use Chinook;

-- View_Track_Details: Tạo một VIEW kết hợp các bảng Track, Album,
-- và Artist để hiển thị thông tin chi tiết về các bài hát có giá lớn hơn 0.99.
create view View_Track_Details
as
select t.TrackId,
	   t.Name as Track_Name,
       t.AlbumId,
       t.GenreId,
       t.Composer,
       t.UnitPrice
from Track t
join Album al on t.AlbumId = al.AlbumId
join Artist ar on al.ArtistId = ar.ArtistId
where t.UnitPrice > 0.99;

select *
from View_Track_Details;

-- View_Customer_Invoice: Tạo một VIEW kết hợp các bảng Customer, Invoice,
-- và Employee để hiển thị danh sách khách hàng và tổng chi tiêu của họ,
-- chỉ bao gồm những khách hàng có tổng chi tiêu lớn hơn 50.
create view View_Customer_Invoice
as
select c.CustomerId,
	   c.FirstName,
       c.LastName,
       sum(i.Total) as TotalAmountSpent,
       e.FirstName as SupportRepFirstName
from Customer c
join Invoice i on c.CustomerId = i.CustomerId
join Employee e on c.SupportRepId = e.EmployeeId
group by c.CustomerId,
	     c.FirstName,
         c.LastName,
         e.FirstName
having sum(i.Total) > 50;

select *
from View_Customer_Invoice;

drop view View_Customer_Invoice;
-- View_Top_Selling_Tracks: Tạo một VIEW kết hợp các bảng Track, InvoiceLine,
-- và Genre để hiển thị danh sách các bài hát có tổng số lượng bán ra trên 10.
create view View_Top_Selling_Tracks
as
select t.TrackId,
	   t.Name,
       t.GenreId,
       count(il.Quantity) as TotalQuantity
from Track t
join InvoiceLine il on t.TrackId = il.TrackId
join Genre g on t.GenreId = g.GenreId
group by t.TrackId,
	     t.Name,
         t.GenreId
having count(il.Quantity) > 10;

select *
from View_Top_Selling_Tracks;

-- idx_Track_Name: Tạo một BTREE INDEX trên cột Name trong bảng Track
-- để tối ưu hóa tìm kiếm bài hát theo tên.
create index idx_Track_Name
on Track(Name);

explain analyze
select Name
from Track
where Name = "Let's Get It Up";

show index from Track;

-- idx_Invoice_Total: Tạo một INDEX trên cột Total trong bảng Invoice
-- để tối ưu hóa truy vấn lọc hóa đơn theo tổng tiền.
create index idx_Invoice_Total
on Invoice(Total);

explain analyze
select Total
from Invoice
where Total = 1.98;

show index from Invoice;

-- GetCustomerSpending: Tạo một Stored Procedure nhận tham số IN là CustomerId.
-- Thủ tục này sẽ trả về tổng số tiền mà khách hàng đã chi tiêidx_Track_Nameu,
-- lấy dữ liệu từ VIEW View_Customer_Invoice.
delimiter //
create procedure GetCustomerSpending (in p_CustomerId int)
begin
select TotalAmountSpent
from View_Customer_Invoice
where CustomerId = p_CustomerId;
end //
delimiter ;

call GetCustomerSpending(1);

-- SearchTrackByKeyword: Tạo một Stored Procedure nhận tham số IN là p_Keyword.
-- Thủ tục này sẽ tìm kiếm bài hát có tên chứa từ khóa và
-- sử dụng INDEX idx_Track_Name để tối ưu hóa truy vấn.
delimiter //
create procedure SearchTrackByKeyword (in p_Keyword varchar(255))
begin
select TrackId,
	   Name,
       AlbumId,
       GenreId
from Track
where Name like CONCAT('%', p_Keyword, '%');
end //
delimiter ;

call SearchTrackByKeyword('Love');

EXPLAIN ANALYZE
SELECT 
    TrackId,
    Name,
    AlbumId,
    GenreId
FROM 
    Track
WHERE 
    Name LIKE '%Love%';

-- GetTopSellingTracks: Tạo một Stored Procedure nhận hai tham số IN là p_MinSales
-- và p_MaxSales. Thủ tục này sẽ trả về danh sách các bài hát có
-- tổng số lượng bán nằm trong khoảng xác định, sử dụng VIEW View_Top_Selling_Tracks.
delimiter //
create procedure GetTopSellingTracks (in p_MinSales decimal(10,2),
										 p_MaxSales decimal(10,2))
begin
select *
from View_Top_Selling_Tracks
where TotalQuantity between p_MinSales and p_MaxSales;
end //
delimiter ;

call GetTopSellingTracks(10,15);

-- Sử dụng DROP để xóa tất cả các VIEW, INDEX, và STORED PROCEDURE đã tạo
-- trong bài tập này.
drop view View_Track_Details;
drop view View_Customer_Invoice;
drop view View_Top_Selling_Tracks;

alter table Track
drop index idx_Track_Name;
alter table Invoice
drop index idx_Invoice_Total;

drop procedure GetCustomerSpending;
drop procedure SearchTrackByKeyword;
drop procedure GetTopSellingTracks;
