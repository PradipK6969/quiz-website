<%@ page contentType="text/html;charset=UTF-8" language="java" isErrorPage="true" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<c:set var="pageTitle" value="System Error" scope="request"/>
<%@ include file="header.jsp" %>

<div class="container text-center" style="padding: 100px 20px;">
  <h1 style="font-size: 8em; color: #e74c3c; margin: 0;">500</h1>
  <h2 style="color: #2c3e50;">Something went wrong!</h2>
  <p style="margin-bottom: 30px; color: #777;">Our servers are having a little trouble right now. Our team (of one student) is looking into it!</p>
  <a href="${pageContext.request.contextPath}/userDashboard" class="btn btn-secondary">Try Refreshing Dashboard</a>
</div>

<%@ include file="footer.jsp" %>