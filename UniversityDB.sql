USE master;
GO

IF DB_ID(N'UniversityDB') IS NOT NULL
BEGIN
    ALTER DATABASE UniversityDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE UniversityDB;
END
GO

CREATE DATABASE UniversityDB
ON
(
    NAME = UniversityDB_Data,
    FILENAME = 'C:\Users\linke\UniversityDB_Final.mdf'
)
LOG ON
(
    NAME = UniversityDB_Log,
    FILENAME = 'C:\Users\linke\UniversityDB_Final_log.ldf'
);
GO

USE UniversityDB;
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

/* =========================================================
   1. USER
   ========================================================= */
CREATE TABLE dbo.[USER]
(
    user_id INT IDENTITY(1,1) NOT NULL,
    username VARCHAR(50) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    email VARCHAR(150) NOT NULL,
    role VARCHAR(30) NOT NULL,
    is_active BIT NOT NULL CONSTRAINT DF_USER_is_active DEFAULT (1),
    email_verified BIT NOT NULL CONSTRAINT DF_USER_email_verified DEFAULT (0),
    verification_token VARCHAR(255) NULL,
    verification_expiry DATETIME NULL,
    created_at DATETIME NOT NULL CONSTRAINT DF_USER_created_at DEFAULT (GETDATE()),
    theme_preference VARCHAR(30) NOT NULL CONSTRAINT DF_USER_theme_preference DEFAULT ('light'),
    pending_password_hash VARCHAR(255) NULL,

    CONSTRAINT PK_USER PRIMARY KEY CLUSTERED (user_id),
    CONSTRAINT UQ_USER_username UNIQUE (username),
    CONSTRAINT UQ_USER_email UNIQUE (email)
);
GO

/* =========================================================
   2. PROGRAMME
   ========================================================= */
CREATE TABLE dbo.PROGRAMME
(
    programme_id INT IDENTITY(1,1) NOT NULL,
    programme_name VARCHAR(150) NOT NULL,
    code VARCHAR(30) NOT NULL,
    duration_years INT NOT NULL,
    department VARCHAR(150) NOT NULL,

    CONSTRAINT PK_PROGRAMME PRIMARY KEY CLUSTERED (programme_id),
    CONSTRAINT UQ_PROGRAMME_code UNIQUE (code),
    CONSTRAINT CK_PROGRAMME_duration CHECK (duration_years > 0)
);
GO

/* =========================================================
   3. ACADEMIC CALENDAR
   ========================================================= */
CREATE TABLE dbo.ACADEMIC_CALENDAR
(
    calendar_id INT IDENTITY(1,1) NOT NULL,
    academic_year VARCHAR(20) NOT NULL,
    semester VARCHAR(30) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    status VARCHAR(30) NOT NULL CONSTRAINT DF_ACADEMIC_CALENDAR_status DEFAULT ('Active'),

    CONSTRAINT PK_ACADEMIC_CALENDAR PRIMARY KEY CLUSTERED (calendar_id),
    CONSTRAINT UQ_ACADEMIC_CALENDAR_year_semester UNIQUE (academic_year, semester),
    CONSTRAINT CK_ACADEMIC_CALENDAR_dates CHECK (end_date >= start_date)
);
GO

/* =========================================================
   4. COURSE
   ========================================================= */
CREATE TABLE dbo.COURSE
(
    course_id INT IDENTITY(1,1) NOT NULL,
    programme_id INT NOT NULL,
    course_name VARCHAR(150) NOT NULL,
    course_code VARCHAR(30) NOT NULL,
    credit_hours INT NOT NULL,
    semester VARCHAR(30) NOT NULL,
    max_students INT NOT NULL CONSTRAINT DF_COURSE_max_students DEFAULT (50),
    is_active BIT NOT NULL CONSTRAINT DF_COURSE_is_active DEFAULT (1),
    course_code_normalized VARCHAR(30) NOT NULL,

    CONSTRAINT PK_COURSE PRIMARY KEY CLUSTERED (course_id),
    CONSTRAINT UQ_COURSE_course_code UNIQUE (course_code),
    CONSTRAINT UQ_COURSE_course_code_normalized UNIQUE (course_code_normalized),
    CONSTRAINT CK_COURSE_credit_hours CHECK (credit_hours > 0),
    CONSTRAINT CK_COURSE_max_students CHECK (max_students > 0),

    CONSTRAINT FK_COURSE_PROGRAMME
        FOREIGN KEY (programme_id)
        REFERENCES dbo.PROGRAMME(programme_id)
);
GO

/* =========================================================
   5. STUDENT
   ========================================================= */
CREATE TABLE dbo.STUDENT
(
    student_id INT IDENTITY(1,1) NOT NULL,
    user_id INT NOT NULL,
    programme_id INT NOT NULL,
    matric_number VARCHAR(50) NOT NULL,
    nric_passport VARCHAR(50) NOT NULL,
    full_name VARCHAR(150) NOT NULL,
    date_of_birth DATE NOT NULL,
    admission_year INT NOT NULL,
    admission_month INT NOT NULL,
    status VARCHAR(30) NOT NULL CONSTRAINT DF_STUDENT_status DEFAULT ('Active'),
    cgpa DECIMAL(4,2) NOT NULL CONSTRAINT DF_STUDENT_cgpa DEFAULT (0.00),
    phone_number VARCHAR(30) NOT NULL,
    current_semester INT NOT NULL CONSTRAINT DF_STUDENT_current_semester DEFAULT (1),
    max_credit_hours INT NOT NULL CONSTRAINT DF_STUDENT_max_credit_hours DEFAULT (21),
    address VARCHAR(500) NULL,
    profile_picture VARCHAR(500) NULL,

    CONSTRAINT PK_STUDENT PRIMARY KEY CLUSTERED (student_id),
    CONSTRAINT UQ_STUDENT_user_id UNIQUE (user_id),
    CONSTRAINT UQ_STUDENT_matric_number UNIQUE (matric_number),
    CONSTRAINT UQ_STUDENT_nric_passport UNIQUE (nric_passport),
    CONSTRAINT CK_STUDENT_cgpa CHECK (cgpa BETWEEN 0 AND 4.00),
    CONSTRAINT CK_STUDENT_admission_month CHECK (admission_month BETWEEN 1 AND 12),
    CONSTRAINT CK_STUDENT_current_semester CHECK (current_semester > 0),
    CONSTRAINT CK_STUDENT_max_credit_hours CHECK (max_credit_hours > 0),

    CONSTRAINT FK_STUDENT_USER
        FOREIGN KEY (user_id)
        REFERENCES dbo.[USER](user_id),

    CONSTRAINT FK_STUDENT_PROGRAMME
        FOREIGN KEY (programme_id)
        REFERENCES dbo.PROGRAMME(programme_id)
);
GO

/* =========================================================
   6. LECTURER
   ========================================================= */
CREATE TABLE dbo.LECTURER
(
    lecturer_id INT IDENTITY(1,1) NOT NULL,
    user_id INT NOT NULL,
    staff_id VARCHAR(50) NOT NULL,
    full_name VARCHAR(150) NOT NULL,
    specialisation VARCHAR(150) NULL,
    hire_date DATE NOT NULL,
    status VARCHAR(30) NOT NULL CONSTRAINT DF_LECTURER_status DEFAULT ('Active'),
    nric_passport VARCHAR(50) NOT NULL,

    CONSTRAINT PK_LECTURER PRIMARY KEY CLUSTERED (lecturer_id),
    CONSTRAINT UQ_LECTURER_user_id UNIQUE (user_id),
    CONSTRAINT UQ_LECTURER_staff_id UNIQUE (staff_id),
    CONSTRAINT UQ_LECTURER_nric_passport UNIQUE (nric_passport),

    CONSTRAINT FK_LECTURER_USER
        FOREIGN KEY (user_id)
        REFERENCES dbo.[USER](user_id)
);
GO

/* =========================================================
   7. COURSE PREREQUISITE
   ========================================================= */
CREATE TABLE dbo.COURSE_PREREQUISITE
(
    prerequisite_id INT IDENTITY(1,1) NOT NULL,
    course_id INT NOT NULL,
    prerequisite_course_id INT NOT NULL,

    CONSTRAINT PK_COURSE_PREREQUISITE PRIMARY KEY CLUSTERED (prerequisite_id),
    CONSTRAINT UQ_COURSE_PREREQUISITE UNIQUE (course_id, prerequisite_course_id),
    CONSTRAINT CK_COURSE_PREREQUISITE_not_same
        CHECK (course_id <> prerequisite_course_id),

    CONSTRAINT FK_COURSE_PREREQUISITE_COURSE
        FOREIGN KEY (course_id)
        REFERENCES dbo.COURSE(course_id),

    CONSTRAINT FK_COURSE_PREREQUISITE_REQUIRED_COURSE
        FOREIGN KEY (prerequisite_course_id)
        REFERENCES dbo.COURSE(course_id)
);
GO

/* =========================================================
   8. COURSE SCHEDULE
   ========================================================= */
CREATE TABLE dbo.COURSE_SCHEDULE
(
    schedule_id INT IDENTITY(1,1) NOT NULL,
    course_id INT NOT NULL,
    day_name VARCHAR(15) NOT NULL,
    start_time TIME(0) NOT NULL,
    end_time TIME(0) NOT NULL,
    room VARCHAR(100) NOT NULL,

    CONSTRAINT PK_COURSE_SCHEDULE PRIMARY KEY CLUSTERED (schedule_id),
    CONSTRAINT UQ_COURSE_SCHEDULE UNIQUE (course_id, day_name, start_time, end_time, room),
    CONSTRAINT CK_COURSE_SCHEDULE_time CHECK (end_time > start_time),
    CONSTRAINT CK_COURSE_SCHEDULE_day CHECK
    (
        day_name IN ('Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday')
    ),

    CONSTRAINT FK_COURSE_SCHEDULE_COURSE
        FOREIGN KEY (course_id)
        REFERENCES dbo.COURSE(course_id)
);
GO

/* =========================================================
   9. COURSE FEE
   ========================================================= */
CREATE TABLE dbo.COURSE_FEE
(
    course_fee_id INT IDENTITY(1,1) NOT NULL,
    course_id INT NOT NULL,
    calendar_id INT NOT NULL,
    fee_amount DECIMAL(12,2) NOT NULL,
    due_date DATE NOT NULL,
    instalment_allowed BIT NOT NULL CONSTRAINT DF_COURSE_FEE_instalment_allowed DEFAULT (0),
    minimum_instalment_amount DECIMAL(12,2) NOT NULL CONSTRAINT DF_COURSE_FEE_min_instalment DEFAULT (0.00),
    is_active BIT NOT NULL CONSTRAINT DF_COURSE_FEE_is_active DEFAULT (1),
    created_at DATETIME NOT NULL CONSTRAINT DF_COURSE_FEE_created_at DEFAULT (GETDATE()),
    updated_at DATETIME NULL,

    CONSTRAINT PK_COURSE_FEE PRIMARY KEY CLUSTERED (course_fee_id),
    CONSTRAINT UQ_COURSE_FEE_course_calendar UNIQUE (course_id, calendar_id),
    CONSTRAINT CK_COURSE_FEE_amount CHECK (fee_amount >= 0),
    CONSTRAINT CK_COURSE_FEE_minimum_amount
        CHECK (minimum_instalment_amount >= 0 AND minimum_instalment_amount <= fee_amount),

    CONSTRAINT FK_COURSE_FEE_COURSE
        FOREIGN KEY (course_id)
        REFERENCES dbo.COURSE(course_id),

    CONSTRAINT FK_COURSE_FEE_CALENDAR
        FOREIGN KEY (calendar_id)
        REFERENCES dbo.ACADEMIC_CALENDAR(calendar_id)
);
GO

/* =========================================================
   10. ENROLMENT
   ========================================================= */
CREATE TABLE dbo.ENROLMENT
(
    enrolment_id INT IDENTITY(1,1) NOT NULL,
    student_id INT NOT NULL,
    course_id INT NOT NULL,
    calendar_id INT NOT NULL,
    semester VARCHAR(30) NOT NULL,
    academic_year VARCHAR(20) NOT NULL,
    enrol_date DATE NOT NULL CONSTRAINT DF_ENROLMENT_enrol_date DEFAULT (GETDATE()),
    status VARCHAR(30) NOT NULL CONSTRAINT DF_ENROLMENT_status DEFAULT ('Active'),

    CONSTRAINT PK_ENROLMENT PRIMARY KEY CLUSTERED (enrolment_id),
    CONSTRAINT UQ_ENROLMENT_student_course_calendar UNIQUE (student_id, course_id, calendar_id),

    CONSTRAINT FK_ENROLMENT_STUDENT
        FOREIGN KEY (student_id)
        REFERENCES dbo.STUDENT(student_id),

    CONSTRAINT FK_ENROLMENT_COURSE
        FOREIGN KEY (course_id)
        REFERENCES dbo.COURSE(course_id),

    CONSTRAINT FK_ENROLMENT_CALENDAR
        FOREIGN KEY (calendar_id)
        REFERENCES dbo.ACADEMIC_CALENDAR(calendar_id)
);
GO

/* =========================================================
   11. LECTURER COURSE
   ========================================================= */
CREATE TABLE dbo.LECTURER_COURSE
(
    lc_id INT IDENTITY(1,1) NOT NULL,
    lecturer_id INT NOT NULL,
    course_id INT NOT NULL,
    academic_year VARCHAR(20) NOT NULL,
    semester VARCHAR(30) NOT NULL,

    CONSTRAINT PK_LECTURER_COURSE PRIMARY KEY CLUSTERED (lc_id),
    CONSTRAINT UQ_LECTURER_COURSE UNIQUE (lecturer_id, course_id, academic_year, semester),

    CONSTRAINT FK_LECTURER_COURSE_LECTURER
        FOREIGN KEY (lecturer_id)
        REFERENCES dbo.LECTURER(lecturer_id),

    CONSTRAINT FK_LECTURER_COURSE_COURSE
        FOREIGN KEY (course_id)
        REFERENCES dbo.COURSE(course_id)
);
GO

/* =========================================================
   12. ASSESSMENT
   ========================================================= */
CREATE TABLE dbo.ASSESSMENT
(
    assessment_id INT IDENTITY(1,1) NOT NULL,
    course_id INT NOT NULL,
    title VARCHAR(150) NOT NULL,
    type VARCHAR(50) NOT NULL,
    max_marks DECIMAL(8,2) NOT NULL,
    weight_percent DECIMAL(5,2) NOT NULL,

    CONSTRAINT PK_ASSESSMENT PRIMARY KEY CLUSTERED (assessment_id),
    CONSTRAINT CK_ASSESSMENT_max_marks CHECK (max_marks > 0),
    CONSTRAINT CK_ASSESSMENT_weight CHECK (weight_percent > 0 AND weight_percent <= 100),

    CONSTRAINT FK_ASSESSMENT_COURSE
        FOREIGN KEY (course_id)
        REFERENCES dbo.COURSE(course_id)
);
GO

/* =========================================================
   13. COURSE MARKS
   ========================================================= */
CREATE TABLE dbo.COURSE_MARKS
(
    mark_id INT IDENTITY(1,1) NOT NULL,
    enrolment_id INT NOT NULL,
    coursework_marks DECIMAL(5,2) NULL,
    final_exam_marks DECIMAL(5,2) NULL,
    total_marks DECIMAL(5,2) NULL,
    grade VARCHAR(5) NULL,
    grade_point DECIMAL(3,2) NULL,
    semester_gpa_included BIT NOT NULL CONSTRAINT DF_COURSE_MARKS_gpa_included DEFAULT (0),

    CONSTRAINT PK_COURSE_MARKS PRIMARY KEY CLUSTERED (mark_id),
    CONSTRAINT UQ_COURSE_MARKS_enrolment UNIQUE (enrolment_id),
    CONSTRAINT CK_COURSE_MARKS_coursework CHECK
        (coursework_marks IS NULL OR coursework_marks BETWEEN 0 AND 100),
    CONSTRAINT CK_COURSE_MARKS_final_exam CHECK
        (final_exam_marks IS NULL OR final_exam_marks BETWEEN 0 AND 100),
    CONSTRAINT CK_COURSE_MARKS_total CHECK
        (total_marks IS NULL OR total_marks BETWEEN 0 AND 100),
    CONSTRAINT CK_COURSE_MARKS_grade_point CHECK
        (grade_point IS NULL OR grade_point BETWEEN 0 AND 4.00),

    CONSTRAINT FK_COURSE_MARKS_ENROLMENT
        FOREIGN KEY (enrolment_id)
        REFERENCES dbo.ENROLMENT(enrolment_id)
);
GO

/* =========================================================
   14. GRADE
   ========================================================= */
CREATE TABLE dbo.GRADE
(
    grade_id INT IDENTITY(1,1) NOT NULL,
    enrolment_id INT NOT NULL,
    assessment_id INT NOT NULL,
    marks_obtained DECIMAL(8,2) NOT NULL,
    letter_grade VARCHAR(5) NULL,
    is_published BIT NOT NULL CONSTRAINT DF_GRADE_is_published DEFAULT (0),

    CONSTRAINT PK_GRADE PRIMARY KEY CLUSTERED (grade_id),
    CONSTRAINT UQ_GRADE_enrolment_assessment UNIQUE (enrolment_id, assessment_id),
    CONSTRAINT CK_GRADE_marks_obtained CHECK (marks_obtained >= 0),

    CONSTRAINT FK_GRADE_ENROLMENT
        FOREIGN KEY (enrolment_id)
        REFERENCES dbo.ENROLMENT(enrolment_id),

    CONSTRAINT FK_GRADE_ASSESSMENT
        FOREIGN KEY (assessment_id)
        REFERENCES dbo.ASSESSMENT(assessment_id)
);
GO

/* =========================================================
   15. ATTENDANCE
   ========================================================= */
CREATE TABLE dbo.ATTENDANCE
(
    attendance_id INT IDENTITY(1,1) NOT NULL,
    enrolment_id INT NOT NULL,
    lecturer_id INT NOT NULL,
    class_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL,
    remarks VARCHAR(500) NULL,

    CONSTRAINT PK_ATTENDANCE PRIMARY KEY CLUSTERED (attendance_id),
    CONSTRAINT UQ_ATTENDANCE_enrolment_date UNIQUE (enrolment_id, class_date),
    CONSTRAINT CK_ATTENDANCE_status
        CHECK (status IN ('Present', 'Absent', 'Late', 'Excused')),

    CONSTRAINT FK_ATTENDANCE_ENROLMENT
        FOREIGN KEY (enrolment_id)
        REFERENCES dbo.ENROLMENT(enrolment_id),

    CONSTRAINT FK_ATTENDANCE_LECTURER
        FOREIGN KEY (lecturer_id)
        REFERENCES dbo.LECTURER(lecturer_id)
);
GO

/* =========================================================
   16. ENROLMENT FEE
   ========================================================= */
CREATE TABLE dbo.ENROLMENT_FEE
(
    enrolment_fee_id INT IDENTITY(1,1) NOT NULL,
    enrolment_id INT NOT NULL,
    course_fee_id INT NOT NULL,
    total_amount DECIMAL(12,2) NOT NULL,
    paid_amount DECIMAL(12,2) NOT NULL CONSTRAINT DF_ENROLMENT_FEE_paid_amount DEFAULT (0.00),
    balance_amount DECIMAL(12,2) NOT NULL,
    status VARCHAR(30) NOT NULL CONSTRAINT DF_ENROLMENT_FEE_status DEFAULT ('Unpaid'),
    due_date DATE NOT NULL,
    created_at DATETIME NOT NULL CONSTRAINT DF_ENROLMENT_FEE_created_at DEFAULT (GETDATE()),
    updated_at DATETIME NULL,

    CONSTRAINT PK_ENROLMENT_FEE PRIMARY KEY CLUSTERED (enrolment_fee_id),
    CONSTRAINT UQ_ENROLMENT_FEE_enrolment_course_fee UNIQUE (enrolment_id, course_fee_id),
    CONSTRAINT CK_ENROLMENT_FEE_amounts CHECK
    (
        total_amount >= 0
        AND paid_amount >= 0
        AND paid_amount <= total_amount
        AND balance_amount >= 0
        AND balance_amount = total_amount - paid_amount
    ),

    CONSTRAINT FK_ENROLMENT_FEE_ENROLMENT
        FOREIGN KEY (enrolment_id)
        REFERENCES dbo.ENROLMENT(enrolment_id),

    CONSTRAINT FK_ENROLMENT_FEE_COURSE_FEE
        FOREIGN KEY (course_fee_id)
        REFERENCES dbo.COURSE_FEE(course_fee_id)
);
GO

/* =========================================================
   17. FEE
   ========================================================= */
CREATE TABLE dbo.FEE
(
    fee_id INT IDENTITY(1,1) NOT NULL,
    student_id INT NOT NULL,
    academic_year VARCHAR(20) NOT NULL,
    semester VARCHAR(30) NOT NULL,
    total_amount DECIMAL(12,2) NOT NULL,
    paid_amount DECIMAL(12,2) NOT NULL CONSTRAINT DF_FEE_paid_amount DEFAULT (0.00),
    balance_amount DECIMAL(12,2) NOT NULL,
    status VARCHAR(30) NOT NULL CONSTRAINT DF_FEE_status DEFAULT ('Unpaid'),
    calendar_id INT NOT NULL,

    CONSTRAINT PK_FEE PRIMARY KEY CLUSTERED (fee_id),
    CONSTRAINT UQ_FEE_student_calendar UNIQUE (student_id, calendar_id),
    CONSTRAINT CK_FEE_amounts CHECK
    (
        total_amount >= 0
        AND paid_amount >= 0
        AND paid_amount <= total_amount
        AND balance_amount >= 0
        AND balance_amount = total_amount - paid_amount
    ),

    CONSTRAINT FK_FEE_STUDENT
        FOREIGN KEY (student_id)
        REFERENCES dbo.STUDENT(student_id),

    CONSTRAINT FK_FEE_CALENDAR
        FOREIGN KEY (calendar_id)
        REFERENCES dbo.ACADEMIC_CALENDAR(calendar_id)
);
GO

/* =========================================================
   18. PAYMENT
   ========================================================= */
CREATE TABLE dbo.PAYMENT
(
    payment_id INT IDENTITY(1,1) NOT NULL,
    fee_id INT NOT NULL,
    payment_date DATE NOT NULL CONSTRAINT DF_PAYMENT_payment_date DEFAULT (GETDATE()),
    amount_paid DECIMAL(12,2) NOT NULL,
    payment_method VARCHAR(50) NOT NULL,
    receipt_no VARCHAR(50) NULL,
    status VARCHAR(30) NOT NULL CONSTRAINT DF_PAYMENT_status DEFAULT ('Completed'),
    remarks VARCHAR(500) NULL,
    created_at DATETIME NOT NULL CONSTRAINT DF_PAYMENT_created_at DEFAULT (GETDATE()),
    payment_reference VARCHAR(100) NULL,
    receipt_generated_at DATETIME NULL,
    gateway_transaction_id VARCHAR(150) NULL,

    CONSTRAINT PK_PAYMENT PRIMARY KEY CLUSTERED (payment_id),
    CONSTRAINT CK_PAYMENT_amount_paid CHECK (amount_paid > 0),

    CONSTRAINT FK_PAYMENT_FEE
        FOREIGN KEY (fee_id)
        REFERENCES dbo.FEE(fee_id)
);
GO

/* =========================================================
   19. PAYMENT ALLOCATION
   ========================================================= */
CREATE TABLE dbo.PAYMENT_ALLOCATION
(
    allocation_id INT IDENTITY(1,1) NOT NULL,
    payment_id INT NOT NULL,
    enrolment_fee_id INT NOT NULL,
    allocated_amount DECIMAL(12,2) NOT NULL,
    created_at DATETIME NOT NULL CONSTRAINT DF_PAYMENT_ALLOCATION_created_at DEFAULT (GETDATE()),

    CONSTRAINT PK_PAYMENT_ALLOCATION PRIMARY KEY CLUSTERED (allocation_id),
    CONSTRAINT UQ_PAYMENT_ALLOCATION UNIQUE (payment_id, enrolment_fee_id),
    CONSTRAINT CK_PAYMENT_ALLOCATION_amount CHECK (allocated_amount > 0),

    CONSTRAINT FK_PAYMENT_ALLOCATION_PAYMENT
        FOREIGN KEY (payment_id)
        REFERENCES dbo.PAYMENT(payment_id),

    CONSTRAINT FK_PAYMENT_ALLOCATION_ENROLMENT_FEE
        FOREIGN KEY (enrolment_fee_id)
        REFERENCES dbo.ENROLMENT_FEE(enrolment_fee_id)
);
GO

/* =========================================================
   20. ANNOUNCEMENT
   ========================================================= */
CREATE TABLE dbo.ANNOUNCEMENT
(
    announcement_id INT IDENTITY(1,1) NOT NULL,
    posted_by INT NOT NULL,
    course_id INT NULL,
    title VARCHAR(250) NOT NULL,
    content VARCHAR(MAX) NOT NULL,
    posted_at DATETIME NOT NULL CONSTRAINT DF_ANNOUNCEMENT_posted_at DEFAULT (GETDATE()),
    target_role VARCHAR(30) NOT NULL CONSTRAINT DF_ANNOUNCEMENT_target_role DEFAULT ('All'),
    priority VARCHAR(20) NOT NULL CONSTRAINT DF_ANNOUNCEMENT_priority DEFAULT ('Normal'),
    is_active BIT NOT NULL CONSTRAINT DF_ANNOUNCEMENT_is_active DEFAULT (1),
    expiry_date DATETIME NULL,
    attachment_url VARCHAR(500) NULL,
    is_edited BIT NOT NULL CONSTRAINT DF_ANNOUNCEMENT_is_edited DEFAULT (0),
    updated_at DATETIME NULL,

    CONSTRAINT PK_ANNOUNCEMENT PRIMARY KEY CLUSTERED (announcement_id),

    CONSTRAINT FK_ANNOUNCEMENT_USER
        FOREIGN KEY (posted_by)
        REFERENCES dbo.[USER](user_id),

    CONSTRAINT FK_ANNOUNCEMENT_COURSE
        FOREIGN KEY (course_id)
        REFERENCES dbo.COURSE(course_id)
);
GO

/* =========================================================
   21. ANNOUNCEMENT READ
   ========================================================= */
CREATE TABLE dbo.ANNOUNCEMENT_READ
(
    read_id INT IDENTITY(1,1) NOT NULL,
    announcement_id INT NOT NULL,
    user_id INT NOT NULL,
    read_at DATETIME NOT NULL CONSTRAINT DF_ANNOUNCEMENT_READ_read_at DEFAULT (GETDATE()),

    CONSTRAINT PK_ANNOUNCEMENT_READ PRIMARY KEY CLUSTERED (read_id),
    CONSTRAINT UQ_ANNOUNCEMENT_READ UNIQUE (announcement_id, user_id),

    CONSTRAINT FK_ANNOUNCEMENT_READ_ANNOUNCEMENT
        FOREIGN KEY (announcement_id)
        REFERENCES dbo.ANNOUNCEMENT(announcement_id),

    CONSTRAINT FK_ANNOUNCEMENT_READ_USER
        FOREIGN KEY (user_id)
        REFERENCES dbo.[USER](user_id)
);
GO

/* =========================================================
   22. ACADEMIC WARNING
   ========================================================= */
CREATE TABLE dbo.ACADEMIC_WARNING
(
    warning_id INT IDENTITY(1,1) NOT NULL,
    student_id INT NOT NULL,
    warning_type VARCHAR(100) NOT NULL,
    warning_message VARCHAR(1000) NOT NULL,
    cgpa DECIMAL(4,2) NULL,
    attendance_percentage DECIMAL(5,2) NULL,
    status VARCHAR(30) NOT NULL CONSTRAINT DF_ACADEMIC_WARNING_status DEFAULT ('Active'),
    created_at DATETIME NOT NULL CONSTRAINT DF_ACADEMIC_WARNING_created_at DEFAULT (GETDATE()),
    resolved_at DATETIME NULL,

    CONSTRAINT PK_ACADEMIC_WARNING PRIMARY KEY CLUSTERED (warning_id),
    CONSTRAINT CK_ACADEMIC_WARNING_cgpa CHECK
        (cgpa IS NULL OR cgpa BETWEEN 0 AND 4.00),
    CONSTRAINT CK_ACADEMIC_WARNING_attendance CHECK
        (attendance_percentage IS NULL OR attendance_percentage BETWEEN 0 AND 100),

    CONSTRAINT FK_ACADEMIC_WARNING_STUDENT
        FOREIGN KEY (student_id)
        REFERENCES dbo.STUDENT(student_id)
);
GO

/* =========================================================
   23. MESSAGE
   ========================================================= */
CREATE TABLE dbo.MESSAGE
(
    message_id INT IDENTITY(1,1) NOT NULL,
    sender_user_id INT NOT NULL,
    receiver_user_id INT NOT NULL,
    subject VARCHAR(250) NULL,
    message_body VARCHAR(MAX) NOT NULL,
    parent_message_id INT NULL,
    is_read BIT NOT NULL CONSTRAINT DF_MESSAGE_is_read DEFAULT (0),
    sent_at DATETIME NOT NULL CONSTRAINT DF_MESSAGE_sent_at DEFAULT (GETDATE()),
    attachment_url VARCHAR(500) NULL,
    message_type VARCHAR(50) NOT NULL CONSTRAINT DF_MESSAGE_message_type DEFAULT ('Direct'),
    deleted_by_sender BIT NOT NULL CONSTRAINT DF_MESSAGE_deleted_sender DEFAULT (0),
    deleted_by_receiver BIT NOT NULL CONSTRAINT DF_MESSAGE_deleted_receiver DEFAULT (0),
    is_deleted BIT NOT NULL CONSTRAINT DF_MESSAGE_is_deleted DEFAULT (0),
    edited_at DATETIME NULL,
    delivered_at DATETIME NULL,
    seen_at DATETIME NULL,

    CONSTRAINT PK_MESSAGE PRIMARY KEY CLUSTERED (message_id),

    CONSTRAINT FK_MESSAGE_SENDER
        FOREIGN KEY (sender_user_id)
        REFERENCES dbo.[USER](user_id),

    CONSTRAINT FK_MESSAGE_RECEIVER
        FOREIGN KEY (receiver_user_id)
        REFERENCES dbo.[USER](user_id),

    CONSTRAINT FK_MESSAGE_PARENT
        FOREIGN KEY (parent_message_id)
        REFERENCES dbo.MESSAGE(message_id)
);
GO

/* =========================================================
   24. NOTIFICATION
   ========================================================= */
CREATE TABLE dbo.NOTIFICATION
(
    notification_id INT IDENTITY(1,1) NOT NULL,
    user_id INT NOT NULL,
    type VARCHAR(50) NOT NULL,
    message VARCHAR(1000) NOT NULL,
    is_read BIT NOT NULL CONSTRAINT DF_NOTIFICATION_is_read DEFAULT (0),
    created_at DATETIME NOT NULL CONSTRAINT DF_NOTIFICATION_created_at DEFAULT (GETDATE()),

    CONSTRAINT PK_NOTIFICATION PRIMARY KEY CLUSTERED (notification_id),

    CONSTRAINT FK_NOTIFICATION_USER
        FOREIGN KEY (user_id)
        REFERENCES dbo.[USER](user_id)
);
GO

/* =========================================================
   25. STUDENT PERFORMANCE LOG
   ========================================================= */
CREATE TABLE dbo.STUDENT_PERFORMANCE_LOG
(
    performance_id INT IDENTITY(1,1) NOT NULL,
    student_id INT NOT NULL,
    semester VARCHAR(30) NOT NULL,
    academic_year VARCHAR(20) NOT NULL,
    gpa DECIMAL(4,2) NOT NULL,
    cgpa DECIMAL(4,2) NOT NULL,
    attendance_percentage DECIMAL(5,2) NOT NULL,
    health_score DECIMAL(5,2) NOT NULL,
    risk_level VARCHAR(30) NOT NULL,
    generated_at DATETIME NOT NULL CONSTRAINT DF_STUDENT_PERFORMANCE_LOG_generated_at DEFAULT (GETDATE()),

    CONSTRAINT PK_STUDENT_PERFORMANCE_LOG PRIMARY KEY CLUSTERED (performance_id),
    CONSTRAINT UQ_STUDENT_PERFORMANCE_LOG UNIQUE (student_id, semester, academic_year),
    CONSTRAINT CK_STUDENT_PERFORMANCE_LOG_gpa CHECK (gpa BETWEEN 0 AND 4.00),
    CONSTRAINT CK_STUDENT_PERFORMANCE_LOG_cgpa CHECK (cgpa BETWEEN 0 AND 4.00),
    CONSTRAINT CK_STUDENT_PERFORMANCE_LOG_attendance CHECK
        (attendance_percentage BETWEEN 0 AND 100),
    CONSTRAINT CK_STUDENT_PERFORMANCE_LOG_health_score CHECK
        (health_score BETWEEN 0 AND 100),

    CONSTRAINT FK_STUDENT_PERFORMANCE_LOG_STUDENT
        FOREIGN KEY (student_id)
        REFERENCES dbo.STUDENT(student_id)
);
GO

/* =========================================================
   26. TRANSACTION LOG
   ========================================================= */
CREATE TABLE dbo.TRANSACTION_LOG
(
    log_id INT IDENTITY(1,1) NOT NULL,
    user_id INT NULL,
    action_type VARCHAR(100) NOT NULL,
    table_name VARCHAR(100) NOT NULL,
    record_id INT NULL,
    description VARCHAR(1000) NULL,
    created_at DATETIME NOT NULL CONSTRAINT DF_TRANSACTION_LOG_created_at DEFAULT (GETDATE()),

    CONSTRAINT PK_TRANSACTION_LOG PRIMARY KEY CLUSTERED (log_id),

    CONSTRAINT FK_TRANSACTION_LOG_USER
        FOREIGN KEY (user_id)
        REFERENCES dbo.[USER](user_id)
);
GO

/* =========================================================
   SUPPORTING INDEXES FOR BETTER PERFORMANCE
   ========================================================= */

CREATE INDEX IX_COURSE_programme_id
ON dbo.COURSE(programme_id);
GO

CREATE INDEX IX_STUDENT_programme_id
ON dbo.STUDENT(programme_id);
GO

CREATE INDEX IX_COURSE_PREREQUISITE_required_course
ON dbo.COURSE_PREREQUISITE(prerequisite_course_id);
GO

CREATE INDEX IX_COURSE_SCHEDULE_course_id
ON dbo.COURSE_SCHEDULE(course_id);
GO

CREATE INDEX IX_COURSE_FEE_calendar_id
ON dbo.COURSE_FEE(calendar_id);
GO

CREATE INDEX IX_ENROLMENT_course_calendar
ON dbo.ENROLMENT(course_id, calendar_id);
GO

CREATE INDEX IX_LECTURER_COURSE_course_id
ON dbo.LECTURER_COURSE(course_id);
GO

CREATE INDEX IX_ASSESSMENT_course_id
ON dbo.ASSESSMENT(course_id);
GO

CREATE INDEX IX_GRADE_assessment_id
ON dbo.GRADE(assessment_id);
GO

CREATE INDEX IX_ATTENDANCE_lecturer_date
ON dbo.ATTENDANCE(lecturer_id, class_date);
GO

CREATE INDEX IX_ENROLMENT_FEE_course_fee_id
ON dbo.ENROLMENT_FEE(course_fee_id);
GO

CREATE INDEX IX_FEE_calendar_id
ON dbo.FEE(calendar_id);
GO

CREATE INDEX IX_PAYMENT_fee_id
ON dbo.PAYMENT(fee_id);
GO

CREATE UNIQUE INDEX UX_PAYMENT_receipt_no
ON dbo.PAYMENT(receipt_no)
WHERE receipt_no IS NOT NULL;
GO

CREATE INDEX IX_PAYMENT_ALLOCATION_enrolment_fee_id
ON dbo.PAYMENT_ALLOCATION(enrolment_fee_id);
GO

CREATE INDEX IX_ANNOUNCEMENT_course_id
ON dbo.ANNOUNCEMENT(course_id);
GO

CREATE INDEX IX_ANNOUNCEMENT_posted_by
ON dbo.ANNOUNCEMENT(posted_by);
GO

CREATE INDEX IX_ACADEMIC_WARNING_student_id
ON dbo.ACADEMIC_WARNING(student_id);
GO

CREATE INDEX IX_MESSAGE_receiver_sent_at
ON dbo.MESSAGE(receiver_user_id, sent_at DESC);
GO

CREATE INDEX IX_MESSAGE_sender_sent_at
ON dbo.MESSAGE(sender_user_id, sent_at DESC);
GO

CREATE INDEX IX_NOTIFICATION_user_read
ON dbo.NOTIFICATION(user_id, is_read);
GO

CREATE INDEX IX_STUDENT_PERFORMANCE_LOG_student_id
ON dbo.STUDENT_PERFORMANCE_LOG(student_id);
GO

CREATE INDEX IX_TRANSACTION_LOG_user_created
ON dbo.TRANSACTION_LOG(user_id, created_at DESC);
GO






SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
ORDER BY TABLE_NAME, ORDINAL_POSITION;



