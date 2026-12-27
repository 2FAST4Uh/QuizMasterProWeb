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
    <link rel="stylesheet" href="<%= ctx %>/assets/app.css?v=2">
</head>
<body>
<div class="app-shell">
    <aside class="sidebar">
        <div class="brand">
            <span class="brand-badge">Q</span>
            <span>QuizMaster Pro</span>
        </div>
        <nav class="nav-group">
            <div class="nav-label">Menu</div>
            <a class="nav-link <%= "/dashboard".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/dashboard">Dashboard</a>
            <% if (curUser != null && curUser.isStudent()) { %>
                <a class="nav-link <%= "/student/quizzes".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/student/quizzes">My Quizzes</a>
                <a class="nav-link <%= "/student/practice".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/student/practice">Practice Mode</a>
                <a class="nav-link <%= "/student/results".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/student/results">My Results</a>
                <a class="nav-link <%= "/student/progress".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/student/progress">Progress</a>
                <a class="nav-link <%= "/student/integrity".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/student/integrity">My Integrity</a>
                <a class="nav-link <%= "/student/leaderboard".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/student/leaderboard">Leaderboard</a>
            <% } else if (curUser != null && curUser.isFaculty()) { %>
                <a class="nav-link <%= "/faculty/questions".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/faculty/questions">Question Bank</a>
                <a class="nav-link <%= "/faculty/quizzes".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/faculty/quizzes">Quizzes</a>
                <a class="nav-link <%= "/faculty/proctor".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/faculty/proctor">Live Proctoring</a>
                <a class="nav-link <%= "/faculty/analytics".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/faculty/analytics">Analytics &amp; Export</a>
                <a class="nav-link <%= "/faculty/violations".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/faculty/violations">Integrity Reports</a>
            <% } else if (curUser != null && curUser.isAdmin()) { %>
                <a class="nav-link <%= "/admin/users".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/admin/users">Users</a>
                <a class="nav-link <%= "/admin/master".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/admin/master">Departments &amp; Subjects</a>
                <a class="nav-link <%= "/faculty/questions".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/faculty/questions">Question Bank</a>
                <a class="nav-link <%= "/faculty/quizzes".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/faculty/quizzes">All Quizzes</a>
                <a class="nav-link <%= "/faculty/proctor".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/faculty/proctor">Live Proctoring</a>
                <a class="nav-link <%= "/faculty/analytics".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/faculty/analytics">Analytics</a>
                <a class="nav-link <%= "/admin/violations".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/admin/violations">Integrity Reports</a>
                <a class="nav-link <%= "/admin/policy".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/admin/policy">Policy Engine</a>
                <a class="nav-link <%= "/admin/logs".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/admin/logs">Activity Logs</a>
                <a class="nav-link" href="<%= ctx %>/admin/backup">SQL Backup</a>
            <% } %>
            <div class="nav-label">General</div>
            <a class="nav-link <%= "/alerts".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/alerts">Alerts</a>
            <a class="nav-link <%= "/calendar".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/calendar">Calendar (30d)</a>
            <a class="nav-link <%= "/settings".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/settings">Settings</a>
            <a class="nav-link <%= "/support".equals(curPath) ? "active" : "" %>" href="<%= ctx %>/support">Support &amp; Rules</a>
        </nav>
        <div class="sidebar-foot">
            <% if (curUser != null) { %>
                <div><strong><%= HtmlUtil.esc(curUser.fullName) %></strong></div>
                <div style="opacity:.8"><%= HtmlUtil.esc(curUser.role.toUpperCase()) %> &bull; <%= HtmlUtil.esc(curUser.username) %></div>
                <div style="margin-top:8px"><a href="<%= ctx %>/logout" style="color:#fca5a5;font-weight:600">Sign out</a></div>
            <% } %>
        </div>
    </aside>
    <div class="main-wrap">
        <header class="topbar">
            <div class="topbar-title"><%= HtmlUtil.esc(uniName) %></div>
            <div class="topbar-actions">
                <a class="btn btn-sm" href="<%= ctx %>/alerts">Alerts</a>
                <a class="btn btn-sm" href="<%= ctx %>/calendar">Calendar</a>
                <a class="btn btn-sm" href="<%= ctx %>/logout">Sign out</a>
            </div>
        </header>
        <main class="content">
            <% if (flashOk != null) { %><div class="alert alert-success"><%= HtmlUtil.esc(flashOk) %></div><% } %>
            <% if (flashErr != null) { %><div class="alert alert-error"><%= HtmlUtil.esc(flashErr) %></div><% } %>
