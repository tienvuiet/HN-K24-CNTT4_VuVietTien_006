create database hackathon;
use hackathon;

drop table Payment;

create table Creator(
  creator_id varchar(5) primary key, 
  creator_name varchar(100),
  creator_email varchar(100) unique, 
  creator_phone varchar(15) unique, 
  creator_platform varchar(50) 
);
create table Studio(
  studio_id varchar(5) primary key, 
  studio_name varchar(100), 
  studio_location varchar(100),
  hourly_price decimal(10,2), 
  studio_status varchar(20)
);

create table LiveSession(
 session_id int primary key auto_increment, 
 creator_id varchar(5), 
 studio_id varchar(5),
 session_date date, 
 duration_hours int , 
 foreign key(creator_id) references Creator(creator_id),
 foreign key(studio_id) references Studio(studio_id)
);
create table Payment(
 payment_id int primary key auto_increment,
 session_id int ,
 payment_method varchar(50),
 payment_amount decimal(10,2),
 payment_date date,
 foreign key(session_id) references LiveSession(session_id)
);

-- chen du lieu
-- bang creator
insert into Creator(creator_id,creator_name, creator_email,creator_phone,creator_platform)
value
   ('CR01', 'Nguyen Van A', 'a@live.com', 0901111111,'tiktok' ),
   ('CR02', 'Le Thi B', 'b@live.com', 0902222222,'youtube' ),
   ('CR03', 'Le Minh C', 'c@live.com', 0903333333,'facebook' ),
   ('CR04', 'Pham Thi D', 'd@live.com', 0904444444,'tiktok' ),
   ('CR05', 'Vu Hoang E', 'e@live.com', 0905555555,'shopee live' );
-- bang studio
insert into Studio(studio_id,studio_name,studio_location,hourly_price,studio_status)
value 
   ('ST01', 'Studio A', 'Ha Noi', '20.00', 'Available'),
   ('ST02', 'Studio B', 'HCM', '25.00', 'Available'),
   ('ST03', 'Studio C', 'Da Nang', '30.00', 'Booked'),
   ('ST04', 'Studio D', 'Ha Noi', '22.00', 'Available'),
   ('ST05', 'Studio E', 'Can Tho', '18.00', 'Maintenance');
   
-- bang liveSession
insert into LiveSession(creator_id,studio_id,session_date,duration_hours)
value 
   ('CR01','ST01', '2025-05-01',3),
   ('CR02','ST02', '2025-05-02',4),
   ('CR03','ST03', '2025-05-03',2),
   ('CR01','ST04', '2025-05-04',5),
   ('CR05','ST02', '2025-05-05',1);
   
-- bang payment
insert into Payment(session_id,payment_method,payment_amount,payment_date)
value
    (1,'Cash',60.00, '2025-05-01'),
    (2,'Credit Card',100.00, '2025-05-02'),
	(3,'Bank Transfer',60.00, '2025-05-03'),
	(4,'Credit Card',110.00, '2025-05-04'),
	(5,'Cash',25.00, '2025-05-05');
    
-- 3. Cập nhật creator_platform của creator CR03 thành "YouTube".(5 điểm)
update Creator
set creator_platform = 'YouTube'
where creator_id = 'CR03';
-- 4. Do studio ST05 hoạt động trở lại, cập nhật studio_status = 'Available' và giảm hourly_price 10%.
update Studio
set studio_status = 'Available' , hourly_price = hourly_price - hourly_price*0.1
where studio_id = 'ST05';
-- 5. Xóa các payment có payment_method = 'Cash' và payment_date trước ngày 2025-05-03. (5 điểm)
delete from Payment
where payment_method = 'Cash' and payment_date < '2025-05-03';

-- PHẦN 2: Truy vấn dữ liệu cơ bản
-- Liệt kê studio có studio_status = 'Available' và hourly_price > 20.
select *from Studio
where studio_status = 'Available' and hourly_price > 20;
-- Lấy thông tin creator (creator_name, creator_phone) có nền tảng là tiktok.(5 điểm)
select creator_name, creator_phone
from Creator
where creator_platform = 'tiktok';
--  Hiển thị danh sách studio gồm studio_id, studio_name, hourly_price sắp xếp theo giá thuê giảm dần.
select studio_id, studio_name, hourly_price
from Studio
order by hourly_price desc;
-- Lấy 3 payment đầu tiên có payment_method = 'Credit Card'
select *
from Payment
where payment_method = 'Credit Card'
limit 3;
-- Hiển thị danh sách creator gồm creator_id, creator_name bỏ qua 2 bản ghi đầu và lấy 2 bản ghi tiếp theo.(5 điểm)
select creator_id, creator_name
from Creator 
limit 2 offset 2;


-- PHẦN 3: Truy vấn dữ liệu nâng cao
-- Hiển thị danh sách livestream gồm: session_id, creator_name, studio_name, duration_hours, payment_amount.
select l.session_id, cr.creator_name, st.studio_name, l.duration_hours, pm.payment_amount
from LiveSession l
join Creator cr on cr.creator_id = l.creator_id
join Studio st on st.studio_id = l.studio_id
join Payment pm on pm.session_id = l.session_id;
-- Liệt kê tất cả studio và số lần được sử dụng (kể cả studio chưa từng được thuê). 
select st.studio_id, count(ls.studio_id)
from Studio st
left join LiveSession ls on ls.studio_id = st.studio_id
group by st.studio_id;
-- Tính tổng doanh thu theo từng payment_method .
select payment_method, sum(payment_amount) as total_revenue
from Payment
group by payment_method;


-- Thống kê số session của mỗi creator chỉ hiển thị creator có từ 2 session trở lên. (5 điểm)
select cr.creator_id,cr.creator_name , count(ls.creator_id) as tongSession
from Creator cr
left join LiveSession ls on ls.creator_id = cr.creator_id
group by cr.creator_id,cr.creator_name 
having tongSession >= 2;
--  Lấy studio có hourly_price cao hơn mức trung bình của tất cả studio. (5 điểm)
select  studio_id, studio_name, hourly_price
from Studio
where hourly_price > (select avg(hourly_price) from Studio);

-- Hiển thị creator_name, creator_email của những creator đã từng livestream tại Studio B.
select  cr.creator_name, cr.creator_email
from Creator cr
join LiveSession ls on ls.creator_id = cr.creator_id
join Studio st on st.studio_id = ls.studio_id
where st.studio_name = 'Studio B';


-- Hiển thị báo cáo tổng hợp gồm: session_id, creator_name, studio_name, payment_method, payment_amount.
select l.session_id,
       cr.creator_name,
       st.studio_name,
       p.payment_method,
       p.payment_amount
from LiveSession l
join Creator cr on cr.creator_id = l.creator_id
join Studio st on st.studio_id = l.studio_id
left join Payment p on p.session_id = l.session_id
order by l.session_id;
