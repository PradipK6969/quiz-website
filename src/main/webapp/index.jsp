<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<c:set var="pageTitle" value="Welcome to QuizMaster" scope="request"/>
<%@ include file="/jsp/header.jsp" %>

<!-- 1. Hero Section -->
<section class="hero-section">
    <div class="container hero-content">
        <h1>Master Your Knowledge</h1>
        <p>The ultimate platform to test your skills, track your progress, and earn certifications in your favorite subjects.</p>

        <div class="hero-btns">
            <c:choose>
                <c:when test="${not empty sessionScope.user}">
                    <a href="${pageContext.request.contextPath}/userDashboard" class="btn btn-primary btn-lg">Go to My Dashboard</a>
                </c:when>
                <c:otherwise>
                    <a href="${pageContext.request.contextPath}/register" class="btn btn-primary btn-lg">Join for Free</a>
                    <a href="${pageContext.request.contextPath}/login" class="btn btn-secondary btn-lg" style="background: white; color: #e67e22;">Sign In</a>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</section>

<!-- 2. Live Stats Bar -->
<div class="stats-bar">
    <div class="container" style="display: flex; justify-content: space-around; text-align: center;">
        <div class="stat-item">
            <strong>${totalQuizzes}</strong>
            <span>Active Quizzes</span>
        </div>
        <div class="stat-item">
            <strong>${totalUsers}</strong>
            <span>Learners Enrolled</span>
        </div>
        <div class="stat-item">
            <strong>10+</strong>
            <span>Categories</span>
        </div>
    </div>
</div>

<!-- 3. Features Section -->
<section class="container" style="margin-top: 60px; margin-bottom: 60px;">
    <h2 style="text-align: center; margin-bottom: 40px;">Why Choose QuizMaster?</h2>
    <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(250px, 1fr)); gap: 30px;">

        <div class="feature-card">
            <div class="icon">📚</div>
            <h3>Diverse Categories</h3>
            <p>From Java Programming to Ancient History, we cover 10+ professional categories to help you grow.</p>
        </div>

        <div class="feature-card">
            <div class="icon">📈</div>
            <h3>Visual Analytics</h3>
            <p>Monitor your performance with interactive charts. See your scores improve attempt by attempt.</p>
        </div>

        <div class="feature-card">
            <div class="icon">🎓</div>
            <h3>Get Certified</h3>
            <p>Score 80% or higher on any quiz and instantly download a professional certificate of achievement.</p>
        </div>
    </div>
</section>

<style>
    .hero-section {
        background: linear-gradient(135deg, #e67e22 0%, #f39c12 100%);
        color: white;
        padding: 100px 0;
        text-align: center;
        border-radius: 0 0 50px 50px;
    }
    .hero-section h1 { font-size: 3.5em; color: black; margin-bottom: 20px; font-weight: 800; }
    .hero-section p { font-size: 1.2em; max-width: 700px; margin: 0 auto 30px; opacity: 0.9; }
    .btn-lg { padding: 15px 35px; font-size: 1.1em; border-radius: 50px; margin: 10px; }

    .stats-bar {
        background: white;
        width: 80%;
        max-width: 900px;
        margin: -40px auto 0;
        padding: 30px;
        border-radius: 15px;
        box-shadow: 0 10px 30px rgba(0,0,0,0.1);
    }
    .stat-item strong { display: block; font-size: 2em; color: #e67e22; }
    .stat-item span { color: #777; font-weight: 500; }

    .feature-card {
        background: white;
        padding: 30px;
        border-radius: 15px;
        text-align: center;
        transition: transform 0.3s ease;
        box-shadow: 0 5px 15px rgba(0,0,0,0.05);
    }
    .feature-card:hover { transform: translateY(-10px); }
    .feature-card .icon { font-size: 3em; margin-bottom: 20px; }
    .feature-card h3 { color: #2c3e50; margin-bottom: 15px; }
</style>

<%@ include file="/jsp/footer.jsp" %>