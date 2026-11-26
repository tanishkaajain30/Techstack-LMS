# Techstack Academy – SQL Learning Management System (MySQL)

## 📌 Project Overview

The **Techstack Academy Learning Management System (LMS)** is a relational database project developed using MySQL. It is designed to manage the complete student journey, from initial enquiry to final placement, along with academic and administrative operations.

The database tracks:

**Enquiry → Counselling → Demo Class → Admission → Batch Allocation → Fees → Tests → Interviews → Placement**

It also manages faculty and staff information, attendance, salary, timetables, online classes, feedback, and student support tickets.

All records used in this project are fictional sample data.

## 🎯 Project Objectives

- Design a structured relational database for an educational institute.
- Manage student admissions, courses, batches, and fee payments.
- Track academic performance, interviews, and placements.
- Maintain faculty and staff operational records.
- Apply SQL queries to extract meaningful business insights.

## 🗄️ Database Structure

The database contains **25 relational tables**, organized into the following modules:

| Module | Tables |
|---|---|
| Student Management | Students, Student_Enquiries, Admission |
| Academic Management | Courses, Batches, Batch_Students, Demo_Class, Tests, Student_Tests, Feedback, Online_Classes |
| Counselling & Support | Counselling, Help_Tickets |
| Placement Management | Companies, Interviews, Placements |
| Faculty Management | Faculty, Faculty_Attendance, Faculty_Timings, Faculty_Salary, Faculty_TimeTable |
| Staff Management | Staff, Staff_Attendance, Staff_Salary |
| Financial Management | Fees |

## 🔑 Database Concepts Implemented

- Primary Keys and Foreign Keys
- One-to-Many and Many-to-Many Relationships
- Composite and Unique Constraints
- NOT NULL and CHECK Constraints
- Referential Integrity
- Cascading Updates and Deletes
- Relational Database Design and Normalization

## 📊 SQL Business Analysis – 24 Queries

The project includes **24 analytical SQL queries** covering different business requirements.

### 1. Student & Admission Analysis
- Overall student and admission summary
- Monthly admission trends
- Admission status distribution
- Students enrolled in multiple courses

### 2. Course Performance Analysis
- Course-wise student enrollment
- Confirmed admissions by course
- Courses with no admissions
- Course-wise enquiry demand

### 3. Batch & Faculty Analysis
- Batch-wise student enrollment
- Batches with fewer than five confirmed students
- Batches without assigned faculty
- Faculty workload analysis

### 4. Financial Analysis
- Total fee collection
- Monthly fee collection trends
- Course-wise revenue analysis
- Student-wise payment history

### 5. Academic & Placement Analysis
- Average test marks by course
- Students scoring below 40 marks
- Company-wise placement analysis
- Overall placement analysis

### 6. Advanced SQL Analysis
- Course-wise revenue ranking using RANK()
- Monthly revenue with running totals and LAG()
- Top three scorers in each course using DENSE_RANK()
- Student-wise fee balance and payment status

## 🛠️ Tools & Technologies

- **Database:** MySQL 8.0+
- **IDE:** MySQL Workbench
- **Language:** SQL

## 📈 Skills Demonstrated

- Relational Database Design
- Database Creation and Management
- SQL Joins and Subqueries
- Aggregate Functions and Grouping
- Common Table Expressions (CTEs)
- Window Functions
- Ranking Functions (RANK and DENSE_RANK)
- Running Totals and LAG()
- Data Analysis and Business Reporting

## 🎓 Project Outcome

This project demonstrates the practical application of SQL in designing and managing a relational database and performing analytical queries to support student management, academic monitoring, financial tracking, faculty operations, and placement reporting.
**Project Type:** SQL Database Management & Data Analysis  
**Domain:** Education / EdTech  
**Database:** Techstack Academy LMS
