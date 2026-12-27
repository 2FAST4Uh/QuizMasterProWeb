<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, java.util.Set, java.time.LocalDateTime, java.time.format.DateTimeFormatter, quiz.DB, quiz.HtmlUtil" %>
<%@ include file="_header.jsp" %>
<%
    @SuppressWarnings("unchecked") List<Object[]> quizzes = (List<Object[]>) request.getAttribute("quizzes");
    @SuppressWarnings("unchecked") List<Object[]> subjects = (List<Object[]>) request.getAttribute("subjects");
    @SuppressWarnings("unchecked") List<Object[]> courses = (List<Object[]>) request.getAttribute("courses");
    @SuppressWarnings("unchecked") List<Object[]> allQuestions = (List<Object[]>) request.getAttribute("allQuestions");
    Object[] eq = (Object[]) request.getAttribute("editQuiz");
    @SuppressWarnings("unchecked") Set<Integer> picked = (Set<Integer>) request.getAttribute("pickedQuestions");
    DateTimeFormatter dtf = DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm");
    String defStart = eq != null ? DB.dt(eq[6]).replace(' ', 'T') : LocalDateTime.now().plusHours(1).format(dtf);
    String defEnd = eq != null ? DB.dt(eq[7]).replace(' ', 'T') : LocalDateTime.now().plusDays(7).format(dtf);
%>
<div class="card">
    <h3><%= eq != null ? "Edit Quiz #" + DB.i(eq[0]) : "Schedule New Quiz" %></h3>
    <form method="post" action="<%= ctx %>/faculty/quizzes">
        <input type="hidden" name="id" value="<%= eq != null ? DB.i(eq[0]) : 0 %>">
        <div class="form-grid">
            <div class="field"><label>Quiz Title</label><input type="text" name="title" required value="<%= eq != null ? HtmlUtil.esc(eq[1]) : "" %>"></div>
            <div class="field"><label>Subject</label>
                <select name="subjectId" required>
                    <% if (subjects != null) for (Object[] s : subjects) { int sid = DB.i(s[0]); %>
                        <option value="<%= sid %>" <%= (eq != null && DB.i(eq[2]) == sid) ? "selected" : "" %>><%= HtmlUtil.esc(s[1]) %></option>
                    <% } %>
                </select>
            </div>
            <div class="field"><label>Target Course</label>
                <select name="courseId">
                    <option value="0">All Courses</option>
                    <% if (courses != null) for (Object[] c : courses) { int cid = DB.i(c[0]); %>
                        <option value="<%= cid %>" <%= (eq != null && eq[3] != null && DB.i(eq[3]) == cid) ? "selected" : "" %>><%= HtmlUtil.esc(c[1]) %></option>
                    <% } %>
                </select>
            </div>
            <div class="field"><label>Semester (0 = All)</label><input type="number" name="semester" min="0" max="8" value="<%= (eq != null && eq[4] != null) ? DB.i(eq[4]) : 0 %>"></div>
            <div class="field"><label>Section (ALL = Everyone)</label><input type="text" name="section" value="<%= eq != null ? HtmlUtil.esc(eq[5]) : "ALL" %>"></div>
            <div class="field"><label>Start Time</label><input type="datetime-local" name="startTime" required value="<%= defStart %>"></div>
            <div class="field"><label>End Time</label><input type="datetime-local" name="endTime" required value="<%= defEnd %>"></div>
            <div class="field"><label>Duration (min)</label><input type="number" name="durationMin" min="1" value="<%= eq != null ? DB.i(eq[8]) : 15 %>"></div>
            <div class="field"><label>Max Attempts</label><input type="number" name="maxAttempts" min="1" value="<%= eq != null ? DB.i(eq[9]) : 1 %>"></div>
            <div class="field"><label>Questions to Ask (0 = All)</label><input type="number" name="numQuestions" min="0" value="<%= eq != null ? DB.i(eq[10]) : 0 %>"></div>
            <div class="field"><label>Negative Marks</label><input type="number" step="0.25" name="negMarks" value="<%= eq != null ? DB.d(eq[13]) : 0 %>"></div>
            <div class="field"><label>Pass %</label><input type="number" name="passPercent" min="0" max="100" value="<%= eq != null ? DB.i(eq[15]) : request.getAttribute("defaultPass") %>"></div>
        </div>
        <div style="display:flex;gap:18px;flex-wrap:wrap;margin:10px 0">
            <label><input type="checkbox" name="shuffleQ" <%= (eq == null || DB.i(eq[11]) == 1) ? "checked" : "" %>> Shuffle Questions</label>
            <label><input type="checkbox" name="shuffleOpt" <%= (eq == null || DB.i(eq[12]) == 1) ? "checked" : "" %>> Shuffle Options</label>
            <label><input type="checkbox" name="strict" <%= (eq == null || DB.i(eq[14]) == 1) ? "checked" : "" %>> Strict Proctoring</label>
        </div>

        <div class="field">
            <label>Select Questions for Quiz Pool</label>
            <div style="max-height:200px;overflow-y:auto;border:1px solid var(--line);border-radius:8px;padding:8px">
                <% if (allQuestions != null) for (Object[] q : allQuestions) { int qid = DB.i(q[0]); %>
                    <label style="display:block;padding:4px 0;font-weight:400">
                        <input type="checkbox" name="questionIds" value="<%= qid %>" <%= (picked != null && picked.contains(qid)) ? "checked" : "" %>>
                        [<%= HtmlUtil.esc(q[1]) %> / <%= HtmlUtil.esc(q[3]) %>] <%= HtmlUtil.esc(q[5]) %>
                    </label>
                <% } %>
            </div>
        </div>
        <button class="btn btn-primary" type="submit"><%= eq != null ? "Update Quiz" : "Create Quiz" %></button>
        <% if (eq != null) { %><a class="btn" href="<%= ctx %>/faculty/quizzes">Cancel Edit</a><% } %>
    </form>
</div>

<div class="card">
    <h3>Scheduled Quizzes</h3>
    <div class="table-wrap">
        <table>
            <thead><tr><th>ID</th><th>Title</th><th>Subject</th><th>Target</th><th>Window</th><th>Min</th><th>Pool / Ask</th><th>Strict</th><th>Actions</th></tr></thead>
            <tbody>
            <% if (quizzes != null) for (Object[] r : quizzes) { int qid = DB.i(r[0]); %>
                <tr>
                    <td><%= qid %></td>
                    <td><strong><%= HtmlUtil.esc(r[1]) %></strong></td>
                    <td><%= HtmlUtil.esc(r[2]) %></td>
                    <td><%= HtmlUtil.esc(r[3]) %> / Sem <%= HtmlUtil.esc(r[4]) %> / <%= HtmlUtil.esc(r[5]) %></td>
                    <td><%= HtmlUtil.esc(DB.dt(r[6])) %> &rarr; <%= HtmlUtil.esc(DB.dt(r[7])) %></td>
                    <td><%= DB.i(r[8]) %>m</td>
                    <td><%= DB.i(r[10]) %> / <%= DB.i(r[11]) %></td>
                    <td><%= DB.i(r[13]) == 1 ? "<span class='pill pill-warn'>Strict</span>" : "Normal" %></td>
                    <td style="white-space:nowrap">
                        <a class="btn btn-sm" href="<%= ctx %>/faculty/quizzes?editId=<%= qid %>">Edit</a>
                        <form method="post" action="<%= ctx %>/faculty/quizzes" style="display:inline" onsubmit="return confirm('Delete this quiz and all attempts?')">
                            <input type="hidden" name="action" value="delete">
                            <input type="hidden" name="id" value="<%= qid %>">
                            <button class="btn btn-danger btn-sm" type="submit">Delete</button>
                        </form>
                    </td>
                </tr>
            <% } %>
            </tbody>
        </table>
    </div>
</div>
<%@ include file="_footer.jsp" %>
