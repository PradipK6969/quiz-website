<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<c:set var="pageTitle" value="Admin Dashboard" scope="request"/>
<%@ include file="header.jsp" %>

<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

<div class="container">
    <h2>Admin Command Center</h2>
    <p>Welcome, System Administrator <strong>${sessionScope.user.username}</strong>.</p>

    <!-- 1. Key Metrics Cards -->
    <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 20px; margin-bottom: 30px;">
        <div class="stat-card" style="border-top: 5px solid #3498db;">
            <h3 style="font-size: 0.9em; color: #666;">Total Users</h3>
            <p style="font-size: 2em; font-weight: bold;">${totalUsers}</p>
        </div>
        <div class="stat-card" style="border-top: 5px solid #e67e22;">
            <h3 style="font-size: 0.9em; color: #666;">Active Quizzes</h3>
            <p style="font-size: 2em; font-weight: bold;">${totalQuizzes}</p>
        </div>
        <div class="stat-card" style="border-top: 5px solid #27ae60;">
            <h3 style="font-size: 0.9em; color: #666;">Total Attempts</h3>
            <p style="font-size: 2em; font-weight: bold;">${totalAttempts}</p>
        </div>
    </div>

    <!-- 2. Charts Section -->
    <div style="display: grid; grid-template-columns: 2fr 1fr; gap: 20px; margin-bottom: 30px;">
        <div class="stat-card">
            <h3>Quiz Popularity (Attempts per Quiz)</h3>
            <canvas id="popularityChart"></canvas>
        </div>
        <div class="stat-card">
            <h3>User Roles</h3>
            <canvas id="roleChart"></canvas>
        </div>
    </div>

    <!-- 3. Quick Management Links -->
    <div class="stat-card">
        <h3>Management Console</h3>
        <div style="display: flex; gap: 15px; margin-top: 15px;">
            <a href="${pageContext.request.contextPath}/createQuiz" class="btn btn-primary">Create New Quiz</a>
            <a href="${pageContext.request.contextPath}/viewQuizzes" class="btn btn-secondary">Manage Quizzes</a>
            <a href="${pageContext.request.contextPath}/admin/manageUsers" class="btn btn-secondary">Manage Users</a>
        </div>
    </div>
</div>

<style>
    .stat-card { background: #fff; padding: 20px; border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.05); }
    .stat-card h3 { margin-top: 0; font-size: 1.1em; color: #2c3e50; }
</style>

<script>
    // Popularity Bar Chart
    const popCtx = document.getElementById('popularityChart').getContext('2d');
    new Chart(popCtx, {
        type: 'bar',
        data: {
            labels: [<c:forEach var="entry" items="${attemptsPerQuiz}">'${entry.key}',</c:forEach>],
            datasets: [{
                label: 'Number of Attempts',
                data: [<c:forEach var="entry" items="${attemptsPerQuiz}">${entry.value},</c:forEach>],
                backgroundColor: '#e67e22'
            }]
        }
    });

    // User Role Pie Chart
    const roleCtx = document.getElementById('roleChart').getContext('2d');
    new Chart(roleCtx, {
        type: 'pie',
        data: {
            labels: [<c:forEach var="entry" items="${roleDistribution}">'${entry.key}',</c:forEach>],
            datasets: [{
                data: [<c:forEach var="entry" items="${roleDistribution}">${entry.value},</c:forEach>],
                backgroundColor: ['#3498db', '#e74c3c']
            }]
        }
    });
</script>

<%@ include file="footer.jsp" %>