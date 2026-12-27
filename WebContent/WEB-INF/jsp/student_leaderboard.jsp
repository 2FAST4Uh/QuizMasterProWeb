<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, quiz.DB, quiz.HtmlUtil" %>
<%@ include file="_header.jsp" %>
<% @SuppressWarnings("unchecked") List<Object[]> leaders = (List<Object[]>) request.getAttribute("leaders"); %>
<div class="card">
    <h2>College Leaderboard</h2>
    <div class="table-wrap">
        <table>
            <thead><tr><th>Rank</th><th>Roll / User</th><th>Name</th><th>Course</th><th>Attempts</th><th>Avg %</th></tr></thead>
            <tbody>
            <% int rank = 0; if (leaders != null) for (Object[] r : leaders) { rank++; %>
                <tr style="<%= DB.i(r[0]) == curUser.id ? "background:var(--accent-soft);font-weight:700" : "" %>">
                    <td>#<%= rank %></td>
                    <td><%= HtmlUtil.esc(r[1]) %></td>
                    <td><%= HtmlUtil.esc(r[2]) %></td>
                    <td><%= HtmlUtil.esc(r[3]) %></td>
                    <td><%= DB.i(r[4]) %></td>
                    <td><strong><%= r[5] %>%</strong></td>
                </tr>
            <% } %>
            </tbody>
        </table>
    </div>
</div>
<%@ include file="_footer.jsp" %>
