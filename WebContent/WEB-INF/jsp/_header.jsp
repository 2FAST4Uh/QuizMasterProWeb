<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="quiz.UserSession, quiz.Config, quiz.HtmlUtil" %>
<%
    UserSession curUser = (UserSession) request.getAttribute("user");
    String ctx = request.getContextPath();
    String curPath = request.getServletPath();
    String uniName = Config.get("university.name", "QuizMaster Pro");
    String flashOk = (String) session.getAttribute("flashSuccess");
    String flashErr = (String) session.getAttribute("flashError");
    if (flashOk != null) session.removeAttribute("flashSuccess");
    if (flashErr != null) session.removeAttribute("flashError");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= HtmlUtil.esc(uniName) %></title>
    <link rel="stylesheet" href="<%= ctx %>/assets/app.css?v=4">
    <script>(function(){try{var t=localStorage.getItem('qmp_theme');if(t)document.documentElement.setAttribute('data-theme',t);}catch(e){}})();</script>
    <script src="<%= ctx %>/assets/theme.js?v=1"></script>
</head>
<body>
<div class="app-shell">
    <aside class="sidebar">
        <div class="brand">
            <span class="brand-badge">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M9 11l3 3L22 4"/><path d="M21 12v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11"/></svg>
            </span>
            <span>QuizMaster Pro</span>
        </div>
        <nav class="nav-group">
            <div class="nav-label">Menu</div>
            <a class="nav-link <%= "/dashboard".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/dashboard">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="3" width="7" height="9" rx="1"/><rect x="14" y="3" width="7" height="5" rx="1"/><rect x="14" y="12" width="7" height="9" rx="1"/><rect x="3" y="16" width="7" height="5" rx="1"/></svg>
                Dashboard
            </a>
            <% if (curUser != null && curUser.isStudent()) { %>
                <a class="nav-link <%= "/student/quizzes".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/student/quizzes">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 5H7a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V7a2 2 0 0 0-2-2h-2"/><rect x="9" y="3" width="6" height="4" rx="1"/></svg>
                    My Quizzes
                </a>
                <a class="nav-link <%= "/student/practice".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/student/practice">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polygon points="13 2 3 14 12 14 11 22 21 10 12 10 13 2"/></svg>
                    Practice Mode
                </a>
                <a class="nav-link <%= "/student/results".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/student/results">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"/><polyline points="22 4 12 14.01 9 11.01"/></svg>
                    My Results
                </a>
                <a class="nav-link <%= "/student/progress".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/student/progress">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M18 20V10"/><path d="M12 20V4"/><path d="M6 20v-6"/></svg>
                    Progress
                </a>
                <a class="nav-link <%= "/student/integrity".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/student/integrity">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg>
                    My Integrity
                </a>
                <a class="nav-link <%= "/student/leaderboard".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/student/leaderboard">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M6 9H4.5a2.5 2.5 0 0 1 0-5H6"/><path d="M18 9h1.5a2.5 2.5 0 0 0 0-5H18"/><path d="M4 22h16"/><path d="M10 14.66V17c0 .55-.47.98-.97 1.21C7.85 18.75 7 20.24 7 22"/><path d="M14 14.66V17c0 .55.47.98.97 1.21C16.15 18.75 17 20.24 17 22"/><path d="M18 2H6v7a6 6 0 0 0 12 0V2z"/></svg>
                    Leaderboard
                </a>
            <% } else if (curUser != null && curUser.isFaculty()) { %>
                <a class="nav-link <%= "/faculty/questions".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/faculty/questions">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><path d="M9.09 9a3 3 0 0 1 5.83 1c0 2-3 3-3 3"/><line x1="12" y1="17" x2="12.01" y2="17"/></svg>
                    Question Bank
                </a>
                <a class="nav-link <%= "/faculty/quizzes".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/faculty/quizzes">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 5H7a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V7a2 2 0 0 0-2-2h-2"/><rect x="9" y="3" width="6" height="4" rx="1"/></svg>
                    Quizzes
                </a>
                <a class="nav-link <%= "/faculty/proctor".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/faculty/proctor">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/></svg>
                    Live Proctoring
                </a>
                <a class="nav-link <%= "/faculty/analytics".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/faculty/analytics">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M18 20V10"/><path d="M12 20V4"/><path d="M6 20v-6"/></svg>
                    Analytics &amp; Export
                </a>
                <a class="nav-link <%= "/faculty/violations".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/faculty/violations">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg>
                    Integrity Reports
                </a>
            <% } else if (curUser != null && curUser.isAdmin()) { %>
                <a class="nav-link <%= "/admin/users".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/admin/users">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/></svg>
                    Users
                </a>
                <a class="nav-link <%= "/admin/master".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/admin/master">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20"/><path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z"/></svg>
                    Departments &amp; Subjects
                </a>
                <a class="nav-link <%= "/faculty/questions".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/faculty/questions">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><path d="M9.09 9a3 3 0 0 1 5.83 1c0 2-3 3-3 3"/><line x1="12" y1="17" x2="12.01" y2="17"/></svg>
                    Question Bank
                </a>
                <a class="nav-link <%= "/faculty/quizzes".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/faculty/quizzes">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 5H7a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V7a2 2 0 0 0-2-2h-2"/><rect x="9" y="3" width="6" height="4" rx="1"/></svg>
                    All Quizzes
                </a>
                <a class="nav-link <%= "/faculty/proctor".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/faculty/proctor">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/></svg>
                    Live Proctoring
                </a>
                <a class="nav-link <%= "/faculty/analytics".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/faculty/analytics">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M18 20V10"/><path d="M12 20V4"/><path d="M6 20v-6"/></svg>
                    Analytics
                </a>
                <a class="nav-link <%= "/admin/violations".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/admin/violations">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg>
                    Integrity Reports
                </a>
                <a class="nav-link <%= "/admin/policy".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/admin/policy">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 0 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-4 0v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 0 1-2.83-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1 0-4h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 0 1 2.83-2.83l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 4 0v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 0 1 2.83 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1z"/></svg>
                    Policy Engine
                </a>
                <a class="nav-link <%= "/admin/logs".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/admin/logs">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/></svg>
                    Activity Logs
                </a>
                <a class="nav-link" href="<%= ctx %>/admin/backup">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" y1="15" x2="12" y2="3"/></svg>
                    SQL Backup
                </a>
            <% } %>
            <div class="nav-label">General</div>
            <a class="nav-link <%= "/alerts".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/alerts">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9"/><path d="M13.73 21a2 2 0 0 1-3.46 0"/></svg>
                Alerts
            </a>
            <a class="nav-link <%= "/calendar".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/calendar">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="4" width="18" height="18" rx="2" ry="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg>
                Calendar (30d)
            </a>
            <a class="nav-link <%= "/settings".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/settings">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/></svg>
                Settings
            </a>
            <a class="nav-link <%= "/support".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/support">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><path d="M12 16v-4"/><path d="M12 8h.01"/></svg>
                Support &amp; Rules
            </a>
        </nav>
        <div class="sidebar-foot">
            <% if (curUser != null) { %>
                <div style="color:#fff"><strong><%= HtmlUtil.esc(curUser.fullName) %></strong></div>
                <div><%= HtmlUtil.esc(curUser.role.toUpperCase()) %> &bull; <%= HtmlUtil.esc(curUser.username) %></div>
                <div style="margin-top:8px"><a href="<%= ctx %>/logout" style="color:#FCA5A5;font-weight:700">Sign out</a></div>
            <% } %>
        </div>
    </aside>
    <div class="main-wrap">
        <header class="topbar">
            <div class="topbar-title"><%= HtmlUtil.esc(uniName) %></div>
            <div class="topbar-actions">
                <div class="theme-bar">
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
                <a class="btn btn-sm" href="<%= ctx %>/alerts">Alerts</a>
                <a class="btn btn-sm" href="<%= ctx %>/calendar">Calendar</a>
                <a class="btn btn-sm" href="<%= ctx %>/logout">Sign out</a>
            </div>
        </header>
        <main class="content">
            <% if (flashOk != null) { %><div class="alert alert-success"><%= HtmlUtil.esc(flashOk) %></div><% } %>
            <% if (flashErr != null) { %><div class="alert alert-error"><%= HtmlUtil.esc(flashErr) %></div><% } %>
