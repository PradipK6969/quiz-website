<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<c:set var="pageTitle" value="My Progress" scope="request"/>
<%@ include file="header.jsp" %>

<!-- 1. Add Chart.js Library -->
<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

<div class="container">
    <h2>My Progress Analytics</h2>

    <!-- 2. The Chart Container -->
    <div style="background: #fff; padding: 20px; border-radius: 15px; box-shadow: 0 4px 15px rgba(0,0,0,0.05); margin-bottom: 30px;">
        <canvas id="performanceChart" style="max-height: 300px;"></canvas>
    </div>

    <h3>Attempt History</h3>
    <c:choose>
        <c:when test="${not empty attemptHistory}">
            <table class="leaderboard-table">
                <thead>
                <tr>
                    <th>Quiz Title</th>
                    <th>Score</th>
                    <th>Date</th>
                    <th>Actions</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="attempt" items="${attemptHistory}">
                    <tr>
                        <td><c:out value="${attempt.title}"/></td>
                        <td>${attempt.score} / ${attempt.total}</td>
                        <td><fmt:formatDate value="${attempt.date}" pattern="MMM dd, yyyy"/></td>
                        <td>
                            <a href="${pageContext.request.contextPath}/reviewAttempt?attemptId=${attempt.id}"
                               class="btn btn-secondary btn-sm">Review</a>
                        </td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </c:when>
        <c:otherwise>
            <p>No quiz history available yet.</p>
        </c:otherwise>
    </c:choose>
    <br>
    <a href="${pageContext.request.contextPath}/userDashboard" class="btn btn-secondary">Back to Dashboard</a>
</div>

<!-- 3. Chart Script Logic -->
<script>
    document.addEventListener('DOMContentLoaded', function() {
        const ctx = document.getElementById('performanceChart').getContext('2d');

        // Prepare data from JSTL to JS
        const labels = [];
        const scores = [];

        <c:forEach var="attempt" items="${attemptHistory}" varStatus="loop">
        labels.push("${attempt.title}");
        scores.push(${ (attempt.score * 100) / attempt.total });
        </c:forEach>

        // Reverse to show oldest to newest in the trend
        labels.reverse();
        scores.reverse();

        new Chart(ctx, {
            type: 'line',
            data: {
                labels: labels,
                datasets: [{
                    label: 'Score Percentage (%)',
                    data: scores,
                    borderColor: '#e67e22',
                    backgroundColor: 'rgba(230, 126, 34, 0.1)',
                    fill: true,
                    tension: 0.4,
                    borderWidth: 3,
                    pointRadius: 5,
                    pointBackgroundColor: '#d35400'
                }]
            },
            options: {
                responsive: true,
                scales: {
                    y: { beginAtZero: true, max: 100 }
                }
            }
        });
    });
</script>

<%@ include file="footer.jsp" %>