<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="quiz.HtmlUtil" %>
<%
    String ctx = request.getContextPath();
    String err = (String) request.getAttribute("error");
    String info = (String) request.getAttribute("info");
    boolean otpSent = Boolean.TRUE.equals(request.getAttribute("otpSent"));
    String email = (String) request.getAttribute("email");
    if (email == null) email = request.getParameter("email");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Forgot Password - QuizMaster Pro</title>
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
<div class="auth-card">
    <h1>Reset Password</h1>
    <p class="auth-sub">Enter your registered email to receive a 6-digit OTP.</p>
    <% if (info != null) { %><div class="alert alert-info"><%= HtmlUtil.esc(info) %></div><% } %>
    <% if (err != null) { %><div class="alert alert-error"><%= HtmlUtil.esc(err) %></div><% } %>

    <form method="post" action="<%= ctx %>/forgot">
        <div class="field">
            <label>Registered Email</label>
            <input type="email" name="email" required value="<%= HtmlUtil.esc(email) %>">
        </div>
        <% if (otpSent) { %>
            <div class="field">
                <label>6-Digit OTP</label>
                <input type="text" name="otp" required maxlength="6">
            </div>
            <div class="field">
                <label>New Password (8+ chars, letters &amp; digits)</label>
                <input type="password" name="password" required>
            </div>
            <button class="btn btn-primary" style="width:100%" type="submit" name="action" value="reset">Reset Password</button>
        <% } else { %>
            <button class="btn btn-primary" style="width:100%" type="submit" name="action" value="send_otp">Send Reset OTP</button>
        <% } %>
    </form>
    <div style="margin-top:14px;text-align:center;font-size:13px">
        <a href="<%= ctx %>/login">Back to Sign In</a>
    </div>
</div>
</body>
</html>
