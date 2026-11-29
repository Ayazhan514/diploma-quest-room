
-- =====================================================
-- QUESTPRO
-- Квест-бөлмелерді автоматтандыру веб-сервисі
-- Database: SQLite
-- =====================================================

PRAGMA foreign_keys = ON;

-- 1. ROLES: пайдаланушы рөлдері
CREATE TABLE IF NOT EXISTS roles (
    role_id INTEGER PRIMARY KEY AUTOINCREMENT,
    role_name VARCHAR(30) NOT NULL UNIQUE,
    description TEXT
);

-- 2. USERS: жүйе пайдаланушылары
CREATE TABLE IF NOT EXISTS users (
    user_id INTEGER PRIMARY KEY AUTOINCREMENT,
    role_id INTEGER NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(20),
    password_hash TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (role_id)
        REFERENCES roles(role_id)
        ON DELETE RESTRICT
);

-- 3. QUESTS: квест түрлері
CREATE TABLE IF NOT EXISTS quests (
    quest_id INTEGER PRIMARY KEY AUTOINCREMENT,
    quest_name VARCHAR(100) NOT NULL,
    description TEXT,
    difficulty VARCHAR(20)
        CHECK (difficulty IN ('easy', 'medium', 'hard')),
    duration_minutes INTEGER NOT NULL
        CHECK (duration_minutes > 0),
    min_players INTEGER NOT NULL DEFAULT 2
        CHECK (min_players > 0),
    max_players INTEGER NOT NULL DEFAULT 6
        CHECK (max_players >= min_players),
    price DECIMAL(10,2) NOT NULL
        CHECK (price >= 0),
    is_active INTEGER NOT NULL DEFAULT 1
        CHECK (is_active IN (0, 1))
);

-- 4. ROOMS: квест бөлмелері
CREATE TABLE IF NOT EXISTS rooms (
    room_id INTEGER PRIMARY KEY AUTOINCREMENT,
    quest_id INTEGER NOT NULL,
    room_name VARCHAR(100) NOT NULL,
    location VARCHAR(150),
    capacity INTEGER NOT NULL
        CHECK (capacity > 0),
    room_status VARCHAR(20) NOT NULL DEFAULT 'available'
        CHECK (room_status IN ('available', 'maintenance', 'inactive')),

    FOREIGN KEY (quest_id)
        REFERENCES quests(quest_id)
        ON DELETE RESTRICT
);

-- 5. TIME_SLOTS: уақыт кестесі
CREATE TABLE IF NOT EXISTS time_slots (
    slot_id INTEGER PRIMARY KEY AUTOINCREMENT,
    room_id INTEGER NOT NULL,
    start_time DATETIME NOT NULL,
    end_time DATETIME NOT NULL,
    slot_status VARCHAR(20) NOT NULL DEFAULT 'available'
        CHECK (slot_status IN ('available', 'unavailable')),

    CHECK (end_time > start_time),

    FOREIGN KEY (room_id)
        REFERENCES rooms(room_id)
        ON DELETE RESTRICT,

    UNIQUE (room_id, start_time)
);

-- 6. BOOKINGS: брондау
CREATE TABLE IF NOT EXISTS bookings (
    booking_id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL,
    slot_id INTEGER NOT NULL,
    booking_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    players_count INTEGER NOT NULL
        CHECK (players_count > 0),
    total_price DECIMAL(10,2) NOT NULL
        CHECK (total_price >= 0),
    booking_status VARCHAR(20) NOT NULL DEFAULT 'pending'
        CHECK (booking_status IN (
            'pending',
            'confirmed',
            'cancelled',
            'completed'
        )),

    FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON DELETE RESTRICT,

    FOREIGN KEY (slot_id)
        REFERENCES time_slots(slot_id)
        ON DELETE RESTRICT
);

-- Бір уақыт аралығына бір ғана белсенді брондау
CREATE UNIQUE INDEX IF NOT EXISTS
idx_unique_active_booking
ON bookings(slot_id)
WHERE booking_status IN ('pending', 'confirmed', 'completed');

-- 7. PAYMENTS: төлемдер
CREATE TABLE IF NOT EXISTS payments (
    payment_id INTEGER PRIMARY KEY AUTOINCREMENT,
    booking_id INTEGER NOT NULL,
    amount DECIMAL(10,2) NOT NULL
        CHECK (amount > 0),
    payment_method VARCHAR(30) NOT NULL
        CHECK (payment_method IN (
            'cash',
            'card',
            'online'
        )),
    payment_status VARCHAR(20) NOT NULL DEFAULT 'pending'
        CHECK (payment_status IN (
            'pending',
            'paid',
            'failed',
            'refunded'
        )),
    transaction_id VARCHAR(100) UNIQUE,
    payment_date DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (booking_id)
        REFERENCES bookings(booking_id)
        ON DELETE RESTRICT
);

-- 8. REVIEWS: клиент пікірлері
CREATE TABLE IF NOT EXISTS reviews (
    review_id INTEGER PRIMARY KEY AUTOINCREMENT,
    booking_id INTEGER NOT NULL UNIQUE,
    rating INTEGER NOT NULL
        CHECK (rating BETWEEN 1 AND 5),
    comment TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (booking_id)
        REFERENCES bookings(booking_id)
        ON DELETE CASCADE
);

-- 9. EQUIPMENT: бөлме жабдықтары
CREATE TABLE IF NOT EXISTS equipment (
    equipment_id INTEGER PRIMARY KEY AUTOINCREMENT,
    equipment_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
);

-- 10. ROOM_EQUIPMENT: бөлме мен жабдық байланысы
CREATE TABLE IF NOT EXISTS room_equipment (
    room_id INTEGER NOT NULL,
    equipment_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL DEFAULT 1
        CHECK (quantity > 0),

    PRIMARY KEY (room_id, equipment_id),

    FOREIGN KEY (room_id)
        REFERENCES rooms(room_id)
        ON DELETE CASCADE,

    FOREIGN KEY (equipment_id)
        REFERENCES equipment(equipment_id)
        ON DELETE CASCADE
);

-- =====================================================
-- Бастапқы рөлдерді енгізу
-- =====================================================

INSERT OR IGNORE INTO roles (role_name, description)
VALUES
    ('client', 'Квестке қатысушы клиент'),
    ('admin', 'Жүйе әкімшісі');

-- =====================================================
-- Индекстер
-- =====================================================

CREATE INDEX IF NOT EXISTS idx_users_email
ON users(email);

CREATE INDEX IF NOT EXISTS idx_bookings_user
ON bookings(user_id);

CREATE INDEX IF NOT EXISTS idx_bookings_status
ON bookings(booking_status);

CREATE INDEX IF NOT EXISTS idx_slots_room_date
ON time_slots(room_id, start_time);

CREATE INDEX IF NOT EXISTS idx_payments_booking
ON payments(booking_id);
