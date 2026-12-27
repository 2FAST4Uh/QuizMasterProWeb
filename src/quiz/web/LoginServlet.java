package quiz.web;

import quiz.AuthService;
import quiz.OtpService;
import quiz.UserSession;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet(urlPatterns = {"/login", "/logout"})
public class LoginServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        if ("/logout".equals(path)) {
            HttpSession hs = req.getSession(false);
            if (hs != null) {
                UserSession u = (UserSession) hs.getAttribute("user");
                AuthService.logout(u);
                hs.invalidate();
            }
            resp.sendRedirect(req.getContextPath() + "/login?msg=Signed+out+successfully.");
            return;
        }

        HttpSession hs = req.getSession(false);
        if (hs != null && hs.getAttribute("user") != null) {
            resp.sendRedirect(req.getContextPath() + "/dashboard");
            return;
        }
        req.getRequestDispatcher("/WEB-INF/jsp/login.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        String ip = req.getRemoteAddr();
        HttpSession hs = req.getSession(true);

        if ("verify2fa".equals(action)) {
            String email = (String) hs.getAttribute("2fa_email");
            String id = (String) hs.getAttribute("2fa_id");
            String pass = (String) hs.getAttribute("2fa_pass");
            String otp = req.getParameter("otp");
            if (email == null || !OtpService.check(email, otp)) {
                req.setAttribute("error", "Invalid or expired 2FA code.");
                req.setAttribute("need2fa", Boolean.TRUE);
                req.setAttribute("email2fa", email);
                req.getRequestDispatcher("/WEB-INF/jsp/login.jsp").forward(req, resp);
                return;
            }
            hs.removeAttribute("2fa_email");
            hs.removeAttribute("2fa_id");
            hs.removeAttribute("2fa_pass");
            AuthService.LoginResult res = AuthService.authenticate(id, pass, ip, true);
            if (res.error != null) {
                req.setAttribute("error", res.error);
                req.getRequestDispatcher("/WEB-INF/jsp/login.jsp").forward(req, resp);
                return;
            }
            hs.setAttribute("user", res.session);
            resp.sendRedirect(req.getContextPath() + "/dashboard");
            return;
        }

        String id = req.getParameter("id");
        String pass = req.getParameter("password");
        if (id == null || id.trim().isEmpty() || pass == null || pass.isEmpty()) {
            req.setAttribute("error", "Enter your username/email and password.");
            req.getRequestDispatcher("/WEB-INF/jsp/login.jsp").forward(req, resp);
            return;
        }

        try {
            AuthService.LoginResult res = AuthService.authenticate(id, pass, ip, false);
            if (res.error != null) {
                req.setAttribute("error", res.error);
                req.getRequestDispatcher("/WEB-INF/jsp/login.jsp").forward(req, resp);
                return;
            }
            if (res.pending2faEmail != null) {
                String demoCode = OtpService.send(res.pending2faEmail, "staff 2FA sign-in");
                hs.setAttribute("2fa_email", res.pending2faEmail);
                hs.setAttribute("2fa_id", id);
                hs.setAttribute("2fa_pass", pass);
                req.setAttribute("need2fa", Boolean.TRUE);
                req.setAttribute("email2fa", res.pending2faEmail);
                if (demoCode != null) {
                    req.setAttribute("info", "DEMO MODE (SMTP not configured): Your 2FA OTP is " + demoCode);
                } else {
                    req.setAttribute("info", "A 6-digit verification code was sent to " + res.pending2faEmail);
                }
                req.getRequestDispatcher("/WEB-INF/jsp/login.jsp").forward(req, resp);
                return;
            }
            hs.setAttribute("user", res.session);
            resp.sendRedirect(req.getContextPath() + "/dashboard");
        } catch (Exception e) {
            req.setAttribute("error", "Database / Server error: " + e.getMessage());
            req.getRequestDispatcher("/WEB-INF/jsp/login.jsp").forward(req, resp);
        }
    }
}
