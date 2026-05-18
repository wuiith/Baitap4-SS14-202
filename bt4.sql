DELIMITER //

CREATE PROCEDURE sp_ThanhToanMotCham(
    IN p_MaBenhNhan INT,
    IN p_SoTienThanhToan DECIMAL(15,2),
    OUT p_ThongBao VARCHAR(255)
)
BEGIN
-- Khai báo biến phụ lưu trữ số dư hiện tại của bệnh nhân
    DECLARE v_SoDuVi DECIMAL(15,2) DEFAULT 0;

-- Tắt tự động lưu và mở một giao dịch an toàn
    SET autocommit = 0;
    START TRANSACTION;

-- TRƯỜNG HỢP 3: Bẫy lỗi khi truyền số tiền âm hoặc bằng 0
    IF p_SoTienThanhToan <= 0 THEN
        ROLLBACK;
        SET p_ThongBao = 'Thất bại: Số tiền thanh toán phải lớn hơn 0';
        SET autocommit = 1;
    ELSE
-- Lấy số dư ví hiện tại của bệnh nhân (Giả định bảng ViDienTu gồm: MaBenhNhan, SoDu)
	SELECT SoDu INTO v_SoDuVi 
	FROM ViDienTu 
	WHERE MaBenhNhan = p_MaBenhNhan;

-- TRƯỜNG HỢP 2: Kiểm tra nếu số dư không đủ thanh toán
	IF v_SoDuVi < p_SoTienThanhToan THEN
		ROLLBACK; -- Chủ động hủy bỏ giao dịch, không để ví bị âm tiền
		SET p_ThongBao = 'Thất bại: Số dư tài khoản không đủ để thanh toán';
		SET autocommit = 1;
        
-- TRƯỜNG HỢP 1: Dữ liệu hoàn toàn hợp lệ, tiến hành xử lý đồng bộ
	ELSE
-- Thao tác 1: Trừ tiền trong ví điện tử của bệnh nhân
		UPDATE ViDienTu 
		SET SoDu = SoDu - p_SoTienThanhToan
		WHERE MaBenhNhan = p_MaBenhNhan;

-- Thao tác 2: Giảm trừ khoản nợ tương ứng (Giả định bảng VienPhi gồm: MaBenhNhan, KhoanNo)
		UPDATE VienPhi 
		SET KhoanNo = KhoanNo - p_SoTienThanhToan
		WHERE MaBenhNhan = p_MaBenhNhan;

-- XÁC NHẬN dữ liệu chuẩn xác, ghi vĩnh viễn vào hệ thống
		COMMIT;
		SET p_ThongBao = 'Thành công: Giao dịch thanh toán hoàn tất';
		SET autocommit = 1;
	END IF;
END IF;

END //

DELIMITER ;