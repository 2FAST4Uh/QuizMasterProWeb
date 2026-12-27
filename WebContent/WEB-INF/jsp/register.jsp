<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, quiz.HtmlUtil, quiz.DB" %>
<%
    String ctx = request.getContextPath();
    String err = (String) request.getAttribute("error");
    String info = (String) request.getAttribute("info");
    boolean otpSent = Boolean.TRUE.equals(request.getAttribute("otpSent"));
    @SuppressWarnings("unchecked")
    List<Object[]> courses = (List<Object[]>) request.getAttribute("courses");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Register - QuizMaster Pro</title>
    <link rel="stylesheet" href="<%= ctx %>/assets/app.css?v=4">
    <script>(function(){try{var t=localStorage.getItem('qmp_theme');if(t)document.documentElement.setAttribute('data-theme',t);}catch(e){}})();</script>
    <script src="<%= ctx %>/assets/theme.js?v=1"></script>
</head>
<body class="auth-bg">
<div class="theme-bar theme-float">
    <select id="themeSelect" class="theme-select" onchange="setAppTheme(this.value)" aria-label="Select color theme">
        <option value="light">Light</option>
        <option value="dark">Dark</option>
        <option value="contrast">High Contrast</option>
        <option value="contrast-dark">Contrast Dark</option>
    </select>
</div>
<div class="auth-card" style="max-width:500px">
    <h1>Create Account</h1>
    <p class="auth-sub">Students can sign in immediately. Faculty accounts require admin approval.</p>
    <% if (info != null) { %><div class="alert alert-info"><%= HtmlUtil.esc(info) %></div><% } %>
    <% if (err != null) { %><div class="alert alert-error"><%= HtmlUtil.esc(err) %></div><% } %>

    <form method="post" action="<%= ctx %>/register">
        <div class="form-grid">
            <div class="field">
                <label>Full Name</label>
                <input type="text" name="fullName" required value="<%= HtmlUtil.esc(request.getParameter("fullName")) %>">
            </div>
            <div class="field">
                <label>Email</label>
                <input type="email" name="email" required value="<%= HtmlUtil.esc(request.getParameter("email")) %>">
            </div>
            <div class="field">
                <label>Role</label>
                <select name="role">
                    <option value="student" <%= "faculty".equals(request.getParameter("role")) ? "" : "selected" %>>Student</option>
                    <option value="faculty" <%= "faculty".equals(request.getParameter("role")) ? "selected" : "" %>>Faculty</option>
                </select>
            </div>
            <div class="field">
                <label>Roll No (Students)</label>
                <input type="text" name="rollNo" value="<%= HtmlUtil.esc(request.getParameter("rollNo")) %>">
            </div>
            <div class="field">
                <label>Course (Students)</label>
                <select name="courseId">
                    <option value="">-- Select --</option>
                    <% if (courses != null) for (Object[] c : courses) { %>
                        <option value="<%= DB.i(c[0]) %>"><%= HtmlUtil.esc(c[1]) %></option>
                    <% } %>
                </select>
            </div>
            <div class="field">
                <label>Semester &amp; Section</label>
                <div style="display:flex;gap:6px">
                    <input type="number" name="semester" min="1" max="8" value="3" style="width:50%">
                    <input type="text" name="section" value="A" maxlength="5" style="width:50%">
                </div>
            </div>
        </div>
        <% if (otpSent) { %>
            <div class="form-grid">
                <div class="field">
                    <label>6-Digit Email OTP</label>
                    <input type="text" name="otp" required maxlength="6">
                </div>
                <div class="field">
                    <label>Password (8+ chars, letters &amp; digits)</label>
                    <input type="password" name="password" required>
                </div>
            </div>
            <button class="btn btn-primary" style="width:100%" type="submit" name="action" value="register">Verify OTP &amp; Create Account</button>
        <% } else { %>
            <button class="btn btn-primary" style="width:100%" type="submit" name="action" value="send_otp">Send Verification OTP</button>
        <% } %>
    </form>
    <div style="margin-top:14px;text-align:center;font-size:13px">
        Already have an account? <a href="<%= ctx %>/login">Sign in</a>
    </div>
</div>
</body>
</html>
