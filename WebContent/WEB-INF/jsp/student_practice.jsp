<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, quiz.DB, quiz.HtmlUtil, quiz.web.StudentQuizServlet.ExamQuestion" %>
<%@ include file="_header.jsp" %>
<%
    @SuppressWarnings("unchecked") List<Object[]> subjects = (List<Object[]>) request.getAttribute("subjects");
    @SuppressWarnings("unchecked") List<ExamQuestion> questions = (List<ExamQuestion>) request.getAttribute("questions");
    Integer selSub = (Integer) request.getAttribute("selectedSubject");
    String selDiff = (String) request.getAttribute("selectedDiff");
%>
<div class="card">
    <h2>Practice Mode (Untimed, No Negative Marking)</h2>
    <form method="get" action="<%= ctx %>/student/practice" class="form-grid" style="align-items:end">
        <div class="field">
            <label>Subject</label>
            <select name="subjectId" required>
                <% if (subjects != null) for (Object[] s : subjects) { int sid = DB.i(s[0]); %>
                    <option value="<%= sid %>" <%= (selSub != null && selSub == sid) ? "selected" : "" %>><%= HtmlUtil.esc(s[1]) %></option>
                <% } %>
            </select>
        </div>
        <div class="field">
            <label>Difficulty</label>
            <select name="difficulty">
                <option value="all" <%= "all".equals(selDiff) ? "selected" : "" %>>All</option>
                <option value="easy" <%= "easy".equals(selDiff) ? "selected" : "" %>>Easy</option>
                <option value="medium" <%= "medium".equals(selDiff) ? "selected" : "" %>>Medium</option>
                <option value="hard" <%= "hard".equals(selDiff) ? "selected" : "" %>>Hard</option>
            </select>
        </div>
        <div class="field">
            <label>Questions</label>
            <input type="number" name="count" min="1" max="30" value="<%= request.getAttribute("selectedCount") != null ? request.getAttribute("selectedCount") : 10 %>">
        </div>
        <div class="field"><button class="btn btn-primary" type="submit">Load Questions</button></div>
    </form>
</div>

<% if (questions != null) { %>
    <% if (questions.isEmpty()) { %>
        <div class="alert alert-warning">No questions found for this selection.</div>
    <% } else { %>
        <div id="practiceArea">
            <% for (int i = 0; i < questions.size(); i++) { ExamQuestion q = questions.get(i); %>
                <div class="card pq-card" data-correct="<%= q.correct %>">
                    <div style="font-weight:700;margin-bottom:10px">Q<%= i + 1 %>. <%= HtmlUtil.esc(q.text) %></div>
                    <% for (int k = 0; k < 4; k++) { %>
                        <label class="opt-label">
                            <input type="radio" name="pq_<%= i %>" value="<%= q.orig[k] %>">
                            <span><strong><%= (char)('A' + k) %>.</strong> <%= HtmlUtil.esc(q.opt[k]) %></span>
                        </label>
                    <% } %>
                    <div class="pq-feedback" style="display:none;margin-top:10px;padding:10px;border-radius:8px;background:#f8fafc">
                        <strong>Correct Answer: <%= q.correct %></strong> &mdash; <%= HtmlUtil.esc(q.expl) %>
                    </div>
                </div>
            <% } %>
            <button class="btn btn-primary" type="button" onclick="checkPractice()">Check All Answers</button>
        </div>
        <script>
        function checkPractice() {
            var cards = document.querySelectorAll('.pq-card');
            var right = 0;
            cards.forEach(function(c, idx) {
                var corr = c.getAttribute('data-correct');
                var sel = c.querySelector('input[name="pq_' + idx + '"]:checked');
                var fb = c.querySelector('.pq-feedback');
                fb.style.display = 'block';
                if (sel && sel.value === corr) {
                    right++;
                    fb.style.background = 'var(--ok-soft)';
                } else {
                    fb.style.background = 'var(--danger-soft)';
                }
            });
            alert('Practice Score: ' + right + ' / ' + cards.length);
        }
        </script>
    <% } %>
<% } %>
<%@ include file="_footer.jsp" %>
