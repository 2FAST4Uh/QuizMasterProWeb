package quiz.web;

import quiz.AuthService;
import quiz.DB;
import quiz.OtpService;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

@WebServlet(urlPatterns = {"/register", "/forgot"})
public class RegisterServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if ("/forgot".equals(req.getServletPath())) {
            req.getRequestDispatcher("/WEB-INF/jsp/forgot.jsp").forward(req, resp);
            return;
        }
        loadCourses(req);
        req.getRequestDispatcher("/WEB-INF/jsp/register.jsp").forward(req, resp);
    }

    private void loadCourses(HttpServletRequest req) {
        try {
            List<Object[]> courses = DB.query("SELECT id, name FROM courses ORDER BY name");
            req.setAttribute("courses", courses);
        } catch (Exception e) {
            req.setAttribute("error", "Could not load courses: " + e.getMessage());
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        String action = req.getParameter("action");
        String ip = req.getRemoteAddr();

        if ("/forgot".equals(path)) {
            String email = req.getParameter("email");
            if (email != null) email = email.trim().toLowerCase();
            if ("send_otp".equals(action)) {
                if (!AuthService.validEmail(email) || !AuthService.emailExists(email)) {
                    req.setAttribute("error", "No account found with that email.");
                } else {
                    try {
                        String demo = OtpService.send(email, "password reset");
                        req.setAttribute("otpSent", Boolean.TRUE);
                        req.setAttribute("email", email);
                        req.setAttribute("info", demo != null
                                ? "DEMO MODE (SMTP off): Your reset OTP is " + demo
                                : "A 6-digit OTP was sent to " + email);
                    } catch (Exception e) {
                        req.setAttribute("error", "Could not send OTP: " + e.getMessage());
                    }
                }
                req.getRequestDispatcher("/WEB-INF/jsp/forgot.jsp").forward(req, resp);
                return;
            }
            String otp = req.getParameter("otp");
            String pass = req.getParameter("password");
            String pe = AuthService.passwordError(pass);
            if (pe != null) {
                req.setAttribute("error", pe);
                req.setAttribute("otpSent", Boolean.TRUE);
                req.setAttribute("email", email);
            } else if (!OtpService.check(email, otp)) {
                req.setAttribute("error", "Invalid or expired OTP.");
                req.setAttribute("otpSent", Boolean.TRUE);
                req.setAttribute("email", email);
            } else {
                AuthService.resetPassword(email, pass, ip);
                resp.sendRedirect(req.getContextPath() + "/login?msg=Password+reset+successfully.+Please+sign+in.");
                return;
            }
            req.getRequestDispatcher("/WEB-INF/jsp/forgot.jsp").forward(req, resp);
            return;
        }

        // /register
        loadCourses(req);
        String name = p(req, "fullName");
        String email = p(req, "email").toLowerCase();
        String role = p(req, "role");
        if (!"faculty".equals(role)) role = "student";
        String roll = p(req, "rollNo");
        String courseStr = p(req, "courseId");
        String semStr = p(req, "semester");
        String sec = p(req, "section").toUpperCase();
        String pass = req.getParameter("password");

        if ("send_otp".equals(action)) {
            if (name.isEmpty() || !AuthService.validEmail(email)) {
                req.setAttribute("error", "Enter your full name and a valid email address.");
            } else if (AuthService.emailExists(email)) {
                req.setAttribute("error", "This email is already registered.");
            } else {
                try {
                    String demo = OtpService.send(email, "account registration");
                    req.setAttribute("otpSent", Boolean.TRUE);
                    req.setAttribute("info", demo != null
                            ? "DEMO MODE (SMTP off): Your verification OTP is " + demo
                            : "A 6-digit OTP was sent to " + email);
                } catch (Exception e) {
                    req.setAttribute("error", "Could not send OTP: " + e.getMessage());
                }
            }
            req.getRequestDispatcher("/WEB-INF/jsp/register.jsp").forward(req, resp);
            return;
        }

        String otp = p(req, "otp");
        String pe = AuthService.passwordError(pass);
        if (pe != null) {
            req.setAttribute("error", pe);
            req.setAttribute("otpSent", Boolean.TRUE);
        } else if (!OtpService.check(email, otp)) {
            req.setAttribute("error", "Invalid or expired OTP.");
            req.setAttribute("otpSent", Boolean.TRUE);
        } else {
            Integer courseId = ("student".equals(role) && !courseStr.isEmpty()) ? Integer.valueOf(courseStr) : null;
            Integer sem = ("student".equals(role) && !semStr.isEmpty()) ? Integer.valueOf(semStr) : null;
            String err = AuthService.register(name, email, "student".equals(role) ? roll : "",
                    courseId, sem, "student".equals(role) ? (sec.isEmpty() ? "A" : sec) : null, pass, role, ip);
            if (err != null) {
                req.setAttribute("error", err);
                req.setAttribute("otpSent", Boolean.TRUE);
            } else {
                String msg = "faculty".equals(role)
                        ? "Faculty account created! Waiting for admin approval."
                        : "Account created! Please sign in.";
                resp.sendRedirect(req.getContextPath() + "/login?msg=" + java.net.URLEncoder.encode(msg, "UTF-8"));
                return;
            }
        }
        req.getRequestDispatcher("/WEB-INF/jsp/register.jsp").forward(req, resp);
    }

    private String p(HttpServletRequest req, String name) {
        String v = req.getParameter(name);
        return v == null ? "" : v.trim();
    }
}
