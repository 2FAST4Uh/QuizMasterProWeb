<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, quiz.DB, quiz.HtmlUtil" %>
<%@ include file="_header.jsp" %>
<%
    Object[] att = (Object[]) request.getAttribute("attempt");
    @SuppressWarnings("unchecked") List<Object[]> items = (List<Object[]>) request.getAttribute("items");
    double pct = DB.d(att[4]);
    int pass = DB.i(att[5]);
%>
<div class="card">
    <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:12px">
        <div>
            <h2 style="margin:0"><%= HtmlUtil.esc(att[1]) %> &mdash; Answer Review</h2>
            <p style="margin:4px 0 0;color:var(--muted)">Score: <strong><%= att[2] %> / <%= att[3] %></strong> (<%= pct %>%) &bull; Warnings: <%= DB.i(att[8]) %></p>
        </div>
        <div>
            <span class="pill <%= pct >= pass ? "pill-ok" : "pill-danger" %>" style="font-size:14px;padding:6px 14px"><%= pct >= pass ? "PASS" : "FAIL" %></span>
            <a class="btn btn-sm" href="<%= ctx %>/student/results" style="margin-left:8px">Back to Results</a>
        </div>
    </div>
</div>

<% if (items != null) for (Object[] it : items) {
    String corr = DB.s(it[6]);
    String chosen = DB.s(it[7]);
    boolean ok = corr.equals(chosen);
%>
<div class="card">
    <div style="display:flex;justify-content:space-between;margin-bottom:8px">
        <strong>Q<%= DB.i(it[0]) %>. <%= HtmlUtil.esc(it[1]) %></strong>
        <span class="pill <%= chosen.isEmpty() ? "pill-muted" : ok ? "pill-ok" : "pill-danger" %>">
            <%= chosen.isEmpty() ? "Skipped" : ok ? ("Correct (+" + it[8] + ")") : ("Wrong (" + it[8] + ")") %>
        </span>
    </div>
    <div style="font-size:13px;color:var(--muted);margin-bottom:8px">
        A: <%= HtmlUtil.esc(it[2]) %> &nbsp;|&nbsp; B: <%= HtmlUtil.esc(it[3]) %> &nbsp;|&nbsp; C: <%= HtmlUtil.esc(it[4]) %> &nbsp;|&nbsp; D: <%= HtmlUtil.esc(it[5]) %>
    </div>
    <div style="font-size:13px">
        Your choice: <strong><%= chosen.isEmpty() ? "-" : chosen %></strong> &bull; Correct: <strong style="color:var(--ok)"><%= corr %></strong>
        <% if (!DB.s(it[10]).isEmpty()) { %>
            <div style="margin-top:6px;padding:8px 10px;background:#f8fafc;border-radius:8px;color:var(--text)">
                <strong>Explanation:</strong> <%= HtmlUtil.esc(it[10]) %>
            </div>
        <% } %>
    </div>
</div>
<% } %>
<%@ include file="_footer.jsp" %>
