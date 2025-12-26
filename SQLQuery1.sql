DECLARE @CustomerID INT = 1;
DECLARE @TotalSpent DECIMAL(10,2);

SELECT @TotalSpent =
    SUM(oi.quantity * oi.list_price * (1 - oi.discount))
FROM sales.orders o
JOIN sales.order_items oi
    ON o.order_id = oi.order_id
WHERE o.customer_id = @CustomerID;

IF @TotalSpent > 5000
    PRINT 'Customer ' + CAST(@CustomerID AS VARCHAR) + ' is a VIP customer';
ELSE
    PRINT 'Customer ' + CAST(@CustomerID AS VARCHAR) + ' is a Regular customer';


	declare @price decimal(10,2)=1500
declare @cnt int

select @cnt = count(*)
from production.products
where list_price > @price

print 'price limit = '+cast(@price as varchar)
print 'products count = '+cast(@cnt as varchar)

declare @staff int=2
declare @yr int=2017
declare @sum decimal(10,2)

select @sum=sum(oi.quantity*oi.list_price*(1-oi.discount))
from sales.orders o , sales.order_items oi
where o.order_id=oi.order_id
and o.staff_id=@staff
and year(o.order_date)=@yr

print 'staff id '+cast(@staff as varchar)
print 'year '+cast(@yr as varchar)
print 'total sales '+cast(@sum as varchar)



select @@servername , @@version
select @@rowcount



declare @q int

select @q=quantity
from production.stocks
where product_id=1 and store_id=1

if @q>20
print 'Well stocked'
else if @q>=10
print 'Moderate stock'
else
print 'Low stock - reorder needed'



select product_name , list_price ,
case
when list_price <300 then 'Budget'
when list_price between 300 and 800 then 'Mid-Range'
when list_price between 801 and 2000 then 'Premium'
else 'Luxury'
end as category
from production.products

if exists(select * from sales.customers where customer_id=5)
begin
select count(*) as orders
from sales.orders
where customer_id=5
end
else
print 'customer not found'

create function CalculateShipping(@t decimal(10,2))
returns decimal(10,2)
as
begin
declare @c decimal(10,2)

if @t>100 set @c=0
else if @t>=50 set @c=5.99
else set @c=12.99

return @c
end


create function CalculateBulkDiscount(@q int)
returns int
as
begin
declare @d int

if @q<=2 set @d=0
else if @q<=5 set @d=5
else if @q<=9 set @d=10
else set @d=15

return @d
end


create proc sp_GetCustomerOrderHistory
@cid int
as
select o.order_id , o.order_date ,
sum(oi.quantity*oi.list_price) total
from sales.orders o join sales.order_items oi
on o.order_id=oi.order_id
where o.customer_id=@cid
group by o.order_id , o.order_date




declare @b int=3

while exists(select * from production.stocks where quantity<5)
begin
 update top(@b) production.stocks
 set quantity=quantity+10
 where quantity<5

 print 'batch done'
end

create function GetProductsByPriceRange
(@min decimal(10,2),@max decimal(10,2))
returns table
as
return
select p.product_name , p.list_price ,
b.brand_name , c.category_name
from production.products p
left join production.brands b
on p.brand_id=b.brand_id
join production.categories c
on p.category_id=c.category_id
where p.list_price between @min and @max





create proc sp_RestockProduct
@store int,@prod int,@add int,
@old int output,@new int output,@ok bit output
as
begin

select @old=quantity
from production.stocks
where store_id=@store and product_id=@prod

update production.stocks
set quantity=quantity+@add
where store_id=@store and product_id=@prod

select @new=quantity
from production.stocks
where store_id=@store and product_id=@prod

set @ok=1
end





create proc sp_ProcessNewOrder
@cid int,@pid int,@q int,@sid int
as
begin
begin try
 begin tran

 insert into sales.orders
 (customer_id,order_status,order_date,store_id,staff_id)
 values(@cid,1,getdate(),@sid,1)

 commit
end try
begin catch
 rollback
 print 'error'
end catch
end


create proc sp_SearchProducts
@name varchar(100)=null,
@cat int=null,
@min decimal(10,2)=null,
@max decimal(10,2)=null
as
begin
declare @sql varchar(max)
set @sql='select * from production.products where 1=1'

if @name is not null
 set @sql=@sql+' and product_name like ''%'+@name+'%'''

if @cat is not null
 set @sql=@sql+' and category_id='+cast(@cat as varchar)

exec(@sql)
end



select staff_id ,
sum(oi.quantity*oi.list_price) total ,
case
when sum(oi.quantity*oi.list_price) >100000 then '10%'
when sum(oi.quantity*oi.list_price) >50000 then '5%'
else '2%'
end bonus
from sales.orders o join sales.order_items oi
on o.order_id=oi.order_id
group by staff_id



declare @qty int=8

if @qty<5
 print 'urgent reorder'
else if @qty<15
 print 'normal reorder'
else
 print 'ok'


 select c.customer_id ,
isnull(sum(oi.quantity*oi.list_price),0) total ,
case
when sum(oi.quantity*oi.list_price) is null then 'no orders'
when sum(oi.quantity*oi.list_price)>10000 then 'platinum'
when sum(oi.quantity*oi.list_price)>5000 then 'gold'
else 'silver'
end tier
from sales.customers c
left join sales.orders o
on c.customer_id=o.customer_id
left join sales.order_items oi
on o.order_id=oi.order_id
group by c.customer_id



create proc sp_DiscontinueProduct
@pid int
as
begin
if exists(select * from sales.order_items where product_id=@pid)
 print 'product has orders'
else
begin
 delete from production.stocks where product_id=@pid
 print 'done'
end
end
