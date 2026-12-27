<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="quiz.DB, quiz.HtmlUtil" %>
<%@ include file="_header.jsp" %>
<%
    Object[] q = (Object[]) request.getAttribute("quiz");
    int quizId = DB.i(q[0]);
    int secToStart = DB.i(q[7]);
    int secToEnd = DB.i(q[8]);
    int pool = DB.i(q[9]);
    int ask = DB.i(q[10]);
    int qCount = (ask > 0 && ask < pool) ? ask : pool;
    int used = DB.i(q[12]), maxA = DB.i(q[11]);
    boolean strict = DB.i(q[5]) == 1;
%>
<div class="card" style="max-width:720px">
    <h2>Waiting Room: <%= HtmlUtil.esc(q[1]) %></h2>
    <p style="color:var(--muted)">Subject: <strong><%= HtmlUtil.esc(q[2]) %></strong> &bull; Questions: <strong><%= qCount %></strong> &bull; Duration: <strong><%= DB.i(q[3]) %> min</strong> &bull; Negative Marking: <strong><%= DB.d(q[4]) %></strong> &bull; Pass: <strong><%= DB.i(q[6]) %>%</strong></p>

    <div class="alert <%= strict ? "alert-warning" : "alert-info" %>">
        <% if (strict) { %>
            <strong>Strict Proctoring Enabled:</strong> Tab switching, window blur, copy/paste, and right-click are monitored and logged. After <strong><%= request.getAttribute("maxWarnings") %></strong> warnings, the next violation auto-submits your exam.
        <% } else { %>
            <strong>Standard Mode:</strong> Strict proctoring is disabled for this quiz.
        <% } %>
    </div>

    <div id="countdownBox" class="kpi" style="margin:16px 0;text-align:center">
        <div class="kpi-label">Exam Status</div>
        <div class="kpi-val" id="cdText">--:--</div>
        <div class="kpi-sub" id="cdSub">Checking schedule...</div>
    </div>

    <div style="display:flex;gap:12px;align-items:center">
        <% if (used >= maxA) { %>
            <span class="pill pill-danger">All <%= maxA %> attempt(s) used</span>
        <% } else if (secToEnd <= 0) { %>
            <span class="pill pill-muted">Quiz Closed</span>
        <% } else { %>
            <a id="startBtn" class="btn btn-primary" href="<%= ctx %>/student/exam?quizId=<%= quizId %>" style="<%= secToStart > 0 ? "pointer-events:none;opacity:.5" : "" %>">Start Exam Now</a>
        <% } %>
        <a class="btn" href="<%= ctx %>/student/quizzes">Back</a>
    </div>
</div>

<script>
(function() {
    var toStart = <%= secToStart %>;
    var toEnd = <%= secToEnd %>;
    var cdText = document.getElementById('cdText');
    var cdSub = document.getElementById('cdSub');
    var startBtn = document.getElementById('startBtn');
    function fmt(s) {
        var h = Math.floor(s / 3600), m = Math.floor((s % 3600) / 60), sec = s % 60;
        return (h > 0 ? h + 'h ' : '') + String(m).padStart(2, '0') + 'm ' + String(sec).padStart(2, '0') + 's';
    }
    function tick() {
        if (toEnd <= 0) {
            cdText.textContent = 'CLOSED';
            cdSub.textContent = 'This quiz window has ended.';
            if (startBtn) { startBtn.style.pointerEvents = 'none'; startBtn.style.opacity = '.5'; }
            return;
        }
        if (toStart > 0) {
            cdText.textContent = fmt(toStart);
            cdSub.textContent = 'Starts in... button unlocks automatically.';
            toStart--;
        } else {
            cdText.textContent = 'LIVE NOW';
            cdText.style.color = 'var(--ok)';
            cdSub.textContent = 'Closes in ' + fmt(toEnd);
            if (startBtn) { startBtn.style.pointerEvents = 'auto'; startBtn.style.opacity = '1'; }
        }
        toEnd--;
        setTimeout(tick, 1000);
    }
    tick();
})();
</script>
<%@ include file="_footer.jsp" %>
