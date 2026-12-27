<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, quiz.DB, quiz.HtmlUtil" %>
<%@ include file="_header.jsp" %>
<%
    @SuppressWarnings("unchecked") List<Object[]> rows = (List<Object[]>) request.getAttribute("liveRows");
    int maxW = (Integer) request.getAttribute("maxWarnings");
%>
<div class="card">
    <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:12px">
        <div>
            <h2 style="margin:0">Live Proctoring</h2>
            <p style="margin:4px 0 0;color:var(--muted)">Auto-refreshes every 5 seconds. Shows students currently taking an exam.</p>
        </div>
        <button class="btn btn-sm" onclick="refreshProctor()">Refresh Now</button>
    </div>

    <div class="table-wrap">
        <table>
            <thead><tr><th>Roll / User</th><th>Student</th><th>Quiz</th><th>Progress</th><th>Warnings</th><th>Violations</th><th>Last Seen</th><th>Status</th><th>Send Warning</th></tr></thead>
            <tbody id="proctorBody">
            <% if (rows != null) for (Object[] r : rows) {
                int aid = DB.i(r[0]), warns = DB.i(r[6]), viol = DB.i(r[7]), seen = DB.i(r[8]);
                String st = seen > 45 ? "Offline" : (warns > maxW) ? "Flagged" : (warns > 0 || viol > 0) ? "Warning" : "Compliant";
            %>
                <tr>
                    <td><%= HtmlUtil.esc(r[1]) %></td>
                    <td><strong><%= HtmlUtil.esc(r[2]) %></strong></td>
                    <td><%= HtmlUtil.esc(r[3]) %></td>
                    <td><%= DB.i(r[4]) %> / <%= DB.i(r[5]) %></td>
                    <td><%= warns %></td>
                    <td><%= viol %></td>
                    <td><%= seen %>s ago</td>
                    <td><span class="pill <%= "Compliant".equals(st) ? "pill-ok" : "Flagged".equals(st) ? "pill-danger" : "Warning".equals(st) ? "pill-warn" : "pill-muted" %>"><%= st %></span></td>
                    <td>
                        <form method="post" action="<%= ctx %>/faculty/proctor" style="display:flex;gap:4px">
                            <input type="hidden" name="attemptId" value="<%= aid %>">
                            <input type="text" name="message" placeholder="Warning message..." style="padding:4px 8px;border:1px solid var(--line);border-radius:6px;width:170px">
                            <button class="btn btn-danger btn-sm" type="submit">Send</button>
                        </form>
                    </td>
                </tr>
            <% } %>
            </tbody>
        </table>
    </div>
</div>

<script>
function refreshProctor() {
    fetch('<%= ctx %>/faculty/proctor?json=1').then(function(r){ return r.json(); }).then(function(list) {
        var tb = document.getElementById('proctorBody');
        tb.innerHTML = '';
        list.forEach(function(r) {
            var cls = r.status === 'Compliant' ? 'pill-ok' : r.status === 'Flagged' ? 'pill-danger' : r.status === 'Warning' ? 'pill-warn' : 'pill-muted';
            var tr = document.createElement('tr');
            tr.innerHTML = '<td>' + esc(r.roll) + '</td><td><strong>' + esc(r.name) + '</strong></td><td>' + esc(r.quiz) + '</td>'
                + '<td>' + esc(r.progress) + '</td><td>' + r.warnings + '</td><td>' + r.violations + '</td><td>' + r.seen + 's ago</td>'
                + '<td><span class="pill ' + cls + '">' + esc(r.status) + '</span></td>'
                + '<td><form method="post" action="<%= ctx %>/faculty/proctor" style="display:flex;gap:4px">'
                + '<input type="hidden" name="attemptId" value="' + r.id + '">'
                + '<input type="text" name="message" placeholder="Warning message..." style="padding:4px 8px;border:1px solid var(--line);border-radius:6px;width:170px">'
                + '<button class="btn btn-danger btn-sm" type="submit">Send</button></form></td>';
            tb.appendChild(tr);
        });
    }).catch(function(){});
}
function esc(s) { var d = document.createElement('div'); d.textContent = s; return d.innerHTML; }
setInterval(refreshProctor, 5000);
</script>
<%@ include file="_footer.jsp" %>
