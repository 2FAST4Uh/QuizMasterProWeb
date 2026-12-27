<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="quiz.HtmlUtil" %>
<%@ include file="_header.jsp" %>
<% Object[] prof = (Object[]) request.getAttribute("profile"); %>
<div class="grid-2">
    <div class="card">
        <h3>Profile Settings</h3>
        <form method="post" action="<%= ctx %>/settings">
            <input type="hidden" name="action" value="profile">
            <div class="field"><label>Username</label><input type="text" disabled value="<%= HtmlUtil.esc(prof[0]) %>"></div>
            <div class="field"><label>Role / Roll No</label><input type="text" disabled value="<%= HtmlUtil.esc(prof[3]) %> / <%= HtmlUtil.esc(prof[4]) %>"></div>
            <div class="field"><label>Email</label><input type="text" disabled value="<%= HtmlUtil.esc(prof[2]) %>"></div>
            <div class="field"><label>Full Name</label><input type="text" name="fullName" required value="<%= HtmlUtil.esc(prof[1]) %>"></div>
            <button class="btn btn-primary" type="submit">Update Name</button>
        </form>
    </div>

    <div class="card">
        <h3>Change Password</h3>
        <form method="post" action="<%= ctx %>/settings">
            <input type="hidden" name="action" value="password">
            <div class="field"><label>Current Password</label><input type="password" name="oldPass" required></div>
            <div class="field"><label>New Password (8+ chars, letters &amp; digits)</label><input type="password" name="newPass" required></div>
            <button class="btn btn-primary" type="submit">Change Password</button>
        </form>
    </div>
</div>
<%@ include file="_footer.jsp" %>
