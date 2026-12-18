-- HOTEL BOOKING SYSTEM: COMPLETE DBMS SQL SCRIPT
-- Pranay Gupta | Roll No. 2510992951 | Section G16

-- PART 1. PHASE 3 TABLES, SAMPLE DATA AND READ-ONLY CHECKS

-- Hotel Booking System - Phase 3 complete setup with sample data
-- Pranay Gupta, Roll No. 2510992951, Section G16

CREATE DATABASE IF NOT EXISTS hotel_booking_db;
USE hotel_booking_db;

CREATE TABLE Guest (
  Guest_ID INT NOT NULL AUTO_INCREMENT,
  First_Name VARCHAR(50) NOT NULL,
  Middle_Name VARCHAR(50) NULL,
  Last_Name VARCHAR(50) NOT NULL,
  Gender VARCHAR(20) NULL,
  Date_of_Birth DATE NULL,
  Phone VARCHAR(20) NOT NULL,
  Email VARCHAR(255) NOT NULL,
  Address VARCHAR(255) NULL,
  ID_Proof_Type VARCHAR(40) NOT NULL,
  ID_Proof_Number VARCHAR(80) NOT NULL,
  Registration_Date DATE NOT NULL DEFAULT (CURRENT_DATE),
  CONSTRAINT pk_guest PRIMARY KEY (Guest_ID),
  CONSTRAINT uq_guest_email UNIQUE (Email),
  CONSTRAINT uq_guest_idproof UNIQUE (ID_Proof_Number)
);

CREATE TABLE Hotel_Branch (
  Branch_ID INT NOT NULL AUTO_INCREMENT,
  Branch_Name VARCHAR(100) NOT NULL,
  City VARCHAR(60) NOT NULL,
  Address VARCHAR(255) NOT NULL,
  Contact_Number VARCHAR(20) NOT NULL,
  Star_Rating DECIMAL(2,1) NULL,
  CONSTRAINT pk_branch PRIMARY KEY (Branch_ID),
  CONSTRAINT chk_branch_star CHECK (Star_Rating BETWEEN 1 AND 5)
);

CREATE TABLE Room_Type (
  RoomType_ID INT NOT NULL AUTO_INCREMENT,
  Type_Name VARCHAR(50) NOT NULL,
  Base_Price DECIMAL(10,2) NOT NULL,
  Max_Occupancy INT NOT NULL,
  Description VARCHAR(300) NULL,
  CONSTRAINT pk_room_type PRIMARY KEY (RoomType_ID),
  CONSTRAINT uq_room_type_name UNIQUE (Type_Name),
  CONSTRAINT chk_rt_price CHECK (Base_Price >= 0),
  CONSTRAINT chk_rt_occ CHECK (Max_Occupancy > 0)
);

CREATE TABLE Room (
  Room_ID INT NOT NULL AUTO_INCREMENT,
  Branch_ID INT NOT NULL,
  RoomType_ID INT NOT NULL,
  Room_Number VARCHAR(20) NOT NULL,
  Floor INT NULL,
  Status VARCHAR(20) NOT NULL DEFAULT 'Available',
  CONSTRAINT pk_room PRIMARY KEY (Room_ID),
  CONSTRAINT uq_room_branch_number UNIQUE (Branch_ID, Room_Number),
  CONSTRAINT fk_room_branch FOREIGN KEY (Branch_ID)
    REFERENCES Hotel_Branch (Branch_ID) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_room_type FOREIGN KEY (RoomType_ID)
    REFERENCES Room_Type (RoomType_ID) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_room_status CHECK
    (Status IN ('Available','Occupied','Reserved','Under Maintenance'))
);

CREATE TABLE Staff (
  Staff_ID INT NOT NULL AUTO_INCREMENT,
  Branch_ID INT NOT NULL,
  First_Name VARCHAR(50) NOT NULL,
  Last_Name VARCHAR(50) NOT NULL,
  Role VARCHAR(50) NOT NULL,
  Phone VARCHAR(20) NOT NULL,
  Email VARCHAR(255) NOT NULL,
  Shift VARCHAR(30) NULL,
  Employment_Status VARCHAR(20) NOT NULL DEFAULT 'Active',
  CONSTRAINT pk_staff PRIMARY KEY (Staff_ID),
  CONSTRAINT uq_staff_email UNIQUE (Email),
  CONSTRAINT fk_staff_branch FOREIGN KEY (Branch_ID)
    REFERENCES Hotel_Branch (Branch_ID) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_staff_status CHECK
    (Employment_Status IN ('Active','On Leave','Inactive'))
);

CREATE TABLE Staff_Language (
  Staff_ID INT NOT NULL,
  Language VARCHAR(50) NOT NULL,
  CONSTRAINT pk_staff_language PRIMARY KEY (Staff_ID, Language),
  CONSTRAINT fk_sl_staff FOREIGN KEY (Staff_ID)
    REFERENCES Staff (Staff_ID) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE Booking (
  Booking_ID BIGINT NOT NULL AUTO_INCREMENT,
  Guest_ID INT NOT NULL,
  Room_ID INT NOT NULL,
  Booking_Date DATE NOT NULL,
  Check_In_Date DATE NOT NULL,
  Check_Out_Date DATE NULL,
  Number_of_Guests INT NOT NULL,
  Status VARCHAR(20) NOT NULL DEFAULT 'Confirmed',
  CONSTRAINT pk_booking PRIMARY KEY (Booking_ID),
  CONSTRAINT fk_booking_guest FOREIGN KEY (Guest_ID)
    REFERENCES Guest (Guest_ID) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_booking_room FOREIGN KEY (Room_ID)
    REFERENCES Room (Room_ID) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_booking_guests CHECK (Number_of_Guests > 0),
  CONSTRAINT chk_booking_dates CHECK
    (Check_Out_Date IS NULL OR Check_Out_Date >= Check_In_Date),
  CONSTRAINT chk_booking_status CHECK
    (Status IN ('Confirmed','Checked-In','Checked-Out','Cancelled','No-Show')),
  CONSTRAINT chk_booking_checkout CHECK
    (Status <> 'Checked-Out' OR Check_Out_Date IS NOT NULL)
);

CREATE TABLE Payment (
  Payment_ID BIGINT NOT NULL AUTO_INCREMENT,
  Booking_ID BIGINT NOT NULL,
  Payment_Date DATETIME NOT NULL,
  Amount DECIMAL(10,2) NOT NULL,
  Payment_Method VARCHAR(30) NOT NULL,
  Transaction_Reference VARCHAR(100) NULL,
  Payment_Status VARCHAR(20) NOT NULL DEFAULT 'Pending',
  CONSTRAINT pk_payment PRIMARY KEY (Payment_ID),
  CONSTRAINT uq_payment_txn UNIQUE (Transaction_Reference),
  CONSTRAINT fk_payment_booking FOREIGN KEY (Booking_ID)
    REFERENCES Booking (Booking_ID) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_payment_amount CHECK (Amount > 0),
  CONSTRAINT chk_payment_status CHECK
    (Payment_Status IN ('Successful','Pending','Failed','Refunded'))
);

CREATE TABLE Service (
  Service_ID INT NOT NULL AUTO_INCREMENT,
  Service_Name VARCHAR(100) NOT NULL,
  Category VARCHAR(50) NULL,
  Price DECIMAL(10,2) NOT NULL,
  Description VARCHAR(300) NULL,
  CONSTRAINT pk_service PRIMARY KEY (Service_ID),
  CONSTRAINT chk_service_price CHECK (Price >= 0)
);

CREATE TABLE Booking_Service (
  BookingService_ID BIGINT NOT NULL AUTO_INCREMENT,
  Booking_ID BIGINT NOT NULL,
  Service_ID INT NOT NULL,
  Quantity INT NOT NULL,
  Service_Date DATE NOT NULL,
  Amount DECIMAL(10,2) NOT NULL,
  CONSTRAINT pk_booking_service PRIMARY KEY (BookingService_ID),
  CONSTRAINT fk_bs_booking FOREIGN KEY (Booking_ID)
    REFERENCES Booking (Booking_ID) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_bs_service FOREIGN KEY (Service_ID)
    REFERENCES Service (Service_ID) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_bs_qty CHECK (Quantity > 0),
  CONSTRAINT chk_bs_amount CHECK (Amount >= 0)
);

CREATE TABLE Review (
  Review_ID BIGINT NOT NULL AUTO_INCREMENT,
  Booking_ID BIGINT NOT NULL,
  Rating INT NOT NULL,
  Comments VARCHAR(1000) NULL,
  Review_Date DATE NOT NULL,
  CONSTRAINT pk_review PRIMARY KEY (Review_ID),
  CONSTRAINT fk_review_booking FOREIGN KEY (Booking_ID)
    REFERENCES Booking (Booking_ID) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_review_rating CHECK (Rating BETWEEN 1 AND 5)
);

-- SETUP: insert sample records (run once after creating the tables)
INSERT INTO Guest
  (Guest_ID, First_Name, Middle_Name, Last_Name, Gender, Date_of_Birth, Phone, Email, Address, ID_Proof_Type, ID_Proof_Number, Registration_Date)
VALUES
  (1,'Aarav',NULL,'Sharma','Male','1992-04-15','9876500001','aarav.sharma@example.com','Sector 70, Mohali','Aadhaar','AADH-1001','2026-01-10'),
  (2,'Meera','K.','Kapoor','Female','1995-08-22','9876500002','meera.kapoor@example.com','Phase 5, Chandigarh','Passport','PASS-2002','2026-02-14'),
  (3,'Karan',NULL,'Verma','Male','1988-12-03','9876500003','karan.verma@example.com',NULL,'Driving License','DL-3003','2026-03-05');

INSERT INTO Hotel_Branch
  (Branch_ID, Branch_Name, City, Address, Contact_Number, Star_Rating)
VALUES
  (1,'Grand Stay Mohali','Mohali','Phase 8, Industrial Area','0172-4001001',4.5),
  (2,'Grand Stay Chandigarh','Chandigarh','Sector 17','0172-4002002',4.0);

INSERT INTO Room_Type (RoomType_ID, Type_Name, Base_Price, Max_Occupancy, Description)
VALUES
  (1,'Standard',3000.00,2,'Basic room with queen bed'),
  (2,'Deluxe',4500.00,3,'Larger room with city view'),
  (3,'Suite',8000.00,4,'Two-room suite with lounge');

INSERT INTO Room (Room_ID, Branch_ID, RoomType_ID, Room_Number, Floor, Status)
VALUES
  (1,1,1,'101',1,'Available'),
  (2,1,2,'102',1,'Occupied'),
  (3,1,3,'201',2,'Available'),
  (4,2,1,'101',1,'Available');

INSERT INTO Staff
  (Staff_ID, Branch_ID, First_Name, Last_Name, Role, Phone, Email, Shift, Employment_Status)
VALUES
  (1,1,'Rohan','Mehta','Receptionist','9876511111','rohan.mehta@grandstay.com','Morning','Active'),
  (2,1,'Simran','Kaur','Manager','9876522222','simran.kaur@grandstay.com','General','Active'),
  (3,2,'Vikram','Singh','Housekeeping','9876533333','vikram.singh@grandstay.com','Night','Active');

INSERT INTO Staff_Language (Staff_ID, Language)
VALUES (1,'English'),(1,'Hindi'),(2,'Punjabi'),(2,'English'),(3,'Hindi');

INSERT INTO Booking
  (Booking_ID, Guest_ID, Room_ID, Booking_Date, Check_In_Date, Check_Out_Date, Number_of_Guests, Status)
VALUES
  (1,1,2,'2026-10-01','2026-10-10','2026-10-12',2,'Checked-Out'),
  (2,2,1,'2026-11-05','2026-11-20','2026-11-22',1,'Confirmed'),
  (3,3,4,'2026-11-10','2026-12-01','2026-12-03',2,'Confirmed');

INSERT INTO Payment
  (Payment_ID, Booking_ID, Payment_Date, Amount, Payment_Method, Transaction_Reference, Payment_Status)
VALUES
  (1,1,'2026-10-10 12:00:00',9000.00,'Credit Card','TXN1001','Successful'),
  (2,1,'2026-10-12 11:00:00',1500.00,'UPI','TXN1002','Successful'),
  (3,2,'2026-11-05 15:30:00',2000.00,'UPI','TXN1003','Pending'),
  (4,3,'2026-11-10 10:15:00',3000.00,'Cash',NULL,'Successful');

INSERT INTO Service (Service_ID, Service_Name, Category, Price, Description)
VALUES
  (1,'Airport Pickup','Transport',1200.00,'One-way airport transfer'),
  (2,'Spa Session','Wellness',2500.00,'60-minute spa session'),
  (3,'Breakfast Buffet','Food',600.00,'Per-person breakfast'),
  (4,'Laundry','Housekeeping',300.00,'Per-bag laundry');

INSERT INTO Booking_Service
  (BookingService_ID, Booking_ID, Service_ID, Quantity, Service_Date, Amount)
VALUES
  (1,1,1,1,'2026-10-10',1200.00),
  (2,1,3,4,'2026-10-11',2400.00),
  (3,2,2,1,'2026-11-21',2500.00);

INSERT INTO Review (Review_ID, Booking_ID, Rating, Comments, Review_Date)
VALUES (1,1,5,'Excellent stay and friendly staff.','2026-10-13');

SHOW TABLES;
SELECT 'Guest' AS Table_Name, COUNT(*) AS Row_Count FROM Guest
UNION ALL SELECT 'Hotel_Branch', COUNT(*) FROM Hotel_Branch
UNION ALL SELECT 'Room_Type', COUNT(*) FROM Room_Type
UNION ALL SELECT 'Room', COUNT(*) FROM Room
UNION ALL SELECT 'Staff', COUNT(*) FROM Staff
UNION ALL SELECT 'Staff_Language', COUNT(*) FROM Staff_Language
UNION ALL SELECT 'Booking', COUNT(*) FROM Booking
UNION ALL SELECT 'Payment', COUNT(*) FROM Payment
UNION ALL SELECT 'Service', COUNT(*) FROM Service
UNION ALL SELECT 'Booking_Service', COUNT(*) FROM Booking_Service
UNION ALL SELECT 'Review', COUNT(*) FROM Review;

SELECT Booking_ID, Guest_ID, Room_ID, Check_In_Date,
       Check_Out_Date, Status
FROM Booking ORDER BY Booking_ID;

-- PART 2. PHASE 4 STORED PROGRAMS AND DEMONSTRATION QUERIES
USE hotel_booking_db;

-- A1. Cursor report: one row for every hotel branch.
DROP PROCEDURE IF EXISTS sp_branch_room_report;
DELIMITER $$
CREATE PROCEDURE sp_branch_room_report()
BEGIN
    DECLARE done INT DEFAULT 0;
    DECLARE v_branch_id INT;
    DECLARE v_branch_name VARCHAR(100);
    DECLARE v_total INT;
    DECLARE v_available INT;
    DECLARE v_occupied INT;

    DECLARE branch_cursor CURSOR FOR
        SELECT Branch_ID, Branch_Name FROM Hotel_Branch ORDER BY Branch_ID;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

    DROP TEMPORARY TABLE IF EXISTS tmp_branch_room_report;
    CREATE TEMPORARY TABLE tmp_branch_room_report (
        Branch_ID INT, Branch_Name VARCHAR(100), Total_Rooms INT,
        Available_Rooms INT, Occupied_Rooms INT
    );

    OPEN branch_cursor;
    branch_loop: LOOP
        FETCH branch_cursor INTO v_branch_id, v_branch_name;
        IF done = 1 THEN LEAVE branch_loop; END IF;

        SELECT COUNT(*),
               COALESCE(SUM(Status = 'Available'), 0),
               COALESCE(SUM(Status = 'Occupied'), 0)
          INTO v_total, v_available, v_occupied
          FROM Room WHERE Branch_ID = v_branch_id;

        INSERT INTO tmp_branch_room_report
        VALUES (v_branch_id, v_branch_name, v_total, v_available, v_occupied);
    END LOOP;
    CLOSE branch_cursor;

    SELECT * FROM tmp_branch_room_report ORDER BY Branch_ID;
    DROP TEMPORARY TABLE IF EXISTS tmp_branch_room_report;
END$$
DELIMITER ;

-- A2. Cursor report: booking and payment summary for every guest.
DROP PROCEDURE IF EXISTS sp_guest_booking_report;
DELIMITER $$
CREATE PROCEDURE sp_guest_booking_report()
BEGIN
    DECLARE done INT DEFAULT 0;
    DECLARE v_guest_id INT;
    DECLARE v_guest_name VARCHAR(101);
    DECLARE v_bookings INT;
    DECLARE v_completed INT;
    DECLARE v_paid DECIMAL(12,2);

    DECLARE guest_cursor CURSOR FOR
        SELECT Guest_ID, CONCAT(First_Name, ' ', Last_Name)
        FROM Guest ORDER BY Guest_ID;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

    DROP TEMPORARY TABLE IF EXISTS tmp_guest_booking_report;
    CREATE TEMPORARY TABLE tmp_guest_booking_report (
        Guest_ID INT, Guest_Name VARCHAR(101), Total_Bookings INT,
        Checked_Out_Bookings INT, Successful_Payments DECIMAL(12,2)
    );

    OPEN guest_cursor;
    guest_loop: LOOP
        FETCH guest_cursor INTO v_guest_id, v_guest_name;
        IF done = 1 THEN LEAVE guest_loop; END IF;

        SELECT COUNT(*), COALESCE(SUM(Status = 'Checked-Out'), 0)
          INTO v_bookings, v_completed
          FROM Booking WHERE Guest_ID = v_guest_id;

        SELECT COALESCE(SUM(p.Amount), 0)
          INTO v_paid
          FROM Payment p
          JOIN Booking b ON b.Booking_ID = p.Booking_ID
         WHERE b.Guest_ID = v_guest_id
           AND p.Payment_Status = 'Successful';

        INSERT INTO tmp_guest_booking_report
        VALUES (v_guest_id, v_guest_name, v_bookings, v_completed, v_paid);
    END LOOP;
    CLOSE guest_cursor;

    SELECT * FROM tmp_guest_booking_report ORDER BY Guest_ID;
    DROP TEMPORARY TABLE IF EXISTS tmp_guest_booking_report;
END$$
DELIMITER ;

-- B1. Check in one confirmed booking and occupy its room together.
DROP PROCEDURE IF EXISTS sp_check_in_booking;
DELIMITER $$
CREATE PROCEDURE sp_check_in_booking(IN p_booking_id BIGINT)
BEGIN
    DECLARE v_count INT DEFAULT 0;
    DECLARE v_room_id INT;
    DECLARE v_booking_status VARCHAR(20);
    DECLARE v_room_status VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    SELECT COUNT(*) INTO v_count FROM Booking WHERE Booking_ID = p_booking_id;
    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Booking does not exist';
    END IF;

    SELECT Room_ID, Status INTO v_room_id, v_booking_status
    FROM Booking WHERE Booking_ID = p_booking_id FOR UPDATE;
    SELECT Status INTO v_room_status
    FROM Room WHERE Room_ID = v_room_id FOR UPDATE;

    IF v_booking_status <> 'Confirmed' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Only a confirmed booking can check in';
    END IF;
    IF v_room_status <> 'Available' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Room is not available';
    END IF;

    UPDATE Booking SET Status = 'Checked-In' WHERE Booking_ID = p_booking_id;
    UPDATE Room SET Status = 'Occupied' WHERE Room_ID = v_room_id;
    COMMIT;
    SELECT p_booking_id AS Booking_ID, 'Checked-In' AS Booking_Status,
           'Occupied' AS Room_Status;
END$$
DELIMITER ;

-- B2. Check out one active booking and release its room together.
DROP PROCEDURE IF EXISTS sp_check_out_booking;
DELIMITER $$
CREATE PROCEDURE sp_check_out_booking(
    IN p_booking_id BIGINT, IN p_checkout_date DATE
)
BEGIN
    DECLARE v_count INT DEFAULT 0;
    DECLARE v_room_id INT;
    DECLARE v_booking_status VARCHAR(20);
    DECLARE v_checkin_date DATE;
    DECLARE v_room_status VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    SELECT COUNT(*) INTO v_count FROM Booking WHERE Booking_ID = p_booking_id;
    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Booking does not exist';
    END IF;

    SELECT Room_ID, Status, Check_In_Date
      INTO v_room_id, v_booking_status, v_checkin_date
      FROM Booking WHERE Booking_ID = p_booking_id FOR UPDATE;
    SELECT Status INTO v_room_status FROM Room
     WHERE Room_ID = v_room_id FOR UPDATE;

    IF v_booking_status <> 'Checked-In' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Only a checked-in booking can check out';
    END IF;
    IF v_room_status <> 'Occupied' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Room is not occupied';
    END IF;
    IF p_checkout_date IS NULL OR p_checkout_date < v_checkin_date THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid checkout date';
    END IF;

    UPDATE Booking
       SET Status = 'Checked-Out', Check_Out_Date = p_checkout_date
     WHERE Booking_ID = p_booking_id;
    UPDATE Room SET Status = 'Available' WHERE Room_ID = v_room_id;
    COMMIT;
    SELECT p_booking_id AS Booking_ID, 'Checked-Out' AS Booking_Status,
           'Available' AS Room_Status;
END$$
DELIMITER ;

-- C1. Room charge plus recorded service amounts.
DROP FUNCTION IF EXISTS fn_booking_total;
DELIMITER $$
CREATE FUNCTION fn_booking_total(p_booking_id BIGINT)
RETURNS DECIMAL(12,2)
READS SQL DATA
BEGIN
    DECLARE v_count INT DEFAULT 0;
    DECLARE v_room_charge DECIMAL(12,2);
    DECLARE v_services DECIMAL(12,2);

    SELECT COUNT(*) INTO v_count FROM Booking WHERE Booking_ID = p_booking_id;
    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Booking does not exist';
    END IF;

    SELECT DATEDIFF(b.Check_Out_Date, b.Check_In_Date) * rt.Base_Price
      INTO v_room_charge
      FROM Booking b
      JOIN Room r ON r.Room_ID = b.Room_ID
      JOIN Room_Type rt ON rt.RoomType_ID = r.RoomType_ID
     WHERE b.Booking_ID = p_booking_id;

    SELECT COALESCE(SUM(Amount), 0) INTO v_services
      FROM Booking_Service WHERE Booking_ID = p_booking_id;
    RETURN v_room_charge + v_services;
END$$
DELIMITER ;

-- C2. Total minus successful payments; pending/failed payments do not count.
DROP FUNCTION IF EXISTS fn_booking_outstanding;
DELIMITER $$
CREATE FUNCTION fn_booking_outstanding(p_booking_id BIGINT)
RETURNS DECIMAL(12,2)
READS SQL DATA
BEGIN
    DECLARE v_paid DECIMAL(12,2);
    SELECT COALESCE(SUM(Amount), 0) INTO v_paid
      FROM Payment
     WHERE Booking_ID = p_booking_id
       AND Payment_Status = 'Successful';
    RETURN fn_booking_total(p_booking_id) - v_paid;
END$$
DELIMITER ;

-- D1. Reject bookings that exceed room capacity or overlap another stay.
DROP TRIGGER IF EXISTS trg_booking_validate_insert;
DELIMITER $$
CREATE TRIGGER trg_booking_validate_insert
BEFORE INSERT ON Booking
FOR EACH ROW
BEGIN
    DECLARE v_capacity INT;

    SELECT rt.Max_Occupancy INTO v_capacity
      FROM Room r
      JOIN Room_Type rt ON rt.RoomType_ID = r.RoomType_ID
     WHERE r.Room_ID = NEW.Room_ID;

    IF v_capacity IS NOT NULL AND NEW.Number_of_Guests > v_capacity THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Guest count exceeds room capacity';
    END IF;

    IF NEW.Status NOT IN ('Cancelled', 'No-Show') AND EXISTS (
        SELECT 1 FROM Booking b
         WHERE b.Room_ID = NEW.Room_ID
           AND b.Status NOT IN ('Cancelled', 'No-Show')
           AND NEW.Check_In_Date < COALESCE(b.Check_Out_Date, '9999-12-31')
           AND b.Check_In_Date < COALESCE(NEW.Check_Out_Date, '9999-12-31')
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Room is already booked for these dates';
    END IF;
END$$
DELIMITER ;

-- D2. Reject a new successful payment above the outstanding amount.
DROP TRIGGER IF EXISTS trg_payment_limit_insert;
DELIMITER $$
CREATE TRIGGER trg_payment_limit_insert
BEFORE INSERT ON Payment
FOR EACH ROW
BEGIN
    DECLARE v_room_charge DECIMAL(12,2);
    DECLARE v_service_total DECIMAL(12,2);
    DECLARE v_paid DECIMAL(12,2);

    IF NEW.Payment_Status = 'Successful' THEN
        SELECT DATEDIFF(b.Check_Out_Date, b.Check_In_Date) * rt.Base_Price
          INTO v_room_charge
          FROM Booking b
          JOIN Room r ON r.Room_ID = b.Room_ID
          JOIN Room_Type rt ON rt.RoomType_ID = r.RoomType_ID
         WHERE b.Booking_ID = NEW.Booking_ID;

        SELECT COALESCE(SUM(Amount), 0) INTO v_service_total
          FROM Booking_Service WHERE Booking_ID = NEW.Booking_ID;
        SELECT COALESCE(SUM(Amount), 0) INTO v_paid
          FROM Payment
         WHERE Booking_ID = NEW.Booking_ID
           AND Payment_Status = 'Successful';

        IF v_room_charge IS NULL THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Checkout date required to verify payment';
        END IF;
        IF NEW.Amount > v_room_charge + v_service_total - v_paid THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Payment exceeds outstanding balance';
        END IF;
    END IF;
END$$
DELIMITER ;


-- 1. Cursor output: branch rooms.
CALL sp_branch_room_report();

-- 2. Cursor output: guest bookings.
CALL sp_guest_booking_report();

-- 3. Functions (run before the successful payment test).
SELECT Booking_ID,
       fn_booking_total(Booking_ID) AS Booking_Total,
       fn_booking_outstanding(Booking_ID) AS Outstanding_Amount
FROM Booking ORDER BY Booking_ID;
-- Phase 3 sample: totals 12600, 8500, 6000;
-- outstanding balances 2100, 8500, 3000.

-- 4. Trigger D1 negative test: run separately; expected error 1644.
-- INSERT INTO Booking
--   (Guest_ID, Room_ID, Booking_Date, Check_In_Date,
--    Check_Out_Date, Number_of_Guests, Status)
-- VALUES
--   (1, 1, '2026-11-06', '2026-11-21',
--    '2026-11-23', 1, 'Confirmed');
-- Expected: Room is already booked for these dates.

-- 5. Trigger D2 negative test: run separately; expected error 1644.
-- INSERT INTO Payment
--   (Booking_ID, Payment_Date, Amount, Payment_Method,
--    Transaction_Reference, Payment_Status)
-- VALUES
--   (2, NOW(), 9000.00, 'UPI', 'PH4-OVERPAY-001', 'Successful');
-- Expected: Payment exceeds outstanding balance (booking 2 owes 8500).

-- 6. Check-in procedure: run once, then query the changed rows.
-- CALL sp_check_in_booking(2);
-- SELECT b.Booking_ID, b.Status AS Booking_Status,
--        r.Room_ID, r.Status AS Room_Status
-- FROM Booking b JOIN Room r ON r.Room_ID = b.Room_ID
-- WHERE b.Booking_ID = 2;

-- 7. Check-out procedure: run after step 6, then query again.
-- CALL sp_check_out_booking(2, '2026-11-22');
-- SELECT b.Booking_ID, b.Status AS Booking_Status,
--        b.Check_Out_Date, r.Room_ID, r.Status AS Room_Status
-- FROM Booking b JOIN Room r ON r.Room_ID = b.Room_ID
-- WHERE b.Booking_ID = 2;

-- 8. Trigger D2 positive test: run once after the negative test.
-- INSERT INTO Payment
--   (Booking_ID, Payment_Date, Amount, Payment_Method,
--    Transaction_Reference, Payment_Status)
-- VALUES (2, NOW(), 500.00, 'Cash', NULL, 'Successful');
-- SELECT Payment_ID, Booking_ID, Amount, Payment_Status
-- FROM Payment WHERE Booking_ID = 2 ORDER BY Payment_ID;
