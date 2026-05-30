-- ЗАДАЧА 1

WITH RECURSIVE emp_hierarchy as (
    SELECT EmployeeID, Name, ManagerID, DepartmentID, RoleID
    FROM Employees
    WHERE EmployeeID = 1

    UNION ALL

    SELECT e.EmployeeID, e.Name, e.ManagerID, e.DepartmentID, e.RoleID
    FROM Employees e
    JOIN emp_hierarchy eh ON e.ManagerID = eh.EmployeeID
)
SELECT eh.EmployeeID, eh.Name as EmployeeName, eh.ManagerID, d.DepartmentName, r.RoleName,
    GROUP_CONCAT(DISTINCT p.ProjectName ORDER BY p.ProjectName SEPARATOR ', ') as ProjectNames,
    GROUP_CONCAT(DISTINCT t.TaskName ORDER BY t.TaskName SEPARATOR ', ') as TaskNames
FROM emp_hierarchy as eh
JOIN Departments as d  ON eh.DepartmentID = d.DepartmentID
JOIN Roles as r ON eh.RoleID = r.RoleID
LEFT JOIN Projects as p ON eh.DepartmentID = p.DepartmentID
LEFT JOIN Tasks as t ON eh.EmployeeID = t.AssignedTo
GROUP BY eh.EmployeeID, eh.Name, eh.ManagerID, d.DepartmentName, r.RoleName
ORDER BY eh.Name;

-- ЗАДАЧА 2

WITH RECURSIVE emp_hierarchy as (
    SELECT EmployeeID, Name, ManagerID, DepartmentID, RoleID
    FROM Employees
    WHERE EmployeeID = 1

    UNION ALL

    SELECT e.EmployeeID, e.Name, e.ManagerID, e.DepartmentID, e.RoleID
    FROM Employees as e
    JOIN emp_hierarchy as eh ON e.ManagerID = eh.EmployeeID
)
SELECT eh.EmployeeID, eh.Name as EmployeeName, eh.ManagerID, d.DepartmentName, r.RoleName,
    GROUP_CONCAT(DISTINCT p.ProjectName ORDER BY p.ProjectName SEPARATOR ', ') as ProjectNames,
    GROUP_CONCAT(DISTINCT t.TaskName ORDER BY t.TaskName SEPARATOR ', ') as TaskNames,
    COUNT(DISTINCT t.TaskID) as TotalTasks,
    (SELECT COUNT(*) FROM Employees sub WHERE sub.ManagerID = eh.EmployeeID)   as TotalSubordinates
FROM emp_hierarchy as eh
JOIN Departments as d ON eh.DepartmentID = d.DepartmentID
JOIN Roles as r ON eh.RoleID = r.RoleID
LEFT JOIN Projects as p ON eh.DepartmentID = p.DepartmentID
LEFT JOIN Tasks as t ON eh.EmployeeID = t.AssignedTo
GROUP BY eh.EmployeeID, eh.Name, eh.ManagerID, d.DepartmentName, r.RoleName
ORDER BY eh.Name;


-- ЗАДАЧА 3

WITH RECURSIVE
subordinate_tree as (
    SELECT ManagerID as manager_id, EmployeeID as subordinate_id
    FROM Employees
    WHERE ManagerID IS NOT NULL

    UNION ALL

    SELECT st.manager_id, e.EmployeeID as subordinate_id
    FROM Employees as e
    JOIN subordinate_tree st ON e.ManagerID = st.subordinate_id
),
subordinate_counts as (
    SELECT manager_id as EmployeeID, COUNT(*) as TotalSubordinates
    FROM subordinate_tree
    GROUP BY manager_id
),
employee_info as (
    SELECT e.EmployeeID, e.Name as EmployeeName, e.ManagerID, d.DepartmentName, r.RoleName,
        GROUP_CONCAT(DISTINCT p.ProjectName ORDER BY p.ProjectName SEPARATOR ', ') as ProjectNames,
        GROUP_CONCAT(DISTINCT t.TaskName ORDER BY t.TaskName SEPARATOR ', ') as TaskNames
    FROM Employees as e
    JOIN Departments as d ON e.DepartmentID = d.DepartmentID
    JOIN Roles as r ON e.RoleID = r.RoleID
    LEFT JOIN Projects as p ON e.DepartmentID = p.DepartmentID
    LEFT JOIN Tasks as t ON e.EmployeeID = t.AssignedTo
    WHERE r.RoleName = 'Менеджер'
    GROUP BY e.EmployeeID, e.Name, e.ManagerID, d.DepartmentName, r.RoleName
)
SELECT ei.EmployeeID, ei.EmployeeName, ei.ManagerID, ei.DepartmentName, ei.RoleName, ei.ProjectNames, ei.TaskNames, sc.TotalSubordinates
FROM employee_info ei
JOIN subordinate_counts sc ON ei.EmployeeID = sc.EmployeeID
ORDER BY ei.EmployeeName;
