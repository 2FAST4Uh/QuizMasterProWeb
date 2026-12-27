<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="quiz.HtmlUtil" %>
<%
    String ctx = request.getContextPath();
    String msg = request.getParameter("msg");
    String err = (String) request.getAttribute("error");
    String info = (String) request.getAttribute("info");
    boolean need2fa = Boolean.TRUE.equals(request.getAttribute("need2fa"));
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sign In - QuizMaster Pro</title>
    <link rel="stylesheet" href="<%= ctx %>/assets/app.css">
</head>
<body class="auth-bg">
<div class="auth-card">
    <h1>QuizMaster Pro</h1>
    <p class="auth-sub">Online Quiz &amp; Proctoring System (Tomcat Web Edition)</p>

    <% if (msg != null && !msg.isEmpty()) { %><div class="alert alert-success"><%= HtmlUtil.esc(msg) %></div><% } %>
    <% if (info != null) { %><div class="alert alert-info"><%= HtmlUtil.esc(info) %></div><% } %>
    <% if (err != null) { %><div class="alert alert-error"><%= HtmlUtil.esc(err) %></div><% } %>

    <% if (need2fa) { %>
        <form method="post" action="<%= ctx %>/login">
            <input type="hidden" name="action" value="verify2fa">
            <div class="field">
                <label>Enter 6-digit Staff 2FA OTP</label>
                <input type="text" name="otp" required maxlength="6" placeholder="123456">
            </div>
            <button class="btn btn-primary" style="width:100%" type="submit">Verify &amp; Sign In</button>
        </form>
    <% } else { %>
        <form method="post" action="<%= ctx %>/login">
            <div class="field">
                <label>Username or Email</label>
                <input type="text" name="id" required placeholder="admin / faculty1 / rahul">
            </div>
            <div class="field">
                <label>Password</label>
                <input type="password" name="password" required placeholder="Password">
            </div>
            <button class="btn btn-primary" style="width:100%;margin-top:4px" type="submit">Sign In</button>
        </form>
        <div style="display:flex;justify-content:space-between;margin-top:14px;font-size:13px">
            <a href="<%= ctx %>/register">Create account</a>
            <a href="<%= ctx %>/forgot">Forgot password?</a>
        </div>
        <div style="margin-top:16px;padding-top:12px;border-top:1px solid var(--line);font-size:12px;color:var(--muted)">
            Default logins: <code>admin/admin123</code> &bull; <code>faculty1/faculty123</code> &bull; <code>rahul/rahul123</code>
        </div>
    <% } %>
</div>
</body>
</html>
