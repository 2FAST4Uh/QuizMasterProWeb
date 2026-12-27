# QuizMaster Pro Web

A full-featured **Online Quiz & Proctoring Web Application** built with **Java 8, Servlets (3.1), JSP (2.3), JDBC, and MySQL**, designed to open directly in **Eclipse IDE** and run on **Apache Tomcat 8.0.53**.

Converted from the [QuizMaster-Pro](https://github.com/cod4r/QuizMaster-Pro) Java Swing desktop application into a multi-user web application using `HttpSession`-based authentication, role-based access control, and browser-based exam proctoring.

---

## Features

### Role-Based Access
- **Admin**
  - Overview dashboard with 7-day attempt metrics, role breakdown, recent activity, and integrity alerts
  - User management: create users, approve/disable pending faculty accounts, force-logout active sessions, and bulk-import students via CSV
  - Master data management: Departments, Courses, and Subjects
  - **Policy Engine** (`settings` table): configure max warnings before auto-submit, clipboard/selection blocking, on-screen watermark, fast-answer flagging, staff 2FA OTP, and default pass percentage
  - Activity Audit Logs, Integrity Reports, and SQL Backup export
- **Faculty**
  - Overview dashboard with pass rate, live quizzes, and integrity alerts
  - Question Bank management with subject/difficulty filters and bulk CSV upload
  - Quiz Scheduler: target course/semester/section, time window, duration, max attempts, question pool & random count, question/option shuffling, negative marking, strict proctoring toggle, and pass %
  - **Live Proctoring** (auto-refreshes every 5s): monitor active students' progress, warnings, violations, online/offline status, and send live warning messages to a student's exam screen
  - Quiz Analytics & CSV results export
- **Student**
  - Overview dashboard with next-quiz countdown, live/upcoming quizzes, college rank, average score, and integrity score
  - Waiting Room with live countdown timer and automatic exam unlock
  - **Proctored Exam Screen**: countdown timer with auto-submit, question palette, watermark overlay, copy/paste/right-click blocking, tab-switch / focus-loss detection, and live faculty warning alerts
  - Untimed **Practice Mode** by subject and difficulty with instant answer explanations
  - Detailed Answer Review, Progress by Subject, Personal Integrity Score & Violation History, and College Leaderboard

### Security & Anti-Cheating
- SHA-256 password hashing
- Single active session per user (`session_token` + 90-second heartbeat validation)
- Email OTP verification for registration, password reset, and optional staff 2FA (runs in **DEMO mode** showing the OTP on screen when SMTP is not configured)
- Automatic database schema migration on Tomcat startup via `AppInitListener` (`Migrate.run()`)

---

## Tech Stack

- **Language:** Java 8 (`1.8`)
- **Web Tier:** Java Servlets 3.1 (`javax.servlet.*`), JSP 2.3, HTML5, CSS3, Vanilla JavaScript
- **Application Server:** Apache Tomcat 8.0.53
- **Database:** MySQL 8.0 (`mysql-connector-j-8.3.0.jar` included in `WebContent/WEB-INF/lib/`)
- **IDE:** Eclipse IDE for Enterprise Java and Web Developers (Dynamic Web Project)

---

## Prerequisites

1. **Java Development Kit / JRE 8** (required by Apache Tomcat 8.0.x)
2. **Apache Tomcat 8.0.53**
3. **MySQL Server 8.0** (or compatible MySQL 5.7+/8.x)
4. **Eclipse IDE** (with Web Tools Platform / Dynamic Web Project support)

---

## Project Structure

```text
QuizMasterProWeb/
├── .settings/                  # Eclipse WTP facets, component, and Java 1.8 prefs
├── .classpath                  # Eclipse build path (Tomcat v8.0 + Web App Libraries)
├── .project                    # Eclipse project descriptor
├── database.sql                # MySQL schema + sample seed data
├── sample_questions.csv        # Sample CSV for bulk question upload
├── src/
│   ├── config.properties       # Database, branding, and optional SMTP settings
│   └── quiz/
│       ├── AuthService.java    # Login, registration, OTP reset, session heartbeat
│       ├── Config.java         # Loads config.properties
│       ├── DB.java             # JDBC query/update/insert helpers
│       ├── DBConnection.java   # MySQL connection factory
│       ├── HtmlUtil.java       # HTML, JS, and CSV escaping utilities
│       ├── IntegrityService.java # Violation logging & integrity score calculation
│       ├── Mailer.java         # Built-in SSL SMTP client (port 465)
│       ├── Migrate.java        # Automatic v4 schema migration
│       ├── OtpService.java     # 6-digit OTP generator & verifier
│       ├── Policy.java         # Admin Policy Engine (cached settings)
│       ├── UserSession.java    # Per-user HttpSession model
│       └── web/
│           ├── AdminServlet.java
│           ├── AppInitListener.java
│           ├── AuthFilter.java
│           ├── CommonServlet.java
│           ├── DashboardServlet.java
│           ├── FacultyProctorServlet.java
│           ├── FacultyQuestionServlet.java
│           ├── FacultyQuizServlet.java
│           ├── LoginServlet.java
│           ├── RegisterServlet.java
│           ├── StudentProgressServlet.java
│           └── StudentQuizServlet.java
└── WebContent/
    ├── assets/app.css          # Indigo theme stylesheet
    └── WEB-INF/
        ├── web.xml             # Servlet 3.1 deployment descriptor
        ├── lib/
        │   └── mysql-connector-j-8.3.0.jar
        └── jsp/                # JSP views for Auth, Admin, Faculty, Student & Common
```

---

## Setup Guide

### 1. Database Setup (MySQL)

1. Ensure your MySQL server is running on port `3306`.
2. Run [`database.sql`](database.sql) to create the `quizdb` database, tables, and sample data:
   ```bash
   mysql -u root -p < database.sql
   ```
   > **Note:** `database.sql` drops and recreates existing tables in `quizdb`.

### 2. Configure Application Properties

Copy [`src/config.properties.example`](src/config.properties.example) to `src/config.properties` and update it to match your local environment:

```properties
db.url=jdbc:mysql://127.0.0.1:3306/quizdb?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC
db.user=root
db.pass=YOUR_MYSQL_PASSWORD

university.name=QuizMaster Pro
support.email=support@quizpro.local
support.phone=+91-00000-00000

# Optional SMTP (leave smtp.user/smtp.pass empty for DEMO OTP mode)
smtp.host=smtp.gmail.com
smtp.port=465
smtp.user=
smtp.pass=
smtp.from=
```

### 3. Import into Eclipse IDE

1. Open **Eclipse IDE**.
2. Go to **File > Import... > General > Existing Projects into Workspace**.
3. Click **Browse...** and select the `QuizMasterProWeb` folder.
4. Ensure `QuizMasterProWeb` is checked and click **Finish**.

### 4. Configure Apache Tomcat 8.0.53 in Eclipse

1. Open the **Servers** view (**Window > Show View > Servers**).
2. Right-click in the Servers view > **New > Server**.
3. Select **Apache > Tomcat v8.0 Server** and click **Next**.
4. Set the **Tomcat installation directory** to your Tomcat 8.0.53 folder (e.g. `C:\apache-tomcat-8.0.53`) and choose a **JRE 8** runtime.
5. Click **Finish**.

### 5. Run the Application

1. Right-click `QuizMasterProWeb` in **Project Explorer** > **Run As > Run on Server**.
2. Select your **Tomcat v8.0 Server** and click **Finish**.
3. Open your browser to:
   ```text
   http://localhost:8080/QuizMasterProWeb/login
   ```

---

## Default Login Credentials

| Role | Username | Password |
|---|---|---|
| **Admin** | `admin` | `admin123` |
| **Faculty** | `faculty1` | `faculty123` |
| **Student** | `rahul` / `priya` / `amit` | `rahul123` / `priya123` / `amit123` |

---

## CSV Import Formats

- **Question Bank** (Faculty > Question Bank, see [`sample_questions.csv`](sample_questions.csv)):
  ```csv
  subject,topic,difficulty,marks,question,option_a,option_b,option_c,option_d,correct,explanation
  ```
- **Bulk Student Import** (Admin > Users):
  ```csv
  roll_no,full_name,course,semester,section
  ```
  *(Student username and initial password are both set to `roll_no`.)*

---

## Troubleshooting

- **HTTP 404 or Server Runtime Error in Eclipse:**
  - Verify **Project > Properties > Project Facets** has **Dynamic Web Module 3.1** and **Java 1.8**.
  - Verify **Project > Properties > Targeted Runtimes** has **Apache Tomcat v8.0** checked.
  - Run **Project > Clean...** and restart the Tomcat server.
- **Database Connection Error:**
  - Confirm MySQL is running on `127.0.0.1:3306` and `db.user` / `db.pass` in `src/config.properties` are correct.
