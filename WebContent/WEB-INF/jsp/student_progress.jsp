<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, quiz.DB, quiz.HtmlUtil" %>
<%@ include file="_header.jsp" %>
<%
    @SuppressWarnings("unchecked") List<Object[]> subjectStats = (List<Object[]>) request.getAttribute("subjectStats");
    @SuppressWarnings("unchecked") List<Object[]> history = (List<Object[]>) request.getAttribute("history");
%>
<div class="grid-2">
    <div class="card">
        <h3>Performance by Subject</h3>
        <% if (subjectStats != null) for (Object[] r : subjectStats) { int pct = (int) Math.round(DB.d(r[2])); %>
            <div class="bar-row">
                <div class="bar-label" style="width:140px"><%= HtmlUtil.esc(r[0]) %></div>
                <div class="bar-track"><div class="bar-fill" style="width:<%= pct %>%"></div></div>
                <div class="bar-val"><%= pct %>%</div>
            </div>
        <% } %>
    </div>
    <div class="card">
        <h3>Recent Attempt History</h3>
        <div class="table-wrap">
            <table>
                <thead><tr><th>Quiz</th><th>Date</th><th>Score</th><th>%</th></tr></thead>
                <tbody>
                <% if (history != null) for (Object[] r : history) { %>
                    <tr>
                        <td><%= HtmlUtil.esc(r[0]) %></td>
                        <td><%= HtmlUtil.esc(DB.dt(r[1])) %></td>
                        <td><%= r[2] %> / <%= r[3] %></td>
                        <td><strong><%= r[4] %>%</strong></td>
                    </tr>
                <% } %>
                </tbody>
            </table>
        </div>
    </div>
</div>
<%@ include file="_footer.jsp" %>
