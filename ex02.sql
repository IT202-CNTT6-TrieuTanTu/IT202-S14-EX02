
DELIMITER //
	CREATE PROCEDURE TransferBed (IN p_patient_id INT, IN p_new_bed_id INT)
    BEGIN 
		-- THAO TÁC 1: GIẢI PHÓNG GIƯỜNG CŨ
		UPDATE Beds
        SET patient_id = NULL
        WHERE patient_id = p_patient_id;
        
        -- THAO TÁC 2: GÁN GIƯỜNG MỚI
        UPDATE Beds
        SET patient_id = p_patient_id 
        WHERE bed_id = p_new_bed_id;
    END //
DELIMITER ;

-- tại vì Việc để một bệnh nhân lơ lửng không có giường như trên đang vi phạm tính chất Atomicity (tính nguyên tử) trong 4 nguyên lý ACID. 
-- Vì thủ tục TransferBed mẫu chạy 2 lệnh UPDATE độc lập - giải phóng giường cũ nhưng chưa kịp gán giường mới  cả cũ và mới đều trống.


-- XÓA THỦ TỤC CŨ
DROP PROCEDURE TransferBed;

-- TẠO THỦ TỤC MỚI
DELIMITER //
	CREATE PROCEDURE TransferBed (IN p_patient_id INT, IN p_new_bed_id INT)
    BEGIN 
		START TRANSACTION;
		UPDATE Beds
        SET patient_id = NULL
        WHERE patient_id = p_patient_id;
        
        IF (SELECT patient_id FROM Beds WHERE bed_id = p_new_bed_id) IS NOT NULL THEN
			SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lỗi giường đã có bệnh nhân!';
            ROLLBACK;
		END IF;
        
        UPDATE Beds
        SET patient_id = p_patient_id 
        WHERE bed_id = p_new_bed_id;
        
        COMMIT;
    END //
DELIMITER ;