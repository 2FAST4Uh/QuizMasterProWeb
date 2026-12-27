package quiz;

import java.io.Serializable;

/** Per-request-user session object stored in HttpSession (replaces static Session). */
public class UserSession implements Serializable {
    private static final long serialVersionUID = 1L;
    public int id;
    public String username;
    public String fullName;
    public String role;
    public String token;
    public String ip = "127.0.0.1";
    public Integer courseId;
    public Integer semester;
    public String section;

    public boolean isAdmin() { return "admin".equals(role); }
    public boolean isFaculty() { return "faculty".equals(role); }
    public boolean isStudent() { return "student".equals(role); }
}
