use Chinook;

-- View_High_Value_Customers: Tạo một VIEW kết hợp các bảng Customer và Invoice
-- để hiển thị danh sách khách hàng có chi tiêu cao. VIEW này sẽ bao gồm các cột
-- CustomerId, FullName, Email, và Total_Spending với các điều kiện lọc phức tạp.
create or replace view View_High_Value_Customers
as
select c.CustomerId,
	   concat(c.FirstName, ' ' ,c.LastName) as FullName,
       c.Email,
       c.Country,
       sum(i.Total) as Total_Spending
from Customer c
join Invoice i on c.CustomerId = i.CustomerId
where i.InvoiceDate >= '2010-01-01'
and c.Country not in ('Brazil')
group by c.CustomerId,
	     FullName,
         c.Email,
         c.Country
having sum(i.Total) > 20.0;

select *
from View_High_Value_Customers;

-- View_Popular_Tracks: Tạo một VIEW kết hợp các bảng Track và InvoiceLine
-- để hiển thị danh sách các bài hát phổ biến dựa trên số lượng bán ra.
create view View_Popular_Tracks
as
select t.TrackId,
	   t.Name,
       count(il.Quantity) as TotalQuantity,
       sum(il.UnitPrice * il.Quantity) as TotalRevenue
from Track t
join InvoiceLine il on t.TrackId = il.TrackId
group by t.TrackId,
	     t.Name
having count(il.Quantity) > 15
and sum(il.UnitPrice * il.Quantity) > 1.00;

-- idx_Customer_Country: Tạo một HASH INDEX trên cột Country của bảng Customer
-- để tối ưu hóa truy vấn tìm kiếm khách hàng theo quốc gia. Viết truy vấn
-- sử dụng các INDEX này và dùng EXPLAIN để kiểm tra hiệu suất.
create index idx_Customer_Country
on Customer(Country)
using HASH;

explain analyze
select CustomerId,
	   FirstName,
       LastName
from Customer
where Country = 'Brazil';

-- idx_Track_Name_FT: Tạo một FULLTEXT INDEX trên cột Name trong bảng Track
-- để tối ưu hóa tìm kiếm bài hát theo tên bằng FULLTEXT SEARCH. Viết truy vấn
-- sử dụng các INDEX này và dùng EXPLAIN để kiểm tra hiệu suất.
create FULLTEXT index idx_Track_Name_FT
on Track(Name);

explain analyze
select TrackId,
	   Name,
       AlbumId
from Track
where match (Name) against ('thing');

show index from Track;
-- GetHighValueCustomersByCountry: Tạo một Stored Procedure nhận tham số IN là
-- p_Country. Thủ tục này sẽ trả về danh sách khách hàng chi tiêu cao từ
-- một quốc gia cụ thể, sử dụng VIEW View_High_Value_Customers và
-- INDEX idx_Customer_Country để tối ưu hóa truy vấn.
delimiter //
create procedure GetHighValueCustomersByCountry (in p_Country varchar(40))
begin
select CustomerId,
	   FullName
from View_High_Value_Customers
where Country = p_Country
order by Total_Spending desc;
end //
delimiter ;

call GetHighValueCustomersByCountry('Canada');

-- UpdateCustomerSpending: Tạo một Stored Procedure nhận hai tham số IN là
-- p_CustomerId và p_Amount. Thủ tục này sẽ cập nhật bảng Invoice để điều chỉnh
-- tổng chi tiêu của khách hàng. UpdateCustomerSpending: cập nhật chi tiêu
-- khách hàng trong bảng Invoice (Total = Total + p_Amount), có thể tăng hoặc giảm.
delimiter //
create procedure UpdateCustomerSpending (in p_CustomerId int,
											p_Amount decimal(10,2))
begin
update Invoice
set Total = Total + p_Amount
where CustomerId = p_CustomerId;
end //
delimiter ;

select *
from Invoice
where CustomerId = 2;

call UpdateCustomerSpending(2,2.00);

-- Sử dụng DROP để xóa tất cả các VIEW, INDEX, và STORED PROCEDURE đã tạo
-- trong bài tập này.
drop view View_High_Value_Customers;
drop view View_Popular_Tracks;

alter table Customer
drop index idx_Customer_Country;
alter table Track
drop index idx_Track_Name_FT;

drop procedure GetHighValueCustomersByCountry;
drop procedure UpdateCustomerSpending;

