use SalesDB;

create table Sales(
	SaleID int primary key,
    OrderID int,
    SaleDate date,
    SaleAmount decimal(10,2) not null,
    
    foreign key (OrderID) references Orders(OrderID)
);

alter table Products
add column PromotionID int;

alter table Products
add foreign key (PromotionID)
references Promotions(PromotionID);

create table Promotions(
	PromotionID int primary key,
    PromotionName varchar(100) not null,
    DiscountPercentage decimal(5,2) not null
);

create view CustomerOrderSummary
as 
select c.CustomerID,
	   c.CustomerName,
       count(o.OrderID) as TotalOrders,
       sum(o.TotalAmount) as TotalAmountSpent
from Customers c
join Orders o on c.CustomerID = o.CustomerID
group by c.CustomerID,
	     c.CustomerName;
         
select CustomerID,
	  CustomerName,
      TotalAmountSpent
from CustomerOrderSummary
where TotalAmountSpent > 50.00;