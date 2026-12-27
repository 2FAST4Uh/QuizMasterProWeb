package quiz.web;

import quiz.*;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.Part;
import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.io.PrintWriter;
import java.nio.charset.StandardCharsets;
import java.util.HashMap;
import java.util.Map;

@WebServlet(urlPatterns = {"/admin/users", "/admin/master", "/admin/policy", "/admin/logs", "/admin/violations", "/admin/backup"})
@MultipartConfig(maxFileSize = 5 * 1024 * 1024)
public class AdminServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();

        if ("/admin/users".equals(path)) {
            req.setAttribute("users", DB.query("SELECT u.id, u.username, u.full_name, u.role, COALESCE(u.email,'-'), COALESCE(u.roll_no,'-'), "
                    + "COALESCE(c.name,'-'), COALESCE(CAST(u.semester AS CHAR),'-'), COALESCE(u.section,'-'), u.active, "
                    + "(u.session_token IS NOT NULL AND u.last_seen > NOW() - INTERVAL 90 SECOND) "
                    + "FROM users u LEFT JOIN courses c ON c.id=u.course_id ORDER BY u.active ASC, u.role, u.id DESC"));
            req.setAttribute("courses", DB.query("SELECT id, name FROM courses ORDER BY name"));
            req.getRequestDispatcher("/WEB-INF/jsp/admin_users.jsp").forward(req, resp);
            return;
        }

        if ("/admin/master".equals(path)) {
            req.setAttribute("depts", DB.query("SELECT id, name FROM departments ORDER BY name"));
            req.setAttribute("courses", DB.query("SELECT c.id, c.name, d.name FROM courses c JOIN departments d ON d.id=c.dept_id ORDER BY c.name"));
            req.setAttribute("subjects", DB.query("SELECT s.id, s.name, c.name, s.semester FROM subjects s JOIN courses c ON c.id=s.course_id ORDER BY c.name, s.semester, s.name"));
            req.getRequestDispatcher("/WEB-INF/jsp/admin_master.jsp").forward(req, resp);
            return;
        }

        if ("/admin/policy".equals(path)) {
            String[] keys = {"max_warnings", "block_clipboard", "scan_apps", "block_extra_monitor",
                    "flag_fast_answers", "watermark", "staff_2fa", "pass_percent", "auto_backup", "banned_apps"};
            Map<String, String> vals = new HashMap<String, String>();
            for (String k : keys) vals.put(k, Policy.get(k));
            req.setAttribute("policy", vals);
            req.getRequestDispatcher("/WEB-INF/jsp/admin_policy.jsp").forward(req, resp);
            return;
        }

        if ("/admin/logs".equals(path)) {
            req.setAttribute("logs", DB.query("SELECT l.created_at, COALESCE(u.username,'-'), l.action, l.details, l.ip "
                    + "FROM activity_log l LEFT JOIN users u ON u.id=l.user_id ORDER BY l.id DESC LIMIT 200"));
            req.getRequestDispatcher("/WEB-INF/jsp/admin_logs.jsp").forward(req, resp);
            return;
        }

        if ("/admin/violations".equals(path)) {
            req.setAttribute("violations", DB.query("SELECT v.created_at, u.full_name, COALESCE(u.roll_no,u.username), COALESCE(z.title,'-'), v.type, v.detail "
                    + "FROM violations v JOIN users u ON u.id=v.user_id LEFT JOIN attempts a ON a.id=v.attempt_id LEFT JOIN quizzes z ON z.id=a.quiz_id "
                    + "ORDER BY v.id DESC LIMIT 200"));
            req.getRequestDispatcher("/WEB-INF/jsp/faculty_violations.jsp").forward(req, resp);
            return;
        }

        if ("/admin/backup".equals(path)) {
            resp.setContentType("application/sql;charset=UTF-8");
            resp.setHeader("Content-Disposition", "attachment; filename=\"quizdb_backup.sql\"");
            PrintWriter out = resp.getWriter();
            out.println("-- QuizMaster Pro Web SQL Backup");
            out.println("USE quizdb;");
            String[] tables = {"departments", "courses", "subjects", "settings"};
            for (String t : tables) {
                out.println("-- Table: " + t);
                for (Object[] r : DB.query("SELECT * FROM " + t)) {
                    StringBuilder sb = new StringBuilder("INSERT IGNORE INTO " + t + " VALUES (");
                    for (int i = 0; i < r.length; i++) {
                        if (i > 0) sb.append(",");
                        if (r[i] == null) sb.append("NULL");
                        else if (r[i] instanceof Number) sb.append(r[i]);
                        else sb.append("'").append(r[i].toString().replace("'", "''")).append("'");
                    }
                    sb.append(");");
                    out.println(sb.toString());
                }
            }
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        UserSession u = (UserSession) req.getAttribute("user");
        String path = req.getServletPath();
        String action = req.getParameter("action");

        if ("/admin/users".equals(path)) {
            if ("toggle".equals(action)) {
                int id = parseInt(req.getParameter("id"), 0);
                DB.update("UPDATE users SET active = 1 - active WHERE id=? AND id<>?", id, u.id);
                req.getSession().setAttribute("flashSuccess", "User status updated.");
            } else if ("force_logout".equals(action)) {
                int id = parseInt(req.getParameter("id"), 0);
                DB.update("UPDATE users SET session_token=NULL WHERE id=?", id);
                AuthService.log(u.id, u.ip, "FORCE_LOGOUT", "targetUser=" + id);
                req.getSession().setAttribute("flashSuccess", "User session terminated.");
            } else if ("delete".equals(action)) {
                int id = parseInt(req.getParameter("id"), 0);
                if (id != u.id) {
                    DB.update("DELETE FROM violations WHERE user_id=?", id);
                    DB.update("DELETE FROM attempt_answers WHERE attempt_id IN (SELECT id FROM attempts WHERE user_id=?)", id);
                    DB.update("DELETE FROM attempts WHERE user_id=?", id);
                    DB.update("DELETE FROM users WHERE id=?", id);
                    AuthService.log(u.id, u.ip, "USER_DELETE", "targetUser=" + id);
                    req.getSession().setAttribute("flashSuccess", "User deleted.");
                }
            } else if ("create".equals(action)) {
                String username = p(req, "username");
                String fullName = p(req, "fullName");
                String role = p(req, "role");
                String email = p(req, "email").toLowerCase();
                String pass = req.getParameter("password");
                String courseStr = p(req, "courseId");
                Integer cid = courseStr.isEmpty() ? null : Integer.valueOf(courseStr);
                Integer sem = p(req, "semester").isEmpty() ? null : Integer.valueOf(p(req, "semester"));
                String sec = p(req, "section").isEmpty() ? null : p(req, "section").toUpperCase();
                try {
                    DB.update("INSERT INTO users (username,password,full_name,role,roll_no,course_id,semester,section,email,active) VALUES (?,?,?,?,?,?,?,?,?,1)",
                            username, AuthService.hash(pass), fullName, role, "student".equals(role) ? username : null, cid, sem, sec, email.isEmpty() ? null : email);
                    req.getSession().setAttribute("flashSuccess", "User created.");
                } catch (Exception e) {
                    req.getSession().setAttribute("flashError", "Could not create user: " + e.getMessage());
                }
            } else if ("csv".equals(action)) {
                try {
                    Part part = req.getPart("csvFile");
                    Map<String, Integer> cMap = new HashMap<String, Integer>();
                    for (Object[] r : DB.query("SELECT id, LOWER(name) FROM courses")) cMap.put(DB.s(r[1]), DB.i(r[0]));
                    int added = 0;
                    try (BufferedReader br = new BufferedReader(new InputStreamReader(part.getInputStream(), StandardCharsets.UTF_8))) {
                        String line;
                        boolean first = true;
                        while ((line = br.readLine()) != null) {
                            if (line.trim().isEmpty()) continue;
                            String[] cols = line.split(",");
                            if (first && cols[0].trim().equalsIgnoreCase("roll_no")) { first = false; continue; }
                            first = false;
                            if (cols.length < 5) continue;
                            String roll = cols[0].trim(), name = cols[1].trim(), cname = cols[2].trim().toLowerCase();
                            int sem = parseInt(cols[3].trim(), 1);
                            String sec = cols[4].trim().toUpperCase();
                            Integer cid = cMap.get(cname);
                            DB.update("INSERT IGNORE INTO users (username,password,full_name,role,roll_no,course_id,semester,section,active) VALUES (?,?,?,'student',?,?,?,?,1)",
                                    roll, AuthService.hash(roll), name, roll, cid, sem, sec);
                            added++;
                        }
                    }
                    req.getSession().setAttribute("flashSuccess", "Imported " + added + " students.");
                } catch (Exception e) {
                    req.getSession().setAttribute("flashError", "CSV import failed: " + e.getMessage());
                }
            }
            resp.sendRedirect(req.getContextPath() + "/admin/users");
            return;
        }

        if ("/admin/master".equals(path)) {
            try {
                if ("add_dept".equals(action)) DB.update("INSERT INTO departments (name) VALUES (?)", p(req, "name"));
                else if ("del_dept".equals(action)) DB.update("DELETE FROM departments WHERE id=?", parseInt(req.getParameter("id"), 0));
                else if ("add_course".equals(action)) DB.update("INSERT INTO courses (dept_id, name) VALUES (?,?)", parseInt(req.getParameter("deptId"), 0), p(req, "name"));
                else if ("del_course".equals(action)) DB.update("DELETE FROM courses WHERE id=?", parseInt(req.getParameter("id"), 0));
                else if ("add_subject".equals(action)) DB.update("INSERT INTO subjects (course_id, semester, name) VALUES (?,?,?)",
                        parseInt(req.getParameter("courseId"), 0), parseInt(req.getParameter("semester"), 1), p(req, "name"));
                else if ("del_subject".equals(action)) DB.update("DELETE FROM subjects WHERE id=?", parseInt(req.getParameter("id"), 0));
                req.getSession().setAttribute("flashSuccess", "Master data updated.");
            } catch (Exception e) {
                req.getSession().setAttribute("flashError", "Operation failed (item may be in use): " + e.getMessage());
            }
            resp.sendRedirect(req.getContextPath() + "/admin/master");
            return;
        }

        if ("/admin/policy".equals(path)) {
            Policy.set("max_warnings", String.valueOf(parseInt(req.getParameter("max_warnings"), 2)));
            Policy.set("pass_percent", String.valueOf(parseInt(req.getParameter("pass_percent"), 40)));
            Policy.set("block_clipboard", req.getParameter("block_clipboard") != null ? "1" : "0");
            Policy.set("scan_apps", req.getParameter("scan_apps") != null ? "1" : "0");
            Policy.set("block_extra_monitor", req.getParameter("block_extra_monitor") != null ? "1" : "0");
            Policy.set("flag_fast_answers", req.getParameter("flag_fast_answers") != null ? "1" : "0");
            Policy.set("watermark", req.getParameter("watermark") != null ? "1" : "0");
            Policy.set("staff_2fa", req.getParameter("staff_2fa") != null ? "1" : "0");
            Policy.set("auto_backup", req.getParameter("auto_backup") != null ? "1" : "0");
            Policy.set("banned_apps", p(req, "banned_apps"));
            AuthService.log(u.id, u.ip, "POLICY_UPDATE", "updated policy settings");
            req.getSession().setAttribute("flashSuccess", "Policy settings saved.");
            resp.sendRedirect(req.getContextPath() + "/admin/policy");
        }
    }

    private String p(HttpServletRequest req, String k) {
        String v = req.getParameter(k);
        return v == null ? "" : v.trim();
    }

    private int parseInt(String s, int def) {
        try { return Integer.parseInt(s); } catch (Exception e) { return def; }
    }
}
