<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>

<c:set var="pageTitle" value="Quiz Results" scope="request"/>
<%@ include file="header.jsp" %>

<div class="container quiz-result-container">
    <div style="text-align: center; margin-bottom: 30px;">
        <h2>Quiz Results: <c:out value="${quiz.title}"/></h2>

        <!-- 1. DISPLAY THE SCORE BOX -->
        <div style="margin: 20px 0; padding: 20px; background: #f8f9fa; border-radius: 15px; border: 1px solid #dee2e6;">
            <p style="font-size: 1.2em; margin-bottom: 5px; color: #666;">Your Final Score</p>
            <h3 style="font-size: 3em; color: #2c3e50; margin: 0;">
                <c:choose>
                    <c:when test="${not empty score}">
                        ${score} / ${totalQuestions}
                    </c:when>
                    <c:otherwise>0 / 0</c:otherwise>
                </c:choose>
            </h3>
        </div>

        <!-- 2. CERTIFICATE LOGIC: CHECK IF SCORE EXISTS AND IS >= 80% -->
        <c:if test="${not empty score && not empty totalQuestions}">
            <c:if test="${(score * 10) >= (totalQuestions * 8)}">
                <div id="certificate-section" style="margin-top: 30px; background-color: #d4edda; border: 2px solid #c3e6cb; padding: 25px; border-radius: 12px;">
                    <h4 style="color: #155724; font-size: 1.5em;">🌟 Excellence Award!</h4>
                    <p style="font-size: 1.1em;">Congratulations, <strong>${sessionScope.user.username}</strong>! You have passed with distinction.</p>
                    <p>An official certificate has been generated for you.</p>

                    <a href="${pageContext.request.contextPath}/generateCertificate?attemptId=${attemptId}"
                       class="btn btn-success" style="padding: 12px 30px; font-weight: bold; margin-top: 15px;" target="_blank">
                        Download My Certificate
                    </a>
                </div>
            </c:if>

            <!-- 3. SHOW RE-TAKE ADVICE IF SCORE IS LOW -->
            <c:if test="${(score * 10) < (totalQuestions * 8)}">
                <div style="margin-top: 20px; padding: 15px; background: #fff3cd; border-radius: 10px;">
                    <p style="color: #856404; margin: 0;">You need <strong>80%</strong> to earn a certificate. Try again to improve your score!</p>
                </div>
            </c:if>
        </c:if>
    </div>

    <!-- 4. REVIEW SECTION -->
    <h4 style="border-bottom: 2px solid #eee; padding-bottom: 10px; margin-top: 40px;">Review Your Answers</h4>
    <div class="review-list">
        <c:forEach var="question" items="${quiz.questions}" varStatus="loop">
            <div class="question-review-item" style="margin-bottom: 15px; padding: 15px; border-radius: 8px; border-left: 5px solid ${answerCorrectness[question.id] ? '#28a745' : '#dc3545'}; background: #fff;">
                <p><strong>Q${loop.count}:</strong> <c:out value="${question.questionText}"/></p>
                <p style="font-size: 0.9em; margin-top: 5px;">
                    Your Answer:
                    <span style="color: ${answerCorrectness[question.id] ? '#28a745' : '#dc3545'}; font-weight: bold;">
                        <c:set var="answered" value="false" />
                        <c:forEach var="opt" items="${question.options}">
                            <c:if test="${opt.id == userAnswers[question.id]}">
                                <c:out value="${opt.optionText}"/>
                                <c:set var="answered" value="true" />
                            </c:if>
                        </c:forEach>
                        <c:if test="${!answered}">[No Answer Selected]</c:if>
                    </span>

                    <c:if test="${!answerCorrectness[question.id]}">
                        <br>Correct Answer: <span style="color: #28a745; font-weight: bold;">
                            <c:forEach var="opt" items="${question.options}">
                                <c:if test="${opt.correct}"><c:out value="${opt.optionText}"/></c:if>
                            </c:forEach>
                        </span>
                    </c:if>
                </p>
            </div>
        </c:forEach>
    </div>

    <div style="margin-top: 30px; text-align: center;">
        <a href="${pageContext.request.contextPath}/userDashboard" class="btn btn-primary">Back to Dashboard</a>
        <a href="${pageContext.request.contextPath}/viewQuizzes" class="btn btn-secondary">Try Another Quiz</a>
    </div>
</div>

<%@ include file="footer.jsp" %>