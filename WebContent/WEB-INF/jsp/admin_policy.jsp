<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.Map, quiz.HtmlUtil" %>
<%@ include file="_header.jsp" %>
<% @SuppressWarnings("unchecked") Map<String, String> p = (Map<String, String>) request.getAttribute("policy"); %>
<div class="card" style="max-width:740px">
    <h2>Admin Policy Engine</h2>
    <p style="color:var(--muted)">Global proctoring, security, and exam defaults stored in table <code>settings</code>.</p>
    <form method="post" action="<%= ctx %>/admin/policy">
        <div class="form-grid">
            <div class="field"><label>Max Warnings Before Auto-Submit</label><input type="number" name="max_warnings" min="0" max="10" value="<%= HtmlUtil.esc(p.get("max_warnings")) %>"></div>
            <div class="field"><label>Default Pass Mark (%)</label><input type="number" name="pass_percent" min="0" max="100" value="<%= HtmlUtil.esc(p.get("pass_percent")) %>"></div>
        </div>
        <div style="display:grid;gap:10px;margin:14px 0">
            <label><input type="checkbox" name="block_clipboard" <%= "1".equals(p.get("block_clipboard")) ? "checked" : "" %>> Block copy/paste, right-click &amp; selection during strict exams</label>
            <label><input type="checkbox" name="watermark" <%= "1".equals(p.get("watermark")) ? "checked" : "" %>> Show student name/ID/IP watermark overlay on exam screen</label>
            <label><input type="checkbox" name="flag_fast_answers" <%= "1".equals(p.get("flag_fast_answers")) ? "checked" : "" %>> Flag suspiciously fast answers on submit</label>
            <label><input type="checkbox" name="staff_2fa" <%= "1".equals(p.get("staff_2fa")) ? "checked" : "" %>> Require Email OTP 2FA for Admin &amp; Faculty sign-in</label>
            <label><input type="checkbox" name="scan_apps" <%= "1".equals(p.get("scan_apps")) ? "checked" : "" %>> Desktop-legacy: scan banned apps</label>
            <label><input type="checkbox" name="block_extra_monitor" <%= "1".equals(p.get("block_extra_monitor")) ? "checked" : "" %>> Desktop-legacy: block extra monitor</label>
            <label><input type="checkbox" name="auto_backup" <%= "1".equals(p.get("auto_backup")) ? "checked" : "" %>> Enable automatic backup flag</label>
        </div>
        <div class="field"><label>Banned Apps List (comma-separated, optional)</label><input type="text" name="banned_apps" value="<%= HtmlUtil.esc(p.get("banned_apps")) %>"></div>
        <button class="btn btn-primary" type="submit">Save Policy</button>
    </form>
</div>
<%@ include file="_footer.jsp" %>
