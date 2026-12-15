-- ==============================================================================
-- AVIR-KIE CAPSTONE PROJECT (SU26AI50 - GSU26AI01)
-- SEED DEMO DATA SCRIPT (PostgreSQL / Supabase & SQLite Compatible)
-- ==============================================================================

-- 1. SEED TAI KHOAN DEMO (users)
-- Mat khau demo mac dinh: 123456
INSERT INTO users (id, email, password_hash, full_name, organization, role)
VALUES 
    ('usr_winmart', 'ketoan@winmart.vn', '123456', 'Kế toán Trưởng WinMart', 'WinMart Retail Group', 'accountant'),
    ('usr_highlands', 'thungan@highlands.vn', '123456', 'Thu ngân Ca 1 Highlands Coffee', 'Highlands Coffee Vietnam', 'cashier'),
    ('usr_auditor', 'kiemtoan@fpt.edu.vn', '123456', 'Kiểm toán viên Độc lập FPT', 'FPT Auditing & Analytics', 'admin')
ON CONFLICT (email) DO NOTHING;

-- 2. SEED HOA DON MAU DA DOI SOAT (saved_receipts)
-- Mau 1: Sieu thi WinMart (5 items, khop so hoc 100%)
INSERT INTO saved_receipts (
    id, created_at, seller, address, receipt_time, 
    total_cost, total_amount, item_count, items_json, 
    is_valid, discrepancy, model_id, image_url, notes, user_id
)
VALUES (
    'HD-20260915-001', 
    '15/09/2026 14:30:00', 
    'SIÊU THỊ WINMART', 
    'Tầng B1, Vincom Center, 72 Lê Thánh Tôn, Bến Nghé, Q.1, TP.HCM', 
    '18/04/2026 19:15:00', 
    '185.000', 
    185000.0, 
    5, 
    '[{"name": "Sữa Tươi Tiệt Trùng Vinamilk 1L", "qty": "2", "price": "36.000", "amount": "72.000"}, {"name": "Bánh Mì Sandwich Kinh Đô 250g", "qty": "1", "price": "22.000", "amount": "22.000"}, {"name": "Mì Hảo Hảo Tôm Chua Cay 75g", "qty": "5", "price": "4.600", "amount": "23.000"}, {"name": "Trứng Gà Ba Huân Hộp 10 Quả", "qty": "1", "price": "34.000", "amount": "34.000"}, {"name": "Nước Ngọt Coca-Cola Chai 1.5L", "qty": "1", "price": "34.000", "amount": "34.000"}]', 
    1, 
    0.0, 
    'qwen3_lora_v2', 
    '/templates_images/winmart_template.jpg', 
    'Hóa đơn bán lẻ WinMart - Kiểm toán khớp số học 100% (185,000 VND)', 
    'usr_winmart'
)
ON CONFLICT (id) DO NOTHING;

-- Mau 2: Highlands Coffee (2 items, F&B khuyet don gia don le, khop 100%)
INSERT INTO saved_receipts (
    id, created_at, seller, address, receipt_time, 
    total_cost, total_amount, item_count, items_json, 
    is_valid, discrepancy, model_id, image_url, notes, user_id
)
VALUES (
    'HD-20260915-002', 
    '15/09/2026 15:10:00', 
    'HIGHLANDS COFFEE', 
    '29 Lê Duẩn, P. Bến Nghé, Quận 1, TP.HCM', 
    '10/05/2026 10:30:15', 
    '104.000', 
    104000.0, 
    2, 
    '[{"name": "Phin Sữa Đá (L)", "qty": "1", "price": "45.000", "amount": "45.000"}, {"name": "Trà Sen Vàng (L)", "qty": "1", "price": "59.000", "amount": "59.000"}]', 
    1, 
    0.0, 
    'qwen3_lora_v2', 
    '/templates_images/highland_template.jpg', 
    'Hóa đơn đồ uống Highlands Coffee - Cột đơn giá khuyết đã được Prompt v2 xử lý chính xác', 
    'usr_highlands'
)
ON CONFLICT (id) DO NOTHING;
