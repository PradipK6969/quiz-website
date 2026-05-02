<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>

<c:if test="${empty sessionScope.user}">
    <c:redirect url="/login"/>
</c:if>

<c:set var="pageTitle" value="Global Leaderboard" scope="request"/>
<%@ include file="header.jsp" %>

<div class="container leaderboard-container">
    <div style="text-align: center; margin-bottom: 30px;">
        <h2 style="font-size: 2.5em; color: #e67e22; margin-bottom: 10px;">🏆 Hall of Fame</h2>
        <p style="color: #666; font-size: 1.1em;">Compete with the best and claim your spot at the top!</p>
    </div>

    <c:choose>
        <c:when test="${not empty leaderboardEntries}">
            <table class="leaderboard-table">
                <thead>
                <tr>
                    <th>Rank</th>
                    <th>Player</th>
                    <th>Quiz Title</th>
                    <th>Score</th>
                    <th>Date Achieved</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="entry" items="${leaderboardEntries}" varStatus="loop">
                    <tr <c:if test="${loop.index < 3}">class="top-rank-row"</c:if>>
                        <td style="font-weight: bold;">
                            <c:choose>
                                <c:when test="${loop.index == 0}">
                                    <span style="font-size: 1.2em;">🥇 1st</span>
                                </c:when>
                                <c:when test="${loop.index == 1}">
                                    <span style="font-size: 1.2em;">🥈 2nd</span>
                                </c:when>
                                <c:when test="${loop.index == 2}">
                                    <span style="font-size: 1.2em;">🥉 3rd</span>
                                </c:when>
                                <c:otherwise>
                                    ${loop.count}
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td>
                            <strong style="color: #2c3e50;"><c:out value="${entry.username}"/></strong>
                        </td>
                        <td><c:out value="${entry.quizTitle}"/></td>
                        <td>
                            <span class="badge-score">${entry.score} / ${entry.totalQuestions}</span>
                        </td>
                        <td>
                            <fmt:formatDate value="${entry.completedAt}" pattern="MMM dd, yyyy"/>
                        </td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </c:when>
        <c:otherwise>
            <div class="text-center" style="padding: 50px; background-color: #fff; border-radius: 15px; box-shadow: 0 4px 15px rgba(0,0,0,0.05);">
                <div style="font-size: 4em; margin-bottom: 20px;">🏜️</div>
                <h3>The Leaderboard is Quiet...</h3>
                <p>No high scores have been recorded yet. Be the first to make history!</p>
                <a href="${pageContext.request.contextPath}/viewQuizzes" class="btn btn-primary" style="margin-top: 20px;">Start a Quiz Now</a>
            </div>
        </c:otherwise>
    </c:choose>

    <div style="margin-top: 30px; text-align: center;">
        <a href="${pageContext.request.contextPath}/viewQuizzes" class="btn btn-primary">Browse More Quizzes</a>
        <a href="${pageContext.request.contextPath}/userDashboard" class="btn btn-secondary">Back to Dashboard</a>
    </div>
</div>

<style>
    .top-rank-row {
        background-color: rgba(243, 156, 18, 0.05) !important; /* Very light orange for top 3 */
    }

    .badge-score {
        background: #27ae60;
        color: white;
        padding: 4px 12px;
        border-radius: 20px;
        font-weight: bold;
        font-size: 0.9em;
    }

    .leaderboard-table tr:hover {
        background-color: #f9f9f9;
        transform: scale(1.002);
        transition: all 0.2s ease;
    }

    /* Make the 1st place username stand out */
    .top-rank-row:first-child td {
        color: #d4af37; /* Gold color text for 1st place */
    }
</style>

<%@ include file="footer.jsp" %>