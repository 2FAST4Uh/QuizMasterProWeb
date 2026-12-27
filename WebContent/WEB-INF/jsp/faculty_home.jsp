<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, quiz.DB, quiz.HtmlUtil" %>
<%@ include file="_header.jsp" %>
<%
    @SuppressWarnings("unchecked") List<Object[]> myQuizzes = (List<Object[]>) request.getAttribute("myQuizzes");
    @SuppressWarnings("unchecked") List<Object[]> myViolations = (List<Object[]>) request.getAttribute("myViolations");
%>
<div class="hero">
    <div>
        <h1>Welcome, <%= HtmlUtil.esc(curUser.fullName) %></h1>
        <p>Your classes, quizzes, live proctoring, and student performance.</p>
    </div>
    <a class="btn btn-white" href="<%= ctx %>/faculty/quizzes">Schedule a Quiz</a>
</div>

<div class="grid-kpi">
    <div class="kpi"><div class="kpi-label">My Questions</div><div class="kpi-val"><%= request.getAttribute("sQuestions") %></div><div class="kpi-sub">in question bank</div></div>
    <div class="kpi"><div class="kpi-label">My Quizzes</div><div class="kpi-val"><%= request.getAttribute("sQuizzes") %></div><div class="kpi-sub">scheduled</div></div>
    <div class="kpi"><div class="kpi-label">Live Now</div><div class="kpi-val" style="color:var(--ok)"><%= request.getAttribute("sLive") %></div><div class="kpi-sub">open to students</div></div>
    <div class="kpi"><div class="kpi-label">Attempts</div><div class="kpi-val"><%= request.getAttribute("sAttempts") %></div><div class="kpi-sub">submitted</div></div>
    <div class="kpi"><div class="kpi-label">Pass Rate</div><div class="kpi-val"><%= request.getAttribute("sPassRate") %></div><div class="kpi-sub">across quizzes</div></div>
    <div class="kpi"><div class="kpi-label">Integrity Alerts</div><div class="kpi-val" style="color:var(--danger)"><%= request.getAttribute("sFlags") %></div><div class="kpi-sub">total violations</div></div>
</div>

<div class="grid-2">
    <div class="card">
        <h3>My Quizzes</h3>
        <div class="table-wrap">
            <table>
                <thead><tr><th>Quiz</th><th>Subject</th><th>Start</th><th>End</th><th>Status</th><th>Attempts</th></tr></thead>
                <tbody>
                <% if (myQuizzes != null) for (Object[] r : myQuizzes) {
                    String st = DB.s(r[5]);
                %>
                    <tr>
                        <td><strong><%= HtmlUtil.esc(r[1]) %></strong></td>
                        <td><%= HtmlUtil.esc(r[2]) %></td>
                        <td><%= HtmlUtil.esc(DB.dt(r[3])) %></td>
                        <td><%= HtmlUtil.esc(DB.dt(r[4])) %></td>
                        <td><span class="pill <%= "Live".equals(st) ? "pill-ok" : "Upcoming".equals(st) ? "pill-info" : "pill-muted" %>"><%= st %></span></td>
                        <td><%= DB.i(r[6]) %></td>
                    </tr>
                <% } %>
                </tbody>
            </table>
        </div>
    </div>
    <div class="card">
        <h3>Integrity Alerts on My Quizzes</h3>
        <div class="table-wrap">
            <table>
                <thead><tr><th>Time</th><th>Student</th><th>Quiz</th><th>Violation</th><th>Detail</th></tr></thead>
                <tbody>
                <% if (myViolations != null) for (Object[] r : myViolations) { %>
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
