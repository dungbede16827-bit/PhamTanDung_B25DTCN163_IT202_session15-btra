create database thithu;
use thithu;
drop database thithu;

create table Customers (
Customer_ID varchar(5) primary key,
Full_Name varchar(150) not null,
Phone_Number varchar(10) unique not null,
Email varchar(100) ,
Register_Date date default (current_date) 
);

create table Internet_Packages (
Package_ID varchar(10) primary key,
Package_Name varchar(150) not null,
Max_Speed int check(Max_Speed > 0),
Monthly_Fee decimal(12,2)

);

create table Subscriptions (
Subscription_ID	varchar(10) primary key,
Customer_ID	varchar(5)  not null,
Package_ID	varchar(10) not null,
Start_Date date default (current_date) 	,
End_Date	date not null ,
Status enum('Active', 'Expired', 'Cancelled') not null,

foreign key(Customer_ID) references Customers(Customer_ID),
foreign key(Package_ID) references Internet_Packages(Package_ID)

);

create table Support_Tickets (
Ticket_ID varchar(10) primary key,
Subscription_ID varchar(10) not null,
Created_Date date default (current_date) ,
Issue_Content varchar(255) not null,
Status  enum('Pending', 'Resolved', 'Rejected') not null,

foreign key(Subscription_ID) references Subscriptions(Subscription_ID)

);

create table  Ticket_Processing_Log(
Log_ID	 varchar(5) primary key,
Ticket_ID	varchar(10) not null,
Action_Detail	varchar(255) not null,
Recorded_At datetime not null,
Processor varchar(50) not null,

foreign key(Ticket_ID) references Support_Tickets(Ticket_ID)

);

insert into Customers(Customer_ID,Full_Name	,Phone_Number,Email,Register_Date)
value ('C001',	'Nguyen Minh Quan'	,'0901112233',	'quan.nm@gmail.com	','2024-01-10'),
('C002'	,'Tran Bao Chau'	,'0988777666'	,'chau.tb@yahoo.com'	,'2024-04-15'),
('C003'	,'Le Hoang Kiet'	,'0903334455'	,'kiet.lh@gmail.com	','2025-03-20'),
('C004'	,'Pham Gia Bao'	,'0355556677'	,'bao.pg@outlook.com ',	'2025-09-01'),
('C005'	,'Hoang Minh Thu'	,'0779998811'	,'thu.hm@gmail.com'	,'2026-02-01');

INSERT INTO Internet_Packages(Package_ID,Package_Name	,Max_Speed	,Monthly_Fee)
VALUES
('PKG01', 'Fiber Basic', 100, 250000),
('PKG02', 'Fiber Premium', 300, 500000),
('PKG03', 'Fiber Business', 500, 1200000),
('PKG04', 'Gaming Ultra', 1000, 2000000),
('PKG05', 'Home Economy', 50, 180000);


INSERT INTO Subscriptions(Subscription_ID	,Customer_ID	,Package_ID,	Start_Date,	End_Date,	Status)
VALUES
('SUB101', 'C001', 'PKG01', '2024-01-10', '2025-01-10', 'Expired'),
('SUB102', 'C002', 'PKG02', '2024-04-15', '2026-04-15', 'Active'),
('SUB103', 'C003', 'PKG03', '2025-03-20', '2027-03-20', 'Active'),
('SUB104', 'C004', 'PKG05', '2025-09-01', '2026-09-01', 'Active'),
('SUB105', 'C005', 'PKG04', '2026-02-01', '2027-02-01', 'Active');


INSERT INTO Support_Tickets(Ticket_ID,	Subscription_ID	,Created_Date	,Issue_Content	,Status)
VALUES
('TIC901', 'SUB102', '2024-06-01', 'Mat ket noi internet', 'Resolved'),
('TIC902', 'SUB103', '2025-05-10', 'Mang cham vao buoi toi', 'Pending'),
('TIC903', 'SUB101', '2024-11-15', 'Loi modem wifi', 'Resolved'),
('TIC904', 'SUB104', '2025-12-20', 'Khong vao duoc mang', 'Rejected'),
('TIC905', 'SUB105', '2026-03-05', 'Yeu cau nang cap modem', 'Pending');



INSERT INTO Ticket_Processing_Log(Log_ID,	Ticket_ID	,Action_Detail,	Recorded_At,	Processor)
VALUES
('L001', 'TIC901', 'Da kiem tra duong truyen', '2024-06-01 09:00:00', 'Staff_01'),
('L002', 'TIC901', 'Hoan tat sua loi internet', '2024-06-01 14:00:00', 'Staff_01'),
('L003', 'TIC902', 'Dang xu ly toc do mang', '2025-05-11 10:30:00', 'Staff_02'),
('L004', 'TIC904', 'Tu choi ho tro do loi khach hang', '2025-12-21 15:00:00', 'Staff_03'),
('L005', 'TIC905', 'Da tiep nhan yeu cau nang cap', '2026-03-05 16:30:00', 'Staff_04');

update Internet_Packages
set Monthly_Fee = Monthly_Fee * 1.1
where Max_Speed > 300;

delete 
from Ticket_Processing_Log
where Recorded_At < '2025-01-01 00:00:00';
-- select * from Ticket_Processing_Log

-- Phần 2
-- câu 1 :
select * 
from Subscriptions
where Status = 'Active' and End_Date < '2027-12-31' ;
-- câu 2 :

select Full_Name , Email
from Customers
where Full_Name like '%Hoang%' and  Register_Date < '2025-12-31';

-- câu 3:
select * 
from Internet_Packages
order by Monthly_Fee desc
limit 3 offset 1;

-- PHẦN 3: TRUY VẤN DỮ LIỆU NÂNG CAO 

-- •	Tên khách hàng Full_Name  Customers
-- •	Tên gói cước Package_Name  Internet_Packages
-- •	Ngày bắt đầu đăng ký Register_Date Customers
-- •	Nội dung yêu cầu hỗ trợ (nếu có) Issue_Content Support_Tickets

-- câu 1
select c.Full_Name , i.Package_Name  , c.Register_Date , st.Issue_Content
from Customers c
left join Subscriptions s on c.Customer_ID = s.Customer_ID
left join Internet_Packages i on s.Package_ID = i.Package_ID
left join Support_Tickets st on  s.Subscription_ID = st.Subscription_ID ;

-- câu 2
select Ticket_ID , Issue_Content , count(*) as total_as_support
from Support_Tickets
where Status = 'Resolved'
group by Ticket_ID,Issue_Content;

-- câu 3
select i.Package_Name , count(s.Package_ID) as total_Package_dangky
from Internet_Packages i 
left join Subscriptions s on i.Package_ID = s.Package_ID
where s.status = 'Active'
group by s.Package_ID , i.Package_Name
order by total_Package_dangky desc
limit 1;

-- phần 4
-- câu 1 
create index idx_subscription_status_date on Subscriptions (status,start_date);

-- câu 2 
create view vw_customer_package_summary as
select c.Full_Name  , count(i.Package_Name) as quantity_package ,sum(i.Monthly_Fee) as Total_price
from Customers c
join Subscriptions s on c.Customer_ID = s.Customer_ID
join Internet_Packages i on s.Package_ID = i.Package_ID
group by c.Customer_ID , c.Full_Name;

-- PHẦN 5: TRIGGER 
-- câu 1:
DELIMITER //
CREATE TRIGGER trg_after_ticket_resolved
before update on Support_Tickets
for each row
begin 
	if new.status = 'Resolved'
    then insert into Ticket_Processing_Log(Log_ID,Ticket_ID,Action_Detail)
    value (concat('L',floor(rand()*100)),new.Ticket_ID,'Issue resolved successfully') ;
    end if;
	end //
	DELIMITER ;
    
    DELIMITER //
    create trigger trg_prevent_delete
    before delete on Subscriptions
    for each row
    begin
    if 
    old.status = 'Active'
    then 
    signal sqlstate '45000'
    set message_text = 'Không thể xóa đăng kí hoạt động';
    end if;
    
    end //
    DELIMITER ;

-- PHẦN 6 :
DELIMITER //
CREATE PROCEDURE sp_check_package_speed(in p_package_id varchar(10),out message varchar(50))
begin
declare d_max_speed int;
select Max_Speed into d_max_speed
from Internet_Packages
where Package_ID = p_package_id;

if d_max_speed >= 500 then set message = 'High Speed' ;
elseif d_max_speed < 500 then set message = 'Normal  Speed';
end if ;
end // 

DELIMITER ;

-- câu 2 
DELIMITER //

CREATE PROCEDURE sp_cancel_subscription(
    IN p_subscription_id VARCHAR(10),
    IN p_ticket_id VARCHAR(10),
    OUT p_message VARCHAR(255)
)

BEGIN

    DECLARE v_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message = 'Failed';
    END;

    START TRANSACTION;

    SELECT COUNT(*)
    INTO v_count
    FROM Subscriptions
    WHERE Subscription_ID = p_subscription_id;

    -- nếu không tồn tại
    IF v_count = 0 THEN

        SET p_message = 'Invalid subscription';

        INSERT INTO Ticket_Processing_Log(Log_ID,Ticket_ID,Action_Detail)
        VALUES(CONCAT('L', FLOOR(RAND()*100)),p_ticket_id,'Subscription not found');
        ROLLBACK;
    ELSE

        UPDATE Subscriptions
        SET Status = 'Cancelled'
        WHERE Subscription_ID = p_subscription_id;

        INSERT INTO Ticket_Processing_Log(Log_ID,Ticket_ID,Action_Detail)
        VALUES(CONCAT('L', FLOOR(RAND()*100)),p_ticket_id,'Subscription cancelled');
        COMMIT;
        SET p_message = 'Cancelled successfully';
    END IF;
END //
DELIMITER ;










