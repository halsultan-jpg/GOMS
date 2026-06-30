from pathlib import Path
import sqlite3

DB_PATH = Path(__file__).parent / "goms.db"


class Database:
    def __init__(self):
        self.conn = sqlite3.connect(DB_PATH)
        self.conn.row_factory = sqlite3.Row
        self.cursor = self.conn.cursor()

    def create_tables(self):

        self.cursor.execute("""
        CREATE TABLE IF NOT EXISTS Students(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            identity TEXT UNIQUE NOT NULL,
            student_number TEXT,
            name TEXT NOT NULL,
            rank TEXT,
            section TEXT,
            course TEXT,
            qr TEXT,
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP
        )
        """)

        self.cursor.execute("""
        CREATE TABLE IF NOT EXISTS Exams(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            exam_name TEXT,
            total_questions INTEGER,
            true_false_questions INTEGER,
            multiple_choice_questions INTEGER,
            total_mark REAL,
            pass_mark REAL,
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP
        )
        """)

        self.cursor.execute("""
        CREATE TABLE IF NOT EXISTS AnswerKeys(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            exam_id INTEGER,
            question_no INTEGER,
            answer TEXT,
            mark REAL,
            FOREIGN KEY(exam_id) REFERENCES Exams(id)
        )
        """)

        self.cursor.execute("""
        CREATE TABLE IF NOT EXISTS Results(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            student_id INTEGER,
            exam_id INTEGER,
            correct INTEGER,
            wrong INTEGER,
            blank INTEGER,
            score REAL,
            percentage REAL,
            scan_time DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY(student_id) REFERENCES Students(id),
            FOREIGN KEY(exam_id) REFERENCES Exams(id)
        )
        """)

        self.cursor.execute("""
        CREATE TABLE IF NOT EXISTS Users(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT UNIQUE,
            password TEXT,
            fullname TEXT,
            role TEXT
        )
        """)

        self.cursor.execute("""
        CREATE TABLE IF NOT EXISTS Settings(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            setting_name TEXT UNIQUE,
            setting_value TEXT
        )
        """)

        self.conn.commit()

    def execute(self, sql, params=()):
        self.cursor.execute(sql, params)
        self.conn.commit()

    def fetchall(self, sql, params=()):
        self.cursor.execute(sql, params)
        return self.cursor.fetchall()

    def fetchone(self, sql, params=()):
        self.cursor.execute(sql, params)
        return self.cursor.fetchone()

    def close(self):
        self.conn.close()


db = Database()
db.create_tables()