<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!DOCTYPE html>
<html>
<head>
    <title>Quiz Certificate - ${cert.quizTitle}</title>
    <link href="https://fonts.googleapis.com/css2?family=Pinyon+Script&family=Montserrat:wght@400;700&display=swap" rel="stylesheet">
    <style>
        body { background-color: #f0f0f0; display: flex; justify-content: center; align-items: center; height: 100vh; margin: 0; }
        .cert-container {
            width: 800px; height: 550px; padding: 50px; background: white; border: 15px double #d4af37;
            box-shadow: 0 0 20px rgba(0,0,0,0.2); position: relative; text-align: center; font-family: 'Montserrat', sans-serif;
        }
        .cert-title { font-family: 'Pinyon Script', cursive; font-size: 60px; color: #d4af37; margin-bottom: 20px; }
        .cert-header { font-size: 20px; text-transform: uppercase; letter-spacing: 5px; margin-bottom: 30px; }
        .user-name { font-size: 40px; border-bottom: 2px solid #333; display: inline-block; padding: 0 30px; margin: 20px 0; color: #2c3e50; }
        .quiz-info { font-size: 22px; margin: 20px 0; }
        .score-info { font-size: 18px; font-weight: bold; color: #27ae60; }
        .footer-date { position: absolute; bottom: 60px; left: 80px; text-align: left; }
        .footer-sign { position: absolute; bottom: 60px; right: 80px; text-align: right; }
        .no-print { position: fixed; top: 20px; right: 20px; padding: 10px 20px; background: #e67e22; color: white; border: none; cursor: pointer; border-radius: 5px; }
        @media print { .no-print { display: none; } body { background: white; } .cert-container { box-shadow: none; border: 10px solid #d4af37; } }
    </style>
</head>
<body>
<button class="no-print" onclick="window.print()">Download as PDF / Print</button>

<div class="cert-container">
    <div class="cert-header">Certificate of Achievement</div>
    <div class="cert-title">Congratulations</div>
    <div class="quiz-info">This is to certify that</div>
    <div class="user-name">${cert.username}</div>
    <div class="quiz-info">has successfully passed the</div>
    <div class="cert-header" style="font-size: 28px; color: #2c3e50;">${cert.quizTitle}</div>
    <div class="score-info">With a final score of ${cert.score} / ${cert.total}</div>

    <div class="footer-date">
        Date: <br>
        <strong><fmt:formatDate value="${cert.date}" pattern="MMMM dd, yyyy"/></strong>
    </div>
    <div class="footer-sign">
        Signed: <br>
        <strong style="font-family: 'Pinyon Script', cursive; font-size: 24px;">QuizMaster Admin</strong>
    </div>
</div>
</body>
</html>