-- =====================================================================
--  TECHSTACK LMS - ANALYTICAL QUERIES
-- =====================================================================
USE Techstack;


-- ---------------------------------------------------------------------
-- Q1. Overall Student and Admission Summary
-- ---------------------------------------------------------------------
SELECT
	(SELECT COUNT(*) FROM Students) AS Total_Students,
    COUNT(*) AS Total_Admissions,
    SUM(Admission_Status = 'Confirmed') AS Confirmed_Admissions,
    SUM(Admission_Status = 'Pending') AS Pending_Admissions,
    SUM(Admission_Status = 'Cancelled') AS Cancelled_Admissions
FROM Admission;

-- ---------------------------------------------------------------------
-- Q2. Monthly Admission Trend
-- ---------------------------------------------------------------------
SELECT 
	YEAR(Admission_Date) AS Admission_Year,
    MONTH(Admission_Date) AS Admission_Month,
    COUNT(*) AS Total_Admissions
FROM Admission
GROUP BY YEAR(Admission_Date), MONTH(Admission_Date)
ORDER BY Admission_Year, Admission_Month;

-- ---------------------------------------------------------------------
-- Q3. Admission Status Distribution
-- ---------------------------------------------------------------------
SELECT
	Admission_Status,
    COUNT(*) AS Total_Admissions,
    ROUND(
		COUNT(*) * 100.0 / (SELECT COUNT(*) FROM Admission),2
	) AS Percentage
FROM Admission
GROUP BY Admission_Status;

-- ---------------------------------------------------------------------
-- Q4. Students enrolled in multiple courses
-- ---------------------------------------------------------------------
SELECT
	s.Student_ID,
    s.Student_Name,
    COUNT(a.Admission_ID) AS Total_Admissions
FROM Students s
JOIN Admission a
ON s.Student_ID = a.Student_ID
GROUP BY s.Student_ID, s.Student_Name
HAVING COUNT(a.Admission_ID) > 1
ORDER BY Total_Admissions DESC;   -- returns no rows = data is healthy

-- ---------------------------------------------------------------------
-- Q5. Course-wise enrollment
-- ---------------------------------------------------------------------
SELECT 
	c.Course_ID,
    c.Course_Name,
    COUNT(a.Admission_ID) AS Total_Admissions
FROM Courses c
LEFT JOIN Admission a
ON c.Course_ID = a.Course_ID
GROUP BY c.Course_ID, c.Course_Name
ORDER BY Total_Admissions DESC;

-- ---------------------------------------------------------------------
-- Q6. Course-wise confirmed enrollment
-- ---------------------------------------------------------------------
SELECT 
    c.Course_Name,
    COUNT(a.Admission_ID) AS Confirmed_Students
FROM Courses c
LEFT JOIN Admission a
ON c.Course_ID = a.Course_ID
AND a.Admission_Status = 'Confirmed'
GROUP BY c.Course_ID, c.Course_Name
ORDER BY Confirmed_Students DESC;

-- ---------------------------------------------------------------------
-- Q7. Courses with no admissions
-- ---------------------------------------------------------------------
SELECT 
	c.Course_ID,
    c.Course_Name
FROM Courses c
LEFT JOIN Admission a
ON c.Course_ID = a.Course_ID
WHERE a.Admission_ID IS NULL
ORDER BY Course_ID;

-- ---------------------------------------------------------------------
-- Q8. Course-wise enquiry demand
-- ---------------------------------------------------------------------
SELECT 
	c.Course_ID,
    c.Course_Name,
    COUNT(e.Enquiry_ID) AS Total_Enquiries
FROM Courses c
LEFT JOIN Student_Enquiries e
ON c.Course_ID = e.Course_ID
GROUP BY c.Course_ID, c.Course_Name
ORDER BY Total_Enquiries DESC;

-- ---------------------------------------------------------------------
-- Q9.Courses that have enquiries but no confirmed admissions
-- ---------------------------------------------------------------------
SELECT
	c.Course_ID,
    c.Course_Name,
    COUNT(DISTINCT e.Enquiry_ID) AS Total_Enquiries
FROM Courses c
JOIN Student_Enquiries e
ON c.Course_ID = e.Course_ID
LEFT JOIN Admission a
ON c.Course_ID = a.Course_ID
AND a.Admission_Status = 'Confirmed'
WHERE a.Admission_ID IS NULL
GROUP BY c.Course_ID, c.Course_Name;

-- ---------------------------------------------------------------------
-- Q10. Batch-wise student enrollment
-- ---------------------------------------------------------------------
SELECT
	b.Batch_ID,
    b.Batch_Name,
    c.Course_Name,
	COUNT(a.Admission_ID) AS Total_Students
FROM Batches b
JOIN Courses c
ON b.Course_ID = c.Course_ID
JOIN Admission a
ON b.Batch_ID = a.Batch_ID
AND a.Admission_Status = 'Confirmed'
GROUP BY b.Batch_ID, b.Batch_Name, c.Course_Name
ORDER BY Total_Students DESC;

-- ---------------------------------------------------------------------
-- Q11. Batches without an assigned faculty member 
-- ---------------------------------------------------------------------
SELECT
	Batch_ID,
    Batch_Name
FROM Batches
WHERE Faculty_ID IS NULL;   -- returns no rows = data is healthy

-- ---------------------------------------------------------------------
-- Q12. Faculty workload
-- ---------------------------------------------------------------------
SELECT 
	f.Faculty_ID,
    f.Faculty_Name,
    COUNT(DISTINCT b.Batch_ID) AS Total_Batches,
    COUNT(DISTINCT a.Admission_ID) AS Total_Students
FROM Faculty f
LEFT JOIN Batches b
ON f.Faculty_ID = b.Faculty_ID
LEFT JOIN Admission a
ON b.Batch_ID = a.Batch_ID
AND a.Admission_Status = 'Confirmed'
GROUP BY f.Faculty_ID, f.Faculty_Name
ORDER BY Total_Students DESC;

-- ---------------------------------------------------------------------
-- Q13. Total fee collection
-- ---------------------------------------------------------------------
SELECT 
	SUM(Amount) AS Total_Received
FROM Fees;

-- ---------------------------------------------------------------------
-- Q14. Monthly fee collection
-- ---------------------------------------------------------------------
SELECT 
	YEAR(Payment_Date) AS  Payment_Year,
    MONTH(Payment_Date) AS Payment_Month,
    SUM(Amount) AS Monthly_Revenue
FROM Fees
GROUP BY YEAR(Payment_Date), MONTH(Payment_Date)
ORDER BY Payment_Year, Payment_Month;

-- ---------------------------------------------------------------------
-- Q15. Course-wise fee collection
-- ---------------------------------------------------------------------
SELECT
	c.Course_ID,
	c.Course_Name,
    SUM(f.Amount) AS Total_Fee_Collected
FROM Fees f
JOIN Admission a
ON f.Admission_ID = a.Admission_ID
JOIN Courses c
ON a.Course_ID = c.Course_ID
GROUP BY c.Course_ID, c.Course_Name
ORDER BY Total_Fee_Collected DESC;

-- ---------------------------------------------------------------------
-- Q16. Student-wise payment history
-- ---------------------------------------------------------------------
SELECT
	s.Student_ID,
    s.Student_Name,
    a.Admission_ID,
    c.Course_Name,
    SUM(f.Amount) AS Total_Paid
FROM Students s
JOIN Admission a
ON s.Student_ID = a.Student_ID
JOIN Courses c
ON a.Course_ID = c.Course_ID
JOIN Fees f
ON a.Admission_ID = f.Admission_ID
GROUP BY 
	s.Student_ID,
    s.Student_Name,
    a.Admission_ID,
    c.Course_Name
ORDER BY Total_Paid DESC;

-- ---------------------------------------------------------------------
-- Q17. Average marks by course
-- ---------------------------------------------------------------------
SELECT
	c.Course_ID,
    c.Course_Name,
    ROUND(AVG(st.Marks),2) AS Average_Marks,
    MAX(st.Marks) AS Highest_Marks,
    MIN(st.Marks) AS Lowest_Marks,
    COUNT(st.StudentTest_ID) AS Total_Test_Attempts
FROM Courses c
JOIN Tests t
ON c.Course_ID = t.Course_ID
JOIN Student_Tests st
ON t.Test_ID = st.Test_ID
GROUP BY c.Course_ID, c.Course_Name
ORDER BY Average_Marks DESC;

-- ---------------------------------------------------------------------
-- Q18. Students who scored below 40
-- ---------------------------------------------------------------------
SELECT 
	s.Student_ID,
    s.Student_Name,
    t.Test_Name,
    st.Marks
FROM Student_Tests st
JOIN Students s
ON st.Student_ID = s.Student_ID
JOIN Tests t
ON st.Test_ID = t.Test_ID
WHERE st.Marks < 40
ORDER BY st.Marks;   -- returns no rows = data is healthy

-- ---------------------------------------------------------------------
-- Q19. Company-wise placements
-- ---------------------------------------------------------------------
SELECT 
	c.Company_ID,
	c.Company_Name,
    COUNT(DISTINCT p.Student_ID) AS Total_Placed_Students
FROM Companies c
LEFT JOIN Placements p
ON c.Company_ID = p.Company_ID
GROUP BY c.Company_ID, c.Company_Name
ORDER BY Total_Placed_Students DESC;

-- ---------------------------------------------------------------------
-- Q20. Overall placement count and placement rate
-- ---------------------------------------------------------------------
SELECT
    COUNT(DISTINCT a.Student_ID) AS Total_Confirmed_Students,
	COUNT(DISTINCT p.Student_ID) AS Total_Placed_Students,
    ROUND(
		COUNT(DISTINCT p.Student_ID) * 100.0 / 
		NULLIF(COUNT(DISTINCT a.Student_ID), 0),
		2
	) AS Placement_Rate
FROM Admission a
LEFT JOIN Placements p
ON a.Student_ID = p.Student_ID
WHERE a.Admission_Status = 'Confirmed'
AND a.Batch_ID IS NOT NULL;

-- ---------------------------------------------------------------------
-- Q21. Course-wise revenue ranking (cancelled admissions excluded)
-- ---------------------------------------------------------------------
WITH course_Revenue AS (
    SELECT
        c.Course_ID,
        c.Course_Name,
        COUNT(DISTINCT a.Admission_ID) AS Total_Admissions,
        SUM(f.Amount) AS Total_Revenue
    FROM Fees f
    JOIN Admission a
        ON f.Admission_ID = a.Admission_ID
    JOIN Courses c
        ON a.Course_ID = c.Course_ID
    WHERE a.Admission_Status <> 'Cancelled'
    GROUP BY c.Course_ID, c.Course_Name
)
SELECT
    RANK() OVER(ORDER BY Total_Revenue DESC) AS Revenue_Rank,
    Course_ID,
    Course_Name,
    Total_Admissions,
    Total_Revenue
FROM course_Revenue
ORDER BY Revenue_Rank;

-- ---------------------------------------------------------------------
-- Q22. Monthly revenue with running total and month-over-month change
-- ---------------------------------------------------------------------
WITH monthly_revenue AS (
	SELECT
		DATE_FORMAT(f.Payment_Date, '%Y-%m') AS Payment_Month,
        SUM(f.Amount) AS Monthly_Revenue
	FROM Fees f
    JOIN Admission a
    ON f.Admission_ID = a.Admission_ID
    WHERE a.Admission_Status <> 'Cancelled'
    GROUP BY DATE_FORMAT(f.Payment_Date, '%Y-%m') 
)
SELECT
	Payment_Month,
    Monthly_Revenue,
    SUM(Monthly_Revenue) OVER(ORDER BY Payment_Month) AS Running_Total,
    Monthly_Revenue - LAG(Monthly_Revenue) OVER(ORDER BY Payment_Month) AS Change_vs_Previous_Month
FROM monthly_revenue
ORDER BY Payment_Month;

-- ---------------------------------------------------------------------
-- Q23. Top 3 scorers in each course
-- ---------------------------------------------------------------------
SELECT
    Course_Name,
    Student_Name,
    Marks,
    Rank_In_Course
FROM (
	SELECT
		c.Course_Name,
        s.Student_Name,
        st.Marks,
        DENSE_RANK() OVER(PARTITION BY c.Course_ID ORDER BY st.Marks DESC) AS Rank_In_Course
	FROM Student_Tests st
    JOIN Tests t
    ON st.Test_ID = t.Test_ID
    JOIN Courses c
    ON t.Course_ID = c.Course_ID
    JOIN Students s
    ON st.Student_ID = s.Student_ID
) ranked
WHERE 	Rank_In_Course <= 3
ORDER BY Course_Name, Rank_In_Course;

-- ---------------------------------------------------------------------
-- Q24. Fee balance per student (paid vs due)
-- ---------------------------------------------------------------------
WITH paid AS (
	SELECT
		Admission_ID,
        SUM(Amount) AS Total_Paid 
	FROM Fees
    GROUP BY Admission_ID
)
SELECT
    s.Student_Name,
    c.Course_Name,
    a.Admission_Status,
    c.Fees AS Course_Fee,
    COALESCE(p.Total_Paid, 0) AS Total_Paid,

    CASE
        WHEN a.Admission_Status = 'Cancelled' THEN 0
        ELSE GREATEST(
            c.Fees - COALESCE(p.Total_Paid, 0), 0
        )
    END AS Balance_Due,
    
    CASE
        WHEN a.Admission_Status = 'Cancelled' THEN 'Cancelled'
        WHEN COALESCE(p.Total_Paid, 0) = 0 THEN 'Not Paid'
        WHEN COALESCE(p.Total_Paid, 0) < c.Fees THEN 'Partially Paid'
        ELSE 'Fully Paid'
    END AS Payment_Status
    
FROM Admission a
JOIN Students s
    ON a.Student_ID = s.Student_ID
JOIN Courses c
    ON a.Course_ID = c.Course_ID
LEFT JOIN paid p
    ON a.Admission_ID = p.Admission_ID
ORDER BY Balance_Due DESC, s.Student_Name;