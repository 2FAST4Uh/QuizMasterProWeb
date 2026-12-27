<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="quiz.HtmlUtil" %>
<%@ include file="_header.jsp" %>
<div class="grid-2">
    <div class="card">
        <h3>Support Contacts</h3>
        <p><strong>Email:</strong> <%= HtmlUtil.esc(request.getAttribute("supportEmail")) %></p>
        <p><strong>Phone:</strong> <%= HtmlUtil.esc(request.getAttribute("supportPhone")) %></p>
        <p style="color:var(--muted)">For login issues, locked sessions, or exam disruptions, contact your faculty or system administrator.</p>
    </div>
    <div class="card">
        <h3>Current Exam Rules (Policy Engine)</h3>
        <ul style="line-height:1.8;padding-left:18px">
            <li>Maximum warnings before auto-submit: <strong><%= request.getAttribute("maxWarnings") %></strong></li>
            <li>Clipboard &amp; selection blocking: <strong><%= Boolean.TRUE.equals(request.getAttribute("blockClipboard")) ? "Enabled" : "Disabled" %></strong></li>
            <li>On-screen student watermark: <strong><%= Boolean.TRUE.equals(request.getAttribute("watermark")) ? "Enabled" : "Disabled" %></strong></li>
            <li>Single active session per account (90s heartbeat timeout).</li>
        </ul>
    </div>
</div>
<%@ include file="_footer.jsp" %>
