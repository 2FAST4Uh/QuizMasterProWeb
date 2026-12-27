package quiz.web;

import quiz.*;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.io.Serializable;
import java.util.*;

@WebServlet(urlPatterns = {"/student/quizzes", "/student/waiting", "/student/exam", "/student/practice", "/student/results", "/student/review"})
public class StudentQuizServlet extends HttpServlet {

    public static class ExamQuestion implements Serializable {
        private static final long serialVersionUID = 1L;
        public int id;
        public String text, expl;
        public String[] opt = new String[4];
        public char[] orig = new char[4];
        public char correct;
        public double marks;
        public int chosen = -1;
    }

    public static class ExamState implements Serializable {
        private static final long serialVersionUID = 1L;
        public int attemptId;
        public int quizId;
        public String title;
        public boolean strict;
        public double negMarks;
        public long startEpochMs;
        public long endEpochMs;
        public int maxWarnings;
        public int warnings;
        public List<ExamQuestion> questions;
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        UserSession u = (UserSession) req.getAttribute("user");
        String path = req.getServletPath();

        if ("/student/quizzes".equals(path)) {
            String visible = "(z.course_id IS NULL OR z.course_id=?) AND (z.semester IS NULL OR z.semester=?) AND (z.section='ALL' OR z.section=?)";
            req.setAttribute("quizzes", DB.query("SELECT z.id, z.title, s.name, z.start_time, z.end_time, z.duration_min, z.max_attempts, z.neg_marks, z.strict, z.pass_percent, "
                    + "CASE WHEN NOW()<z.start_time THEN 'Upcoming' WHEN NOW()>z.end_time THEN 'Closed' ELSE 'Live' END, "
                    + "(SELECT COUNT(*) FROM attempts a WHERE a.quiz_id=z.id AND a.user_id=?) "
                    + "FROM quizzes z JOIN subjects s ON s.id=z.subject_id WHERE " + visible + " ORDER BY z.start_time DESC",
                    u.id, u.courseId, u.semester, u.section));
            req.getRequestDispatcher("/WEB-INF/jsp/student_quizzes.jsp").forward(req, resp);
            return;
        }

        if ("/student/waiting".equals(path)) {
            int quizId = parseInt(req.getParameter("quizId"), 0);
            List<Object[]> rows = DB.query("SELECT z.id, z.title, s.name, z.duration_min, z.neg_marks, z.strict, z.pass_percent, "
                    + "TIMESTAMPDIFF(SECOND, NOW(), z.start_time), TIMESTAMPDIFF(SECOND, NOW(), z.end_time), "
                    + "(SELECT COUNT(*) FROM quiz_questions qq WHERE qq.quiz_id=z.id), z.num_questions, z.max_attempts, "
                    + "(SELECT COUNT(*) FROM attempts a WHERE a.quiz_id=z.id AND a.user_id=?) "
                    + "FROM quizzes z JOIN subjects s ON s.id=z.subject_id WHERE z.id=?", u.id, quizId);
            if (rows.isEmpty()) { resp.sendRedirect(req.getContextPath() + "/student/quizzes"); return; }
            req.setAttribute("quiz", rows.get(0));
            req.setAttribute("maxWarnings", Policy.i("max_warnings", 2));
            req.getRequestDispatcher("/WEB-INF/jsp/student_waiting.jsp").forward(req, resp);
            return;
        }

        if ("/student/exam".equals(path)) {
            int quizId = parseInt(req.getParameter("quizId"), 0);
            HttpSession hs = req.getSession();
            ExamState state = startOrResumeExam(u, quizId, hs, req);
            if (state == null) {
                resp.sendRedirect(req.getContextPath() + "/student/quizzes");
                return;
            }
            req.setAttribute("exam", state);
            req.setAttribute("blockClipboard", Policy.on("block_clipboard"));
            req.setAttribute("watermark", Policy.on("watermark"));
            req.getRequestDispatcher("/WEB-INF/jsp/student_exam.jsp").forward(req, resp);
            return;
        }

        if ("/student/practice".equals(path)) {
            req.setAttribute("subjects", DB.query("SELECT id, name FROM subjects ORDER BY name"));
            String subStr = req.getParameter("subjectId");
            if (subStr != null && !subStr.isEmpty()) {
                int sid = parseInt(subStr, 0);
                String diff = req.getParameter("difficulty");
                int count = Math.min(30, Math.max(1, parseInt(req.getParameter("count"), 10)));
                String sql = "SELECT id,question,option_a,option_b,option_c,option_d,correct_option,marks,explanation FROM questions "
                        + "WHERE subject_id=? " + (diff == null || diff.isEmpty() || "all".equals(diff) ? "" : "AND difficulty=? ")
                        + "ORDER BY RAND() LIMIT " + count;
                List<Object[]> rows = (diff == null || diff.isEmpty() || "all".equals(diff))
                        ? DB.query(sql, sid) : DB.query(sql, sid, diff);
                req.setAttribute("questions", buildQuestions(rows, true));
                req.setAttribute("selectedSubject", sid);
                req.setAttribute("selectedDiff", diff);
                req.setAttribute("selectedCount", count);
            }
            req.getRequestDispatcher("/WEB-INF/jsp/student_practice.jsp").forward(req, resp);
            return;
        }

        if ("/student/results".equals(path)) {
            req.setAttribute("results", DB.query("SELECT a.id, z.title, s.name, a.started_at, a.submitted_at, a.score, a.total_marks, "
                    + "ROUND(a.score/NULLIF(a.total_marks,0)*100,1), z.pass_percent, a.tab_warnings, a.auto_submitted "
                    + "FROM attempts a JOIN quizzes z ON z.id=a.quiz_id JOIN subjects s ON s.id=z.subject_id "
                    + "WHERE a.user_id=? AND a.submitted_at IS NOT NULL ORDER BY a.started_at DESC", u.id));
            req.getRequestDispatcher("/WEB-INF/jsp/student_results.jsp").forward(req, resp);
            return;
        }

        if ("/student/review".equals(path)) {
            int attemptId = parseInt(req.getParameter("attemptId"), 0);
            List<Object[]> att = DB.query("SELECT a.id, z.title, a.score, a.total_marks, ROUND(a.score/NULLIF(a.total_marks,0)*100,1), "
                    + "z.pass_percent, a.started_at, a.submitted_at, a.tab_warnings, a.auto_submitted "
                    + "FROM attempts a JOIN quizzes z ON z.id=a.quiz_id WHERE a.id=? AND a.user_id=?", attemptId, u.id);
            if (att.isEmpty()) { resp.sendRedirect(req.getContextPath() + "/student/results"); return; }
            req.setAttribute("attempt", att.get(0));
            req.setAttribute("items", DB.query("SELECT aa.sort_no, q.question, q.option_a, q.option_b, q.option_c, q.option_d, "
                    + "q.correct_option, aa.chosen, aa.marks_awarded, q.marks, q.explanation "
                    + "FROM attempt_answers aa JOIN questions q ON q.id=aa.question_id WHERE aa.attempt_id=? ORDER BY aa.sort_no", attemptId));
            req.getRequestDispatcher("/WEB-INF/jsp/student_review.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        UserSession u = (UserSession) req.getAttribute("user");
        HttpSession hs = req.getSession();
        String action = req.getParameter("action");
        int attemptId = parseInt(req.getParameter("attemptId"), 0);
        ExamState state = (ExamState) hs.getAttribute("exam_" + attemptId);

        if ("ping".equals(action)) {
            resp.setContentType("application/json;charset=UTF-8");
            if (state == null) {
                resp.getWriter().write("{\"ok\":false}");
                return;
            }
            int answered = parseInt(req.getParameter("answered"), 0);
            DB.update("UPDATE attempts SET last_ping=NOW(), answered=? WHERE id=? AND user_id=?", answered, attemptId, u.id);
            Object msgObj = DB.one("SELECT faculty_msg FROM attempts WHERE id=?", attemptId);
            String fmsg = DB.s(msgObj);
            if (!fmsg.isEmpty()) {
                DB.update("UPDATE attempts SET faculty_msg=NULL WHERE id=?", attemptId);
            }
            resp.getWriter().write("{\"ok\":true,\"facultyMsg\":\"" + HtmlUtil.js(fmsg) + "\"}");
            return;
        }

        if ("violation".equals(action)) {
            resp.setContentType("application/json;charset=UTF-8");
            if (state == null) {
                resp.getWriter().write("{\"autoSubmit\":false,\"warnings\":0,\"max\":2}");
                return;
            }
            String type = req.getParameter("type");
            if (type == null || type.isEmpty()) type = "FOCUS_LOST";
            String detail = req.getParameter("detail");
            if (detail == null) detail = "Browser focus/visibility lost";
            state.warnings++;
            DB.update("UPDATE attempts SET tab_warnings=? WHERE id=? AND user_id=?", state.warnings, attemptId, u.id);
            IntegrityService.report(attemptId, u.id, type, detail);
            AuthService.log(u.id, u.ip, "VIOLATION", type + " attempt=" + attemptId);
            boolean auto = state.strict && state.warnings > state.maxWarnings;
            resp.getWriter().write("{\"warnings\":" + state.warnings + ",\"max\":" + state.maxWarnings + ",\"autoSubmit\":" + auto + "}");
            return;
        }

        if ("submit".equals(action)) {
            if (state == null) {
                resp.sendRedirect(req.getContextPath() + "/student/results");
                return;
            }
            boolean auto = "1".equals(req.getParameter("autoSubmit"));
            double score = 0, total = 0;
            int answeredCount = 0;

            for (int idx = 0; idx < state.questions.size(); idx++) {
                ExamQuestion q = state.questions.get(idx);
                total += q.marks;
                String ans = req.getParameter("q_" + idx);
                int chosenIdx = parseInt(ans, -1);
                Character chosenChar = null;
                double awarded = 0;
                if (chosenIdx >= 0 && chosenIdx < 4) {
                    answeredCount++;
                    chosenChar = Character.valueOf(q.orig[chosenIdx]);
                    if (chosenChar.charValue() == q.correct) {
                        awarded = q.marks;
                    } else {
                        awarded = -state.negMarks;
                    }
                    score += awarded;
                }
                DB.update("INSERT INTO attempt_answers (attempt_id, question_id, sort_no, chosen, marks_awarded) VALUES (?,?,?,?,?) "
                        + "ON DUPLICATE KEY UPDATE chosen=?, marks_awarded=?",
                        attemptId, q.id, idx + 1, chosenChar == null ? null : String.valueOf(chosenChar), awarded,
                        chosenChar == null ? null : String.valueOf(chosenChar), awarded);
            }

            long elapsedSec = (System.currentTimeMillis() - state.startEpochMs) / 1000L;
            if (state.strict && Policy.on("flag_fast_answers") && answeredCount >= 3 && elapsedSec < answeredCount * 2L) {
                IntegrityService.report(attemptId, u.id, "FAST_ANSWERS",
                        answeredCount + " questions answered in " + elapsedSec + "s");
            }

            DB.update("UPDATE attempts SET submitted_at=NOW(), score=?, total_marks=?, tab_warnings=?, auto_submitted=?, answered=? WHERE id=? AND user_id=?",
                    Math.max(0, score), total, state.warnings, auto ? 1 : 0, answeredCount, attemptId, u.id);
            AuthService.log(u.id, u.ip, "QUIZ_SUBMIT", "attempt=" + attemptId + " score=" + score + "/" + total);
            hs.removeAttribute("exam_" + attemptId);
            resp.sendRedirect(req.getContextPath() + "/student/review?attemptId=" + attemptId);
        }
    }

    private ExamState startOrResumeExam(UserSession u, int quizId, HttpSession hs, HttpServletRequest req) {
        List<Object[]> zRows = DB.query("SELECT title, duration_min, max_attempts, num_questions, shuffle_q, shuffle_opt, neg_marks, "
                + "(NOW() BETWEEN start_time AND end_time), TIMESTAMPDIFF(SECOND, NOW(), end_time), strict FROM quizzes WHERE id=?", quizId);
        if (zRows.isEmpty()) { hs.setAttribute("flashError", "Quiz not found."); return null; }
        Object[] z = zRows.get(0);
        if (DB.i(z[7]) == 0) { hs.setAttribute("flashError", "This quiz is not open right now."); return null; }
        int used = DB.i(DB.one("SELECT COUNT(*) FROM attempts WHERE quiz_id=? AND user_id=?", quizId, u.id));
        if (used >= DB.i(z[2])) { hs.setAttribute("flashError", "You have used all attempts for this quiz."); return null; }

        List<Object[]> rawQs = DB.query("SELECT q.id,q.question,q.option_a,q.option_b,q.option_c,q.option_d,q.correct_option,q.marks,q.explanation "
                + "FROM quiz_questions qq JOIN questions q ON q.id=qq.question_id WHERE qq.quiz_id=?", quizId);
        List<ExamQuestion> pool = buildQuestions(rawQs, DB.i(z[5]) == 1);
        if (pool.isEmpty()) { hs.setAttribute("flashError", "This quiz has no questions yet."); return null; }

        if (DB.i(z[4]) == 1) Collections.shuffle(pool);
        int n = DB.i(z[3]);
        List<ExamQuestion> chosen = new ArrayList<ExamQuestion>(n > 0 && n < pool.size() ? pool.subList(0, n) : pool);

        int attemptId = (int) DB.insert("INSERT INTO attempts (quiz_id, user_id, started_at, ip, q_count, last_ping) VALUES (?,?,NOW(),?,?,NOW())",
                quizId, u.id, req.getRemoteAddr(), chosen.size());
        AuthService.log(u.id, u.ip, "QUIZ_START", "quiz=" + quizId + " attempt=" + attemptId);

        int secs = Math.min(DB.i(z[1]) * 60, Math.max(DB.i(z[8]), 10));
        ExamState state = new ExamState();
        state.attemptId = attemptId;
        state.quizId = quizId;
        state.title = DB.s(z[0]);
        state.strict = DB.i(z[9]) == 1;
        state.negMarks = DB.d(z[6]);
        state.startEpochMs = System.currentTimeMillis();
        state.endEpochMs = state.startEpochMs + secs * 1000L;
        state.maxWarnings = Policy.i("max_warnings", 2);
        state.warnings = 0;
        state.questions = chosen;
        hs.setAttribute("exam_" + attemptId, state);
        return state;
    }

    private List<ExamQuestion> buildQuestions(List<Object[]> rows, boolean shuffleOptions) {
        List<ExamQuestion> list = new ArrayList<ExamQuestion>();
        for (Object[] r : rows) {
            ExamQuestion q = new ExamQuestion();
            q.id = DB.i(r[0]);
            q.text = DB.s(r[1]);
            String[] raw = {DB.s(r[2]), DB.s(r[3]), DB.s(r[4]), DB.s(r[5])};
            q.correct = DB.s(r[6]).charAt(0);
            q.marks = DB.d(r[7]);
            q.expl = DB.s(r[8]);
            List<Integer> idx = new ArrayList<Integer>(Arrays.asList(0, 1, 2, 3));
            if (shuffleOptions) Collections.shuffle(idx);
            for (int k = 0; k < 4; k++) {
                q.orig[k] = (char) ('A' + idx.get(k));
                q.opt[k] = raw[idx.get(k)];
            }
            list.add(q);
        }
        return list;
    }

    private int parseInt(String s, int def) {
        try { return Integer.parseInt(s); } catch (Exception e) { return def; }
    }
}
