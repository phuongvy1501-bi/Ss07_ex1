-- 1. BẢN VẼ LOGIC (MỔ XẺ BẪY TOÁN TỬ)
-- ---------------------------------------------------------
/* * PHÂN TÍCH: 
 * - Lỗi thường gặp: Viết điều kiện OR mà không có dấu ngoặc đơn. 
 * - Vì toán tử AND có độ ưu tiên cao hơn OR, nên nếu viết: 
 * WHERE total_amount... AND status != 'CANCELLED' AND note LIKE '%gấp%' OR user_id IS NULL
 * - SQL sẽ hiểu là: (Toàn bộ cụm điều kiện trước) HOẶC (user_id IS NULL). 
 * Hậu quả là những đơn ảo (user_id NULL) dù có giá trị 10 triệu hay bị hủy vẫn lọt vào danh sách.
 * * KỸ THUẬT KHÓA CHẶT: Sử dụng cặp dấu ngoặc đơn () để bao bọc nhóm điều kiện OR, 
 * ép SQL phải xử lý chúng thành một khối trước khi xét đến các điều kiện bắt buộc khác.
 */

SELECT 
    order_id,
    user_id,
    total_amount,
    status,
    note,
    -- Yêu cầu 4: Tạo cột ảo Alert_Level phân loại mức độ nguy hiểm
    CASE 
        WHEN total_amount > 4000000 THEN 'Nguy hiểm'
        ELSE 'Bình thường'
    END AS Alert_Level
FROM 
    Orders
WHERE 
    -- Yêu cầu 1: Lọc khoảng giá trị thanh toán
    total_amount BETWEEN 2000000 AND 5000000
    
    -- Yêu cầu 2: Loại bỏ tuyệt đối các đơn đã hủy
    AND status != 'CANCELLED'
    
    -- Yêu cầu 3: Bộ lọc kép (Dùng ngoặc đơn để khóa chặt logic AND/OR)
    AND (
        note LIKE '%gấp%' 
        OR user_id IS NULL
    )

-- Yêu cầu 5: Sắp xếp đơn đắt tiền nhất lên đầu
ORDER BY 
    total_amount DESC

-- Yêu cầu 5: Phân trang (Lấy trang 3, mỗi trang 20 dòng)
LIMIT 20 OFFSET 40;

/* * GHI CHÚ KỸ THUẬT:
 * - Cấu trúc (Điều kiện bắt buộc AND (Điều kiện tùy chọn OR Điều kiện tùy chọn)) 
 * đảm bảo yêu cầu về giá và trạng thái luôn được thỏa mãn trước.
 */