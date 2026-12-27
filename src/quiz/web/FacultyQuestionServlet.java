package quiz.web;

import quiz.DB;
import quiz.UserSession;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.Part;
import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/faculty/questions")
@MultipartConfig(maxFileSize = 5 * 1024 * 1024)
public class FacultyQuestionServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        UserSession u = (UserSession) req.getAttribute("user");
        int filterSub = parseInt(req.getParameter("subjectId"), 0);
        String filterDiff = req.getParameter("difficulty");

        req.setAttribute("subjects", DB.query("SELECT s.id, CONCAT(s.name,' (',c.name,' Sem ',s.semester,')') FROM subjects s JOIN courses c ON c.id=s.course_id ORDER BY s.name"));

        StringBuilder sql = new StringBuilder("SELECT q.id, s.name, q.topic, q.difficulty, q.marks, q.question, q.option_a, q.option_b, q.option_c, q.option_d, q.correct_option, q.explanation, q.subject_id "
                + "FROM questions q JOIN subjects s ON s.id=q.subject_id WHERE (?=1 OR q.created_by=?) ");
        List<Object> params = new ArrayList<Object>();
        params.add(u.isAdmin() ? 1 : 0);
        params.add(u.id);
        if (filterSub > 0) {
            sql.append("AND q.subject_id=? ");
            params.add(filterSub);
        }
        if (filterDiff != null && !filterDiff.isEmpty() && !"all".equals(filterDiff)) {
            sql.append("AND q.difficulty=? ");
            params.add(filterDiff);
        }
        sql.append("ORDER BY q.id DESC");
        req.setAttribute("questions", DB.query(sql.toString(), params.toArray()));
        req.setAttribute("filterSub", filterSub);
        req.setAttribute("filterDiff", filterDiff);
        req.getRequestDispatcher("/WEB-INF/jsp/faculty_questions.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        UserSession u = (UserSession) req.getAttribute("user");
        String action = req.getParameter("action");

        if ("delete".equals(action)) {
            int id = parseInt(req.getParameter("id"), 0);
            DB.update("DELETE FROM quiz_questions WHERE question_id=?", id);
            DB.update("DELETE FROM attempt_answers WHERE question_id=?", id);
            DB.update("DELETE FROM questions WHERE id=? AND (?=1 OR created_by=?)", id, u.isAdmin() ? 1 : 0, u.id);
            req.getSession().setAttribute("flashSuccess", "Question deleted.");
            resp.sendRedirect(req.getContextPath() + "/faculty/questions");
            return;
        }

        if ("csv".equals(action)) {
            try {
                Part filePart = req.getPart("csvFile");
                Map<String, Integer> subMap = new HashMap<String, Integer>();
                for (Object[] r : DB.query("SELECT id, LOWER(name) FROM subjects")) {
                    subMap.put(DB.s(r[1]), DB.i(r[0]));
                }
                int added = 0;
                try (BufferedReader br = new BufferedReader(new InputStreamReader(filePart.getInputStream(), StandardCharsets.UTF_8))) {
                    String line;
                    boolean first = true;
                    while ((line = br.readLine()) != null) {
                        if (line.trim().isEmpty()) continue;
                        List<String> cols = parseCsvLine(line);
                        if (first && cols.get(0).equalsIgnoreCase("subject")) { first = false; continue; }
                        first = false;
                        if (cols.size() < 10) continue;
                        Integer sid = subMap.get(cols.get(0).trim().toLowerCase());
                        if (sid == null) continue;
                        double marks = 1;
                        try { marks = Double.parseDouble(cols.get(3).trim()); } catch (Exception ignored) { }
                        String corr = cols.get(9).trim().toUpperCase();
                        if (corr.length() > 1) corr = corr.substring(0, 1);
                        String expl = cols.size() > 10 ? cols.get(10).trim() : "";
                        DB.update("INSERT INTO questions (subject_id,created_by,topic,difficulty,marks,question,option_a,option_b,option_c,option_d,correct_option,explanation) VALUES (?,?,?,?,?,?,?,?,?,?,?,?)",
                                sid, u.id, cols.get(1).trim(), cols.get(2).trim().toLowerCase(), marks,
                                cols.get(4).trim(), cols.get(5).trim(), cols.get(6).trim(), cols.get(7).trim(), cols.get(8).trim(), corr, expl);
                        added++;
                    }
                }
                req.getSession().setAttribute("flashSuccess", "Imported " + added + " questions from CSV.");
            } catch (Exception e) {
                req.getSession().setAttribute("flashError", "CSV import failed: " + e.getMessage());
            }
            resp.sendRedirect(req.getContextPath() + "/faculty/questions");
            return;
        }

        // add or update
        int id = parseInt(req.getParameter("id"), 0);
        int subjectId = parseInt(req.getParameter("subjectId"), 0);
        String topic = p(req, "topic");
        String diff = p(req, "difficulty");
        double marks = 1;
        try { marks = Double.parseDouble(req.getParameter("marks")); } catch (Exception ignored) { }
        String qText = p(req, "question");
        String a = p(req, "optionA"), b = p(req, "optionB"), c = p(req, "optionC"), d = p(req, "optionD");
        String corr = p(req, "correctOption").toUpperCase();
        String expl = p(req, "explanation");

        if (id > 0) {
            DB.update("UPDATE questions SET subject_id=?,topic=?,difficulty=?,marks=?,question=?,option_a=?,option_b=?,option_c=?,option_d=?,correct_option=?,explanation=? WHERE id=? AND (?=1 OR created_by=?)",
                    subjectId, topic, diff, marks, qText, a, b, c, d, corr, expl, id, u.isAdmin() ? 1 : 0, u.id);
            req.getSession().setAttribute("flashSuccess", "Question updated.");
        } else {
            DB.update("INSERT INTO questions (subject_id,created_by,topic,difficulty,marks,question,option_a,option_b,option_c,option_d,correct_option,explanation) VALUES (?,?,?,?,?,?,?,?,?,?,?,?)",
                    subjectId, u.id, topic, diff, marks, qText, a, b, c, d, corr, expl);
            req.getSession().setAttribute("flashSuccess", "Question added.");
        }
        resp.sendRedirect(req.getContextPath() + "/faculty/questions");
    }

    private List<String> parseCsvLine(String line) {
        List<String> out = new ArrayList<String>();
        StringBuilder cur = new StringBuilder();
        boolean inQ = false;
        for (int i = 0; i < line.length(); i++) {
            char ch = line.charAt(i);
            if (inQ) {
                if (ch == '"' && i + 1 < line.length() && line.charAt(i + 1) == '"') {
                    cur.append('"');
                    i++;
                } else if (ch == '"') {
                    inQ = false;
                } else {
                    cur.append(ch);
                }
            } else {
                if (ch == '"') inQ = true;
                else if (ch == ',') { out.add(cur.toString()); cur.setLength(0); }
                else cur.append(ch);
            }
        }
        out.add(cur.toString());
        return out;
    }

    private String p(HttpServletRequest req, String k) {
        String v = req.getParameter(k);
        return v == null ? "" : v.trim();
    }

    private int parseInt(String s, int def) {
        try { return Integer.parseInt(s); } catch (Exception e) { return def; }
    }
}
