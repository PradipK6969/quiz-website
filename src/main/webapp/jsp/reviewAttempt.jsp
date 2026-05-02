<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>

<c:set var="pageTitle" value="Review Attempt" scope="request"/>
<%@ include file="header.jsp" %>

<div class="container">
  <h2>Review: ${quizTitle}</h2>
  <p>See where you excelled and where you can improve.</p>

  <div class="review-list">
    <c:forEach var="item" items="${reviewData}" varStatus="loop">
      <div class="question-review-item ${item.isCorrect ? 'correct-answer' : 'incorrect-answer'}"
           style="margin-bottom: 20px; padding: 20px; border-radius: 10px; border-left: 10px solid ${item.isCorrect ? '#27ae60' : '#e74c3c'}; background: #fff; box-shadow: 0 4px 6px rgba(0,0,0,0.05);">

        <p><strong>Question ${loop.count}: ${item.question}</strong></p>

        <div style="margin-top: 10px;">
          <p>Your Answer: <span style="color: ${item.isCorrect ? '#27ae60' : '#e74c3c'}; font-weight: bold;">
              ${item.userAnswer != null ? item.userAnswer : 'No answer selected'}
          </span></p>

          <c:if test="${!item.isCorrect}">
            <p>Correct Answer: <span style="color: #27ae60; font-weight: bold;">${item.correctAnswer}</span></p>
          </c:if>
        </div>
      </div>
    </c:forEach>
  </div>

  <div style="margin-top: 30px;">
    <a href="${pageContext.request.contextPath}/viewProgress" class="btn btn-secondary">Back to History</a>
  </div>
</div>

<%@ include file="footer.jsp" %>