-- idx_unique_email: Tạo một UNIQUE INDEX trên cột email của bảng customer.
create unique index idx_unique_email
on customer(email);

-- Chạy câu lệnh INSERT được cung cấp để quan sát lỗi do vi phạm ràng buộc UNIQUE.
select email
from customer
where customer_id = 5;

insert into customer(customer_id,store_id,first_name,last_name,email,address_id)
values (600,1,'Linh','Vu','ELIZABETH.BROWN@sakilacustomer.org',2);

-- CheckCustomerEmail: Tạo một Stored Procedure nhận tham số IN là email_input và
-- tham số OUT là exists_flag. Thủ tục này sẽ kiểm tra xem một email đã tồn tại
-- trong hệ thống hay chưa, sử dụng UNIQUE INDEX idx_unique_email để tăng tốc
-- truy vấn.
delimiter //
create procedure CheckCustomerEmail(in email_input varchar(50),
									out exists_flag tinyint)
begin 
select exists (
	select 1 
    from customer
    where email = email_input
) into exists_flag;
end //
delimiter ;

set @flag = 0;

call CheckCustomerEmail('ELIZABETH.BROWN@sakilacustomer.org',@flag);
select 'Email có tồn tại không?' as 'Check', @flag as 'Result';
                                    
-- idx_rental_customer_id: Tạo một INDEX trên cột customer_id của bảng rental.
create index idx_rental_customer_id   
on rental(customer_id);       

-- idx_payment_customer_id: Tạo một INDEX trên cột customer_id của bảng payment.
create index idx_payment_customer_id   
on payment(customer_id);

-- view_customer_payments: Tạo một VIEW kết hợp các bảng customer và payment để
-- hiển thị danh sách khách hàng và tổng tiền thanh toán của họ.  
create or replace view view_customer_payments
as
select c.customer_id,
	   c.first_name,
       c.last_name,
       c.email,
       p.payment_date,
       sum(p.amount) as TotalAmount
from customer c
join payment p on c.customer_id = p.customer_id
group by c.customer_id,
	     c.first_name,
         c.last_name,
         c.email,
         p.payment_date;

select *
from view_customer_payments;

-- Viết một truy vấn để lấy danh sách khách hàng đã thanh toán từ một mức tiền
-- nhất định trở lên và trong một khoảng thời gian cụ thể. Truy vấn này sẽ sử
-- dụng VIEW view_customer_payments để lấy dữ liệu nhanh hơn.    
select *
from view_customer_payments
where TotalAmount > 7.00
and payment_date between '2005-06-18 13:33:59' and '2005-06-21 06:24:45';

-- Sử dụng DROP để xóa tất cả các VIEW, INDEX, và STORED PROCEDURE đã tạo
-- trong bài tập này.
alter table customer
drop index idx_unique_email;
alter table rental
drop index idx_rental_customer_id;
alter table payment
drop index idx_payment_customer_id;

drop procedure CheckCustomerEmail;

drop view view_customer_payments;