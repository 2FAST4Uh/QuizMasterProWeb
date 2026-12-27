<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="quiz.Config, quiz.HtmlUtil" %>
<%
    String ctx = request.getContextPath();
    String msg = request.getParameter("msg");
    String err = (String) request.getAttribute("error");
    String info = (String) request.getAttribute("info");
    boolean need2fa = Boolean.TRUE.equals(request.getAttribute("need2fa"));
    String uniName = Config.get("university.name", "QuizMaster Pro");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sign In - <%= HtmlUtil.esc(uniName) %></title>
    <link rel="stylesheet" href="<%= ctx %>/assets/app.css?v=4">
    <script>(function(){try{var t=localStorage.getItem('qmp_theme');if(t)document.documentElement.setAttribute('data-theme',t);}catch(e){}})();</script>
    <script src="<%= ctx %>/assets/theme.js?v=1"></script>
</head>
<body class="auth-bg">
<div class="theme-bar theme-float">
    <button type="button" class="btn btn-sm" onclick="toggleDarkTheme()" title="Toggle Light / Dark" aria-label="Toggle Light or Dark theme">
        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z"/></svg>
    </button>
    <select id="themeSelect" class="theme-select" onchange="setAppTheme(this.value)" aria-label="Select color theme">
        <option value="light">Light</option>
        <option value="dark">Dark</option>
        <option value="contrast">High Contrast</option>
        <option value="contrast-dark">Contrast Dark</option>
    </select>
</div>
<div class="auth-shell">
    <section class="auth-hero">
        <div>
            <div class="auth-brand">
                <span class="auth-brand-icon">
                    <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M9 11l3 3L22 4"/><path d="M21 12v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11"/>
                    </svg>
                </span>
                <span><%= HtmlUtil.esc(uniName) %></span>
            </div>
            <h2>Smart, Secure Online Assessments.</h2>
            <p>A unified assessment platform for universities and institutions with real-time proctoring, automated grading, and instant analytics.</p>
            <div class="auth-features">
                <div class="auth-feat">
                    <div class="auth-feat-ico">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg>
                    </div>
                    <div>
                        <strong>Live Exam Proctoring</strong>
                        <span>Tab-switch detection, watermarks &amp; real-time faculty alerts</span>
                    </div>
                </div>
                <div class="auth-feat">
                    <div class="auth-feat-ico">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M18 20V10"/><path d="M12 20V4"/><path d="M6 20v-6"/></svg>
                    </div>
                    <div>
                        <strong>Instant Analytics &amp; Exports</strong>
                        <span>Pass rates, subject skill tracking &amp; one-click CSV reports</span>
                    </div>
                </div>
                <div class="auth-feat">
                    <div class="auth-feat-ico">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/></svg>
                    </div>
                    <div>
                        <strong>Dedicated Role Portals</strong>
                        <span>Tailored workflows for Administrators, Faculty &amp; Students</span>
                    </div>
                </div>
            </div>
        </div>
        <div style="font-size:12px;color:#a5b4fc;margin-top:24px">
            Powered by Java Servlets &amp; Apache Tomcat 8.0
        </div>
    </section>

    <section class="auth-panel">
        <h1><%= need2fa ? "Two-Factor Verification" : "Welcome back" %></h1>
        <p class="auth-sub"><%= need2fa ? "Enter the 6-digit code sent to your email." : "Sign in to continue to your dashboard." %></p>

        <% if (msg != null && !msg.isEmpty()) { %><div class="alert alert-success"><%= HtmlUtil.esc(msg) %></div><% } %>
        <% if (info != null) { %><div class="alert alert-info"><%= HtmlUtil.esc(info) %></div><% } %>
        <% if (err != null) { %><div class="alert alert-error"><%= HtmlUtil.esc(err) %></div><% } %>

        <% if (need2fa) { %>
            <form method="post" action="<%= ctx %>/login">
                <input type="hidden" name="action" value="verify2fa">
                <div class="field">
                    <label>6-Digit Staff 2FA OTP</label>
                    <div class="input-icon-wrap">
                        <span class="in-ico">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="11" width="18" height="11" rx="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/></svg>
                        </span>
                        <input type="text" name="otp" required maxlength="6" placeholder="123456" autocomplete="one-time-code">
                    </div>
                </div>
                <button class="btn btn-primary auth-btn" type="submit">Verify &amp; Sign In</button>
            </form>
        <% } else { %>
            <form method="post" action="<%= ctx %>/login">
                <div class="field">
                    <label>Username or Email</label>
                    <div class="input-icon-wrap">
                        <span class="in-ico">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/></svg>
                        </span>
                        <input type="text" id="loginId" name="id" required placeholder="Enter username or email" autocomplete="username">
                    </div>
                </div>
                <div class="field">
                    <label>Password</label>
                    <div class="input-icon-wrap">
                        <span class="in-ico">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="11" width="18" height="11" rx="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/></svg>
                        </span>
                        <input type="password" id="loginPass" name="password" required placeholder="Enter your password" autocomplete="current-password">
                        <button type="button" class="pw-toggle" onclick="togglePw()" title="Show / hide password" aria-label="Toggle password visibility">
                            <svg id="eyeIcon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/></svg>
                        </button>
                    </div>
                </div>
                <div style="display:flex;justify-content:space-between;align-items:center;margin:4px 0 16px;font-size:13px">
                    <a href="<%= ctx %>/register">Create account</a>
                    <a href="<%= ctx %>/forgot">Forgot password?</a>
                </div>
                <button class="btn btn-primary auth-btn" type="submit">Sign In</button>
            </form>

            <div class="demo-box">
                <div class="demo-title">Quick Demo Fill</div>
                <div class="demo-chips">
                    <button type="button" class="demo-chip" onclick="fillDemo('admin','admin123')">Admin</button>
                    <button type="button" class="demo-chip" onclick="fillDemo('faculty1','faculty123')">Faculty</button>
                    <button type="button" class="demo-chip" onclick="fillDemo('rahul','rahul123')">Student</button>
                </div>
            </div>
        <% } %>
    </section>
</div>

<script>
function togglePw() {
    var p = document.getElementById('loginPass');
    if (!p) return;
    p.type = (p.type === 'password') ? 'text' : 'password';
}
function fillDemo(u, pw) {
    document.getElementById('loginId').value = u;
    document.getElementById('loginPass').value = pw;
}
</script>
</body>
</html>
