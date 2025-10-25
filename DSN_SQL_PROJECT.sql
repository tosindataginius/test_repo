-- drop table if exists database_warehouse; 

-- create database database_warehouse;
use health_care_management;
 create table branch (
branch_id varchar(10) primary key,
manager_id varchar(10),
branch_address varchar(100),
contact_no varchar(10)
);

drop table branch

create table books (
isbn_title varchar(75),
category varchar(20),
rental_price float,
status varchar (10),
publisher varchar(50)
);
*/



drop table if exists branch;
create table branch
	(
		branch_id varchar(10) primary key,
        manager_id varchar(10),
        branch_address varchar(50),
        contact_no varchar(10)
	);
    
    

alter table branch
modify column contact_no varchar(20);

drop table if exists employees;    
create table employees
	(
		emp_id varchar(10) primary key,
        emp_name varchar(25),
        position varchar(15),
        salary int,
        branch_id varchar(25)
    );
    
drop table if exists books;
create table books
	(
		isbn varchar(25) primary key,
        book_title varchar(75),
        category varchar(20),
        rental_price float,
        status varchar(10),
        author varchar(35),
        publisher varchar(50)
	
    );
    
drop table if exists members;
create table members
	(
		member_id varchar(10) primary key,
        member_name varchar(35),
        member_address varchar(75),
        reg_date date
        
    );
    

-- drop table if exists issued_status;
create table issued_status
	(
		issued_id varchar(20) primary key,
        issued_member_id varchar(10),
        issued_book_name varchar(75),
        issued_date date,
        issued_book_isbn varchar(25),
        issued_emp_id varchar(10)
        
    );

-- drop table if exists return_status;
create table return_status
	(
		return_id varchar(10) primary key,
        issued_id varchar(10),
        return_book_name varchar(75),
        return_date date,
        ruturn_book_isbn varchar(25)
    );
    
    
    -- Foreign Key Constraints

alter table issued_status
add constraint fk_members
foreign key (issued_member_id)
references members(member_id);

alter table issued_status
add constraint fk_books
foreign key (issued_book_isbn)
references books(isbn);

alter table issued_status
add constraint fk_employees
foreign key (issued_emp_id)
references employees(emp_id);

alter table issued_status
add constraint fk_books
foreign key (issued_book_isbn)
references books(isbn);

alter table return_status
add constraint fk_issued_status
foreign key (issued_id)
references issued_status(issued_id);

alter table employees
add constraint fk_branch
foreign key (branch_id)
references branch(branch_id);


-- Insert into the tables 
select * from books;
select * from branch;
select * from employees;
select * from issued_status;
select * from members;
select * from return_status;

SELECT * FROM branch;
SELECT * FROM employees;
SELECT * FROM  books;
SELECT * FROM return_status;

-- left join
select b.branch_address, e.position
from branch b
inner join employees e
on b.branch_id = e.branch_id;


-- right join
select ist.issued_date as issued_date,
	ist.issued_book_name as book_name,
    mem.member_name as member_name
    from issued_status ist
    right join members mem
    on ist.issued_member_id = mem.member_id;





-- full join
select b.branch_address, e.position
from branch b
inner join employees e
on b.branch_id = e.branch_id
union
select ist.issued_date as issued_date,
	ist.issued_book_name as book_name,
    mem.member_name as member_name
    from issued_status ist
    right join members mem
    on ist.issued_member_id = mem.member_id;
    
    
    -- subquery
    -- find all employees in
    -- subquery
    
    SELECT e.emp_id, e.emp_name
    FROM employees e
    WHERE branch_id = (
    SELECT branch_id
    FROM branch
    WHERE branch_address = '123 Main St'
    );
    
    
    -- sub query from
    SELECT b.branch_address, emp_counts.total_employees
    FROM branch b
    INNER JOIN (
    SELECT branch_id, count(*) AS total_employees
    FROM employees
    GROUP BY branch_id
    ) AS emp_counts
    ON b.branch_id = emp_counts.branch_id;
    
    
    SELECT mem.member_id
		issued_book_counts.total_book_issued
        FROM members mem
        INNER JOIN (
			SELECT issued_id,
            issued_member_id,
            count(*) AS total_book_issued
            FROM issued_status 
            GROUP BY 1
            ) AS issued_book_counts
            ON mem.ber id = issued book counts.issued member id
            
            
		
-- CONTINUATION 11/10/25
-- INTERSECT
-- Returns rows from the first query that are not in the second
-- MySQL does not support INTERSECT directly
-- but you can simulate it with LEFT JOIN + WHERE NULL or NOT IN
-- 
SELECT issued_id
FROM issued_status
WHERE issued_id IN (SELECT issued_id FROM return_status);


-- List of employees that has issued a book and their saleries
SELECT e.emp_id, e.emp_name, e.salary, e.branch_id FROM employees e
WHERE e.emp_id in (SELECT emp_id from issued_status);

-- Find all books that have beem issued but not returned yet

SELECT issued_id, issued_book_name
FROM issued_status i
WHERE issued_id NOT IN (SELECT issued_id FROM return_status);

SELECT i.issued_id, i.issued_book_name
FROM issued_status i
LEFT JOIN return_status r ON i.issued_id = r.issued_id
WHERE r.issued_id IS NULL;


-- <--> Use window functions (ROW_NUMBER, RANK, LEAD, LAG) for advanced data analysis

-- List all issued books with a row number per member (to see the order of their borrowings

SELECT 
	issued_member_id,
    issued_id,
    issued_date,
    issued_book_name,
		ROW_NUMBER() OVER (PARTITION BY issued_member_id ORDER BY issued_date) AS row_mum
        FROM issued_status;
	


-- 2. RANK() and DENSE_RANK()
-- RANK() -> gives ranking with gaps if there are ties.
-- DENSE_RANK() -> same as rank but no gaps

-- Rank books by how many times they were borrowed:
SELECT issued_book_name , count(*) as total_borrows,
rank() over (order by count(*) desc) as row_num
from issued_status
group by issued_book_name;

select issued_book_name, issued_id,  count(*) as total_borrows,
rank() over (order by count(*) desc) as row_num
from issued_status
group by 1,2;

select issued_book_isbn, issued_book_name,  count(*) as total_borrows,
rank() over (order by count(*) desc) as row_num
from issued_status
group by 1,2;

SELECT issued_book_isbn 

-- LEAD() AND LAG()
-- Track each member's borrowing history with the gap between book:
	SELECT issued_member_id, issued_id, issued_date,
    LAG(issued_date)
    OVER (PARTITION BY issued_member_id
    ORDER BY issued_date) AS prev_issued_date,
    DATEDIFF(issued_date, LAG(issued_date)
    OVER (PARTITION BY issued_member_id
    ORDER BY issued_date)) AS days_since_last_issue
    FROM issued_status;
    
    
    -- A CTE (introduced with WITH) is like a temporary named result set you can reuse inside your query.
-- It makes complex queries more readable than using nested subqueries.
 
 -- count borrows per books and rank them
 
WITH borrow_counts AS (
    SELECT issued_id, COUNT(*) AS total_borrows
    FROM issued_status
    GROUP BY issued_id
)
SELECT issued_id, total_borrows,
       RANK() OVER (ORDER BY total_borrows DESC) AS borrow_rank
FROM borrow_counts;

-- 2. Find members who borrowed more than 5 books
WITH member_borrows AS (
    SELECT issued_member_id, COUNT(*) AS total_borrows
    FROM issued_status
    GROUP BY issued_member_id
)
SELECT issued_member_id, total_borrows
FROM member_borrows
WHERE total_borrows > 5;

-- OLAP-style queries in SQL:
--  GROUPING SETS, ROLLUP, and CUBE allow multidimensional aggregations without writing multiple queries.

-- 1. GROUPING SETS
-- Lets you define exactly which groupings you want.
-- Think of it as multiple GROUP BY queries combined into one.
-- Example: Count books borrowed per branch, per member, and overall:

-- Borrow count per member + per book + grand total
-- Borrow count per member
SELECT issued_member_id, NULL AS issued_book_isbn, COUNT(*) AS total_borrows
FROM issued_status
GROUP BY issued_member_id

UNION ALL

-- Borrow count per book
SELECT NULL AS issued_member_id, issued_book_isbn, COUNT(*) AS total_borrows
FROM issued_status
GROUP BY issued_book_isbn

UNION ALL

-- Grand total
SELECT NULL AS issued_member_id, NULL AS issued_book_isbn, COUNT(*) AS total_borrows
FROM issued_status;


-- Borrow count per member (with subtotals & grand total)
SELECT issued_member_id, COUNT(*) AS total_borrows
FROM issued_status
GROUP BY issued_member_id WITH ROLLUP;

-- Borrow count hierarchy: Member → Book → Total (using ROLLUP)
SELECT issued_member_id, issued_book_isbn, COUNT(*) AS total_borrows
FROM issued_status
GROUP BY issued_member_id, issued_book_isbn WITH ROLLUP;

-- string manipulation and date functions in SQL, 
-- which are very useful for data cleansing before doing deeper analysis.

-- String Functions for Data Cleansing
-- MySQL provides many functions to clean and format text data.
-- removing white spaces

SELECT TRIM('   Odey Philip   ') AS cleaned_name;
-- Result: 'Odey Philip'

-- removing left trim
SELECT LTRIM('   Odey Philip   ') AS cleaned_name;
-- Result: 'Odey Philip '

-- removing right trim
SELECT RTRIM('   Odey Philip   ') AS cleaned_name;
-- Result: ' Odey Philip'

-- Substring Extraction
SELECT SUBSTRING(issued_book_isbn, 1, 3) AS isbn_prefix
FROM issued_status;

-- replace unwanted characters
SELECT REPLACE('LIB-001-OLD', 'OLD', 'NEW') AS fixed_code;

-- concatenate 
SELECT CONCAT(issued_member_id, '-', issued_book_isbn) AS member_book_key
FROM issued_status;

-- Extract year, month, day
SELECT 
    YEAR(issued_date) AS issue_year,
    MONTH(issued_date) AS issue_month,
    DAY(issued_date) AS issue_day
FROM issued_status;



-- Format dates consistently
SELECT DATE_FORMAT(issued_date, '%Y-%m-%d') AS formatted_date
FROM issued_status;


SELECT DATEDIFF(return_date, issued_date) AS days_borrowed
FROM issued_status i
JOIN return_status r ON i.issued_id = r.return_id;

-- Book due date = issue date + 14 days
SELECT issued_date, 
       DATE_ADD(issued_date, INTERVAL 14 DAY) AS due_date
FROM issued_status;

-- Categorize members into "Heavy Borrower" vs "Light Borrower"
SELECT 
    issued_member_id,
    COUNT(*) AS total_borrows,
    CASE 
        WHEN COUNT(*) >= 20 THEN 'Heavy Borrower'
        WHEN COUNT(*) BETWEEN 10 AND 19 THEN 'Moderate Borrower'
        ELSE 'Light Borrower'
    END AS borrower_category
FROM issued_status
GROUP BY issued_member_id;

-- You can check how many books of each category have been issued
SELECT 
    b.category,
    COUNT(*) AS total_issued,
    COUNT(CASE WHEN b.status = 'available' THEN 1 END) AS available_books,
    COUNT(CASE WHEN b.status = 'issued' THEN 1 END) AS issued_books
FROM books b
LEFT JOIN issued_status i 
       ON b.isbn = i.issued_book_isbn
GROUP BY b.category;

-- Employee performance — total books issued by each staff
SELECT 
    e.emp_id,
    e.emp_name,
    COUNT(i.issued_id) AS total_books_issued,
    CASE 
        WHEN COUNT(i.issued_id) >= 30 THEN 'Excellent'
        WHEN COUNT(i.issued_id) BETWEEN 15 AND 29 THEN 'Good'
        WHEN COUNT(i.issued_id) BETWEEN 1 AND 14 THEN 'Low Activity'
        ELSE 'No Activity'
    END AS performance_rating
FROM employees e
LEFT JOIN issued_status i
       ON e.emp_id = i.issued_emp_id
GROUP BY e.emp_id, e.emp_name;

-- Userstanding indexing
SELECT * 
FROM issued_status 
WHERE issued_member_id = 'C102';
CREATE INDEX idx_issued_member ON issued_status(issued_member_id);

-- We have difference types of index 
-- Single column index

CREATE INDEX idx_book_isbn ON books(isbn);

-- Composite (Multi-column) index
CREATE INDEX idx_member_date ON issued_status(issued_member_id, issued_date);
SELECT * FROM issued_status 
WHERE issued_member_id = 'M102' 
or issued_date BETWEEN '2024-01-01' AND '2024-12-31';

-- unique index 
-- Automatically created when you declare a column as PRIMARY KEY or UNIQUE.
ALTER TABLE members 
ADD CONSTRAINT unique_member_name UNIQUE (member_name);


-- Fulltext Index (for searching text)
-- If you search through long text fields (like book titles):

CREATE FULLTEXT INDEX idx_book_title ON books(book_title);
SELECT * FROM books
WHERE MATCH(book_title) AGAINST ('the');

-- Viewing and Removing Indexes
-- View all indexes:
SHOW INDEXES FROM issued_status;

-- Drop an index:
DROP INDEX idx_issued_member ON issued_status;


-- Meaning of columns:
-- table → which table is being accessed
-- type → access method (e.g., ALL, ref, eq_ref, index, etc.)
-- key → index actually used
-- rows → estimated rows scanned
-- Extra → notes like “Using where”, “Using temporary”, “Using filesort”

-- you’re now entering the query optimization stage, which is where professionals really make SQL fly
EXPLAIN SELECT * 
FROM issued_status
WHERE issued_member_id = 'C102';

-- EXPLAIN ANALYZE actually runs the query and shows real execution time, not just an estimate.


EXPLAIN analyze select * 
FROM issued_status
WHERE issued_member_id = 'C102';

CREATE INDEX idx_issued_member ON issued_status(issued_member_id);
CREATE INDEX idx_issued_book ON issued_status(issued_book_isbn);
EXPLAIN 
SELECT m.member_name, b.book_title 
FROM members m
JOIN issued_status i ON m.member_id = i.issued_member_id
JOIN books b ON i.issued_book_isbn = b.isbn;

EXPLAIN 
SELECT m.member_name, b.book_title 
FROM members m
JOIN issued_status i ON m.member_id = i.issued_member_id
JOIN books b ON i.issued_book_isbn = b.isbn;

    
    
    
    
