-- =====================================================================
--  TECHSTACK ACADEMY - LEARNING MANAGEMENT SYSTEM
-- =====================================================================

DROP DATABASE IF EXISTS Techstack;
CREATE DATABASE Techstack;
USE Techstack;

-- =====================================================================
-- 1. MASTER TABLES (no foreign keys)
-- =====================================================================

CREATE TABLE Students(
    Student_ID INT PRIMARY KEY,
    Student_Name VARCHAR(50) NOT NULL,
    Phone_No VARCHAR(15),
    Email VARCHAR(50) UNIQUE,
    Address VARCHAR(100),
    DOB DATE,
    Gender VARCHAR(10) CHECK (Gender IN ('Male','Female','Other')),
    Registration_Date DATE            
);

CREATE TABLE Staff(
    Staff_ID INT PRIMARY KEY,
    Staff_Name VARCHAR(50) NOT NULL,
    Designation VARCHAR(50) CHECK (Designation IN ('Counsellor','Receptionist','Admin','Help Care','Office Assistant')),
    Phone_No VARCHAR(15),
    Email VARCHAR(50) UNIQUE
);

CREATE TABLE Faculty(
    Faculty_ID INT PRIMARY KEY,
    Faculty_Name VARCHAR(50) NOT NULL,
    Phone_No VARCHAR(15),
    Email VARCHAR(50) UNIQUE,
    Qualification VARCHAR(50)
);

CREATE TABLE Courses(
    Course_ID INT PRIMARY KEY,
    Course_Name VARCHAR(50) NOT NULL UNIQUE,
    Duration VARCHAR(50),
    Fees DECIMAL(10,2) NOT NULL CHECK (Fees > 0)
);

CREATE TABLE Companies(
    Company_ID INT PRIMARY KEY,
    Company_Name VARCHAR(50) NOT NULL,
    Location VARCHAR(50),
    Contact_Person VARCHAR(50)
);

-- =====================================================================
-- 2. BATCHES, ADMISSIONS AND OTHER TRANSACTION TABLES
-- =====================================================================

-- Each batch teaches ONE course with ONE lead faculty
CREATE TABLE Batches(
    Batch_ID   INT PRIMARY KEY,
    Batch_Name VARCHAR(50) NOT NULL,
    Course_ID  INT NOT NULL,
    Faculty_ID INT NOT NULL,
    Start_Date DATE,
    End_Date   DATE,
    CONSTRAINT chk_batch_dates CHECK (End_Date >= Start_Date),
    CONSTRAINT uq_batch_course UNIQUE (Batch_ID, Course_ID),   -- lets Admission verify batch/course match
    FOREIGN KEY (Course_ID)  REFERENCES Courses(Course_ID)  ON UPDATE CASCADE,
    FOREIGN KEY (Faculty_ID) REFERENCES Faculty(Faculty_ID) ON UPDATE CASCADE
);

CREATE TABLE Student_Enquiries(
    Enquiry_ID   INT PRIMARY KEY,
    Student_ID   INT NOT NULL,
    Course_ID    INT NOT NULL,
    Enquiry_Date DATE,
    Source       VARCHAR(50),
    FOREIGN KEY (Student_ID) REFERENCES Students(Student_ID) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (Course_ID)  REFERENCES Courses(Course_ID)   ON UPDATE CASCADE
);

CREATE TABLE Counselling(
    Counselling_ID   INT PRIMARY KEY,
    Student_ID       INT NOT NULL,
    Counsellor_ID    INT NOT NULL,
    Counselling_Date DATE,
    Remarks          VARCHAR(100),
    FOREIGN KEY (Student_ID)    REFERENCES Students(Student_ID) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (Counsellor_ID) REFERENCES Staff(Staff_ID)      ON UPDATE CASCADE
);

CREATE TABLE Demo_Class(
    Demo_ID    INT PRIMARY KEY,
    Student_ID INT NOT NULL,
    Faculty_ID INT NOT NULL,
    Course_ID  INT NOT NULL,
    Demo_Date  DATE,
    Status     VARCHAR(50) CHECK (Status IN ('Attended','Pending','Cancelled')),
    FOREIGN KEY (Student_ID) REFERENCES Students(Student_ID) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (Faculty_ID) REFERENCES Faculty(Faculty_ID)  ON UPDATE CASCADE,
    FOREIGN KEY (Course_ID)  REFERENCES Courses(Course_ID)   ON UPDATE CASCADE
);

-- One admission = one student joining one course 
CREATE TABLE Admission(
    Admission_ID INT PRIMARY KEY,
    Student_ID INT NOT NULL,
    Course_ID INT NOT NULL,
    Batch_ID INT NULL,                
    Admission_Date DATE,
    Admission_Status VARCHAR(50) CHECK (Admission_Status IN ('Confirmed','Pending','Cancelled')),
    UNIQUE (Student_ID, Course_ID),
    FOREIGN KEY (Student_ID) REFERENCES Students(Student_ID) ON UPDATE CASCADE,
    FOREIGN KEY (Course_ID)  REFERENCES Courses(Course_ID)   ON UPDATE CASCADE,
    -- composite FK: the batch MUST belong to the same course as the admission
    FOREIGN KEY (Batch_ID, Course_ID) REFERENCES Batches(Batch_ID, Course_ID) ON UPDATE CASCADE
);

CREATE TABLE Batch_Students(
    BatchStudents_ID INT PRIMARY KEY,
    Batch_ID INT NOT NULL,
    Student_ID INT NOT NULL,
    UNIQUE (Batch_ID, Student_ID),
    FOREIGN KEY (Batch_ID) REFERENCES Batches(Batch_ID)    ON UPDATE CASCADE,
    FOREIGN KEY (Student_ID) REFERENCES Students(Student_ID) ON UPDATE CASCADE
);

-- Fee payments: one admission can have many installments
CREATE TABLE Fees(
    Fee_ID INT PRIMARY KEY,
    Admission_ID INT NOT NULL,
    Amount DECIMAL(10,2) NOT NULL CHECK (Amount > 0),
    Payment_Date DATE,
    Payment_Mode VARCHAR(50) CHECK (Payment_Mode IN ('UPI','Card','Cash','Net Banking')),
    FOREIGN KEY (Admission_ID) REFERENCES Admission(Admission_ID) ON UPDATE CASCADE
);

CREATE TABLE Feedback(
    Feedback_ID   INT PRIMARY KEY,
    Student_ID    INT NOT NULL,
    Rating        INT CHECK (Rating BETWEEN 1 AND 5),
    Comments      VARCHAR(100),
    Feedback_Date DATE,
    FOREIGN KEY (Student_ID) REFERENCES Students(Student_ID) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE Tests(
    Test_ID INT PRIMARY KEY,
    Test_Name VARCHAR(50),
    Course_ID INT NOT NULL,
    FOREIGN KEY (Course_ID) REFERENCES Courses(Course_ID) ON UPDATE CASCADE
);

CREATE TABLE Student_Tests(
    StudentTest_ID INT PRIMARY KEY,
    Student_ID INT NOT NULL,
    Test_ID INT NOT NULL,
    Marks INT CHECK (Marks BETWEEN 0 AND 100),
    UNIQUE (Student_ID, Test_ID),
    FOREIGN KEY (Student_ID) REFERENCES Students(Student_ID) ON UPDATE CASCADE,
    FOREIGN KEY (Test_ID)    REFERENCES Tests(Test_ID)       ON UPDATE CASCADE
);

CREATE TABLE Online_Classes(
    OnlineClass_ID INT PRIMARY KEY,
    Batch_ID INT NOT NULL,
    Class_Date DATE,
    Meet_Link VARCHAR(100),
    Platform VARCHAR(50) CHECK (Platform IN ('Google Meet','Zoom','Teams')),
    FOREIGN KEY (Batch_ID) REFERENCES Batches(Batch_ID) ON UPDATE CASCADE
);

CREATE TABLE Interviews(
    Interview_ID INT PRIMARY KEY,
    Student_ID INT NOT NULL,
    Company_ID INT NOT NULL,
    Interview_Date DATE,
    Status VARCHAR(50) CHECK (Status IN ('Selected','Pending','Rejected')),
    FOREIGN KEY (Student_ID) REFERENCES Students(Student_ID)  ON UPDATE CASCADE,
    FOREIGN KEY (Company_ID) REFERENCES Companies(Company_ID) ON UPDATE CASCADE
);

CREATE TABLE Placements(
    Placements_ID INT PRIMARY KEY,
    Student_ID  INT NOT NULL,
    Company_ID  INT NOT NULL,
    Package_LPA DECIMAL(5,2) NOT NULL CHECK (Package_LPA > 0),
    Joining_Date DATE,
    UNIQUE (Student_ID, Company_ID),
    FOREIGN KEY (Student_ID) REFERENCES Students(Student_ID)  ON UPDATE CASCADE,
    FOREIGN KEY (Company_ID) REFERENCES Companies(Company_ID) ON UPDATE CASCADE
);

CREATE TABLE Help_Tickets(
    Ticket_ID INT PRIMARY KEY,
    Student_ID INT NOT NULL,
    Issue VARCHAR(100),
    Status VARCHAR(50) CHECK (Status IN ('Open','In Progress','Closed')),
    Created_Date DATE,
    FOREIGN KEY (Student_ID) REFERENCES Students(Student_ID) ON DELETE CASCADE ON UPDATE CASCADE
);

-- =====================================================================
-- 3. FACULTY AND STAFF OPERATIONS
-- =====================================================================

CREATE TABLE Faculty_Attendance(
    Attendance_ID INT PRIMARY KEY,
    Faculty_ID INT NOT NULL,
    Attendance_Date DATE,
    Status VARCHAR(50) CHECK (Status IN ('Present','Absent','Leave')),
    UNIQUE (Faculty_ID, Attendance_Date),
    FOREIGN KEY (Faculty_ID) REFERENCES Faculty(Faculty_ID) ON UPDATE CASCADE
);

CREATE TABLE Faculty_Timings(
    Timing_ID  INT PRIMARY KEY,
    Faculty_ID INT NOT NULL,
    Start_Time TIME,
    End_Time TIME,
    CHECK (End_Time > Start_Time),
    FOREIGN KEY (Faculty_ID) REFERENCES Faculty(Faculty_ID) ON UPDATE CASCADE
);

CREATE TABLE Faculty_TimeTable(
    TimeTable_ID INT PRIMARY KEY,
    Faculty_ID INT NOT NULL,
    Batch_ID INT NOT NULL,
    Day_Name VARCHAR(20) CHECK (Day_Name IN ('Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday')),
    Time_Slot TIME,
    CONSTRAINT uq_faculty_batch_day_time UNIQUE (Faculty_ID, Batch_ID, Day_Name, Time_Slot),
    FOREIGN KEY (Faculty_ID) REFERENCES Faculty(Faculty_ID) ON UPDATE CASCADE,
    FOREIGN KEY (Batch_ID)   REFERENCES Batches(Batch_ID)   ON UPDATE CASCADE
);

-- Salary_Month stores the 1st of the month (e.g. 2026-10-01) so month AND year are known
CREATE TABLE Faculty_Salary(
    Salary_ID INT PRIMARY KEY,
    Faculty_ID INT NOT NULL,
    Salary_Month DATE NOT NULL,
    Amount DECIMAL(10,2) NOT NULL CHECK (Amount > 0),
    UNIQUE (Faculty_ID, Salary_Month),
    FOREIGN KEY (Faculty_ID) REFERENCES Faculty(Faculty_ID) ON UPDATE CASCADE
);

CREATE TABLE Staff_Attendance(
    Attendance_ID INT PRIMARY KEY,
    Staff_ID INT NOT NULL,
    Attendance_Date DATE,
    Status VARCHAR(50) CHECK (Status IN ('Present','Absent','Leave')),
    UNIQUE (Staff_ID, Attendance_Date),
    FOREIGN KEY (Staff_ID) REFERENCES Staff(Staff_ID) ON UPDATE CASCADE
);

CREATE TABLE Staff_Salary(
    Salary_ID INT PRIMARY KEY,
    Staff_ID INT NOT NULL,
    Salary_Month DATE NOT NULL,
    Amount DECIMAL(10,2) NOT NULL CHECK (Amount > 0),
    UNIQUE (Staff_ID, Salary_Month),
    FOREIGN KEY (Staff_ID) REFERENCES Staff(Staff_ID) ON UPDATE CASCADE
);

-- =====================================================================
-- 4. DATA INSERTION
-- =====================================================================

INSERT INTO Students VALUES
(101,'Tanishka','9876543120','tanishka@gmail.com','Delhi','2004-10-30','Female','2026-05-20'),
(102,'Aman','8907654490','aman123@gmail.com','Noida','2004-06-30','Male','2026-07-15'),
(103,'Priya','8799091230','priya231@gmail.com','Delhi','2004-05-02','Female','2026-03-10'),
(104,'Priyanka','7890347891','priyanka987@gmail.com','Gurgaon','2003-09-10','Female','2026-06-01'),
(105,'Krish','9088234501','krish123@gmail.com','Noida','2004-05-25','Male','2026-04-01'),
(106,'Muskan','8800123901','muskan980@gmail.com','Gurgaon','2003-11-14','Female','2026-02-05'),
(107,'Kavya','8331299045','kavya980@gmail.com','Ghaziabad','2004-09-10','Female','2026-06-01'),
(108,'Parth','9900135556','parth123@gmail.com','Noida','2005-10-03','Male','2026-06-25'),
(109,'Vaibhav','9870446771','vaibhav1234@gmail.com','Delhi','2004-12-01','Male','2026-09-08'),
(110,'Nitya','7809558901','nitya678@gmail.com','Gurgaon','2004-03-22','Female','2026-07-02');

INSERT INTO Staff VALUES
(201,'Namita','Counsellor','8970998723','namita@techstack.com'),
(202,'Priyesh','Admin','9800231456','priyesh123@techstack.com'),
(203,'Kavita','Receptionist','7890034540','kavita@techstack.com'),
(204,'Raman','Help Care','9800346781','raman@techstack.com'),
(205,'Archana','Office Assistant','8900123489','archana@techstack.com'),
(206,'Preksha','Admin','9021335677','preksha12@techstack.com'),
(207,'Aditi','Counsellor','7890021356','aditi@techstack.com'),
(208,'Ram','Help Care','9870067889','ram@techstack.com'),
(209,'Krishna','Counsellor','9807891355','krishna@techstack.com'),
(210,'Samiksha','Receptionist','7833120098','samiksha@techstack.com');

INSERT INTO Faculty VALUES
(301,'Ritika','8900345678','ritika@techstack.com','B.Tech'),
(302,'Anamika','8900456671','anamika@techstack.com','MCA'),
(303,'Yuvraj','7801134789','yuvraj@techstack.com','B.Tech'),
(304,'Akash','9800234567','akash@techstack.com','M.Sc'),
(305,'Kavita','7800566781','kavita@techstack.com','MCA'),
(306,'Vaibhav','9800667810','vaibhav@techstack.com','B.Tech'),
(307,'Tanish','8900222341','tanish@techstack.com','MBA'),
(308,'Ananya','9800033441','ananya@techstack.com','BCA'),
(309,'Rashika','9990021113','rashika@techstack.com','MBA'),
(310,'Arjun','9900336671','arjun@techstack.com','M.Sc');

INSERT INTO Courses VALUES
(401,'Data Analytics','6 Months',35000),
(402,'Data Science','1 Year',60000),
(403,'AI','6 Months',55000),
(404,'Digital Marketing','8 Months',60000),
(405,'Python','2 Months',25000),
(406,'Power BI','2 Months',20000),
(407,'Advance Excel','2 Months',10000),
(408,'Java','3 Months',30000),
(409,'SQL','3 Months',20000),
(410,'AI Basics','3 Months',25000),
(411,'Machine Learning','6 Months',45000);

INSERT INTO Companies VALUES
(601,'Deloitte','Gurgaon','Rashmika Singh'),
(602,'TCS','Noida','Kushagra Shrivastava'),
(603,'Infosys','Delhi','Rohit Singh'),
(604,'HCL Technologies','Hyderabad','Vivek Aggarwal'),
(605,'Wipro','Chennai','Swati Sachdeva'),
(606,'Tech Mahindra','Bengaluru','Rashmika Singh'),
(607,'Capgemini','Gurgaon','Vikas Sharma'),
(608,'Genpact','Pune','Dilip Joshi'),
(609,'IBM','Noida','Anuj Dagar'),
(610,'Accenture','Bengaluru','Anshika Singh');

-- Batch -> (course, faculty). Batch name matches its course.
INSERT INTO Batches VALUES
(501,'Python-Morning',405,301,'2026-06-01','2026-08-01'),
(502,'DA-Morning',401,302,'2026-07-01','2027-01-01'),
(503,'SQL-Evening',409,303,'2026-05-04','2026-08-04'),
(504,'Python-Evening',405,304,'2026-09-01','2026-11-01'),
(505,'Data Science-Morning',402,305,'2026-08-01','2027-08-01'),
(506,'Power BI-Morning',406,306,'2026-09-06','2026-11-06'),
(507,'SQL-Morning',409,307,'2026-03-01','2026-06-01'),
(508,'Data Science-Evening',402,308,'2026-08-01','2027-08-01'),
(509,'Java-Morning',408,309,'2026-09-06','2026-12-06'),
(510,'Digital Marketing-Morning',404,310,'2026-03-01','2026-11-01');

-- Lead -> counselling -> demo -> admission -> fee
INSERT INTO Student_Enquiries VALUES
(1,101,401,'2026-05-20','Instagram'),
(2,102,406,'2026-07-15','Google'),
(3,103,409,'2026-03-10','YouTube'),
(4,104,411,'2026-06-01','Google'),
(5,105,405,'2026-04-01','Reference'),
(6,106,409,'2026-02-05','YouTube'),
(7,107,405,'2026-06-01','Instagram'),
(8,108,401,'2026-06-25','Reference'),
(9,109,403,'2026-09-08','Google'),
(10,110,406,'2026-07-02','Instagram');

INSERT INTO Counselling VALUES
(1,101,201,'2026-05-22','Interested in Data Analytics'),
(2,102,207,'2026-07-18','Interested in Power BI'),
(3,103,209,'2026-03-12','Interested in SQL'),
(4,104,201,'2026-06-05','Asked for fee details'),
(5,105,207,'2026-04-05','Looking for certification'),
(6,106,209,'2026-02-08','Interested in SQL'),
(7,107,201,'2026-06-05','Will join next month'),
(8,108,207,'2026-06-27','Interested in Data Analytics'),
(9,109,209,'2026-09-10','Demo class required'),
(10,110,201,'2026-07-05','Interested in Power BI');

-- Demo is taken by the faculty who teaches that student's batch
INSERT INTO Demo_Class VALUES
(1,101,302,401,'2026-05-25','Attended'),
(2,102,306,406,'2026-07-22','Attended'),
(3,103,303,409,'2026-03-15','Attended'),
(4,104,304,411,'2026-06-12','Attended'),
(5,105,301,405,'2026-04-10','Attended'),
(6,106,307,409,'2026-02-12','Attended'),
(7,107,304,405,'2026-06-10','Attended'),
(8,108,302,401,'2026-06-30','Attended'),
(9,109,309,403,'2026-09-14','Attended'),
(10,110,306,406,'2026-07-10','Attended');

INSERT INTO Admission VALUES
(1,101,401,502,'2026-06-10','Confirmed'),
(2,102,406,506,'2026-08-10','Confirmed'),
(3,103,409,503,'2026-04-12','Confirmed'),
(4,104,411,NULL,'2026-06-15','Pending'),
(5,105,405,501,'2026-05-20','Confirmed'),
(6,106,409,507,'2026-02-20','Confirmed'),
(7,107,405,504,'2026-07-10','Confirmed'),
(8,108,401,502,'2026-07-15','Confirmed'),
(9,109,403,NULL,'2026-09-20','Confirmed'),
(10,110,406,NULL,'2026-08-12','Cancelled');

-- Only students with an assigned batch
INSERT INTO Batch_Students VALUES
(1,502,101),
(2,506,102),
(3,503,103),
(4,501,105),
(5,507,106),
(6,504,107),
(7,502,108);

-- Installments are allowed. Students 101-103 and 105-108 have paid their course fee in full;
-- 109 has 35,000 still due; 104 (pending) and 110 (cancelled) only paid a 5,000 booking amount
INSERT INTO Fees VALUES
(1,1,35000,'2026-06-10','UPI'),
(2,2,10000,'2026-08-10','Card'),
(3,2,10000,'2026-09-10','Card'),
(4,3,10000,'2026-04-12','Cash'),
(5,3,10000,'2026-05-10','Cash'),
(6,4,5000,'2026-06-15','UPI'),
(7,5,25000,'2026-05-20','Card'),
(8,6,20000,'2026-02-20','Cash'),
(9,7,10000,'2026-07-10','UPI'),
(10,7,15000,'2026-08-20','Card'),
(11,8,20000,'2026-07-15','Card'),
(12,8,15000,'2026-08-20','Card'),
(13,9,20000,'2026-09-20','Cash'),
(14,10,5000,'2026-08-12','UPI');

INSERT INTO Feedback VALUES
(1,101,5,'Excellent','2026-10-11'),
(2,102,3,'Good','2026-10-12'),
(3,103,5,'Nice','2026-08-05'),
(4,105,5,'Nice Session','2026-08-03'),
(5,106,3,'Good','2026-06-02'),
(6,107,5,'Excellent','2026-10-17'),
(7,108,3,'Average','2026-10-18');

INSERT INTO Tests VALUES
(1,'Data Analytics Test',401),
(2,'Data Science Test',402),
(3,'AI Test',403),
(4,'Digital Marketing Test',404),
(5,'Python Test',405),
(6,'Power BI Test',406),
(7,'Advance Excel Test',407),
(8,'Java Test',408),
(9,'SQL Test',409),
(10,'AI Basics Test',410),
(11,'Machine Learning Test',411);

-- Each student sits the test of the course they are enrolled in
INSERT INTO Student_Tests VALUES
(1,101,1,85),
(2,102,6,95),
(3,103,9,75),
(4,105,5,85),
(5,106,9,67),
(6,107,5,60),
(7,108,1,59);

INSERT INTO Online_Classes VALUES
(1,501,'2026-06-01','https://meet.google.com/ts-py-0601','Google Meet'),
(2,502,'2026-07-01','https://zoom.us/j/5020701001','Zoom'),
(3,503,'2026-05-04','https://teams.microsoft.com/l/meetup/sql0504','Teams'),
(4,504,'2026-09-01','https://meet.google.com/ts-py-0901','Google Meet'),
(5,505,'2026-08-01','https://zoom.us/j/5050801002','Zoom'),
(6,506,'2026-09-06','https://teams.microsoft.com/l/meetup/pbi0906','Teams'),
(7,507,'2026-03-01','https://meet.google.com/ts-sql-0301','Google Meet'),
(8,508,'2026-08-01','https://zoom.us/j/5080801003','Zoom'),
(9,509,'2026-09-06','https://teams.microsoft.com/l/meetup/java0906','Teams'),
(10,510,'2026-03-01','https://meet.google.com/ts-dm-0301','Google Meet');

-- Interviews only for students who joined a batch
INSERT INTO Interviews VALUES
(1,101,601,'2026-11-12','Selected'),
(2,102,602,'2026-11-20','Pending'),
(3,103,603,'2026-09-12','Selected'),
(4,105,605,'2026-09-14','Rejected'),
(5,105,610,'2026-11-23','Pending'),
(6,106,606,'2026-07-15','Selected'),
(7,107,607,'2026-11-18','Pending'),
(8,108,608,'2026-11-14','Selected');

-- One placement per 'Selected' interview; joining date after the interview
INSERT INTO Placements VALUES
(1,101,601,5.00,'2027-01-15'),
(2,103,603,6.00,'2026-10-15'),
(3,106,606,4.50,'2026-08-20'),
(4,108,608,3.50,'2027-01-20');

-- Tickets raised after the student's admission
INSERT INTO Help_Tickets VALUES
(1,101,'Fee Receipt Required','Open','2026-07-02'),
(2,102,'Batch Change Request','Open','2026-09-08'),
(3,103,'Login Issue','Closed','2026-05-06'),
(4,104,'Admission Status Query','Open','2026-06-18'),
(5,105,'Class Recording Needed','Closed','2026-06-15'),
(6,106,'Certificate Query','Closed','2026-06-10'),
(7,107,'Placement Support Query','In Progress','2026-11-03'),
(8,108,'Exam Schedule Query','Open','2026-08-10'),
(9,109,'Batch Allocation Query','In Progress','2026-10-05'),
(10,110,'Refund Query','Open','2026-08-20');

INSERT INTO Faculty_Attendance VALUES
(1,301,'2026-03-02','Present'),
(2,302,'2026-03-02','Present'),
(3,303,'2026-03-02','Absent'),
(4,304,'2026-03-02','Present'),
(5,305,'2026-03-02','Present'),
(6,306,'2026-03-02','Leave'),
(7,307,'2026-03-02','Present'),
(8,308,'2026-03-02','Present'),
(9,309,'2026-03-02','Present'),
(10,310,'2026-03-02','Absent');

INSERT INTO Faculty_Timings VALUES
(1,301,'09:00','17:00'),
(2,302,'10:00','18:00'),
(3,303,'09:30','17:30'),
(4,304,'11:00','19:00'),
(5,305,'09:00','17:00'),
(6,306,'10:00','18:00'),
(7,307,'09:00','17:00'),
(8,308,'11:00','19:00'),
(9,309,'10:00','18:00'),
(10,310,'09:30','17:30');

-- Faculty/batch pairs match Batches.Faculty_ID; every slot is inside the faculty's working hours;
-- Evening batches (503, 504, 508) now run in the evening
INSERT INTO Faculty_TimeTable VALUES
(1,301,501,'Monday','09:00'),
(2,302,502,'Tuesday','10:00'),
(3,303,503,'Wednesday','16:30'),
(4,304,504,'Thursday','17:00'),
(5,305,505,'Friday','09:00'),
(6,306,506,'Saturday','10:00'),
(7,307,507,'Monday','11:00'),
(8,308,508,'Tuesday','17:00'),
(9,309,509,'Wednesday','10:00'),
(10,310,510,'Thursday','10:00');

INSERT INTO Faculty_Salary VALUES
(1,301,'2026-10-01',65000),(2,301,'2026-11-01',65000),
(3,302,'2026-10-01',45000),(4,302,'2026-11-01',45000),
(5,303,'2026-10-01',55000),(6,303,'2026-11-01',55000),
(7,304,'2026-10-01',40000),(8,304,'2026-11-01',40000),
(9,305,'2026-10-01',60000),(10,305,'2026-11-01',60000),
(11,306,'2026-10-01',35000),(12,306,'2026-11-01',35000),
(13,307,'2026-10-01',45000),(14,307,'2026-11-01',45000),
(15,308,'2026-10-01',35000),(16,308,'2026-11-01',35000),
(17,309,'2026-10-01',55000),(18,309,'2026-11-01',55000),
(19,310,'2026-10-01',75000),(20,310,'2026-11-01',75000);

INSERT INTO Staff_Salary VALUES
(1,201,'2026-10-01',25000),(2,201,'2026-11-01',25000),
(3,202,'2026-10-01',20000),(4,202,'2026-11-01',20000),
(5,203,'2026-10-01',24000),(6,203,'2026-11-01',24000),
(7,204,'2026-10-01',15000),(8,204,'2026-11-01',15000),
(9,205,'2026-10-01',20000),(10,205,'2026-11-01',20000),
(11,206,'2026-10-01',25000),(12,206,'2026-11-01',25000),
(13,207,'2026-10-01',15000),(14,207,'2026-11-01',15000),
(15,208,'2026-10-01',20000),(16,208,'2026-11-01',20000),
(17,209,'2026-10-01',25000),(18,209,'2026-11-01',25000),
(19,210,'2026-10-01',22000),(20,210,'2026-11-01',22000);

INSERT INTO Staff_Attendance VALUES
(1,201,'2026-06-01','Present'),
(2,202,'2026-06-01','Present'),
(3,203,'2026-06-01','Absent'),
(4,204,'2026-06-01','Present'),
(5,205,'2026-06-01','Present'),
(6,206,'2026-06-01','Absent'),
(7,207,'2026-06-01','Present'),
(8,208,'2026-06-01','Present'),
(9,209,'2026-06-01','Absent'),
(10,210,'2026-06-01','Present');
