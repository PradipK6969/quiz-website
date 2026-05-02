<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>

<c:if test="${empty sessionScope.user}">
    <c:redirect url="${pageContext.request.contextPath}/login"/>
</c:if>
<c:if test="${empty quiz}">
    <c:redirect url="${pageContext.request.contextPath}/viewQuizzes?error=QuizNotLoaded"/>
</c:if>

<c:set var="pageTitle" value="Taking: ${quiz.title}" scope="request"/>
<%@ include file="header.jsp" %>

<div class="container quiz-taking-layout">

    <!-- 1. MAIN QUESTION AREA -->
    <div class="quiz-main-content">
        <div class="quiz-header-info">
            <h2><c:out value="${quiz.title}"/></h2>
            <div class="quiz-progress-bar-container">
                <div class="quiz-progress-bar" id="quizProgressBar"></div>
            </div>
            <p id="questionCounter" class="question-counter-text">Question 1 of ${quiz.questions.size()}</p>
        </div>

        <c:if test="${quiz.durationMinutes > 0}">
            <div id="timer-display" class="timer-display-box">⏳ Time: <span id="time"></span></div>
        </c:if>

        <form id="quizForm" action="${pageContext.request.contextPath}/submitQuiz" method="post">
            <input type="hidden" name="quizId" value="${quiz.id}">

            <div id="questions-wrapper">
                <c:forEach var="question" items="${quiz.questions}" varStatus="loop">
                    <div class="question-item-paginated" id="question-block-${loop.index}" style="display: ${loop.index == 0 ? 'block' : 'none'};">
                        <h3 class="question-text">Question ${loop.count}: <c:out value="${question.questionText}"/></h3>

                        <ul class="options-list">
                            <c:forEach var="option" items="${question.options}">
                                <li>
                                    <label class="option-container">
                                        <input type="radio" name="question_${question.id}" value="${option.id}"
                                               onchange="markAsAnswered(${loop.index})" required>
                                        <span class="option-text"><c:out value="${option.optionText}"/></span>
                                    </label>
                                </li>
                            </c:forEach>
                        </ul>
                    </div>
                </c:forEach>
            </div>

            <div class="quiz-navigation-buttons">
                <button type="button" id="prevQuestionBtn" class="btn btn-secondary">Previous</button>
                <button type="button" id="nextQuestionBtn" class="btn btn-primary">Next Question</button>
                <button type="submit" id="submitQuizBtn" class="btn btn-success" style="display: none;">Finish & Submit</button>
            </div>
        </form>
    </div>

    <!-- 2. NAVIGATION SIDEBAR -->
    <div class="quiz-sidebar">
        <h3>Question Map</h3>
        <div class="question-grid">
            <c:forEach var="q" items="${quiz.questions}" varStatus="loop">
                <button type="button" class="nav-dot" id="nav-dot-${loop.index}" onclick="showQuestion(${loop.index})">
                        ${loop.count}
                </button>
            </c:forEach>
        </div>
        <div class="legend">
            <div class="legend-item"><span class="dot-sample active"></span> Current</div>
            <div class="legend-item"><span class="dot-sample answered"></span> Answered</div>
            <div class="legend-item"><span class="dot-sample"></span> Unvisited</div>
        </div>
    </div>
</div>

<style>
    .quiz-taking-layout { display: grid; grid-template-columns: 3fr 1fr; gap: 30px; align-items: start; }
    .quiz-main-content { background: white; padding: 30px; border-radius: 15px; box-shadow: 0 4px 15px rgba(0,0,0,0.05); }

    /* Sidebar Styling */
    .quiz-sidebar { background: white; padding: 20px; border-radius: 15px; box-shadow: 0 4px 15px rgba(0,0,0,0.05); position: sticky; top: 100px; }
    .question-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 10px; margin-top: 15px; }
    .nav-dot { width: 40px; height: 40px; border-radius: 8px; border: 1px solid #ddd; background: #f8f9fa; cursor: pointer; font-weight: bold; transition: all 0.2s; }

    .nav-dot.active { background: #e67e22 !important; color: white; border-color: #d35400; transform: scale(1.1); }
    .nav-dot.answered { background: #27ae60; color: white; border-color: #219150; }

    .legend { margin-top: 20px; font-size: 0.85em; border-top: 1px solid #eee; padding-top: 15px; }
    .legend-item { display: flex; align-items: center; margin-bottom: 5px; }
    .dot-sample { width: 12px; height: 12px; border-radius: 3px; display: inline-block; margin-right: 8px; background: #f8f9fa; border: 1px solid #ddd; }
    .dot-sample.active { background: #e67e22; }
    .dot-sample.answered { background: #27ae60; }

    @media (max-width: 768px) { .quiz-taking-layout { grid-template-columns: 1fr; } .quiz-sidebar { position: static; } }
</style>

<script>
    let currentIdx = 0;
    const totalQs = ${quiz.questions.size()};

    function showQuestion(index) {
        // Hide all questions
        document.querySelectorAll('.question-item-paginated').forEach(div => div.style.display = 'none');
        // Show selected
        document.getElementById('question-block-' + index).style.display = 'block';

        // Update Nav Dots
        document.querySelectorAll('.nav-dot').forEach(btn => btn.classList.remove('active'));
        document.getElementById('nav-dot-' + index).classList.add('active');

        // Update Buttons
        document.getElementById('prevQuestionBtn').style.visibility = (index === 0) ? 'hidden' : 'visible';
        document.getElementById('nextQuestionBtn').style.display = (index === totalQs - 1) ? 'none' : 'inline-block';
        document.getElementById('submitQuizBtn').style.display = (index === totalQs - 1) ? 'inline-block' : 'none';

        // Update Progress
        document.getElementById('quizProgressBar').style.width = ((index + 1) / totalQs * 100) + '%';
        document.getElementById('questionCounter').innerText = "Question " + (index + 1) + " of " + totalQs;

        currentIdx = index;
    }

    function markAsAnswered(index) {
        document.getElementById('nav-dot-' + index).classList.add('answered');
    }

    document.getElementById('nextQuestionBtn').addEventListener('click', () => { if(currentIdx < totalQs -1) showQuestion(currentIdx + 1); });
    document.getElementById('prevQuestionBtn').addEventListener('click', () => { if(currentIdx > 0) showQuestion(currentIdx - 1); });

    // Initialize
    window.onload = () => {
        showQuestion(0);
        <c:if test="${quiz.durationMinutes > 0}">
        startTimer(${quiz.durationMinutes});
        </c:if>
    };

    function startTimer(minutes) {
        let time = minutes * 60;
        const display = document.getElementById('time');
        setInterval(() => {
            let mins = Math.floor(time / 60);
            let secs = time % 60;
            display.innerText = mins + ":" + (secs < 10 ? "0" : "") + secs;
            if (time <= 0) document.getElementById('quizForm').submit();
            time--;
        }, 1000);
    }
</script>

<%@ include file="footer.jsp" %>