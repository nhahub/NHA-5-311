-- 1. عدد الموظفين ومتوسط الرواتب لكل قسم
SELECT 
    Department,
    COUNT(*) AS Total_Employees,
    AVG(Salary) AS Avg_Salary
FROM Employees
GROUP BY Department
ORDER BY Total_Employees DESC;


-- 2. مقارنة الرواتب والرضا الوظيفي حسب النوع (Gender)
SELECT 
    Gender,
    COUNT(*) AS Employees_Count,
    CAST(AVG(CAST(Salary AS FLOAT)) AS DECIMAL(10,2)) AS Avg_Salary,
    CAST(AVG(CAST(OverallSatisfaction AS FLOAT)) AS DECIMAL(3,2)) AS Avg_Satisfaction
FROM Employees
GROUP BY Gender;


-- 3. إجمالي الزيادات في الرواتب لكل موظف (INNER JOIN)
SELECT 
    e.EmployeeID,
    e.FullName,
    e.Department,
    SUM(c.NewSalary - c.OldSalary) AS Total_Increase
FROM Employees e INNER JOIN CompensationHistory c
ON e.EmployeeID = c.EmployeeID
GROUP BY e.EmployeeID, e.FullName, e.Department
ORDER BY Total_Increase DESC;


-- 4. معدل الدوران الوظيفي (Attrition Rate) لكل قسم
SELECT 
    Department,
    COUNT(*) AS Total_Employees,
    SUM(CASE WHEN Status = 'Terminated' THEN 1 ELSE 0 END) AS Left_Employees,
    CAST(SUM(CASE WHEN Status = 'Terminated' THEN 1.0 ELSE 0 END) / COUNT(*) * 100 AS DECIMAL(5,2)) AS Attrition_Rate_Pct
FROM Employees
GROUP BY Department
ORDER BY Attrition_Rate_Pct DESC;


-- 5. تصنيف خطر ترك العمل للموظفين مع أيام الإجازات (CTE + JOIN + CASE WHEN)
WITH Leave_CTE AS (
    SELECT EmployeeID, SUM(Days) AS Total_Leave_Days
    FROM LeaveAttendance
    GROUP BY EmployeeID
)
SELECT 
    e.EmployeeID,
    e.FullName,
    e.Department,
    ISNULL(l.Total_Leave_Days, 0) AS Total_Leave_Days,
    p.Leave_Risk,
    CASE 
        WHEN p.Leave_Risk >= 0.30 THEN 'High Risk'
        WHEN p.Leave_Risk >= 0.20 THEN 'Medium Risk'
        ELSE 'Low Risk'
    END AS Risk_Level
FROM Employees e
LEFT JOIN Leave_CTE l ON e.EmployeeID = l.EmployeeID
INNER JOIN Attrition_Predictions p ON e.EmployeeID = p.EmployeeID
ORDER BY p.Leave_Risk DESC;


-- 6. تصنيف أداء الموظفين النشطين (CASE WHEN)
SELECT 
    EmployeeID,
    FullName,
    Department,
    PerformanceRating,
    CASE 
        WHEN PerformanceRating >= 4 THEN 'High Performer'
        WHEN PerformanceRating = 3 THEN 'Average Performer'
        ELSE 'Needs Improvement'
    END AS Performance_Category
FROM Employees
WHERE Status = 'Active';


-- 7. متوسط درجات التقييم التفصيلية (التواصل، العمل الجماعي، حل المشكلات) لكل قسم
SELECT 
    e.Department,
    CAST(AVG(CAST(r.Communication AS FLOAT)) AS DECIMAL(3,2)) AS Avg_Communication,
    CAST(AVG(CAST(r.Teamwork AS FLOAT)) AS DECIMAL(3,2)) AS Avg_Teamwork,
    CAST(AVG(CAST(r.ProblemSolving AS FLOAT)) AS DECIMAL(3,2)) AS Avg_ProblemSolving
FROM Employees e INNER JOIN PerformanceReviews r
ON e.EmployeeID = r.EmployeeID
GROUP BY e.Department;


-- 8. عدد الدورات التدريبية ومتوسط الدرجات لكل موظف (CTE + LEFT JOIN)
WITH Training_CTE AS (
    SELECT 
        EmployeeID, 
        COUNT(*) AS Courses_Count, 
        AVG(CAST(Score AS FLOAT)) AS Avg_Score
    FROM TrainingRecords
    GROUP BY EmployeeID
)
SELECT 
    e.EmployeeID,
    e.FullName,
    e.Department,
    ISNULL(t.Courses_Count, 0) AS Courses_Count,
    CAST(ISNULL(t.Avg_Score, 0) AS DECIMAL(5,2)) AS Avg_Training_Score
FROM Employees e LEFT JOIN Training_CTE t 
ON e.EmployeeID = t.EmployeeID
ORDER BY Courses_Count DESC;


-- 9. تحليل أنواع الإجازات الأكثر طلباً وإجمالي أيامها (LeaveAttendance)
SELECT 
    LeaveType,
    COUNT(*) AS Requests_Count,
    SUM(Days) AS Total_Days
FROM LeaveAttendance
GROUP BY LeaveType
ORDER BY Total_Days DESC;


-- 10. أكثر 5 مهارات منتشرة بين الموظفين (SkillsInventory)
SELECT TOP 5
    SkillName,
    COUNT(EmployeeID) AS Employees_Count
FROM SkillsInventory
GROUP BY SkillName
ORDER BY Employees_Count DESC;


-- 11. حالة الوظائف وعدد المتقدمين لكل وظيفة (LEFT JOIN)
SELECT 
    p.PositionID,
    p.JobTitle,
    p.Department,
    p.PositionStatus,
    COUNT(r.CandidateID) AS Total_Applicants
FROM dbo.Positions p LEFT JOIN RecruitmentFunnel r 
ON p.PositionID = r.PositionID
GROUP BY p.PositionID, p.JobTitle, p.Department, p.PositionStatus
ORDER BY Total_Applicants DESC;


-- 12. كفاءة مصادر التوظيف ونسبة الوصول للعرض الوظيفي (RecruitmentFunnel)
SELECT 
    Source,
    COUNT(*) AS Total_Applicants,
    SUM(CASE WHEN Stage = 'Offer' THEN 1 ELSE 0 END) AS Offers_Count,
    CAST(SUM(CASE WHEN Stage = 'Offer' THEN 1.0 ELSE 0 END) / COUNT(*) * 100 AS DECIMAL(5,2)) AS Offer_Rate_Pct
FROM dbo.RecruitmentFunnel
GROUP BY Source
ORDER BY Offer_Rate_Pct DESC;


-- 13. عدد التعيينات الجديدة في كل سنة
SELECT 
    YEAR(CAST(HireDate AS DATE)) AS Hire_Year,
    COUNT(*) AS Hired_Employees
FROM Employees
GROUP BY YEAR(CAST(HireDate AS DATE))
ORDER BY Hire_Year;


-- 14. أعلى موظف راتباً داخل كل قسم (CTE + Window Function RANK)
WITH Ranked_Salaries AS (
    SELECT 
        FullName,
        Department,
        JobTitle,
        Salary,
        RANK() OVER (PARTITION BY Department ORDER BY Salary DESC) AS Salary_Rank
    FROM Employees
    WHERE Status = 'Active'
)
SELECT Department, FullName, JobTitle, Salary
FROM Ranked_Salaries
WHERE Salary_Rank = 1
ORDER BY Salary DESC;


-- 15. View بسيطة جاهزة للربط مع Power BI و Tableau (ظللها وشغلها F5)
CREATE VIEW vw_HR_Dashboard AS
SELECT 
    e.EmployeeID,
    e.FullName,
    e.Gender,
    e.Department,
    e.JobTitle,
    e.Status,
    e.Salary,
    e.PerformanceRating,
    ISNULL(p.Leave_Risk, 0) AS Leave_Risk
FROM dbo.Employees e
LEFT JOIN dbo.Attrition_Predictions p ON e.EmployeeID = p.EmployeeID;
-- عرض الداتا في veiw
SELECT * FROM dbo.vw_HR_Dashboard;

-- 16. Stored Procedure بسيطة لاستخراج تقرير أي قسم وموظفيه المعرضين للخطر (ظللها وشغلها F5)
CREATE PROCEDURE dbo.sp_GetDepartmentReport
    @DeptName VARCHAR(50)
AS
BEGIN
    SELECT 
        e.EmployeeID,
        e.FullName,
        e.JobTitle,
        e.Salary,
        e.PerformanceRating,
        ISNULL(p.Leave_Risk, 0) AS Leave_Risk
    FROM dbo.Employees e
    LEFT JOIN dbo.Attrition_Predictions p ON e.EmployeeID = p.EmployeeID
    WHERE e.Department = @DeptName
      AND e.Status = 'Active'
    ORDER BY p.Leave_Risk DESC;
END;


-- 17. مثال لتشغيل الـ Stored Procedure لأي قسم (مثلاً Marketing أو IT أو Sales)
EXEC dbo.sp_GetDepartmentReport @DeptName = 'Marketing';
