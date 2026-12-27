package quiz.web;

import quiz.AuthService;
import quiz.DB;
import quiz.Policy;
import quiz.UserSession;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

@WebServlet("/faculty/quizzes")
public class FacultyQuizServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        UserSession u = (UserSession) req.getAttribute("user");
        req.setAttribute("quizzes", DB.query("SELECT z.id, z.title, s.name, COALESCE(c.name,'All courses'), COALESCE(CAST(z.semester AS CHAR),'All'), z.section, "
                + "z.start_time, z.end_time, z.duration_min, z.max_attempts, (SELECT COUNT(*) FROM quiz_questions qq WHERE qq.quiz_id=z.id), z.num_questions, "
                + "z.neg_marks, z.strict, z.pass_percent, z.shuffle_q, z.shuffle_opt "
                + "FROM quizzes z JOIN subjects s ON s.id=z.subject_id LEFT JOIN courses c ON c.id=z.course_id "
                + "WHERE (?=1 OR z.created_by=?) ORDER BY z.start_time DESC", u.isAdmin() ? 1 : 0, u.id));
        req.setAttribute("subjects", DB.query("SELECT id, name FROM subjects ORDER BY name"));
        req.setAttribute("courses", DB.query("SELECT id, name FROM courses ORDER BY name"));
        req.setAttribute("allQuestions", DB.query("SELECT q.id, s.name, q.topic, q.difficulty, q.marks, q.question, q.subject_id "
                + "FROM questions q JOIN subjects s ON s.id=q.subject_id ORDER BY s.name, q.id DESC"));
        req.setAttribute("defaultPass", Policy.get("pass_percent"));

        String editIdStr = req.getParameter("editId");
        if (editIdStr != null && !editIdStr.isEmpty()) {
            int editId = parseInt(editIdStr, 0);
            List<Object[]> qRows = DB.query("SELECT id,title,subject_id,course_id,semester,section,start_time,end_time,duration_min,max_attempts,num_questions,shuffle_q,shuffle_opt,neg_marks,strict,pass_percent FROM quizzes WHERE id=?", editId);
            if (!qRows.isEmpty()) {
                req.setAttribute("editQuiz", qRows.get(0));
                Set<Integer> picked = new HashSet<Integer>();
                for (Object[] r : DB.query("SELECT question_id FROM quiz_questions WHERE quiz_id=?", editId)) {
                    picked.add(DB.i(r[0]));
                }
                req.setAttribute("pickedQuestions", picked);
            }
        }
        req.getRequestDispatcher("/WEB-INF/jsp/faculty_quizzes.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        UserSession u = (UserSession) req.getAttribute("user");
        String action = req.getParameter("action");

        if ("delete".equals(action)) {
            int id = parseInt(req.getParameter("id"), 0);
            DB.update("DELETE FROM attempt_answers WHERE attempt_id IN (SELECT id FROM attempts WHERE quiz_id=?)", id);
            DB.update("DELETE FROM attempts WHERE quiz_id=?", id);
            DB.update("DELETE FROM quiz_questions WHERE quiz_id=?", id);
            DB.update("DELETE FROM quizzes WHERE id=? AND (?=1 OR created_by=?)", id, u.isAdmin() ? 1 : 0, u.id);
            AuthService.log(u.id, u.ip, "QUIZ_DELETE", "id=" + id);
            req.getSession().setAttribute("flashSuccess", "Quiz deleted.");
            resp.sendRedirect(req.getContextPath() + "/faculty/quizzes");
            return;
        }

        int id = parseInt(req.getParameter("id"), 0);
        String title = p(req, "title");
        int subjectId = parseInt(req.getParameter("subjectId"), 0);
        String courseStr = p(req, "courseId");
        Integer courseId = courseStr.isEmpty() || "0".equals(courseStr) ? null : Integer.valueOf(courseStr);
        String semStr = p(req, "semester");
        Integer sem = semStr.isEmpty() || "0".equals(semStr) ? null : Integer.valueOf(semStr);
        String section = p(req, "section").toUpperCase();
        if (section.isEmpty()) section = "ALL";
        String startTime = p(req, "startTime").replace('T', ' ');
        if (startTime.length() == 16) startTime += ":00";
        String endTime = p(req, "endTime").replace('T', ' ');
        if (endTime.length() == 16) endTime += ":00";
        int duration = parseInt(req.getParameter("durationMin"), 15);
        int maxAtt = parseInt(req.getParameter("maxAttempts"), 1);
        int numQ = parseInt(req.getParameter("numQuestions"), 0);
        double neg = 0;
        try { neg = Double.parseDouble(req.getParameter("negMarks")); } catch (Exception ignored) { }
        int passPct = parseInt(req.getParameter("passPercent"), 40);
        int shQ = req.getParameter("shuffleQ") != null ? 1 : 0;
        int shO = req.getParameter("shuffleOpt") != null ? 1 : 0;
        int strict = req.getParameter("strict") != null ? 1 : 0;
        String[] qIds = req.getParameterValues("questionIds");

        if (id > 0) {
            DB.update("UPDATE quizzes SET title=?,subject_id=?,course_id=?,semester=?,section=?,start_time=?,end_time=?,duration_min=?,max_attempts=?,num_questions=?,shuffle_q=?,shuffle_opt=?,neg_marks=?,strict=?,pass_percent=? WHERE id=?",
                    title, subjectId, courseId, sem, section, startTime, endTime, duration, maxAtt, numQ, shQ, shO, neg, strict, passPct, id);
            DB.update("DELETE FROM quiz_questions WHERE quiz_id=?", id);
        } else {
            id = (int) DB.insert("INSERT INTO quizzes (title,subject_id,created_by,course_id,semester,section,start_time,end_time,duration_min,max_attempts,num_questions,shuffle_q,shuffle_opt,neg_marks,strict,pass_percent) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)",
                    title, subjectId, u.id, courseId, sem, section, startTime, endTime, duration, maxAtt, numQ, shQ, shO, neg, strict, passPct);
        }
        if (qIds != null) {
            for (String qid : qIds) {
                DB.update("INSERT IGNORE INTO quiz_questions (quiz_id, question_id) VALUES (?,?)", id, parseInt(qid, 0));
            }
        }
        req.getSession().setAttribute("flashSuccess", "Quiz saved successfully.");
        resp.sendRedirect(req.getContextPath() + "/faculty/quizzes");
    }

    private String p(HttpServletRequest req, String k) {
        String v = req.getParameter(k);
        return v == null ? "" : v.trim();
    }

    private int parseInt(String s, int def) {
        try { return Integer.parseInt(s); } catch (Exception e) { return def; }
    }
}
