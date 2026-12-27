<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, quiz.DB, quiz.HtmlUtil" %>
<%@ include file="_header.jsp" %>
<%
    @SuppressWarnings("unchecked") List<Object[]> subjects = (List<Object[]>) request.getAttribute("subjects");
    @SuppressWarnings("unchecked") List<Object[]> questions = (List<Object[]>) request.getAttribute("questions");
    Integer filterSub = (Integer) request.getAttribute("filterSub");
    String filterDiff = (String) request.getAttribute("filterDiff");
%>
<div class="grid-2">
    <div class="card">
        <h3>Add New Question</h3>
        <form method="post" action="<%= ctx %>/faculty/questions">
            <div class="form-grid">
                <div class="field"><label>Subject</label>
                    <select name="subjectId" required>
                        <% if (subjects != null) for (Object[] s : subjects) { %>
                            <option value="<%= DB.i(s[0]) %>"><%= HtmlUtil.esc(s[1]) %></option>
                        <% } %>
                    </select>
                </div>
                <div class="field"><label>Topic</label><input type="text" name="topic" placeholder="e.g. OOP"></div>
                <div class="field"><label>Difficulty</label>
                    <select name="difficulty"><option value="easy">Easy</option><option value="medium" selected>Medium</option><option value="hard">Hard</option></select>
                </div>
                <div class="field"><label>Marks</label><input type="number" step="0.5" name="marks" value="1"></div>
            </div>
            <div class="field"><label>Question</label><textarea name="question" rows="2" required></textarea></div>
            <div class="form-grid">
                <div class="field"><label>Option A</label><input type="text" name="optionA" required></div>
                <div class="field"><label>Option B</label><input type="text" name="optionB" required></div>
                <div class="field"><label>Option C</label><input type="text" name="optionC" required></div>
                <div class="field"><label>Option D</label><input type="text" name="optionD" required></div>
            </div>
            <div class="form-grid">
                <div class="field"><label>Correct Option</label>
                    <select name="correctOption"><option value="A">A</option><option value="B">B</option><option value="C">C</option><option value="D">D</option></select>
                </div>
                <div class="field"><label>Explanation</label><input type="text" name="explanation"></div>
            </div>
            <button class="btn btn-primary" type="submit">Add Question</button>
        </form>
    </div>

    <div class="card">
        <h3>Bulk Upload CSV</h3>
        <p style="color:var(--muted);font-size:12px">Columns: <code>subject,topic,difficulty,marks,question,option_a,option_b,option_c,option_d,correct,explanation</code></p>
        <form method="post" action="<%= ctx %>/faculty/questions?action=csv" enctype="multipart/form-data">
            <div class="field"><label>Select CSV File</label><input type="file" name="csvFile" accept=".csv" required></div>
            <button class="btn btn-primary" type="submit">Upload CSV</button>
        </form>
        <hr style="border:none;border-top:1px solid var(--line);margin:18px 0">
        <h3>Filter Questions</h3>
        <form method="get" action="<%= ctx %>/faculty/questions" class="form-grid" style="align-items:end">
            <div class="field"><label>Subject</label>
                <select name="subjectId">
                    <option value="0">All Subjects</option>
                    <% if (subjects != null) for (Object[] s : subjects) { int sid = DB.i(s[0]); %>
                        <option value="<%= sid %>" <%= (filterSub != null && filterSub == sid) ? "selected" : "" %>><%= HtmlUtil.esc(s[1]) %></option>
                    <% } %>
                </select>
            </div>
            <div class="field"><label>Difficulty</label>
                <select name="difficulty">
                    <option value="all">All</option>
                    <option value="easy" <%= "easy".equals(filterDiff) ? "selected" : "" %>>Easy</option>
                    <option value="medium" <%= "medium".equals(filterDiff) ? "selected" : "" %>>Medium</option>
                    <option value="hard" <%= "hard".equals(filterDiff) ? "selected" : "" %>>Hard</option>
                </select>
            </div>
            <div class="field"><button class="btn" type="submit">Filter</button></div>
        </form>
    </div>
</div>

<div class="card">
    <h3>Question Bank (<%= questions != null ? questions.size() : 0 %>)</h3>
    <div class="table-wrap">
        <table>
            <thead><tr><th>ID</th><th>Subject</th><th>Topic</th><th>Diff</th><th>Marks</th><th>Question</th><th>Ans</th><th>Action</th></tr></thead>
            <tbody>
            <% if (questions != null) for (Object[] r : questions) { %>
                <tr>
                    <td><%= DB.i(r[0]) %></td>
                    <td><%= HtmlUtil.esc(r[1]) %></td>
                    <td><%= HtmlUtil.esc(r[2]) %></td>
                    <td><span class="pill pill-info"><%= HtmlUtil.esc(r[3]) %></span></td>
                    <td><%= r[4] %></td>
                    <td><%= HtmlUtil.esc(r[5]) %></td>
                    <td><strong><%= HtmlUtil.esc(r[10]) %></strong></td>
                    <td>
                        <form method="post" action="<%= ctx %>/faculty/questions" style="display:inline" onsubmit="return confirm('Delete this question?')">
                            <input type="hidden" name="action" value="delete">
                            <input type="hidden" name="id" value="<%= DB.i(r[0]) %>">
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
