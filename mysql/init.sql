-- ===========================================
-- Maxwell CDC Demo - MySQL初期化SQL
-- ===========================================

-- Maxwell用のスキーマ・ポジション保存DB
CREATE DATABASE IF NOT EXISTS maxwell;

-- Maxwell用ユーザーに必要な権限を付与
-- REPLICATION SLAVE: binlogの読み取りに必要
-- REPLICATION CLIENT: SHOW MASTER STATUS等に必要
GRANT ALL ON maxwell.* TO 'maxwell'@'%';
GRANT SELECT, REPLICATION CLIENT, REPLICATION SLAVE ON *.* TO 'maxwell'@'%';

-- テスト用テーブル
USE testdb;

CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL,
    status ENUM('active', 'inactive', 'pending') DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

CREATE TABLE orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    product_name VARCHAR(255) NOT NULL,
    quantity INT NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id)
) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- 初期データ
INSERT INTO users (name, email, status) VALUES 
    ('田中太郎', 'tanaka@example.com', 'active'),
    ('佐藤花子', 'sato@example.com', 'active');
