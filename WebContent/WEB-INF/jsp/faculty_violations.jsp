<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, quiz.DB, quiz.HtmlUtil, quiz.IntegrityService" %>
<%@ include file="_header.jsp" %>
<% @SuppressWarnings("unchecked") List<Object[]> viols = (List<Object[]>) request.getAttribute("violations"); %>
<div class="card">
    <h2>Integrity &amp; Violation Reports</h2>
    <div class="table-wrap">
        <table>
            <thead><tr><th>Time</th><th>Student</th><th>Roll / User</th><th>Quiz</th><th>Type</th><th>Severity</th><th>Detail</th></tr></thead>
            <tbody>
            <% if (viols != null) for (Object[] r : viols) { String t = DB.s(r[4]); String sev = IntegrityService.severity(t); %>
                <tr>
                    <td><%= HtmlUtil.esc(DB.dt(r[0])) %></td>
                    <td><strong><%= HtmlUtil.esc(r[1]) %></strong></td>
                    <td><%= HtmlUtil.esc(r[2]) %></td>
                    <td><%= HtmlUtil.esc(r[3]) %></td>
                    <td><%= HtmlUtil.esc(t) %></td>
                    <td><span class="pill <%= "High".equals(sev) ? "pill-danger" : "Medium".equals(sev) ? "pill-warn" : "pill-info" %>"><%= sev %></span></td>
                    <td><%= HtmlUtil.esc(r[5]) %></td>
                </tr>
            <% } %>
            </tbody>
        </table>
    </div>
</div>
<%@ include file="_footer.jsp" %>
