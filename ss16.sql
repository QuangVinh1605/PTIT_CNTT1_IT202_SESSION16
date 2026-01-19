
create database quanlybanhang;
use quanlybanhang;

-- 2.2 tạo các bảng dữ liệu
-- bảng khách hàng
create table customers (
    customer_id int primary key auto_increment,
    customer_name varchar(100) not null,
    phone varchar(20) not null unique,
    address varchar(255)
);

-- bảng sản phẩm
create table products (
    product_id int primary key auto_increment,
    product_name varchar(100) not null unique,
    price decimal(10,2) not null,
    quantity int not null check (quantity >= 0),
    category varchar(50) not null
);

-- bảng nhân viên
create table employees (
    employee_id int primary key auto_increment,
    employee_name varchar(100) not null,
    birthday date,
    position varchar(50) not null,
    salary decimal(10,2) not null,
    revenue decimal(10,2) default 0
);

-- bảng đơn hàng
create table orders (
    order_id int primary key auto_increment,
    customer_id int,
    employee_id int,
    order_date datetime default current_timestamp,
    total_amount decimal(10,2) default 0,
    foreign key (customer_id) references customers(customer_id),
    foreign key (employee_id) references employees(employee_id)
);

-- bảng chi tiết đơn hàng
create table orderdetails (
    order_detail_id int primary key auto_increment,
    order_id int,
    product_id int,
    quantity int not null check (quantity > 0),
    unit_price decimal(10,2) not null,
    foreign key (order_id) references orders(order_id),
    foreign key (product_id) references products(product_id)
);

-- 3.1 thêm cột email vào bảng customers
alter table customers add column email varchar(100) not null unique;

-- 3.2 xóa cột ngày sinh khỏi bảng employees
alter table employees drop column birthday;

-- câu 4: chèn dữ liệu mẫu
insert into customers (customer_name, phone, address, email) values
('nguyen van a', '0901234567', 'ha noi', 'a@gmail.com'),
('tran thi b', '0902345678', 'da nang', 'b@gmail.com'),
('le van c', '0903456789', 'hcm', 'c@gmail.com'),
('pham minh d', '0904567890', 'can tho', 'd@gmail.com'),
('hoang anh e', '0905678901', 'hai phong', 'e@gmail.com');

insert into products (product_name, price, quantity, category) values
('iphone 15', 1200.00, 50, 'phone'),
('laptop dell xps', 1500.00, 20, 'laptop'),
('macbook m3', 2000.00, 15, 'laptop'),
('airpods pro', 250.00, 100, 'accessories'),
('samsung s24', 1100.00, 40, 'phone');

insert into employees (employee_name, position, salary) values
('nv sales 1', 'nhân viên bán hàng', 1000.00),
('nv sales 2', 'nhân viên bán hàng', 1100.00),
('nv sales 3', 'nhân viên bán hàng', 1050.00),
('manager 1', 'quản lý', 2000.00),
('nv sales 4', 'nhân viên bán hàng', 950.00);

insert into orders (customer_id, employee_id, total_amount) values
(1, 1, 2700.00), (2, 2, 1500.00), (3, 1, 250.00), (1, 3, 1100.00), (4, 2, 2000.00);

insert into orderdetails (order_id, product_id, quantity, unit_price) values
(1, 1, 1, 1200.00), (1, 2, 1, 1500.00), (2, 2, 1, 1500.00), (3, 4, 1, 250.00), (4, 5, 1, 1100.00);

-- câu 5: truy vấn cơ bản
-- 5.1 danh sách khách hàng
select customer_id, customer_name, email, phone, address from customers;

-- 5.2 sửa thông tin sản phẩm
update products 
set product_name = 'laptop dell xps2', price = 99.99 
where product_id = 1;

-- 5.3 thông tin đơn hàng
select o.order_id, c.customer_name, e.employee_name, o.total_amount, o.order_date
from orders o
join customers c on o.customer_id = c.customer_id
join employees e on o.employee_id = e.employee_id;

-- câu 6: truy vấn đầy đủ
-- 6.1 đếm số đơn hàng mỗi khách
select c.customer_id, c.customer_name, count(o.order_id) as total_orders
from customers c
left join orders o on c.customer_id = o.customer_id
group by c.customer_id, c.customer_name;

-- 6.2 doanh thu nhân viên năm hiện tại
select e.employee_id, e.employee_name, sum(o.total_amount) as revenue
from employees e
join orders o on e.employee_id = o.employee_id
where year(o.order_date) = year(curdate())
group by e.employee_id, e.employee_name;

-- câu 7: truy vấn nâng cao
-- 7.1 khách chưa từng đặt hàng
select customer_id, customer_name 
from customers 
where customer_id not in (select distinct customer_id from orders);

-- 7.2 sản phẩm giá cao hơn mức trung bình
select * from products 
where price > (select avg(price) from products);

-- câu 8: tạo view
create view view_order_list as
select o.order_id, c.customer_name, e.employee_name, o.total_amount, o.order_date
from orders o
join customers c on o.customer_id = c.customer_id
join employees e on o.employee_id = e.employee_id
order by o.order_date desc;

-- 8.1 kiểm tra view danh sách đơn hàng
select * from view_order_list;

-- 8.2 kiểm tra view chi tiết đơn hàng sản phẩm
select * from view_order_detail_product;

use quanlybanhang;

-- 9.1 thủ tục thêm nhân viên
drop procedure if exists proc_insert_employee;
delimiter //
create procedure proc_insert_employee(
    in p_name varchar(100), 
    in p_position varchar(50), 
    in p_salary decimal(10,2),
    out p_new_id int
)
begin
    insert into employees (employee_name, position, salary) 
    values (p_name, p_position, p_salary);
    set p_new_id = last_insert_id();
end //
delimiter ;

-- 9.2 thủ tục lấy chi tiết đơn hàng
drop procedure if exists proc_get_orderdetails;
delimiter //
create procedure proc_get_orderdetails(in p_order_id int)
begin
    select * from orderdetails where order_id = p_order_id;
end //
delimiter ;

-- 9.3 thủ tục đếm số loại sản phẩm trong đơn hàng
drop procedure if exists proc_cal_total_amount_by_order;
delimiter //
create procedure proc_cal_total_amount_by_order(in p_order_id int, out p_count int)
begin
    select count(distinct product_id) into p_count 
    from orderdetails 
    where order_id = p_order_id;
end //
delimiter ;
-- test 9.1: thêm nhân viên và lấy id
set @new_id = 0;
call proc_insert_employee('nguyen van test', 'nhân viên mới', 1200.00, @new_id);
select @new_id as ma_nhan_vien_vua_them;

-- test 9.2: lấy chi tiết của đơn hàng số 1
call proc_get_orderdetails(1);

-- test 9.3: đếm số loại sản phẩm trong đơn hàng số 1
set @product_count = 0;
call proc_cal_total_amount_by_order(1, @product_count);
select @product_count as so_loai_san_pham;
-- câu 10: tạo trigger cập nhật kho
delimiter //
create trigger trigger_after_insert_order_details
before insert on orderdetails
for each row
begin
    declare stock_qty int;
    select quantity into stock_qty from products where product_id = new.product_id;
    
    if stock_qty < new.quantity then
        signal sqlstate '45000' set message_text = 'số lượng sản phẩm trong kho không đủ';
    else
        update products set quantity = quantity - new.quantity where product_id = new.product_id;
    end if;
end //
delimiter ;

-- bước 1: xem số lượng sản phẩm id = 1 hiện tại
select product_id, product_name, quantity from products where product_id = 1;

-- bước 2: test trường hợp thành công (mua số lượng ít hơn tồn kho)
insert into orderdetails (order_id, product_id, quantity, unit_price) 
values (1, 1, 2, 50.00);

-- bước 3: xem lại số lượng tồn kho (sẽ thấy bị trừ đi 2)
select product_id, product_name, quantity from products where product_id = 1;

-- bước 4: test trường hợp lỗi (mua số lượng lớn hơn tồn kho)
-- giả sử tồn kho còn 48, mình đặt mua 100 -> sẽ báo lỗi "số lượng sản phẩm trong kho không đủ"
insert into orderdetails (order_id, product_id, quantity, unit_price) 
values (1, 1, 100, 50.00);

-- câu 11: quản lý transaction
delimiter //
create procedure proc_insert_order_details(
    in p_order_id int, 
    in p_product_id int, 
    in p_quantity int, 
    in p_price decimal(10,2)
)
begin
    declare exit handler for sqlexception
    begin
        rollback;
        resignal;
    end;

    start transaction;
        if not exists (select 1 from orders where order_id = p_order_id) then
            signal sqlstate '45000' set message_text = 'không tồn tại mã hóa đơn';
        end if;

        insert into orderdetails (order_id, product_id, quantity, unit_price)
        values (p_order_id, p_product_id, p_quantity, p_price);

        update orders set total_amount = total_amount + (p_quantity * p_price)
        where order_id = p_order_id;
    commit;
end //
delimiter ;

-- bước 1: xem số lượng sản phẩm id = 1 hiện tại
select product_id, product_name, quantity from products where product_id = 1;

-- bước 2: test trường hợp thành công (mua số lượng ít hơn tồn kho)
insert into orderdetails (order_id, product_id, quantity, unit_price) 
values (1, 1, 2, 50.00);

-- bước 3: xem lại số lượng tồn kho (sẽ thấy bị trừ đi 2)
select product_id, product_name, quantity from products where product_id = 1;

-- bước 4: test trường hợp lỗi (mua số lượng lớn hơn tồn kho)
-- giả sử tồn kho còn 48, mình đặt mua 100 -> sẽ báo lỗi "số lượng sản phẩm trong kho không đủ"
insert into orderdetails (order_id, product_id, quantity, unit_price) 
values (1, 1, 100, 50.00);