-- FinSight MVP — MySQL 8+ schema for XAMPP
-- Import this file into phpMyAdmin after creating the finsight database.

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS transactions;
DROP TABLE IF EXISTS streaks;
DROP TABLE IF EXISTS subcategories;
DROP TABLE IF EXISTS budgets;
DROP TABLE IF EXISTS users;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE users (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE budgets (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL UNIQUE,
    period_type ENUM('MONTHLY', 'YEARLY') NOT NULL DEFAULT 'MONTHLY',
    total_amount DECIMAL(12,2) NOT NULL,
    needs_pct SMALLINT NOT NULL,
    wants_pct SMALLINT NOT NULL,
    savings_pct SMALLINT NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT chk_budget_total CHECK (total_amount > 0),
    CONSTRAINT chk_needs_pct CHECK (needs_pct BETWEEN 0 AND 100),
    CONSTRAINT chk_wants_pct CHECK (wants_pct BETWEEN 0 AND 100),
    CONSTRAINT chk_savings_pct CHECK (savings_pct BETWEEN 0 AND 100),
    CONSTRAINT chk_budget_pct_sum CHECK (needs_pct + wants_pct + savings_pct = 100),
    CONSTRAINT fk_budgets_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE subcategories (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NULL,
    pillar ENUM('NEEDS', 'WANTS', 'SAVINGS') NOT NULL,
    label VARCHAR(255) NOT NULL,
    is_custom BOOLEAN NOT NULL DEFAULT FALSE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_subcategories_pillar (pillar),
    CONSTRAINT fk_subcategories_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE transactions (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    pillar ENUM('NEEDS', 'WANTS', 'SAVINGS') NOT NULL,
    subcategory_id BIGINT UNSIGNED NULL,
    note VARCHAR(500) NULL,
    payee VARCHAR(255) NULL,
    txn_date DATE NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_transactions_user_date (user_id, txn_date DESC),
    INDEX idx_transactions_user_pillar (user_id, pillar),
    CONSTRAINT chk_transaction_amount CHECK (amount > 0),
    CONSTRAINT fk_transactions_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_transactions_subcategory FOREIGN KEY (subcategory_id) REFERENCES subcategories(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE streaks (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL UNIQUE,
    current_streak INT NOT NULL DEFAULT 0,
    longest_streak INT NOT NULL DEFAULT 0,
    last_logged_date DATE NULL,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_streaks_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO subcategories (pillar, label, is_custom) VALUES
    ('NEEDS', 'Rent / EMI', FALSE),
    ('NEEDS', 'Groceries', FALSE),
    ('NEEDS', 'Utilities', FALSE),
    ('NEEDS', 'Healthcare', FALSE),
    ('NEEDS', 'Transport / Fuel', FALSE),
    ('NEEDS', 'Internet & Mobile', FALSE),
    ('WANTS', 'Dining Out', FALSE),
    ('WANTS', 'Entertainment', FALSE),
    ('WANTS', 'Shopping', FALSE),
    ('WANTS', 'Travel', FALSE),
    ('WANTS', 'Personal Care', FALSE),
    ('SAVINGS', 'Emergency Fund', FALSE),
    ('SAVINGS', 'Mutual Funds / SIP', FALSE),
    ('SAVINGS', 'Fixed Deposit', FALSE),
    ('SAVINGS', 'Insurance Premium', FALSE);
