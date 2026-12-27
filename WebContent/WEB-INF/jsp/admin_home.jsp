<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, quiz.DB, quiz.HtmlUtil, quiz.IntegrityService" %>
<%@ include file="_header.jsp" %>
<%
    @SuppressWarnings("unchecked") List<String> dayLabels = (List<String>) request.getAttribute("dayLabels");
    @SuppressWarnings("unchecked") List<Integer> dayCounts = (List<Integer>) request.getAttribute("dayCounts");
    @SuppressWarnings("unchecked") List<Object[]> roleCounts = (List<Object[]>) request.getAttribute("roleCounts");
    @SuppressWarnings("unchecked") List<Object[]> recentActivity = (List<Object[]>) request.getAttribute("recentActivity");
    @SuppressWarnings("unchecked") List<Object[]> recentViolations = (List<Object[]>) request.getAttribute("recentViolations");
    int maxDay = 1;
    if (dayCounts != null) for (Integer c : dayCounts) if (c > maxDay) maxDay = c;
%>
<div class="hero">
    <div>
        <h1>Welcome, Admin</h1>
        <p>Platform overview &mdash; users, exams, and integrity at a glance.</p>
    </div>
    <a class="btn btn-white" href="<%= ctx %>/admin/violations">Integrity Reports</a>
</div>

<div class="grid-kpi">
    <div class="kpi"><div class="kpi-label">Students</div><div class="kpi-val"><%= request.getAttribute("sStudents") %></div><div class="kpi-sub">registered</div></div>
    <div class="kpi"><div class="kpi-label">Faculty</div><div class="kpi-val"><%= request.getAttribute("sFaculty") %></div><div class="kpi-sub"><%= request.getAttribute("sPending") %> waiting approval</div></div>
    <div class="kpi"><div class="kpi-label">Quizzes</div><div class="kpi-val"><%= request.getAttribute("sQuizzes") %></div><div class="kpi-sub"><%= request.getAttribute("sLive") %> live now</div></div>
    <div class="kpi"><div class="kpi-label">Attempts</div><div class="kpi-val"><%= request.getAttribute("sAttempts") %></div><div class="kpi-sub">submitted</div></div>
    <div class="kpi"><div class="kpi-label">Online Now</div><div class="kpi-val"><%= request.getAttribute("sOnline") %></div><div class="kpi-sub">active sessions</div></div>
    <div class="kpi"><div class="kpi-label">Violations (7d)</div><div class="kpi-val" style="color:var(--danger)"><%= request.getAttribute("sViolations") %></div><div class="kpi-sub">cheating alerts</div></div>
</div>

<div class="grid-2">
    <div class="card">
        <h3>Quiz Attempts (Last 7 Days)</h3>
        <% if (dayLabels != null) for (int i = 0; i < dayLabels.size(); i++) {
            int val = dayCounts.get(i);
            int pct = (int) Math.round(val * 100.0 / maxDay);
        %>
            <div class="bar-row">
                <div class="bar-label"><%= HtmlUtil.esc(dayLabels.get(i)) %></div>
                <div class="bar-track"><div class="bar-fill" style="width:<%= pct %>%"></div></div>
                <div class="bar-val"><%= val %></div>
            </div>
        <% } %>
    </div>
    <div class="card">
        <h3>Users by Role</h3>
        <% if (roleCounts != null) for (Object[] r : roleCounts) { %>
            <div class="bar-row">
                <div class="bar-label"><%= HtmlUtil.esc(r[0]) %></div>
                <div class="bar-track"><div class="bar-fill" style="width:100%;background:#7c3aed"></div></div>
                <div class="bar-val"><%= DB.i(r[1]) %></div>
            </div>
        <% } %>
    </div>
</div>

<div class="grid-2">
    <div class="card">
        <h3>Recent Activity</h3>
        <div class="table-wrap">
            <table>
                <thead><tr><th>Time</th><th>User</th><th>Action</th><th>Severity</th><th>Details</th></tr></thead>
                <tbody>
                <% if (recentActivity != null) for (Object[] r : recentActivity) {
                    String act = DB.s(r[2]);
                    String sev = IntegrityService.actionSeverity(act);
                %>
                    <tr>
                        <td><%= HtmlUtil.esc(DB.dt(r[0])) %></td>
                        <td><%= HtmlUtil.esc(r[1]) %></td>
                        <td><%= HtmlUtil.esc(act) %></td>
                        <td><span class="pill <%= "High".equals(sev) ? "pill-danger" : "Medium".equals(sev) ? "pill-warn" : "pill-info" %>"><%= sev %></span></td>
                        <td><%= HtmlUtil.esc(r[3]) %></td>
                    </tr>
                <% } %>
                </tbody>
            </table>
        </div>
    </div>
    <div class="card">
        <h3>Recent Integrity Alerts</h3>
        <div class="table-wrap">
            <table>
                <thead><tr><th>Time</th><th>Student</th><th>Quiz</th><th>Violation</th><th>Detail</th></tr></thead>
                <tbody>
                <% if (recentViolations != null) for (Object[] r : recentViolations) { %>
                    <tr>
                        <td><%= HtmlUtil.esc(DB.dt(r[0])) %></td>
                        <td><%= HtmlUtil.esc(r[1]) %></td>
                        <td><%= HtmlUtil.esc(r[2]) %></td>
                        <td><span class="pill pill-danger"><%= HtmlUtil.esc(r[3]) %></span></td>
                        <td><%= HtmlUtil.esc(r[4]) %></td>
                    </tr>
                <% } %>
                </tbody>
            </table>
        </div>
    </div>
</div>
<%@ include file="_footer.jsp" %>
