<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>

<c:set var="pageTitle" value="User Dashboard" scope="request"/>
<%@ include file="header.jsp" %>

<div class="container">
    <!-- 1. GREETING & RANK SECTION -->
    <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 30px;">
        <div>
            <h2 style="margin-bottom: 5px;">Welcome back, ${sessionScope.user.username}!</h2>
            <span style="background: ${rankColor}; color: white; padding: 5px 15px; border-radius: 20px; font-weight: bold; font-size: 0.9em;">
                Rank: ${userRank}
            </span>
        </div>
        <a href="${pageContext.request.contextPath}/viewProgress" class="btn btn-primary">View My Full History</a>
    </div>

    <!-- 2. QUICK STAT CARDS -->
    <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 20px; margin-bottom: 40px;">
        <div class="quick-stat-card" style="border-left: 5px solid #e67e22;">
            <span class="stat-label">Quizzes Taken</span>
            <span class="stat-value">${stats.totalAttempts}</span>
        </div>
        <div class="quick-stat-card" style="border-left: 5px solid #27ae60;">
            <span class="stat-label">Average Score</span>
            <span class="stat-value">${stats.avgScore}%</span>
        </div>
        <div class="quick-stat-card" style="border-left: 5px solid #d4af37;">
            <span class="stat-label">Certificates</span>
            <span class="stat-value">🏆 ${stats.certificates}</span>
        </div>
    </div>

    <!-- 3. LEARNING INSIGHTS -->
    <div style="margin-bottom: 40px;">
        <h3 class="section-title">🧠 Learning Insights</h3>
        <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); gap: 20px;">
            <c:choose>
                <c:when test="${not empty strongest}">
                    <div class="insight-card" style="border-left: 5px solid #27ae60; background: #f0fff4;">
                        <span style="font-size: 1.5em; margin-right: 15px;">🌟</span>
                        <div>
                            <strong>Your Strength: ${strongest.category}</strong>
                            <p style="margin: 0; font-size: 0.85em; color: #555;">
                                Average: <fmt:formatNumber value="${strongest.average}" maxFractionDigits="1"/>%
                            </p>
                        </div>
                    </div>
                    <c:if test="${not empty weakest}">
                        <div class="insight-card" style="border-left: 5px solid #e74c3c; background: #fff5f5;">
                            <span style="font-size: 1.5em; margin-right: 15px;">🎯</span>
                            <div>
                                <strong>Needs Practice: ${weakest.category}</strong>
                                <p style="margin: 0; font-size: 0.85em; color: #555;">
                                    Average: <fmt:formatNumber value="${weakest.average}" maxFractionDigits="1"/>%
                                </p>
                            </div>
                        </div>
                    </c:if>
                </c:when>
                <c:otherwise>
                    <div class="insight-card" style="border-left: 5px solid #3498db; background: #f0f7ff; width: 100%;">
                        <p style="margin: 0;">Complete quizzes in different categories to unlock insights!</p>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>

    <!-- 4. TROPHY CASE -->
    <div style="margin-bottom: 40px;">
        <h3 class="section-title">🏆 Your Trophy Case</h3>
        <div style="display: grid; grid-template-columns: repeat(auto-fill, minmax(140px, 1fr)); gap: 15px;">
            <div class="badge-item ${badges.firstStep ? 'unlocked' : 'locked'}">
                <div class="badge-icon">🏁</div>
                <div class="badge-name">First Step</div>
            </div>
            <div class="badge-item ${badges.perfectionist ? 'unlocked' : 'locked'}">
                <div class="badge-icon">💎</div>
                <div class="badge-name">Perfectionist</div>
            </div>
            <div class="badge-item ${badges.certHunter ? 'unlocked' : 'locked'}">
                <div class="badge-icon">🎖️</div>
                <div class="badge-name">Cert Hunter</div>
            </div>
            <div class="badge-item ${badges.subjectExpert ? 'unlocked' : 'locked'}">
                <div class="badge-icon">🧠</div>
                <div class="badge-name">Expert</div>
            </div>
        </div>
    </div>

    <!-- 5. ACTION GRID (QUICK ACTIONS & SUGGESTIONS) -->
    <div style="display: grid; grid-template-columns: 1fr 2fr; gap: 30px;">
        <!-- Left: Quick Actions -->
        <div class="dashboard-card">
            <h3>Quick Actions</h3>
            <ul style="list-style: none; padding: 0;">
                <li style="margin-bottom: 10px;"><a href="${pageContext.request.contextPath}/viewQuizzes" class="btn btn-secondary btn-block action-btn">Browse All Quizzes</a></li>
                <li style="margin-bottom: 10px;"><a href="${pageContext.request.contextPath}/leaderboard" class="btn btn-secondary btn-block action-btn">Global Leaderboard</a></li>
                <li style="margin-bottom: 10px;"><a href="${pageContext.request.contextPath}/profile" class="btn btn-secondary btn-block action-btn">My Profile Settings</a></li>
                <li>
                    <button onclick="toggleRecentActivity()" id="activityBtn" class="btn btn-primary btn-block">
                        🕒 View Recent Activity
                    </button>
                </li>
            </ul>
        </div>

        <!-- Right: Suggestions -->
        <div class="dashboard-card">
            <h3>Ready for a challenge?</h3>
            <div class="quiz-list" style="grid-template-columns: 1fr 1fr; gap: 15px;">
                <c:forEach var="quiz" items="${suggestedQuizzes}">
                    <div class="quiz-card" style="padding: 15px; border-top: 3px solid #e67e22;">
                        <h4 style="font-size: 1.1em; margin-bottom: 5px;"><c:out value="${quiz.title}"/></h4>
                        <p style="font-size: 0.8em; color: #777; margin-bottom: 10px;"><c:out value="${quiz.category}"/></p>
                        <a href="${pageContext.request.contextPath}/takeQuiz?quizId=${quiz.id}" class="btn btn-primary btn-sm">Start</a>
                    </div>
                </c:forEach>
            </div>
        </div>
    </div>

    <!-- 6. HIDDEN RECENT ACTIVITY SECTION -->
    <div id="recentActivitySection" class="dashboard-card" style="display: none; margin-top: 30px; animation: slideDown 0.4s ease-out;">
        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px;">
            <h3 style="margin: 0;">🕒 Your Recent Activity</h3>
            <button onclick="toggleRecentActivity()" style="background: none; border: none; font-size: 1.5em; cursor: pointer;">&times;</button>
        </div>
        <div class="timeline">
            <c:choose>
                <c:when test="${not empty recentActivity}">
                    <c:forEach var="act" items="${recentActivity}">
                        <div class="timeline-item">
                            <div class="timeline-marker"></div>
                            <div class="timeline-content">
                                <strong>Completed: <c:out value="${act.title}"/></strong>
                                <p>Score: ${act.score} | Date: <fmt:formatDate value="${act.date}" pattern="MMM dd, HH:mm"/></p>
                            </div>
                        </div>
                    </c:forEach>
                </c:when>
                <c:otherwise>
                    <p>No recent activity. Go take a quiz!</p>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</div>

<style>
    .section-title { font-size: 1.2em; color: #2c3e50; margin-bottom: 15px; }
    .quick-stat-card { background: white; padding: 20px; border-radius: 12px; box-shadow: 0 4px 12px rgba(0,0,0,0.05); display: flex; flex-direction: column; }
    .stat-label { font-size: 0.8em; color: #777; text-transform: uppercase; letter-spacing: 1px; }
    .stat-value { font-size: 1.8em; font-weight: bold; color: #2c3e50; }
    .insight-card { padding: 15px 20px; border-radius: 12px; display: flex; align-items: center; box-shadow: 0 4px 10px rgba(0,0,0,0.03); }
    .badge-item { background: #fff; padding: 15px 5px; border-radius: 12px; text-align: center; border: 1px solid #eee; transition: all 0.3s; }
    .badge-icon { font-size: 2em; margin-bottom: 5px; }
    .badge-name { font-weight: bold; font-size: 0.8em; }
    .locked { opacity: 0.3; filter: grayscale(1); }
    .unlocked { border: 1px solid #d4af37; background: #fffdf0; transform: scale(1.03); }
    .dashboard-card { background: #fff; padding: 25px; border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.05); }
    .action-btn { background: #f8f9fa !important; color: #333 !important; border: 1px solid #ddd !important; }
    .action-btn:hover { background: #e9ecef !important; }
    .timeline { border-left: 3px solid #eee; margin-left: 20px; padding-left: 20px; }
    .timeline-item { position: relative; margin-bottom: 20px; }
    .timeline-marker { position: absolute; left: -28px; top: 5px; width: 12px; height: 12px; background: #e67e22; border-radius: 50%; border: 2px solid white; }
    @keyframes slideDown { from { opacity: 0; transform: translateY(-10px); } to { opacity: 1; transform: translateY(0); } }
</style>

<script>
    function toggleRecentActivity() {
        const section = document.getElementById('recentActivitySection');
        const btn = document.getElementById('activityBtn');
        if (section.style.display === 'none') {
            section.style.display = 'block';
            btn.innerHTML = "Close Activity View";
            section.scrollIntoView({ behavior: 'smooth' });
        } else {
            section.style.display = 'none';
            btn.innerHTML = "🕒 View Recent Activity";
        }
    }
</script>

<%@ include file="footer.jsp" %>