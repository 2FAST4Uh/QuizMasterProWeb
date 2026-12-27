<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, quiz.DB, quiz.HtmlUtil, quiz.IntegrityService" %>
<%@ include file="_header.jsp" %>
<%
    int score = (Integer) request.getAttribute("intScore");
    String lbl = (String) request.getAttribute("intLabel");
    @SuppressWarnings("unchecked") List<Object[]> viols = (List<Object[]>) request.getAttribute("violations");
%>
<div class="card">
    <h2>My Integrity Score: <span style="color:<%= score >= 75 ? "var(--ok)" : "var(--danger)" %>"><%= score %> / 100 (<%= HtmlUtil.esc(lbl) %>)</span></h2>
    <p style="color:var(--muted)">Your integrity score starts at 100 and deducts points for proctoring violations.</p>
    <div class="table-wrap">
        <table>
            <thead><tr><th>Time</th><th>Quiz</th><th>Type</th><th>Severity</th><th>Detail</th></tr></thead>
            <tbody>
            <% if (viols != null) for (Object[] r : viols) { String t = DB.s(r[2]); String sev = IntegrityService.severity(t); %>
                <tr>
                    <td><%= HtmlUtil.esc(DB.dt(r[0])) %></td>
                    <td><%= HtmlUtil.esc(r[1]) %></td>
                    <td><%= HtmlUtil.esc(t) %></td>
                    <td><span class="pill <%= "High".equals(sev) ? "pill-danger" : "Medium".equals(sev) ? "pill-warn" : "pill-info" %>"><%= sev %></span></td>
                    <td><%= HtmlUtil.esc(r[3]) %></td>
                </tr>
            <% } %>
            </tbody>
        </table>
    </div>
</div>
<%@ include file="_footer.jsp" %>
