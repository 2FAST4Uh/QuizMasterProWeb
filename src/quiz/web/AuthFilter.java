package quiz.web;

import quiz.AuthService;
import quiz.UserSession;

import javax.servlet.*;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/** Protects all routes, validates single-session token, and enforces role access. */
@WebFilter("/*")
public class AuthFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) {}

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");

        String ctx = req.getContextPath();
        String path = req.getRequestURI().substring(ctx.length());

        if (path.equals("/") || path.equals("/login") || path.equals("/logout")
                || path.equals("/register") || path.equals("/forgot")
                || path.startsWith("/assets/")) {
            chain.doFilter(request, response);
            return;
        }

        HttpSession httpSession = req.getSession(false);
        UserSession user = (httpSession == null) ? null : (UserSession) httpSession.getAttribute("user");
        if (user == null) {
            resp.sendRedirect(ctx + "/login");
            return;
        }

        if (!AuthService.heartbeat(user)) {
            httpSession.invalidate();
            resp.sendRedirect(ctx + "/login?msg=" + java.net.URLEncoder.encode("Your session expired or was logged out from another device.", "UTF-8"));
            return;
        }

        if (path.startsWith("/admin/") && !user.isAdmin()) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Admin access required.");
            return;
        }
        if (path.startsWith("/faculty/") && !user.isFaculty() && !user.isAdmin()) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Faculty access required.");
            return;
        }
        if (path.startsWith("/student/") && !user.isStudent()) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Student access required.");
            return;
        }

        req.setAttribute("user", user);
        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {}
}
