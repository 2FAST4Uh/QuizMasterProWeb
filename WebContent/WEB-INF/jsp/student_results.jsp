<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, quiz.DB, quiz.HtmlUtil" %>
<%@ include file="_header.jsp" %>
<% @SuppressWarnings("unchecked") List<Object[]> results = (List<Object[]>) request.getAttribute("results"); %>
<div class="card">
    <h2>My Quiz Results</h2>
    <div class="table-wrap">
        <table>
            <thead><tr><th>Quiz</th><th>Subject</th><th>Date</th><th>Score</th><th>%</th><th>Result</th><th>Warnings</th><th>Action</th></tr></thead>
            <tbody>
            <% if (results != null) for (Object[] r : results) {
                double pct = DB.d(r[7]);
                int pass = DB.i(r[8]);
            %>
                <tr>
                    <td><strong><%= HtmlUtil.esc(r[1]) %></strong></td>
                    <td><%= HtmlUtil.esc(r[2]) %></td>
                    <td><%= HtmlUtil.esc(DB.dt(r[3])) %></td>
                    <td><%= r[5] %> / <%= r[6] %></td>
                    <td><strong><%= pct %>%</strong></td>
                    <td><span class="pill <%= pct >= pass ? "pill-ok" : "pill-danger" %>"><%= pct >= pass ? "PASS" : "FAIL" %></span></td>
                    <td><%= DB.i(r[9]) %> <%= DB.i(r[10]) == 1 ? "(Auto)" : "" %></td>
                    <td><a class="btn btn-sm" href="<%= ctx %>/student/review?attemptId=<%= DB.i(r[0]) %>">Review Answers</a></td>
                </tr>
            <% } %>
            </tbody>
        </table>
    </div>
</div>
<%@ include file="_footer.jsp" %>
