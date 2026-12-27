<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, quiz.DB, quiz.HtmlUtil" %>
<%@ include file="_header.jsp" %>
<%
    @SuppressWarnings("unchecked") List<Object[]> users = (List<Object[]>) request.getAttribute("users");
    @SuppressWarnings("unchecked") List<Object[]> courses = (List<Object[]>) request.getAttribute("courses");
%>
<div class="grid-2">
    <div class="card">
        <h3>Create User</h3>
        <form method="post" action="<%= ctx %>/admin/users">
            <input type="hidden" name="action" value="create">
            <div class="form-grid">
                <div class="field"><label>Username / Roll No</label><input type="text" name="username" required></div>
                <div class="field"><label>Full Name</label><input type="text" name="fullName" required></div>
                <div class="field"><label>Role</label>
                    <select name="role"><option value="student">Student</option><option value="faculty">Faculty</option><option value="admin">Admin</option></select>
                </div>
                <div class="field"><label>Email</label><input type="email" name="email"></div>
                <div class="field"><label>Password</label><input type="password" name="password" required></div>
                <div class="field"><label>Course</label>
                    <select name="courseId"><option value="">-- None --</option>
                        <% if (courses != null) for (Object[] c : courses) { %><option value="<%= DB.i(c[0]) %>"><%= HtmlUtil.esc(c[1]) %></option><% } %>
                    </select>
                </div>
                <div class="field"><label>Semester</label><input type="number" name="semester" min="1" max="8"></div>
                <div class="field"><label>Section</label><input type="text" name="section" value="A"></div>
            </div>
            <button class="btn btn-primary" type="submit">Create User</button>
        </form>
    </div>

    <div class="card">
        <h3>Bulk Import Students (CSV)</h3>
        <p style="color:var(--muted);font-size:12px">Format: <code>roll_no,full_name,course,semester,section</code> (username &amp; initial password = roll_no)</p>
        <form method="post" action="<%= ctx %>/admin/users?action=csv" enctype="multipart/form-data">
            <div class="field"><label>CSV File</label><input type="file" name="csvFile" accept=".csv" required></div>
            <button class="btn btn-primary" type="submit">Import Students</button>
        </form>
    </div>
</div>

<div class="card">
    <h3>All Users</h3>
    <div class="table-wrap">
        <table>
            <thead><tr><th>ID</th><th>User</th><th>Name</th><th>Role</th><th>Email</th><th>Course/Sem</th><th>Status</th><th>Session</th><th>Actions</th></tr></thead>
            <tbody>
            <% if (users != null) for (Object[] u : users) {
                int uid = DB.i(u[0]);
                boolean active = DB.i(u[9]) == 1;
                boolean online = DB.i(u[10]) == 1;
            %>
                <tr>
                    <td><%= uid %></td>
                    <td><strong><%= HtmlUtil.esc(u[1]) %></strong></td>
                    <td><%= HtmlUtil.esc(u[2]) %></td>
                    <td><span class="pill pill-info"><%= HtmlUtil.esc(u[3]) %></span></td>
                    <td><%= HtmlUtil.esc(u[4]) %></td>
                    <td><%= HtmlUtil.esc(u[6]) %> / <%= HtmlUtil.esc(u[7]) %> / <%= HtmlUtil.esc(u[8]) %></td>
                    <td><span class="pill <%= active ? "pill-ok" : "pill-warn" %>"><%= active ? "Active" : "Pending/Disabled" %></span></td>
                    <td><%= online ? "<span class='pill pill-ok'>Online</span>" : "<span class='pill pill-muted'>Offline</span>" %></td>
                    <td style="white-space:nowrap">
                        <% if (uid != curUser.id) { %>
                            <form method="post" action="<%= ctx %>/admin/users" style="display:inline">
                                <input type="hidden" name="action" value="toggle"><input type="hidden" name="id" value="<%= uid %>">
                                <button class="btn btn-sm" type="submit"><%= active ? "Disable" : "Approve/Enable" %></button>
                            </form>
                            <% if (online) { %>
                                <form method="post" action="<%= ctx %>/admin/users" style="display:inline">
                                    <input type="hidden" name="action" value="force_logout"><input type="hidden" name="id" value="<%= uid %>">
                                    <button class="btn btn-sm" type="submit">Force Logout</button>
                                </form>
                            <% } %>
                            <form method="post" action="<%= ctx %>/admin/users" style="display:inline" onsubmit="return confirm('Delete user?')">
                                <input type="hidden" name="action" value="delete"><input type="hidden" name="id" value="<%= uid %>">
                                <button class="btn btn-danger btn-sm" type="submit">Delete</button>
                            </form>
                        <% } %>
                    </td>
                </tr>
            <% } %>
            </tbody>
        </table>
    </div>
</div>
<%@ include file="_footer.jsp" %>
