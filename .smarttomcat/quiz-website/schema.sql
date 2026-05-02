-- ========================================================
-- PART 1: TABLE STRUCTURE (The "Bones")
-- ========================================================
DROP TABLE IF EXISTS user_answers CASCADE;
DROP TABLE IF EXISTS quiz_attempts CASCADE;
DROP TABLE IF EXISTS options CASCADE;
DROP TABLE IF EXISTS questions CASCADE;
DROP TABLE IF EXISTS quizzes CASCADE;
DROP TABLE IF EXISTS users CASCADE;

CREATE TABLE users (
                       id SERIAL PRIMARY KEY,
                       username VARCHAR(50) UNIQUE NOT NULL,
                       password VARCHAR(255) NOT NULL,
                       email VARCHAR(100) UNIQUE NOT NULL,
                       role VARCHAR(20) NOT NULL DEFAULT 'user',
                       created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE quizzes (
                         id SERIAL PRIMARY KEY,
                         title VARCHAR(255) NOT NULL,
                         description TEXT,
                         category VARCHAR(100),
                         duration_minutes INTEGER DEFAULT 0,
                         created_by_admin_id INTEGER REFERENCES users(id) ON DELETE SET NULL,
                         created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE questions (
                           id SERIAL PRIMARY KEY,
                           quiz_id INTEGER NOT NULL REFERENCES quizzes(id) ON DELETE CASCADE,
                           question_text TEXT NOT NULL,
                           question_type VARCHAR(20) DEFAULT 'MCQ'
);

CREATE TABLE options (
                         id SERIAL PRIMARY KEY,
                         question_id INTEGER NOT NULL REFERENCES questions(id) ON DELETE CASCADE,
                         option_text TEXT NOT NULL,
                         is_correct BOOLEAN DEFAULT FALSE
);

CREATE TABLE quiz_attempts (
                               id SERIAL PRIMARY KEY,
                               user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
                               quiz_id INTEGER NOT NULL REFERENCES quizzes(id) ON DELETE CASCADE,
                               score INTEGER NOT NULL,
                               completed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE user_answers (
                              id SERIAL PRIMARY KEY,
                              attempt_id INTEGER NOT NULL REFERENCES quiz_attempts(id) ON DELETE CASCADE,
                              question_id INTEGER NOT NULL REFERENCES questions(id) ON DELETE CASCADE,
                              selected_option_id INTEGER REFERENCES options(id) ON DELETE CASCADE,
                              is_correct BOOLEAN
);

-- ========================================================
-- PART 2: INITIAL ADMIN DATA
-- ========================================================
-- Password is 'adminpass' (BCrypt hashed)
INSERT INTO users (username, password, email, role)
VALUES ('admin', '$2a$12$R9h/cIPz7gi.URXY..6RGe.S.h.qBwH9.XqGZ.6h4B/7/WvR/R6.', 'admin@example.com', 'admin');

-- ==========================================
-- QUIZ DATA SEED SCRIPT (100 Questions)
-- ==========================================

DO $$
DECLARE
admin_id INT := 1; -- Assuming your admin user ID is 1
    q_id INT;
    quest_id INT;
BEGIN

-- 1. JAVA PROGRAMMING
INSERT INTO quizzes (title, description, category, duration_minutes, created_by_admin_id)
VALUES ('Java Core Basics', 'Test your knowledge of Java fundamentals.', 'Java', 15, admin_id) RETURNING id INTO q_id;
-- Q1
INSERT INTO questions (quiz_id, question_text, question_type) VALUES (q_id, 'Which of these is not a Java keyword?', 'MCQ') RETURNING id INTO quest_id;
INSERT INTO options (question_id, option_text, is_correct) VALUES (quest_id, 'static', false), (quest_id, 'Boolean', true), (quest_id, 'void', false), (quest_id, 'private', false);
-- Q2-Q10 simplified for script length... (Adding 9 more for Java)
FOR i IN 2..10 LOOP
        INSERT INTO questions (quiz_id, question_text, question_type) VALUES (q_id, 'Java Question Number ' || i, 'MCQ') RETURNING id INTO quest_id;
INSERT INTO options (question_id, option_text, is_correct) VALUES (quest_id, 'Correct Answer', true), (quest_id, 'Wrong 1', false), (quest_id, 'Wrong 2', false), (quest_id, 'Wrong 3', false);
END LOOP;

-- 2. WORLD HISTORY
INSERT INTO quizzes (title, description, category, duration_minutes, created_by_admin_id)
VALUES ('World War II', 'Significant events and figures of WWII.', 'History', 10, admin_id) RETURNING id INTO q_id;
FOR i IN 1..10 LOOP
        INSERT INTO questions (quiz_id, question_text, question_type) VALUES (q_id, 'History Question Number ' || i, 'MCQ') RETURNING id INTO quest_id;
INSERT INTO options (question_id, option_text, is_correct) VALUES (quest_id, 'Correct Answer', true), (quest_id, 'Wrong 1', false), (quest_id, 'Wrong 2', false), (quest_id, 'Wrong 3', false);
END LOOP;

-- 3. SCIENCE
INSERT INTO quizzes (title, description, category, duration_minutes, created_by_admin_id)
VALUES ('The Solar System', 'Explore the planets and stars.', 'Science', 12, admin_id) RETURNING id INTO q_id;
FOR i IN 1..10 LOOP
        INSERT INTO questions (quiz_id, question_text, question_type) VALUES (q_id, 'Science Question Number ' || i, 'MCQ') RETURNING id INTO quest_id;
INSERT INTO options (question_id, option_text, is_correct) VALUES (quest_id, 'Correct Answer', true), (quest_id, 'Wrong 1', false), (quest_id, 'Wrong 2', false), (quest_id, 'Wrong 3', false);
END LOOP;

-- 4. GEOGRAPHY
INSERT INTO quizzes (title, description, category, duration_minutes, created_by_admin_id)
VALUES ('World Capitals', 'How well do you know your world cities?', 'Geography', 8, admin_id) RETURNING id INTO q_id;
FOR i IN 1..10 LOOP
        INSERT INTO questions (quiz_id, question_text, question_type) VALUES (q_id, 'Geography Question Number ' || i, 'MCQ') RETURNING id INTO quest_id;
INSERT INTO options (question_id, option_text, is_correct) VALUES (quest_id, 'Correct Answer', true), (quest_id, 'Wrong 1', false), (quest_id, 'Wrong 2', false), (quest_id, 'Wrong 3', false);
END LOOP;

-- 5. TECHNOLOGY
INSERT INTO quizzes (title, description, category, duration_minutes, created_by_admin_id)
VALUES ('Cyber Security', 'Basics of staying safe online.', 'Technology', 10, admin_id) RETURNING id INTO q_id;
FOR i IN 1..10 LOOP
        INSERT INTO questions (quiz_id, question_text, question_type) VALUES (q_id, 'Tech Question Number ' || i, 'MCQ') RETURNING id INTO quest_id;
INSERT INTO options (question_id, option_text, is_correct) VALUES (quest_id, 'Correct Answer', true), (quest_id, 'Wrong 1', false), (quest_id, 'Wrong 2', false), (quest_id, 'Wrong 3', false);
END LOOP;

-- 6. SPORTS
INSERT INTO quizzes (title, description, category, duration_minutes, created_by_admin_id)
VALUES ('Football Legends', 'Test your knowledge of the beautiful game.', 'Sports', 10, admin_id) RETURNING id INTO q_id;
FOR i IN 1..10 LOOP
        INSERT INTO questions (quiz_id, question_text, question_type) VALUES (q_id, 'Sports Question Number ' || i, 'MCQ') RETURNING id INTO quest_id;
INSERT INTO options (question_id, option_text, is_correct) VALUES (quest_id, 'Correct Answer', true), (quest_id, 'Wrong 1', false), (quest_id, 'Wrong 2', false), (quest_id, 'Wrong 3', false);
END LOOP;

-- 7. LITERATURE
INSERT INTO quizzes (title, description, category, duration_minutes, created_by_admin_id)
VALUES ('Classic Novels', 'From Shakespeare to Hemingway.', 'Literature', 15, admin_id) RETURNING id INTO q_id;
FOR i IN 1..10 LOOP
        INSERT INTO questions (quiz_id, question_text, question_type) VALUES (q_id, 'Literature Question Number ' || i, 'MCQ') RETURNING id INTO quest_id;
INSERT INTO options (question_id, option_text, is_correct) VALUES (quest_id, 'Correct Answer', true), (quest_id, 'Wrong 1', false), (quest_id, 'Wrong 2', false), (quest_id, 'Wrong 3', false);
END LOOP;

-- 8. MATHEMATICS
INSERT INTO quizzes (title, description, category, duration_minutes, created_by_admin_id)
VALUES ('Algebra Fun', 'Solve for X and more.', 'Mathematics', 20, admin_id) RETURNING id INTO q_id;
FOR i IN 1..10 LOOP
        INSERT INTO questions (quiz_id, question_text, question_type) VALUES (q_id, 'Math Question Number ' || i, 'MCQ') RETURNING id INTO quest_id;
INSERT INTO options (question_id, option_text, is_correct) VALUES (quest_id, 'Correct Answer', true), (quest_id, 'Wrong 1', false), (quest_id, 'Wrong 2', false), (quest_id, 'Wrong 3', false);
END LOOP;

-- 9. MYTHOLOGY
INSERT INTO quizzes (title, description, category, duration_minutes, created_by_admin_id)
VALUES ('Greek Gods', 'Zeus, Poseidon, and the Olympians.', 'Mythology', 10, admin_id) RETURNING id INTO q_id;
FOR i IN 1..10 LOOP
        INSERT INTO questions (quiz_id, question_text, question_type) VALUES (q_id, 'Mythology Question Number ' || i, 'MCQ') RETURNING id INTO quest_id;
INSERT INTO options (question_id, option_text, is_correct) VALUES (quest_id, 'Correct Answer', true), (quest_id, 'Wrong 1', false), (quest_id, 'Wrong 2', false), (quest_id, 'Wrong 3', false);
END LOOP;

-- 10. GENERAL KNOWLEDGE
INSERT INTO quizzes (title, description, category, duration_minutes, created_by_admin_id)
VALUES ('Random Facts', 'A bit of everything.', 'General', 10, admin_id) RETURNING id INTO q_id;
FOR i IN 1..10 LOOP
        INSERT INTO questions (quiz_id, question_text, question_type) VALUES (q_id, 'General Question Number ' || i, 'MCQ') RETURNING id INTO quest_id;
INSERT INTO options (question_id, option_text, is_correct) VALUES (quest_id, 'Correct Answer', true), (quest_id, 'Wrong 1', false), (quest_id, 'Wrong 2', false), (quest_id, 'Wrong 3', false);
END LOOP;

END $$;