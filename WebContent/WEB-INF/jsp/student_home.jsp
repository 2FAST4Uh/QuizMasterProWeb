<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, quiz.DB, quiz.HtmlUtil" %>
<%@ include file="_header.jsp" %>
<%
    Object[] nextQuiz = (Object[]) request.getAttribute("nextQuiz");
    @SuppressWarnings("unchecked") List<Object[]> avail = (List<Object[]>) request.getAttribute("availQuizzes");
    @SuppressWarnings("unchecked") List<Object[]> results = (List<Object[]>) request.getAttribute("latestResults");
%>
<div class="hero">
    <div>
        <h1>Welcome, <%= HtmlUtil.esc(curUser.fullName.split(" ")[0]) %></h1>
        <p>
            <% if (nextQuiz != null) { %>
                Next Quiz: <strong><%= HtmlUtil.esc(nextQuiz[1]) %></strong>
            <% } else { %>
                No quiz is scheduled right now. Use Practice Mode to stay sharp!
            <% } %>
        </p>
    </div>
    <% if (nextQuiz != null) { %>
        <a class="btn btn-white" href="<%= ctx %>/student/waiting?quizId=<%= DB.i(nextQuiz[0]) %>">Enter Waiting Room</a>
    <% } else { %>
        <a class="btn btn-white" href="<%= ctx %>/student/practice">Start Practice</a>
    <% } %>
</div>

<div class="grid-kpi">
    <div class="kpi"><div class="kpi-label">Live Quizzes</div><div class="kpi-val" style="color:var(--ok)"><%= request.getAttribute("sLive") %></div><div class="kpi-sub"><%= request.getAttribute("sUpcoming") %> upcoming</div></div>
    <div class="kpi"><div class="kpi-label">Attempted</div><div class="kpi-val"><%= request.getAttribute("sDone") %></div><div class="kpi-sub">quizzes submitted</div></div>
    <div class="kpi"><div class="kpi-label">Average Score</div><div class="kpi-val"><%= request.getAttribute("sAvg") %></div><div class="kpi-sub">all attempts</div></div>
    <div class="kpi"><div class="kpi-label">College Rank</div><div class="kpi-val"><%= request.getAttribute("sRank") %></div><div class="kpi-sub">overall standing</div></div>
    <div class="kpi"><div class="kpi-label">Integrity Score</div><div class="kpi-val"><%= request.getAttribute("sIntegrity") %></div><div class="kpi-sub">proctoring standing</div></div>
</div>

<div class="grid-2">
    <div class="card">
        <h3>Available Quizzes</h3>
        <div class="table-wrap">
            <table>
                <thead><tr><th>Quiz</th><th>Subject</th><th>Min</th><th>Status</th><th>Attempts</th><th>Action</th></tr></thead>
                <tbody>
                <% if (avail != null) for (Object[] r : avail) {
                    String st = DB.s(r[5]);
                    int used = DB.i(r[6]), maxA = DB.i(r[7]);
                %>
                    <tr>
                        <td><strong><%= HtmlUtil.esc(r[1]) %></strong></td>
                        <td><%= HtmlUtil.esc(r[2]) %></td>
                        <td><%= DB.i(r[4]) %>m</td>
                        <td><span class="pill <%= "Live".equals(st) ? "pill-ok" : "pill-info" %>"><%= st %></span></td>
                        <td><%= used %> / <%= maxA %></td>
                        <td>
                            <% if (used < maxA) { %>
                                <a class="btn btn-primary btn-sm" href="<%= ctx %>/student/waiting?quizId=<%= DB.i(r[0]) %>"><%= "Live".equals(st) ? "Start" : "Wait Room" %></a>
                            <% } else { %>
                                <span class="pill pill-muted">Done</span>
                            <% } %>
                        </td>
                    </tr>
                <% } %>
                </tbody>
            </table>
        </div>
    </div>
    <div class="card">
        <h3>Latest Results</h3>
        <div class="table-wrap">
            <table>
                <thead><tr><th>Quiz</th><th>Date</th><th>Score</th><th>%</th><th>Review</th></tr></thead>
                <tbody>
                <% if (results != null) for (Object[] r : results) { %>
                    <tr>
                        <td><%= HtmlUtil.esc(r[1]) %></td>
                        <td><%= HtmlUtil.esc(DB.dt(r[2])) %></td>
                        <td><%= r[3] %> / <%= r[4] %></td>
                        <td><strong><%= r[5] %>%</strong></td>
                        <td><a class="btn btn-sm" href="<%= ctx %>/student/review?attemptId=<%= DB.i(r[0]) %>">Review</a></td>
                    </tr>
                <% } %>
                </tbody>
            </table>
        </div>
    </div>
</div>
<%@ include file="_footer.jsp" %>
