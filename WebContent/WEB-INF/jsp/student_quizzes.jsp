<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, quiz.DB, quiz.HtmlUtil" %>
<%@ include file="_header.jsp" %>
<% @SuppressWarnings("unchecked") List<Object[]> quizzes = (List<Object[]>) request.getAttribute("quizzes"); %>
<div class="card">
    <h2>My Quizzes</h2>
    <div class="table-wrap">
        <table>
            <thead><tr><th>Title</th><th>Subject</th><th>Start</th><th>End</th><th>Duration</th><th>Pass %</th><th>Strict</th><th>Attempts</th><th>Status</th><th>Action</th></tr></thead>
            <tbody>
            <% if (quizzes != null) for (Object[] r : quizzes) {
                String st = DB.s(r[10]);
                int used = DB.i(r[11]), maxA = DB.i(r[6]);
            %>
                <tr>
                    <td><strong><%= HtmlUtil.esc(r[1]) %></strong></td>
                    <td><%= HtmlUtil.esc(r[2]) %></td>
                    <td><%= HtmlUtil.esc(DB.dt(r[3])) %></td>
                    <td><%= HtmlUtil.esc(DB.dt(r[4])) %></td>
                    <td><%= DB.i(r[5]) %> min</td>
                    <td><%= DB.i(r[9]) %>%</td>
                    <td><%= DB.i(r[8]) == 1 ? "<span class='pill pill-warn'>Strict</span>" : "<span class='pill pill-muted'>Normal</span>" %></td>
                    <td><%= used %> / <%= maxA %></td>
                    <td><span class="pill <%= "Live".equals(st) ? "pill-ok" : "Upcoming".equals(st) ? "pill-info" : "pill-muted" %>"><%= st %></span></td>
                    <td>
                        <% if (!"Closed".equals(st) && used < maxA) { %>
                            <a class="btn btn-primary btn-sm" href="<%= ctx %>/student/waiting?quizId=<%= DB.i(r[0]) %>"><%= "Live".equals(st) ? "Enter Exam" : "Waiting Room" %></a>
                        <% } else { %>
                            <span class="pill pill-muted">Unavailable</span>
                        <% } %>
                    </td>
                </tr>
            <% } %>
            </tbody>
        </table>
    </div>
</div>
<%@ include file="_footer.jsp" %>
