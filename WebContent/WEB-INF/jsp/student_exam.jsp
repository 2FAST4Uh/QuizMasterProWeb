<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="quiz.web.StudentQuizServlet.ExamState, quiz.web.StudentQuizServlet.ExamQuestion, quiz.UserSession, quiz.HtmlUtil" %>
<%
    String ctx = request.getContextPath();
    UserSession u = (UserSession) request.getAttribute("user");
    ExamState exam = (ExamState) request.getAttribute("exam");
    boolean blockClipboard = Boolean.TRUE.equals(request.getAttribute("blockClipboard"));
    boolean watermark = Boolean.TRUE.equals(request.getAttribute("watermark"));
    long secsLeft = Math.max(1, (exam.endEpochMs - System.currentTimeMillis()) / 1000L);
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= HtmlUtil.esc(exam.title) %> - Exam</title>
    <link rel="stylesheet" href="<%= ctx %>/assets/app.css?v=4">
    <script>(function(){try{var t=localStorage.getItem('qmp_theme');if(t)document.documentElement.setAttribute('data-theme',t);}catch(e){}})();</script>
    <script src="<%= ctx %>/assets/theme.js?v=1"></script>
</head>
<body class="<%= (exam.strict && blockClipboard) ? "no-select" : "" %>">

<% if (exam.strict && watermark) { %>
<div class="watermark">
    <% for (int w = 0; w < 12; w++) { %>
        <span><%= HtmlUtil.esc(u.fullName) %> &bull; <%= HtmlUtil.esc(u.username) %> &bull; <%= HtmlUtil.esc(u.ip) %></span>
    <% } %>
</div>
<% } %>

<header class="topbar" style="position:sticky;top:0;z-index:60">
    <div class="topbar-title"><%= HtmlUtil.esc(exam.title) %> (<%= exam.questions.size() %> Questions)</div>
    <div class="topbar-actions">
        <select id="themeSelect" class="theme-select" onchange="setAppTheme(this.value)" aria-label="Select color theme">
            <option value="light">Light</option>
            <option value="dark">Dark</option>
            <option value="contrast">High Contrast</option>
            <option value="contrast-dark">Contrast Dark</option>
        </select>
        <span id="warnBadge" class="pill pill-warn">Warnings: <span id="warnCnt"><%= exam.warnings %></span> / <%= exam.maxWarnings %></span>
        <span id="timerBadge" class="pill pill-info" style="font-size:14px">--:--</span>
        <button type="button" class="btn btn-primary btn-sm" onclick="submitExam(false)">Submit Exam</button>
    </div>
</header>

<div id="facultyAlert" class="alert alert-danger" style="display:none;max-width:1100px;margin:14px auto 0"></div>

<% if (exam.strict) { %>
<div id="fsGate" style="position:fixed;inset:0;z-index:90;background:rgba(15,23,42,.92);backdrop-filter:blur(8px);display:flex;align-items:center;justify-content:center;padding:24px">
    <div class="card" style="max-width:460px;text-align:center;margin:0">
        <h2 style="margin-bottom:8px">Fullscreen Exam Lock</h2>
        <p id="fsGateMsg" style="color:var(--muted);margin:0 0 18px">This exam uses strict proctoring. Enter fullscreen mode to view and answer questions. Exiting fullscreen counts as a violation.</p>
        <button type="button" class="btn btn-primary" onclick="enterExamFullscreen()">Enter Fullscreen</button>
    </div>
</div>
<% } %>

<form id="examForm" method="post" action="<%= ctx %>/student/exam">
    <input type="hidden" name="action" value="submit">
    <input type="hidden" name="attemptId" value="<%= exam.attemptId %>">
    <input type="hidden" name="autoSubmit" id="autoSubmitField" value="0">

    <div class="exam-shell">
        <div>
            <% for (int i = 0; i < exam.questions.size(); i++) {
                ExamQuestion q = exam.questions.get(i);
            %>
                <div class="q-card" id="qcard_<%= i %>" style="<%= i == 0 ? "" : "display:none" %>">
                    <div style="display:flex;justify-content:space-between;margin-bottom:12px;color:var(--muted);font-weight:600">
                        <span>Question <%= i + 1 %> of <%= exam.questions.size() %></span>
                        <span>Marks: <%= q.marks %></span>
                    </div>
                    <h3 style="margin:0 0 18px;font-size:17px;line-height:1.5"><%= HtmlUtil.esc(q.text) %></h3>
                    <% for (int k = 0; k < 4; k++) { %>
                        <label class="opt-label">
                            <input type="radio" name="q_<%= i %>" value="<%= k %>" onchange="markAnswered(<%= i %>)">
                            <span><strong><%= (char)('A' + k) %>.</strong> <%= HtmlUtil.esc(q.opt[k]) %></span>
                        </label>
                    <% } %>
                    <div style="display:flex;justify-content:space-between;margin-top:18px">
                        <button type="button" class="btn" onclick="showQ(<%= i - 1 %>)" <%= i == 0 ? "disabled" : "" %>>Previous</button>
                        <% if (i < exam.questions.size() - 1) { %>
                            <button type="button" class="btn btn-primary" onclick="showQ(<%= i + 1 %>)">Next</button>
                        <% } else { %>
                            <button type="button" class="btn btn-primary" onclick="submitExam(false)">Finish &amp; Submit</button>
                        <% } %>
                    </div>
                </div>
            <% } %>
        </div>

        <aside class="card" style="height:fit-content">
            <h3>Question Palette</h3>
            <div class="palette-grid">
                <% for (int i = 0; i < exam.questions.size(); i++) { %>
                    <button type="button" class="pal-btn <%= i == 0 ? "current" : "" %>" id="pal_<%= i %>" onclick="showQ(<%= i %>)"><%= i + 1 %></button>
                <% } %>
            </div>
            <div style="margin-top:16px;font-size:12px;color:var(--muted)">
                Negative marking: <strong><%= exam.negMarks %></strong> per wrong answer.
            </div>
        </aside>
    </div>
</form>

<script>
var curIdx = 0;
var totalQ = <%= exam.questions.size() %>;
var secsLeft = <%= secsLeft %>;
var strict = <%= exam.strict %>;
var attemptId = <%= exam.attemptId %>;
var ctx = '<%= ctx %>';
var submitted = false;
var answeredSet = {};
var lastViol = 0;

function showQ(idx) {
    if (idx < 0 || idx >= totalQ) return;
    document.getElementById('qcard_' + curIdx).style.display = 'none';
    document.getElementById('pal_' + curIdx).classList.remove('current');
    curIdx = idx;
    document.getElementById('qcard_' + curIdx).style.display = 'block';
    document.getElementById('pal_' + curIdx).classList.add('current');
}

function markAnswered(idx) {
    answeredSet[idx] = true;
    document.getElementById('pal_' + idx).classList.add('answered');
}

function submitExam(auto) {
    if (submitted) return;
    if (!auto && !confirm('Submit your exam now?')) return;
    submitted = true;
    if (document.fullscreenElement && document.exitFullscreen) {
        try { document.exitFullscreen(); } catch (e) {}
    }
    document.getElementById('autoSubmitField').value = auto ? '1' : '0';
    document.getElementById('examForm').submit();
}

// Timer
setInterval(function() {
    if (submitted) return;
    var m = Math.floor(secsLeft / 60), s = secsLeft % 60;
    document.getElementById('timerBadge').textContent = String(m).padStart(2, '0') + ':' + String(s).padStart(2, '0');
    if (secsLeft <= 0) {
        submitExam(true);
        return;
    }
    secsLeft--;
}, 1000);

// Live Proctoring Heartbeat (every 10s)
setInterval(function() {
    if (submitted) return;
    var cnt = Object.keys(answeredSet).length;
    fetch(ctx + '/student/exam', {
        method: 'POST',
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: 'action=ping&attemptId=' + attemptId + '&answered=' + cnt
    }).then(function(r) { return r.json(); }).then(function(d) {
        if (d.facultyMsg) {
            var box = document.getElementById('facultyAlert');
            box.textContent = 'Proctor Warning: ' + d.facultyMsg;
            box.style.display = 'block';
        }
    }).catch(function(){});
}, 10000);

// Strict Proctoring Listeners
if (strict) {
    var hasEnteredFullscreen = false;

    window.enterExamFullscreen = function() {
        var el = document.documentElement;
        var req = el.requestFullscreen || el.webkitRequestFullscreen || el.msRequestFullscreen;
        if (req) {
            Promise.resolve(req.call(el)).then(function() {
                hasEnteredFullscreen = true;
                var gate = document.getElementById('fsGate');
                if (gate) gate.style.display = 'none';
            }).catch(function() {
                var gate = document.getElementById('fsGate');
                if (gate) gate.style.display = 'none';
            });
        } else {
            var gate = document.getElementById('fsGate');
            if (gate) gate.style.display = 'none';
        }
    };

    function onFsChange() {
        var inFs = !!(document.fullscreenElement || document.webkitFullscreenElement);
        var gate = document.getElementById('fsGate');
        if (inFs) {
            hasEnteredFullscreen = true;
            if (gate) gate.style.display = 'none';
        } else if (hasEnteredFullscreen && !submitted) {
            if (gate) {
                document.getElementById('fsGateMsg').textContent = 'You exited fullscreen mode. This has been logged as a violation. Re-enter fullscreen to continue.';
                gate.style.display = 'flex';
            }
            logViolation('FULLSCREEN_EXIT', 'Exited fullscreen mode during exam');
        }
    }
    document.addEventListener('fullscreenchange', onFsChange);
    document.addEventListener('webkitfullscreenchange', onFsChange);

    function logViolation(type, detail) {
        var now = Date.now();
        if (submitted || now - lastViol < 2500) return;
        lastViol = now;
        fetch(ctx + '/student/exam', {
            method: 'POST',
            headers: {'Content-Type': 'application/x-www-form-urlencoded'},
            body: 'action=violation&attemptId=' + attemptId + '&type=' + encodeURIComponent(type) + '&detail=' + encodeURIComponent(detail)
        }).then(function(r) { return r.json(); }).then(function(d) {
            document.getElementById('warnCnt').textContent = d.warnings;
            if (d.autoSubmit) {
                alert('Maximum proctoring warnings exceeded. Your exam is being submitted.');
                submitExam(true);
            } else {
                alert('Proctoring Warning (' + d.warnings + '/' + d.max + '): ' + detail);
            }
        }).catch(function(){});
    }

    document.addEventListener('visibilitychange', function() {
        if (document.hidden) logViolation('TAB_SWITCH', 'Switched browser tab or minimized window');
    });
    window.addEventListener('blur', function() {
        logViolation('FOCUS_LOST', 'Exam window lost focus');
    });

    <% if (blockClipboard) { %>
    ['copy', 'cut', 'paste', 'contextmenu'].forEach(function(ev) {
        document.addEventListener(ev, function(e) { e.preventDefault(); });
    });
    document.addEventListener('keydown', function(e) {
        if ((e.ctrlKey || e.metaKey) && ['c','v','x','a','p','s','u'].indexOf(e.key.toLowerCase()) >= 0) {
            e.preventDefault();
        }
        if (e.key === 'PrintScreen') {
            logViolation('SCREENSHOT_KEY', 'PrintScreen key pressed');
        }
    });
    <% } %>
}
</script>
</body>
</html>
