DROP DATABASE IF EXISTS baikiemtracuoimon;
CREATE DATABASE baikiemtracuoimon;
USE  baikiemtracuoimon;


CREATE TABLE shippers(
driver_id INT AUTO_INCREMENT PRIMARY KEY,
full_name VARCHAR(50) NOT NULL,
phone_number VARCHAR(50) NOT NULL UNIQUE ,
license_type VARCHAR(50) NOT NULL,
rating DECIMAL(2,1) DEFAULT  5.0 CHECK (rating BETWEEN 0.0 AND 5.0)
);

CREATE TABLE vehicle_details(
vehicle_id INT AUTO_INCREMENT PRIMARY KEY,
driver_id  INT NOT NULL,
license_plate VARCHAR(50) NOT NULL UNIQUE ,
vehicle_type  enum('Truck', 'Motorbike', 'Contaier') NOT NULL,
max_payload INT CHECK  (max_payload >0 ),
FOREIGN KEY (driver_id ) REFERENCES  shippers (driver_id)
);
DROP TABLE IF EXISTS  shipment;
CREATE TABLE shipment(
shipment_id  INT AUTO_INCREMENT PRIMARY KEY,
product_name VARCHAR(50) NOT NULL,
actual_weight decimal(4,1)  CHECK (actual_weight >0),
shipment_value DECIMAL(12,2) NOT NULL,
shipment_status  ENUM('In Trasit', 'Delivered', 'Returned') NOT NULL 
);
CREATE TABLE delivery_orders(
order_id INT AUTO_INCREMENT PRIMARY KEY,
shipment_id  INT NOT NULL,
driver_id INT NOT NULL,
vehicle_id INT NOT NULL,
assigned_time DATETIME DEFAULT CURRENT_TIMESTAMP,
shipping_fee DECIMAL(12,2) NOT NULL,
order_status ENUM('Pending', 'Processing', 'Finished','Returned'),
FOREIGN KEY (shipment_id  ) REFERENCES  shipment (shipment_id ),
FOREIGN KEY (driver_id ) REFERENCES  shippers (driver_id),
FOREIGN KEY (vehicle_id ) REFERENCES  vehicle_details (vehicle_id)
);
CREATE TABLE delivery_log(
log_id INT AUTO_INCREMENT PRIMARY KEY,
order_id INT NOT NULL,
current_location VARCHAR(50) NOT NULL,
log_time DATETIME NOT NULL ,
note TEXT ,
FOREIGN KEY (order_id ) REFERENCES  delivery_orders   (order_id)
);

INSERT INTO shippers
VALUES
(1,'Nguyễn VĂn An', '0901234567', 'C', 4.8),
(2,'Tran Thi Binh', '0912345678', 'A2', 5.0),
(3,'Le Hoang Nam ', '0983456789', 'FC', 4.2),
(4,'Pham Minh Duc', '0354567890', 'B2', 4.9),
(5,'Hoang Quoc Viet', '077567890', 'C', 4.7);

INSERT INTO vehicle_details
VALUES
(101, 1, '29C-123.45', 'Truck', 3500),
(102, 2, '59A-888.88', 'Motorbike', 500),
(103, 3, '19R-999.99', 'Contaier', 32000),
(104, 4, '30F-111.22', 'Truck', 1500),
(105, 5, '43C-444.55', 'Truck', 5000);

INSERT INTO  shipment
VALUES 
(5001, 'Smart Tv Samsung 55 inch', 25, 15000000,'In Trasit'),
(5002 , 'Laptop Dell XPs', 2, 35000000,'Delivered'),
(5003, 'Smart Tv Samsung 55 inch', 450, 120000000,'In Trasit'),
(5004, 'Smart Tv Samsung 55 inch', 115, 2500000,'Returned'),
(5005, 'Smart Tv Samsung 55 inch', 70, 9500000,'In Trasit');

INSERT INTO delivery_orders
VALUES 
(9001,5001, 1,101, '2024-05-20 08:00:00',20000000,'Processing'),
(9002,5002, 2,103, '2024-05-20 09:30:00',35000000,'Finished'),
(9003,5003, 3,103, '2024-05-20 10:15:00',25000000,'Processing'),
(9004,5004, 5,104, '2024-05-20 07:00:00',15000000,'Finished'),
(9005,5005, 4,105, '2024-05-20 08:45:00',25000000,'Pending');

INSERT INTO delivery_log
VALUES 
(1,9001, 'Kho tổng Hà Nội', '2024-05-20 08:15:00','Rời kho'),
(2,9001, 'trạm thu phí phú lý', '2024-05-20 10:00:00',35000000,'Đang giao'),
(3,9002, 'quận 1 TP HCM', '2024-05-20 10:30:00',25000000,'đã đến điểm '),
(4,9003, 'Cảng Hải Phong',  '2024-05-20 11:00:00',15000000,'Rời kho'),
(5,9004, 'Kho Hoàn Hàng' ,'2024-05-20 14:00:00',25000000,'Đã nhập kho trả hàng');


set SQL_SAFE_UPDATES = 0 ;
update delivery_orders as   dor
join shipment as s
on  dor.shipment_id = s.shipment_id
set shipping_fee =shipping_fee * 1.1
where dor.order_status = 'Finished' and s.actual_weight > 100 ;

DELETE FROM delivery_log
WHERE log_time < '2024-05-21';


SELECT license_plate, vehicle_type ,max_payload
FROM  vehicle_details
WHERE max_payload > 5000 OR vehicle_type  = 'Contaier';

SELECT full_name,phone_number ,rating
FROM  shippers
WHERE (rating BETWEEN 4.5 AND 5.0)
AND phone_number like('090%');

select * 
from shipment
order by  shipment_value DESC 
LIMIT 2;

SELECT  s.full_name, COUNT(dor.shipping_fee )
FROM delivery_orders as dor
join shippers as s
on  s.driver_id = dor.driver_id 
group by s.full_name 
having count(dor.shipping_fee) > 3000000;

select *
from shippers
where rating = (select max(rating) from shippers);

create index idx_shipement_status_valueon on shipment(shipment_status,shipment_value);
select * from  idx_shipement_status_value;

create or replace view vw_driver_performance as
select 