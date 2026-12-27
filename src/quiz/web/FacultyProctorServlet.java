package quiz.web;

import quiz.*;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

@WebServlet(urlPatterns = {"/faculty/proctor", "/faculty/analytics", "/faculty/violations"})
public class FacultyProctorServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        UserSession u = (UserSession) req.getAttribute("user");
        String path = req.getServletPath();
        boolean all = u.isAdmin();

        if ("/faculty/proctor".equals(path)) {
            int maxW = Policy.i("max_warnings", 2);
            List<Object[]> rows = DB.query("SELECT a.id, COALESCE(u.roll_no,u.username), u.full_name, z.title, a.answered, a.q_count, a.tab_warnings, "
                    + "(SELECT COUNT(*) FROM violations v WHERE v.attempt_id=a.id), TIMESTAMPDIFF(SECOND, COALESCE(a.last_ping,a.started_at), NOW()) "
                    + "FROM attempts a JOIN users u ON u.id=a.user_id JOIN quizzes z ON z.id=a.quiz_id "
                    + "WHERE a.submitted_at IS NULL AND a.started_at > NOW() - INTERVAL 6 HOUR AND (?=1 OR z.created_by=?) ORDER BY a.started_at DESC",
                    all ? 1 : 0, u.id);
            if ("1".equals(req.getParameter("json"))) {
                resp.setContentType("application/json;charset=UTF-8");
                StringBuilder sb = new StringBuilder("[");
                for (int i = 0; i < rows.size(); i++) {
                    Object[] r = rows.get(i);
                    int warns = DB.i(r[6]), viol = DB.i(r[7]), seen = DB.i(r[8]);
                    String status = seen > 45 ? "Offline" : (warns > maxW) ? "Flagged" : (warns > 0 || viol > 0) ? "Warning" : "Compliant";
                    if (i > 0) sb.append(",");
                    sb.append("{\"id\":").append(DB.i(r[0]))
                      .append(",\"roll\":\"").append(HtmlUtil.js(r[1]))
                      .append("\",\"name\":\"").append(HtmlUtil.js(r[2]))
                      .append("\",\"quiz\":\"").append(HtmlUtil.js(r[3]))
                      .append("\",\"progress\":\"").append(DB.i(r[4])).append(" / ").append(DB.i(r[5]))
                      .append("\",\"warnings\":").append(warns)
                      .append(",\"violations\":").append(viol)
                      .append(",\"seen\":").append(seen)
                      .append(",\"status\":\"").append(status).append("\"}");
                }
                sb.append("]");
                resp.getWriter().write(sb.toString());
                return;
            }
            req.setAttribute("liveRows", rows);
            req.setAttribute("maxWarnings", maxW);
            req.getRequestDispatcher("/WEB-INF/jsp/faculty_proctor.jsp").forward(req, resp);
            return;
        }

        if ("/faculty/analytics".equals(path)) {
            int quizId = parseInt(req.getParameter("quizId"), 0);
            if ("csv".equals(req.getParameter("export")) && quizId > 0) {
                resp.setContentType("text/csv;charset=UTF-8");
                resp.setHeader("Content-Disposition", "attachment; filename=\"quiz_" + quizId + "_results.csv\"");
                PrintWriter out = resp.getWriter();
                out.println("Roll No,Student,Started,Submitted,Score,Total,Percent,Status,Warnings,AutoSubmitted");
                for (Object[] r : DB.query("SELECT COALESCE(u.roll_no,u.username), u.full_name, a.started_at, a.submitted_at, a.score, a.total_marks, "
                        + "ROUND(a.score/NULLIF(a.total_marks,0)*100,1), CASE WHEN a.score/NULLIF(a.total_marks,0)*100 >= z.pass_percent THEN 'PASS' ELSE 'FAIL' END, "
                        + "a.tab_warnings, a.auto_submitted FROM attempts a JOIN users u ON u.id=a.user_id JOIN quizzes z ON z.id=a.quiz_id "
                        + "WHERE a.quiz_id=? AND a.submitted_at IS NOT NULL ORDER BY a.score DESC", quizId)) {
                    out.println(HtmlUtil.csv(r[0]) + "," + HtmlUtil.csv(r[1]) + "," + HtmlUtil.csv(r[2]) + "," + HtmlUtil.csv(r[3])
                            + "," + r[4] + "," + r[5] + "," + r[6] + "," + r[7] + "," + r[8] + "," + r[9]);
                }
                return;
            }

            List<Object[]> quizzes = DB.query("SELECT id, title FROM quizzes WHERE (?=1 OR created_by=?) ORDER BY start_time DESC", all ? 1 : 0, u.id);
            req.setAttribute("quizzes", quizzes);
            if (quizId == 0 && !quizzes.isEmpty()) quizId = DB.i(quizzes.get(0)[0]);
            req.setAttribute("selectedQuizId", quizId);
            if (quizId > 0) {
                req.setAttribute("summary", DB.query("SELECT COUNT(*), ROUND(AVG(a.score/NULLIF(a.total_marks,0)*100),1), "
                        + "ROUND(MAX(a.score/NULLIF(a.total_marks,0)*100),1), "
                        + "ROUND(AVG(CASE WHEN a.score/NULLIF(a.total_marks,0)*100 >= z.pass_percent THEN 100 ELSE 0 END),1) "
                        + "FROM attempts a JOIN quizzes z ON z.id=a.quiz_id WHERE a.quiz_id=? AND a.submitted_at IS NOT NULL", quizId).get(0));
                req.setAttribute("attempts", DB.query("SELECT COALESCE(u.roll_no,u.username), u.full_name, a.started_at, a.score, a.total_marks, "
                        + "ROUND(a.score/NULLIF(a.total_marks,0)*100,1), CASE WHEN a.score/NULLIF(a.total_marks,0)*100 >= z.pass_percent THEN 'PASS' ELSE 'FAIL' END, "
                        + "a.tab_warnings, a.auto_submitted FROM attempts a JOIN users u ON u.id=a.user_id JOIN quizzes z ON z.id=a.quiz_id "
                        + "WHERE a.quiz_id=? AND a.submitted_at IS NOT NULL ORDER BY a.score DESC", quizId));
            }
            req.getRequestDispatcher("/WEB-INF/jsp/faculty_analytics.jsp").forward(req, resp);
            return;
        }

        // /faculty/violations
        req.setAttribute("violations", DB.query("SELECT v.created_at, u.full_name, COALESCE(u.roll_no,u.username), COALESCE(z.title,'-'), v.type, v.detail "
                + "FROM violations v JOIN users u ON u.id=v.user_id LEFT JOIN attempts a ON a.id=v.attempt_id LEFT JOIN quizzes z ON z.id=a.quiz_id "
                + "WHERE (?=1 OR z.created_by=?) ORDER BY v.id DESC LIMIT 100", all ? 1 : 0, u.id));
        req.getRequestDispatcher("/WEB-INF/jsp/faculty_violations.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        UserSession u = (UserSession) req.getAttribute("user");
        if ("/faculty/proctor".equals(req.getServletPath())) {
            int attemptId = parseInt(req.getParameter("attemptId"), 0);
            String msg = req.getParameter("message");
            if (msg != null && !msg.trim().isEmpty()) {
                DB.update("UPDATE attempts SET faculty_msg=? WHERE id=?", msg.trim(), attemptId);
                AuthService.log(u.id, u.ip, "PROCTOR_WARNING", "attempt=" + attemptId + " " + msg.trim());
                req.getSession().setAttribute("flashSuccess", "Warning sent to student.");
            }
            resp.sendRedirect(req.getContextPath() + "/faculty/proctor");
        }
    }

    private int parseInt(String s, int def) {
        try { return Integer.parseInt(s); } catch (Exception e) { return def; }
    }
}
