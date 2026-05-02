<%@ page contentType="text/html;charset=UTF-8" language="java" isErrorPage="true" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<c:set var="pageTitle" value="Page Not Found" scope="request"/>
<%@ include file="header.jsp" %>

<div class="container text-center" style="padding: 100px 20px;">
    <h1 style="font-size: 8em; color: #e67e22; margin: 0;">404</h1>
    <h2 style="color: #2c3e50;">Oops! This page is missing.</h2>
    <p style="margin-bottom: 30px; color: #777;">It looks like you followed a broken link or entered a URL that doesn't exist on QuizMaster.</p>
    <a href="${pageContext.request.contextPath}/home" class="btn btn-primary btn-lg">Back to Home</a>
</div>

<%@ include file="footer.jsp" %>