USE RikkeiClinicDB;

DELIMITER //

CREATE TRIGGER PreventStatusRevert
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    -- Lỗi logic: Dùng NEW thay vì OLD khiến toàn bộ hệ thống bị "tê liệt"
    IF NEW.status = 'Completed' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lỗi: Không được phép thao tác trên lịch khám này!';
    END IF;
END //

DELIMITER ;

-- Phần A: Phân tích 
-- Viết một câu lệnh UPDATE thử chuyển lịch khám có mã appointment_id = 104 từ trạng thái 'Pending' sang 'Completed' để quan sát lỗi do Trigger gây ra.
update Appointments
set status = 'Complete'
where appointment_id = 104;
-- để kiểm tra xem 1 lịch khám trong quá khứ đã hoàn thành hay chưa 
-- thì ta dùng old, vì ta phải kiểm tra dữ liệu cũ chứ không phải
-- kiểm tra dữ liệu mới vào 

-- Phần B: Sửa chữa mã nguồn
-- Viết lệnh DROP để xóa Trigger cũ.
drop trigger PreventStatusRevert

-- Viết lệnh CREATE tạo lại Trigger PreventStatusRevert mới. Viết lại Trigger PreventStatusRevert để chặn UPDATE.
DELIMITER //

CREATE TRIGGER PreventStatusRevert
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    IF OLD.status = 'Completed' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lỗi: Không được phép thao tác trên lịch khám này!';
    END IF;
END //

DELIMITER ;