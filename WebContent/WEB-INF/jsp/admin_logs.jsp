<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, quiz.DB, quiz.HtmlUtil, quiz.IntegrityService" %>
<%@ include file="_header.jsp" %>
<% @SuppressWarnings("unchecked") List<Object[]> logs = (List<Object[]>) request.getAttribute("logs"); %>
<div class="card">
    <h2>Activity Audit Logs</h2>
    <div class="table-wrap">
        <table>
            <thead><tr><th>Time</th><th>User</th><th>Action</th><th>Severity</th><th>Details</th><th>IP</th></tr></thead>
            <tbody>
            <% if (logs != null) for (Object[] r : logs) { String act = DB.s(r[2]); String sev = IntegrityService.actionSeverity(act); %>
                <tr>
                    <td><%= HtmlUtil.esc(DB.dt(r[0])) %></td>
                    <td><%= HtmlUtil.esc(r[1]) %></td>
                    <td><strong><%= HtmlUtil.esc(act) %></strong></td>
                    <td><span class="pill <%= "High".equals(sev) ? "pill-danger" : "Medium".equals(sev) ? "pill-warn" : "pill-info" %>"><%= sev %></span></td>
                    <td><%= HtmlUtil.esc(r[3]) %></td>
                    <td><%= HtmlUtil.esc(r[4]) %></td>
                </tr>
            <% } %>
            </tbody>
        </table>
    </div>
</div>
<%@ include file="_footer.jsp" %>
