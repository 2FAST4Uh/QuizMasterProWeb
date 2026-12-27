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

@WebServlet(urlPatterns = {"/student/progress", "/student/integrity", "/student/leaderboard"})
public class StudentProgressServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        UserSession u = (UserSession) req.getAttribute("user");
        String path = req.getServletPath();

        if ("/student/progress".equals(path)) {
            req.setAttribute("subjectStats", DB.query("SELECT s.name, COUNT(*), ROUND(AVG(a.score/NULLIF(a.total_marks,0)*100),1), "
                    + "ROUND(MAX(a.score/NULLIF(a.total_marks,0)*100),1) "
                    + "FROM attempts a JOIN quizzes z ON z.id=a.quiz_id JOIN subjects s ON s.id=z.subject_id "
                    + "WHERE a.user_id=? AND a.submitted_at IS NOT NULL GROUP BY s.name ORDER BY s.name", u.id));
            req.setAttribute("history", DB.query("SELECT z.title, a.started_at, a.score, a.total_marks, ROUND(a.score/NULLIF(a.total_marks,0)*100,1) "
                    + "FROM attempts a JOIN quizzes z ON z.id=a.quiz_id WHERE a.user_id=? AND a.submitted_at IS NOT NULL ORDER BY a.started_at DESC LIMIT 20", u.id));
            req.getRequestDispatcher("/WEB-INF/jsp/student_progress.jsp").forward(req, resp);
            return;
        }

        if ("/student/integrity".equals(path)) {
            int score = IntegrityService.score(u.id);
            req.setAttribute("intScore", score);
            req.setAttribute("intLabel", IntegrityService.label(score));
            req.setAttribute("violations", DB.query("SELECT v.created_at, COALESCE(z.title,'-'), v.type, v.detail "
                    + "FROM violations v LEFT JOIN attempts a ON a.id=v.attempt_id LEFT JOIN quizzes z ON z.id=a.quiz_id "
                    + "WHERE v.user_id=? ORDER BY v.id DESC LIMIT 50", u.id));
            req.getRequestDispatcher("/WEB-INF/jsp/student_integrity.jsp").forward(req, resp);
            return;
        }

        // /student/leaderboard
        req.setAttribute("leaders", DB.query("SELECT u.id, COALESCE(u.roll_no,u.username), u.full_name, COALESCE(c.name,'-'), "
                + "COUNT(a.id), ROUND(AVG(a.score/NULLIF(a.total_marks,0)*100),1) avg_pct "
                + "FROM attempts a JOIN users u ON u.id=a.user_id LEFT JOIN courses c ON c.id=u.course_id "
                + "WHERE a.submitted_at IS NOT NULL GROUP BY u.id, u.roll_no, u.username, u.full_name, c.name "
                + "ORDER BY avg_pct DESC LIMIT 30"));
        req.getRequestDispatcher("/WEB-INF/jsp/student_leaderboard.jsp").forward(req, resp);
    }
}
