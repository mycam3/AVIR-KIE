-- ==============================================================================
-- AVIR-KIE CAPSTONE PROJECT (SU26AI50 - GSU26AI01)
-- DATABASE SCHEMA DDL SCRIPT (PostgreSQL / Supabase & SQLite Compatible)
-- ==============================================================================

-- 1. TABLE: users (Tai khoan nguoi dung & phan quyen he thong)
CREATE TABLE IF NOT EXISTS users (
    id VARCHAR(64) PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(255),
    organization VARCHAR(255),
    role VARCHAR(50) DEFAULT 'client', -- 'admin', 'accountant', 'cashier', 'client'
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 2. TABLE: saved_receipts (Lich su luu tru & doi soat hoa don trich xuat)
CREATE TABLE IF NOT EXISTS saved_receipts (
    id VARCHAR(64) PRIMARY KEY,
    created_at VARCHAR(64) NOT NULL,
    seller VARCHAR(255),
    address TEXT,
    receipt_time VARCHAR(64),
    total_cost VARCHAR(64),
    total_amount NUMERIC(15, 2) DEFAULT 0.0,
    item_count INTEGER DEFAULT 0,
    items_json TEXT,                    -- Luu tru mang doi tuong JSON [ITEMS]
    is_valid INTEGER DEFAULT 1,         -- 1: Khop so hoc 100%, 0: Co canh bao lech so hoc
    discrepancy NUMERIC(15, 2) DEFAULT 0.0, -- Do lech delta arithmetic
    model_id VARCHAR(64),               -- Mo hinh thuc hien trich xuat (e.g. qwen3_lora_v2)
    image_url TEXT,                     -- Duong dan anh hoac Cloud Storage URL
    notes TEXT,                         -- Ghi chu kiem toan ke toan
    user_id VARCHAR(64) REFERENCES users(id) ON DELETE SET NULL
);

-- 3. INDEXES: Toi uu hoa truy van tim kiem lich su
CREATE INDEX IF NOT EXISTS idx_saved_receipts_user_id ON saved_receipts(user_id);
CREATE INDEX IF NOT EXISTS idx_saved_receipts_created_at ON saved_receipts(created_at);
CREATE INDEX IF NOT EXISTS idx_saved_receipts_seller ON saved_receipts(seller);
