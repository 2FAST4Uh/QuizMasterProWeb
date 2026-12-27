package quiz.web;

import quiz.*;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

@WebServlet(urlPatterns = {"/settings", "/support", "/alerts", "/calendar"})
public class CommonServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        UserSession u = (UserSession) req.getAttribute("user");
        String path = req.getServletPath();

        if ("/settings".equals(path)) {
            req.setAttribute("profile", DB.query("SELECT username, full_name, email, role, COALESCE(roll_no,'-') FROM users WHERE id=?", u.id).get(0));
            req.getRequestDispatcher("/WEB-INF/jsp/settings.jsp").forward(req, resp);
            return;
        }

        if ("/support".equals(path)) {
            req.setAttribute("supportEmail", Config.get("support.email", "support@quizpro.local"));
            req.setAttribute("supportPhone", Config.get("support.phone", "+91-00000-00000"));
            req.setAttribute("maxWarnings", Policy.i("max_warnings", 2));
            req.setAttribute("blockClipboard", Policy.on("block_clipboard"));
            req.setAttribute("watermark", Policy.on("watermark"));
            req.getRequestDispatcher("/WEB-INF/jsp/support.jsp").forward(req, resp);
            return;
        }

        if ("/alerts".equals(path)) {
            List<String[]> alerts = new ArrayList<String[]>();
            if (u.isAdmin()) {
                int pending = DB.i(DB.one("SELECT COUNT(*) FROM users WHERE role='faculty' AND active=0"));
                if (pending > 0) alerts.add(new String[]{"Pending Faculty", pending + " faculty account(s) waiting for approval.", "warning"});
                int viol = DB.i(DB.one("SELECT COUNT(*) FROM violations WHERE created_at > NOW() - INTERVAL 24 HOUR"));
                if (viol > 0) alerts.add(new String[]{"Integrity Alerts", viol + " proctoring violation(s) in the last 24 hours.", "danger"});
            } else if (u.isFaculty()) {
                int live = DB.i(DB.one("SELECT COUNT(*) FROM quizzes WHERE created_by=? AND NOW() BETWEEN start_time AND end_time", u.id));
                if (live > 0) alerts.add(new String[]{"Live Quizzes", "You have " + live + " quiz(zes) currently open to students.", "success"});
                int viol = DB.i(DB.one("SELECT COUNT(*) FROM violations v JOIN attempts a ON a.id=v.attempt_id JOIN quizzes z ON z.id=a.quiz_id WHERE z.created_by=? AND v.created_at > NOW() - INTERVAL 24 HOUR", u.id));
                if (viol > 0) alerts.add(new String[]{"Student Violations", viol + " violation(s) on your quizzes in the last 24h.", "danger"});
            } else {
                String visible = "(z.course_id IS NULL OR z.course_id=?) AND (z.semester IS NULL OR z.semester=?) AND (z.section='ALL' OR z.section=?)";
                int live = DB.i(DB.one("SELECT COUNT(*) FROM quizzes z WHERE " + visible + " AND NOW() BETWEEN z.start_time AND z.end_time", u.courseId, u.semester, u.section));
                if (live > 0) alerts.add(new String[]{"Live Exam", "You have " + live + " live quiz(zes) available right now!", "success"});
            }
            req.setAttribute("alerts", alerts);
            req.getRequestDispatcher("/WEB-INF/jsp/alerts.jsp").forward(req, resp);
            return;
        }

        // /calendar
        req.setAttribute("events", DB.query("SELECT z.title, s.name, z.start_time, z.end_time, z.duration_min, "
                + "CASE WHEN NOW()<z.start_time THEN 'Upcoming' WHEN NOW()>z.end_time THEN 'Closed' ELSE 'Live' END "
                + "FROM quizzes z JOIN subjects s ON s.id=z.subject_id "
                + "WHERE z.end_time >= NOW() AND z.start_time <= NOW() + INTERVAL 30 DAY ORDER BY z.start_time"));
        req.getRequestDispatcher("/WEB-INF/jsp/calendar.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        UserSession u = (UserSession) req.getAttribute("user");
        if ("/settings".equals(req.getServletPath())) {
            String action = req.getParameter("action");
            if ("profile".equals(action)) {
                String name = req.getParameter("fullName");
                if (name != null && !name.trim().isEmpty()) {
                    DB.update("UPDATE users SET full_name=? WHERE id=?", name.trim(), u.id);
                    u.fullName = name.trim();
                    req.getSession().setAttribute("flashSuccess", "Profile updated.");
                }
            } else if ("password".equals(action)) {
                String err = AuthService.changePassword(u, req.getParameter("oldPass"), req.getParameter("newPass"));
                if (err != null) req.getSession().setAttribute("flashError", err);
                else req.getSession().setAttribute("flashSuccess", "Password changed successfully.");
            }
            resp.sendRedirect(req.getContextPath() + "/settings");
        }
    }
}
