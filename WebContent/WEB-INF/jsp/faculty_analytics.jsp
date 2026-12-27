<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, quiz.DB, quiz.HtmlUtil" %>
<%@ include file="_header.jsp" %>
<%
    @SuppressWarnings("unchecked") List<Object[]> quizzes = (List<Object[]>) request.getAttribute("quizzes");
    Integer selId = (Integer) request.getAttribute("selectedQuizId");
    Object[] sum = (Object[]) request.getAttribute("summary");
    @SuppressWarnings("unchecked") List<Object[]> attempts = (List<Object[]>) request.getAttribute("attempts");
%>
<div class="card">
    <h2>Quiz Analytics &amp; CSV Export</h2>
    <form method="get" action="<%= ctx %>/faculty/analytics" style="display:flex;gap:10px;align-items:end;flex-wrap:wrap">
        <div class="field" style="margin:0;min-width:280px">
            <label>Select Quiz</label>
            <select name="quizId" onchange="this.form.submit()">
                <% if (quizzes != null) for (Object[] q : quizzes) { int qid = DB.i(q[0]); %>
                    <option value="<%= qid %>" <%= (selId != null && selId == qid) ? "selected" : "" %>><%= HtmlUtil.esc(q[1]) %></option>
                <% } %>
            </select>
        </div>
        <% if (selId != null && selId > 0) { %>
            <a class="btn btn-primary" href="<%= ctx %>/faculty/analytics?quizId=<%= selId %>&export=csv">Export Results CSV</a>
        <% } %>
    </form>
</div>

<% if (sum != null) { %>
<div class="grid-kpi">
    <div class="kpi"><div class="kpi-label">Submissions</div><div class="kpi-val"><%= DB.i(sum[0]) %></div></div>
    <div class="kpi"><div class="kpi-label">Average Score</div><div class="kpi-val"><%= sum[1] != null ? sum[1] + "%" : "-" %></div></div>
    <div class="kpi"><div class="kpi-label">Top Score</div><div class="kpi-val"><%= sum[2] != null ? sum[2] + "%" : "-" %></div></div>
    <div class="kpi"><div class="kpi-label">Pass Rate</div><div class="kpi-val" style="color:var(--ok)"><%= sum[3] != null ? sum[3] + "%" : "-" %></div></div>
</div>
<% } %>

<div class="card">
    <h3>Student Attempts</h3>
    <div class="table-wrap">
        <table>
            <thead><tr><th>Roll No</th><th>Student</th><th>Started</th><th>Score</th><th>%</th><th>Result</th><th>Warnings</th></tr></thead>
            <tbody>
            <% if (attempts != null) for (Object[] r : attempts) { String res = DB.s(r[6]); %>
                <tr>
                    <td><%= HtmlUtil.esc(r[0]) %></td>
                    <td><strong><%= HtmlUtil.esc(r[1]) %></strong></td>
                    <td><%= HtmlUtil.esc(DB.dt(r[2])) %></td>
                    <td><%= r[3] %> / <%= r[4] %></td>
                    <td><strong><%= r[5] %>%</strong></td>
                    <td><span class="pill <%= "PASS".equals(res) ? "pill-ok" : "pill-danger" %>"><%= res %></span></td>
                    <td><%= DB.i(r[7]) %> <%= DB.i(r[8]) == 1 ? "(Auto)" : "" %></td>
                </tr>
            <% } %>
            </tbody>
        </table>
    </div>
</div>
<%@ include file="_footer.jsp" %>
