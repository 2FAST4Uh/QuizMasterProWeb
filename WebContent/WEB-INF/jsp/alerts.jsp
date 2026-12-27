<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, quiz.HtmlUtil" %>
<%@ include file="_header.jsp" %>
<% @SuppressWarnings("unchecked") List<String[]> alerts = (List<String[]>) request.getAttribute("alerts"); %>
<div class="card" style="max-width:760px">
    <h2>Live Alerts</h2>
    <% if (alerts == null || alerts.isEmpty()) { %>
        <div class="alert alert-info">No new alerts right now.</div>
    <% } else { for (String[] a : alerts) { %>
        <div class="alert alert-<%= HtmlUtil.esc(a[2]) %>">
            <strong><%= HtmlUtil.esc(a[0]) %>:</strong> <%= HtmlUtil.esc(a[1]) %>
        </div>
    <% } } %>
</div>
<%@ include file="_footer.jsp" %>
