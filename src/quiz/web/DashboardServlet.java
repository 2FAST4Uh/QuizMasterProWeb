package quiz.web;

import quiz.DB;
import quiz.IntegrityService;
import quiz.UserSession;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.time.LocalDate;
import java.util.*;

@WebServlet("/dashboard")
public class DashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        UserSession u = (UserSession) req.getAttribute("user");

        if (u.isAdmin()) {
            req.setAttribute("sStudents", DB.i(DB.one("SELECT COUNT(*) FROM users WHERE role='student'")));
            req.setAttribute("sFaculty", DB.i(DB.one("SELECT COUNT(*) FROM users WHERE role='faculty' AND active=1")));
            req.setAttribute("sPending", DB.i(DB.one("SELECT COUNT(*) FROM users WHERE role='faculty' AND active=0")));
            req.setAttribute("sQuizzes", DB.i(DB.one("SELECT COUNT(*) FROM quizzes")));
            req.setAttribute("sLive", DB.i(DB.one("SELECT COUNT(*) FROM quizzes WHERE NOW() BETWEEN start_time AND end_time")));
            req.setAttribute("sAttempts", DB.i(DB.one("SELECT COUNT(*) FROM attempts WHERE submitted_at IS NOT NULL")));
            req.setAttribute("sOnline", DB.i(DB.one("SELECT COUNT(*) FROM users WHERE session_token IS NOT NULL AND last_seen > NOW() - INTERVAL 90 SECOND")));
            req.setAttribute("sViolations", DB.i(DB.one("SELECT COUNT(*) FROM violations WHERE created_at > NOW() - INTERVAL 7 DAY")));

            Map<String, Integer> perDay = new HashMap<String, Integer>();
            for (Object[] r : DB.query("SELECT DATE(started_at), COUNT(*) FROM attempts WHERE started_at >= CURDATE() - INTERVAL 6 DAY GROUP BY DATE(started_at)")) {
                perDay.put(DB.s(r[0]), DB.i(r[1]));
            }
            List<String> dayLabels = new ArrayList<String>();
            List<Integer> dayCounts = new ArrayList<Integer>();
            for (int i = 0; i < 7; i++) {
                LocalDate d = LocalDate.now().minusDays(6 - i);
                dayLabels.add(d.getDayOfWeek().toString().substring(0, 3));
                Integer c = perDay.get(d.toString());
                dayCounts.add(c == null ? 0 : c);
            }
            req.setAttribute("dayLabels", dayLabels);
            req.setAttribute("dayCounts", dayCounts);
            req.setAttribute("roleCounts", DB.query("SELECT role, COUNT(*) FROM users GROUP BY role"));
            req.setAttribute("recentActivity", DB.query("SELECT l.created_at, COALESCE(u.username,'-'), l.action, l.details FROM activity_log l LEFT JOIN users u ON u.id=l.user_id ORDER BY l.id DESC LIMIT 12"));
            req.setAttribute("recentViolations", DB.query("SELECT v.created_at, u.full_name, COALESCE(z.title,'-'), v.type, v.detail "
                    + "FROM violations v JOIN users u ON u.id=v.user_id LEFT JOIN attempts a ON a.id=v.attempt_id LEFT JOIN quizzes z ON z.id=a.quiz_id "
                    + "ORDER BY v.id DESC LIMIT 12"));
            req.getRequestDispatcher("/WEB-INF/jsp/admin_home.jsp").forward(req, resp);
            return;
        }

        if (u.isFaculty()) {
            int me = u.id;
            req.setAttribute("sQuestions", DB.i(DB.one("SELECT COUNT(*) FROM questions WHERE created_by=?", me)));
            req.setAttribute("sQuizzes", DB.i(DB.one("SELECT COUNT(*) FROM quizzes WHERE created_by=?", me)));
            req.setAttribute("sLive", DB.i(DB.one("SELECT COUNT(*) FROM quizzes WHERE created_by=? AND NOW() BETWEEN start_time AND end_time", me)));
            req.setAttribute("sAttempts", DB.i(DB.one("SELECT COUNT(*) FROM attempts a JOIN quizzes z ON z.id=a.quiz_id WHERE z.created_by=? AND a.submitted_at IS NOT NULL", me)));
            Object pr = DB.one("SELECT AVG(CASE WHEN a.score/NULLIF(a.total_marks,0)*100 >= z.pass_percent THEN 100 ELSE 0 END) FROM attempts a JOIN quizzes z ON z.id=a.quiz_id WHERE z.created_by=? AND a.submitted_at IS NOT NULL", me);
            req.setAttribute("sPassRate", pr == null ? "-" : String.format("%.0f%%", DB.d(pr)));
            req.setAttribute("sFlags", DB.i(DB.one("SELECT COUNT(*) FROM violations v JOIN attempts a ON a.id=v.attempt_id JOIN quizzes z ON z.id=a.quiz_id WHERE z.created_by=?", me)));
            req.setAttribute("myQuizzes", DB.query("SELECT z.id, z.title, s.name, z.start_time, z.end_time, CASE WHEN NOW()<z.start_time THEN 'Upcoming' WHEN NOW()>z.end_time THEN 'Closed' ELSE 'Live' END, "
                    + "(SELECT COUNT(*) FROM attempts a WHERE a.quiz_id=z.id) FROM quizzes z JOIN subjects s ON s.id=z.subject_id WHERE z.created_by=? ORDER BY z.start_time DESC LIMIT 15", me));
            req.setAttribute("myViolations", DB.query("SELECT v.created_at, u.full_name, COALESCE(z.title,'-'), v.type, v.detail "
                    + "FROM violations v JOIN users u ON u.id=v.user_id JOIN attempts a ON a.id=v.attempt_id JOIN quizzes z ON z.id=a.quiz_id "
                    + "WHERE z.created_by=? ORDER BY v.id DESC LIMIT 12", me));
            req.getRequestDispatcher("/WEB-INF/jsp/faculty_home.jsp").forward(req, resp);
            return;
        }

        // Student
        String visible = "(z.course_id IS NULL OR z.course_id=?) AND (z.semester IS NULL OR z.semester=?) AND (z.section='ALL' OR z.section=?)";
        req.setAttribute("sLive", DB.i(DB.one("SELECT COUNT(*) FROM quizzes z WHERE " + visible + " AND NOW() BETWEEN z.start_time AND z.end_time", u.courseId, u.semester, u.section)));
        req.setAttribute("sUpcoming", DB.i(DB.one("SELECT COUNT(*) FROM quizzes z WHERE " + visible + " AND NOW() < z.start_time", u.courseId, u.semester, u.section)));
        req.setAttribute("sDone", DB.i(DB.one("SELECT COUNT(*) FROM attempts WHERE user_id=? AND submitted_at IS NOT NULL", u.id)));
        Object avg = DB.one("SELECT AVG(score/NULLIF(total_marks,0)*100) FROM attempts WHERE user_id=? AND submitted_at IS NOT NULL", u.id);
        req.setAttribute("sAvg", avg == null ? "-" : String.format("%.1f%%", DB.d(avg)));

        int rank = 0, total = 0, pos = 0;
        for (Object[] r : DB.query("SELECT user_id, AVG(score/NULLIF(total_marks,0)*100) a FROM attempts WHERE submitted_at IS NOT NULL GROUP BY user_id ORDER BY a DESC")) {
            pos++;
            total++;
            if (DB.i(r[0]) == u.id) rank = pos;
        }
        req.setAttribute("sRank", rank == 0 ? "-" : ("#" + rank + " / " + total));
        int intScore = IntegrityService.score(u.id);
        req.setAttribute("sIntegrity", intScore + "/100 (" + IntegrityService.label(intScore) + ")");

        List<Object[]> nextQuiz = DB.query("SELECT z.id, z.title, TIMESTAMPDIFF(SECOND,NOW(),z.start_time), TIMESTAMPDIFF(SECOND,NOW(),z.end_time) FROM quizzes z WHERE "
                + visible + " AND z.end_time>NOW() AND (SELECT COUNT(*) FROM attempts a WHERE a.quiz_id=z.id AND a.user_id=?) < z.max_attempts "
                + "ORDER BY CASE WHEN NOW()>=z.start_time THEN 0 ELSE 1 END, z.start_time LIMIT 1",
                u.courseId, u.semester, u.section, u.id);
        if (!nextQuiz.isEmpty()) req.setAttribute("nextQuiz", nextQuiz.get(0));

        req.setAttribute("availQuizzes", DB.query("SELECT z.id, z.title, s.name, z.end_time, z.duration_min, CASE WHEN NOW()<z.start_time THEN 'Upcoming' ELSE 'Live' END, "
                + "(SELECT COUNT(*) FROM attempts a WHERE a.quiz_id=z.id AND a.user_id=?), z.max_attempts "
                + "FROM quizzes z JOIN subjects s ON s.id=z.subject_id WHERE " + visible + " AND z.end_time>NOW() ORDER BY z.start_time",
                u.id, u.courseId, u.semester, u.section));
        req.setAttribute("latestResults", DB.query("SELECT a.id, z.title, a.started_at, a.score, a.total_marks, ROUND(a.score/NULLIF(a.total_marks,0)*100,1) "
                + "FROM attempts a JOIN quizzes z ON z.id=a.quiz_id WHERE a.user_id=? AND a.submitted_at IS NOT NULL ORDER BY a.started_at DESC LIMIT 8", u.id));
        req.getRequestDispatcher("/WEB-INF/jsp/student_home.jsp").forward(req, resp);
    }
}
