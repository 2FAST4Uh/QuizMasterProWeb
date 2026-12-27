<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, quiz.DB, quiz.HtmlUtil" %>
<%@ include file="_header.jsp" %>
<% @SuppressWarnings("unchecked") List<Object[]> events = (List<Object[]>) request.getAttribute("events"); %>
<div class="card">
    <h2>Exam Calendar (Next 30 Days)</h2>
    <div class="table-wrap">
        <table>
            <thead><tr><th>Quiz</th><th>Subject</th><th>Start</th><th>End</th><th>Duration</th><th>Status</th></tr></thead>
            <tbody>
            <% if (events != null) for (Object[] r : events) { String st = DB.s(r[5]); %>
                <tr>
                    <td><strong><%= HtmlUtil.esc(r[0]) %></strong></td>
                    <td><%= HtmlUtil.esc(r[1]) %></td>
                    <td><%= HtmlUtil.esc(DB.dt(r[2])) %></td>
                    <td><%= HtmlUtil.esc(DB.dt(r[3])) %></td>
                    <td><%= DB.i(r[4]) %> min</td>
                    <td><span class="pill <%= "Live".equals(st) ? "pill-ok" : "Upcoming".equals(st) ? "pill-info" : "pill-muted" %>"><%= st %></span></td>
                </tr>
            <% } %>
            </tbody>
        </table>
    </div>
</div>
<%@ include file="_footer.jsp" %>
