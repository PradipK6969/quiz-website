# QuizMaster - Advanced Learning & Assessment Platform

QuizMaster is a full-stack Java Web Application developed as a final-year project for the **BCA 8th Semester (Tribhuvan University)**. The platform is designed to provide a comprehensive environment for students to test their knowledge across various categories, track their progress through data visualization, and earn certifications.

## 🚀 Key Features

### 👤 User Module
*   **Modern Landing Page:** A professional "Hero" section with live platform statistics.
*   **Personal Dashboard:** A centralized hub showing user stats, learning insights, and suggested quizzes.
*   **Smart Quiz Interface:**
    *   One-question-at-a-time (Paginated) layout.
    *   **Question Map Sidebar:** Jump to any question and see real-time "Answered" status.
    *   **Progress Tracking:** Visual progress bar and live countdown timer.
*   **Detailed Performance Review:** Users can review past attempts to see correct answers versus their chosen options.
*   **Gamification (Badges):** A "Trophy Case" system that unlocks badges for milestones (Perfectionist, First Step, Cert Hunter, etc.).
*   **Visual Analytics:** Interactive performance charts using **Chart.js** to track score trends.
*   **Automatic Certification:** Users scoring **80% or higher** receive a downloadable/printable Certificate of Achievement.
*   **Profile Management:** Secure update of email and passwords.

### 🛡️ Admin Module
*   **Insights Dashboard:** Visual reports showing user distribution (Pie charts) and quiz popularity (Bar charts).
*   **User Management:** Full CRUD operations on users, including role management.
*   **Quiz Management:** Tools to create and edit quizzes with dynamic question/option fields.
*   **Data Reporting:** One-click **Export to CSV** to download comprehensive user performance reports.

## 🧠 Advanced Logic & Algorithms
*   **Recommendation Engine:** Uses basic collaborative filtering to suggest quizzes based on what other users with similar interests have taken.
*   **Ranking Algorithm:** Dynamically assigns user levels (Novice, Apprentice, Scholar, Grandmaster) based on aggregate average scores.
*   **Achievement Logic:** Server-side verification for badge unlocking and certificate eligibility (80% threshold).

## 🛠️ Tech Stack
*   **Backend:** Java Servlets (Java 17), JSP, JSTL.
*   **Database:** PostgreSQL (Relational Database).
*   **Security:** **BCrypt** Password Hashing (Industry standard).
*   **Frontend:** HTML5, CSS3 (Flexbox/Grid), JavaScript (ES6+).
*   **Visualization:** Chart.js Library.
*   **Build Tool:** Maven.
*   **Deployment:** Docker Ready.

## 📂 Project Structure
```text
src/main/java/com/example/quiz/
├── dao/        # Data Access Objects (SQL Logic)
├── model/      # Data Models (POJOs)
├── servlet/    # Controllers (Request Handling)
├── util/       # Security and Utility Helpers
src/main/webapp/
├── jsp/        # View Layer (User & Admin interfaces)
├── css/        # Custom Stylesheets
├── js/         # Timer & Navigation Logic
├── index.jsp   # Public Landing Page
└── schema.sql  # Full Database Setup & 100 Questions Script

⚙️ Setup & Installation
1. Database Setup
Install PostgreSQL.
Create a database named quizdb.
Open the schema.sql file provided in this repository and execute it in your Query Tool (pgAdmin). This will create all tables and populate 100 professional questions across 10 categories.
2. Local Configuration
Open the project in IntelliJ IDEA.
Update src/main/java/com/example/quiz/dao/DBUtil.java with your PostgreSQL username and password.
Configure Apache Tomcat 9.
Run mvn clean install to build the .war file.
3. Default Credentials
Admin: admin / adminpass
User: Register a new account via the UI.
📄 License
This project was developed for academic purposes as part of the BCA program.