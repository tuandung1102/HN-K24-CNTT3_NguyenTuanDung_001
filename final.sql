CREATE DATABASE finalsql;
USE finalsql;

/*==========Phần 1==========*/

CREATE TABLE Shippers (
    DriverID INT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Phone VARCHAR(15) UNIQUE NOT NULL,
    LicenseType VARCHAR(10) NOT NULL,
    Rating DECIMAL(3,1) DEFAULT 5.0 CHECK (Rating BETWEEN 0 AND 5)
);

CREATE TABLE Vehicle_Details (
    VehicleID INT PRIMARY KEY,
    DriverID INT NOT NULL,
    LicensePlate VARCHAR(20) UNIQUE NOT NULL,
    VehicleType ENUM('Tải', 'Xe máy', 'Container') NOT NULL,
    MaxPayload DECIMAL(10,2) NOT NULL CHECK (MaxPayload > 0),
    FOREIGN KEY (DriverID) REFERENCES Shippers(DriverID) ON DELETE CASCADE
);

CREATE TABLE Shipments (
    ShipmentID INT PRIMARY KEY,
    ItemName VARCHAR(150) NOT NULL,
    ActualWeight DECIMAL(10,2) NOT NULL CHECK (ActualWeight > 0),
    ItemValue DECIMAL(15,2) NOT NULL,
    Status ENUM('In Transit', 'Delivered', 'Returned') NOT NULL
);

CREATE TABLE Delivery_Orders (
    OrderID INT PRIMARY KEY,
    ShipmentID INT NOT NULL,
    DriverID INT NOT NULL,
    DispatchTime DATETIME DEFAULT CURRENT_TIMESTAMP,
    TransportFee DECIMAL(12,2) NOT NULL,
    OrderStatus ENUM('Pending', 'Processing', 'Finished') NOT NULL,
    FOREIGN KEY (ShipmentID) REFERENCES Shipments(ShipmentID) ON DELETE RESTRICT,
    FOREIGN KEY (DriverID) REFERENCES Shippers(DriverID) ON DELETE RESTRICT
);

CREATE TABLE Delivery_Log (
    LogID INT PRIMARY KEY,
    OrderID INT NOT NULL,
    CurrentLocation VARCHAR(150) NOT NULL,
    LogTime DATETIME NOT NULL,
    Note VARCHAR(200) NOT NULL,
    FOREIGN KEY (OrderID) REFERENCES Delivery_Orders(OrderID) ON DELETE CASCADE
);

INSERT INTO Shippers(DriverID, FullName, Phone, LicenseType, Rating) VALUES
(1,'Nguyen Van An','0901234567','C',4.8),
(2,'Tran Thi Binh','0912345678','A2',5.0),
(3,'Le Hoang Nam','0983456789','FC',4.2),
(4,'Pham Minh Duc','0354567890','B2',4.9),
(5,'Hoang Quoc Viet','0775678901','C',4.7);

INSERT INTO Vehicle_Details(VehicleID, DriverID, LicensePlate, VehicleType, MaxPayload) VALUES
(101,1,'29C-123.45','Tải',3500),
(102,2,'59A-888.88','Xe máy',500),
(103,3,'15R-999.99','Container',32000),
(104,4,'30F-111.22','Tải',1500),
(105,5,'43C-444.55','Tải',5000);

INSERT INTO Shipments(ShipmentID, ItemName, ActualWeight, ItemValue, Status) VALUES
(5001,'Smart TV Samsung 55 inch',25.5,15000000,'In Transit'),
(5002,'Laptop Dell XPS',2.0,35000000,'Delivered'),
(5003,'Máy nén khí công nghiệp',450.0,120000000,'In Transit'),
(5004,'Thùng trái cây nhập khẩu',15.0,2500000,'Returned'),
(5005,'Máy giặt LG Inverter',70.0,9500000,'In Transit');

INSERT INTO Delivery_Orders(OrderID, ShipmentID, DriverID, DispatchTime, TransportFee, OrderStatus) VALUES
(9001, 5001, 1,'2024-05-20 08:00:00',2000000,'Processing'),
(9002, 5002, 2,'2024-05-20 09:30:00',3500000,'Finished'),
(9003, 5003, 3,'2024-05-20 10:15:00',2500000,'Processing'),
(9004, 5004, 5,'2024-05-21 07:00:00',1500000,'Finished'),
(9005, 5005, 4,'2024-05-21 08:45:00',2500000,'Pending');

INSERT INTO Delivery_Log(LogID, OrderID, CurrentLocation, LogTime, Note) VALUES
(1, 9001,'Kho tổng (Hà Nội)','2021-05-15 08:15:00','Rời kho'),
(2, 9001,'Trạm thu phí Phủ Lý','2021-05-17 10:00:00','Đang giao'),
(3, 9002,'Quận 1, TP.HCM','2024-05-19 10:30:00','Đã đến điểm đích'),
(4, 9003,'Cảng Hải Phòng','2024-05-20 11:00:00','Rời kho'),
(5, 9004,'Kho hoàn hàng (Đà Nẵng)','2024-05-21 14:00:00','Đã nhập kho trả hàng');

/*Câu a*/
UPDATE Delivery_Orders do
JOIN Shipments sh ON do.ShipmentID = sh.ShipmentID
SET do.TransportFee = do.TransportFee * 1.10
WHERE do.OrderStatus = 'Finished'
  AND sh.ActualWeight > 100;

/*Câu b*/
DELETE FROM Delivery_Log 
WHERE LogTime < '2024-05-17 00:00:00';

/*==========Phần 2==========*/

/*Câu 1*/
SELECT LicensePlate, VehicleType, MaxPayload
FROM Vehicle_Details
WHERE MaxPayload > 5000
   OR (VehicleType = 'Container' AND MaxPayload < 2000);

/*Câu 2*/
SELECT FullName, Phone
FROM Shippers
WHERE Rating BETWEEN 4.5 AND 5.0
  AND Phone LIKE '090%';

/*Câu 3*/
SELECT ShipmentID, ItemName, ActualWeight, ItemValue, Status
FROM Shipments
ORDER BY ItemValue DESC
LIMIT 2 OFFSET 2;

/*==========Phần 3==========*/

/*Câu 1*/
SELECT s.FullName, sh.ShipmentID, sh.ItemName, d.TransportFee, d.DispatchTime
FROM Delivery_Orders d
JOIN Shippers s ON d.DriverID = s.DriverID
JOIN Shipments sh ON d.ShipmentID = sh.ShipmentID;

/*Câu 2*/
SELECT s.DriverID, s.FullName, SUM(d.TransportFee) AS TotalFee
FROM Delivery_Orders d
JOIN Shippers s ON d.DriverID = s.DriverID
GROUP BY s.DriverID, s.FullName
HAVING SUM(d.TransportFee) > 3000000;

/*Câu 3*/
SELECT DriverID, FullName, Rating
FROM Shippers
WHERE Rating = (SELECT MAX(Rating) FROM Shippers);

/*==========Phần 4==========*/

/*Câu 1*/
CREATE INDEX idx_shipment_status_value 
ON Shipments (Status, ItemValue);

/*Câu 2*/
CREATE VIEW vw_driver_performance AS
SELECT 
    s.FullName,
    COUNT(do.OrderID) AS TotalTrips,
    COALESCE(SUM(do.TransportFee), 0) AS TotalRevenue
FROM Shippers s
LEFT JOIN Delivery_Orders do ON s.DriverID = do.DriverID 
    AND do.OrderStatus != 'Cancelled'  
GROUP BY s.DriverID, s.FullName;

/*==========Phần 5==========*/

DELIMITER //
CREATE TRIGGER trg_after_delivery_finish
AFTER UPDATE ON Delivery_Orders
FOR EACH ROW
BEGIN
    IF NEW.OrderStatus = 'Finished' AND OLD.OrderStatus != 'Finished' THEN
        INSERT INTO Delivery_Log (OrderID, CurrentLocation, LogTime, Note)
        VALUES (NEW.OrderID, 'Tại điểm đích', NOW(), 'Delivery Completed Successfully');
    END IF;
END //

CREATE TRIGGER trg_update_driver_rating
AFTER INSERT ON Delivery_Orders
FOR EACH ROW
BEGIN
    IF NEW.OrderStatus = 'Finished' THEN
        UPDATE Shippers
        SET Rating = LEAST(Rating + 0.1, 5.0)
        WHERE DriverID = NEW.DriverID;
    END IF;
END //
DELIMITER ;

/*==========Phần 6==========*/

DELIMITER //

CREATE PROCEDURE sp_check_payload_status(
    IN p_VehicleID INT,
    OUT p_message VARCHAR(50)
)
BEGIN
    DECLARE v_max_payload DECIMAL(10,2);
    DECLARE v_total_weight DECIMAL(10,2) DEFAULT 0;

    SELECT MaxPayload INTO v_max_payload
    FROM Vehicle_Details WHERE VehicleID = p_VehicleID;

    SELECT COALESCE(SUM(sh.ActualWeight), 0) INTO v_total_weight
    FROM Delivery_Orders do
    JOIN Shipments sh ON do.ShipmentID = sh.ShipmentID
    JOIN Vehicle_Details vd ON do.DriverID = vd.DriverID
    WHERE vd.VehicleID = p_VehicleID
      AND do.OrderStatus IN ('Pending', 'Processing', 'In Transit');

    IF v_total_weight > v_max_payload THEN
        SET p_message = 'Quá tải';
    ELSEIF v_total_weight = v_max_payload THEN
        SET p_message = 'Đầy tải';
    ELSE
        SET p_message = 'An toàn';
    END IF;
END //
DELIMITER ;
