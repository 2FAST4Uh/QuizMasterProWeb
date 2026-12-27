<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, quiz.DB, quiz.HtmlUtil" %>
<%@ include file="_header.jsp" %>
<%
    @SuppressWarnings("unchecked") List<Object[]> depts = (List<Object[]>) request.getAttribute("depts");
    @SuppressWarnings("unchecked") List<Object[]> courses = (List<Object[]>) request.getAttribute("courses");
    @SuppressWarnings("unchecked") List<Object[]> subjects = (List<Object[]>) request.getAttribute("subjects");
%>
<div class="grid-2">
    <div class="card">
        <h3>Departments</h3>
        <form method="post" action="<%= ctx %>/admin/master" style="display:flex;gap:8px;margin-bottom:12px">
            <input type="hidden" name="action" value="add_dept">
            <input type="text" name="name" required placeholder="Department name" style="flex:1;padding:8px;border:1px solid var(--line);border-radius:8px">
            <button class="btn btn-primary btn-sm" type="submit">Add</button>
        </form>
        <table>
            <thead><tr><th>Name</th><th>Action</th></tr></thead>
            <tbody>
            <% if (depts != null) for (Object[] d : depts) { %>
                <tr>
                    <td><%= HtmlUtil.esc(d[1]) %></td>
                    <td><form method="post" action="<%= ctx %>/admin/master"><input type="hidden" name="action" value="del_dept"><input type="hidden" name="id" value="<%= DB.i(d[0]) %>"><button class="btn btn-danger btn-sm" type="submit">Delete</button></form></td>
                </tr>
            <% } %>
            </tbody>
        </table>
    </div>

    <div class="card">
        <h3>Courses</h3>
        <form method="post" action="<%= ctx %>/admin/master" style="display:flex;gap:8px;margin-bottom:12px;flex-wrap:wrap">
            <input type="hidden" name="action" value="add_course">
            <select name="deptId" required style="padding:8px;border:1px solid var(--line);border-radius:8px">
                <% if (depts != null) for (Object[] d : depts) { %><option value="<%= DB.i(d[0]) %>"><%= HtmlUtil.esc(d[1]) %></option><% } %>
            </select>
            <input type="text" name="name" required placeholder="Course name" style="flex:1;padding:8px;border:1px solid var(--line);border-radius:8px">
            <button class="btn btn-primary btn-sm" type="submit">Add</button>
        </form>
        <table>
            <thead><tr><th>Course</th><th>Department</th><th>Action</th></tr></thead>
            <tbody>
            <% if (courses != null) for (Object[] c : courses) { %>
                <tr>
                    <td><%= HtmlUtil.esc(c[1]) %></td><td><%= HtmlUtil.esc(c[2]) %></td>
                    <td><form method="post" action="<%= ctx %>/admin/master"><input type="hidden" name="action" value="del_course"><input type="hidden" name="id" value="<%= DB.i(c[0]) %>"><button class="btn btn-danger btn-sm" type="submit">Delete</button></form></td>
                </tr>
            <% } %>
            </tbody>
        </table>
    </div>
</div>

<div class="card">
    <h3>Subjects</h3>
    <form method="post" action="<%= ctx %>/admin/master" style="display:flex;gap:8px;margin-bottom:12px;flex-wrap:wrap">
        <input type="hidden" name="action" value="add_subject">
        <select name="courseId" required style="padding:8px;border:1px solid var(--line);border-radius:8px">
            <% if (courses != null) for (Object[] c : courses) { %><option value="<%= DB.i(c[0]) %>"><%= HtmlUtil.esc(c[1]) %></option><% } %>
        </select>
        <input type="number" name="semester" min="1" max="8" value="1" style="width:90px;padding:8px;border:1px solid var(--line);border-radius:8px">
        <input type="text" name="name" required placeholder="Subject name" style="flex:1;padding:8px;border:1px solid var(--line);border-radius:8px">
        <button class="btn btn-primary btn-sm" type="submit">Add Subject</button>
    </form>
    <table>
        <thead><tr><th>Subject</th><th>Course</th><th>Sem</th><th>Action</th></tr></thead>
        <tbody>
        <% if (subjects != null) for (Object[] s : subjects) { %>
            <tr>
                <td><%= HtmlUtil.esc(s[1]) %></td><td><%= HtmlUtil.esc(s[2]) %></td><td><%= DB.i(s[3]) %></td>
                <td><form method="post" action="<%= ctx %>/admin/master"><input type="hidden" name="action" value="del_subject"><input type="hidden" name="id" value="<%= DB.i(s[0]) %>"><button class="btn btn-danger btn-sm" type="submit">Delete</button></form></td>
            </tr>
        <% } %>
        </tbody>
    </table>
</div>
<%@ include file="_footer.jsp" %>
