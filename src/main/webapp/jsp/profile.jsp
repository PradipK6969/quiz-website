<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<c:set var="pageTitle" value="My Profile" scope="request"/>
<%@ include file="header.jsp" %>

<div class="container form-container" style="max-width: 500px;">
  <h2>Profile Settings</h2>

  <c:if test="${not empty successMessage}">
    <p class="message success-message">${successMessage}</p>
  </c:if>
  <c:if test="${not empty errorMessage}">
    <p class="message error-message">${errorMessage}</p>
  </c:if>

  <form action="${pageContext.request.contextPath}/profile" method="post">
    <div class="form-group">
      <label>Username</label>
      <input type="text" value="${sessionScope.user.username}" disabled style="background-color: #f0f0f0; cursor: not-allowed;">
      <small>Username cannot be changed.</small>
    </div>

    <div class="form-group">
      <label for="email">Email Address</label>
      <input type="email" id="email" name="email" value="${sessionScope.user.email}" required>
    </div>

    <div class="form-group" style="margin-top: 20px; border-top: 1px solid #eee; padding-top: 20px;">
      <label for="password">Change Password</label>
      <input type="password" id="password" name="password" placeholder="Leave blank to keep current">
      <small>Only enter a value if you want to change your password.</small>
    </div>

    <button type="submit" class="btn btn-primary btn-block">Save Changes</button>
  </form>

  <div style="text-align: center; margin-top: 20px;">
    <a href="${pageContext.request.contextPath}/userDashboard" class="btn btn-secondary">Back to Dashboard</a>
  </div>
</div>

<%@ include file="footer.jsp" %>