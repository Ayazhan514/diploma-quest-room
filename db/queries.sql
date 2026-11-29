
-- =====================================================
-- QUESTPRO
-- SQL QUERIES
-- Квест-бөлмелерді автоматтандыру веб-сервисі
-- Database: SQLite
-- =====================================================


-- =====================================================
-- 1. SELECT
-- Барлық квесттерді шығару
-- =====================================================

SELECT
    quest_id,
    quest_name,
    difficulty,
    duration_minutes,
    min_players,
    max_players,
    price
FROM quests
ORDER BY price ASC;


-- =====================================================
-- 2. WHERE
-- Белсенді және қолжетімді квесттерді іздеу
-- =====================================================

SELECT
    quest_name,
    difficulty,
    price
FROM quests
WHERE is_active = 1
AND difficulty IN ('easy', 'medium');


-- =====================================================
-- 3. INNER JOIN
-- Брондау туралы толық ақпарат
-- Клиент, квест, бөлме және уақыт
-- =====================================================

SELECT
    b.booking_id,
    u.full_name AS client_name,
    q.quest_name,
    r.room_name,
    ts.start_time,
    ts.end_time,
    b.players_count,
    b.total_price,
    b.booking_status
FROM bookings b
INNER JOIN users u
    ON b.user_id = u.user_id
INNER JOIN time_slots ts
    ON b.slot_id = ts.slot_id
INNER JOIN rooms r
    ON ts.room_id = r.room_id
INNER JOIN quests q
    ON r.quest_id = q.quest_id
ORDER BY ts.start_time;


-- =====================================================
-- 4. LEFT JOIN
-- Барлық пайдаланушылар және олардың брондаулары
-- Брондауы жоқ пайдаланушылар да көрсетіледі
-- =====================================================

SELECT
    u.user_id,
    u.full_name,
    u.email,
    COUNT(b.booking_id) AS total_bookings
FROM users u
LEFT JOIN bookings b
    ON u.user_id = b.user_id
GROUP BY
    u.user_id,
    u.full_name,
    u.email
ORDER BY total_bookings DESC;


-- =====================================================
-- 5. GROUP BY және COUNT
-- Әр квест бойынша брондаулар санын есептеу
-- =====================================================

SELECT
    q.quest_name,
    COUNT(b.booking_id) AS bookings_count
FROM quests q
INNER JOIN rooms r
    ON q.quest_id = r.quest_id
INNER JOIN time_slots ts
    ON r.room_id = ts.room_id
LEFT JOIN bookings b
    ON ts.slot_id = b.slot_id
GROUP BY
    q.quest_id,
    q.quest_name
ORDER BY bookings_count DESC;


-- =====================================================
-- 6. HAVING және AVG
-- Орташа бағасы 11000 теңгеден жоғары
-- квесттерді көрсету
-- =====================================================

SELECT
    q.quest_name,
    COUNT(b.booking_id) AS bookings_count,
    AVG(b.total_price) AS average_booking_price
FROM quests q
INNER JOIN rooms r
    ON q.quest_id = r.quest_id
INNER JOIN time_slots ts
    ON r.room_id = ts.room_id
INNER JOIN bookings b
    ON ts.slot_id = b.slot_id
GROUP BY
    q.quest_id,
    q.quest_name
HAVING AVG(b.total_price) > 11000;


-- =====================================================
-- 7. SUBQUERY
-- Орташа бағадан қымбат квесттерді табу
-- =====================================================

SELECT
    quest_name,
    price
FROM quests
WHERE price > (
    SELECT AVG(price)
    FROM quests
)
ORDER BY price DESC;


-- =====================================================
-- 8. JOIN
-- Квест бөлмелеріндегі жабдықтар тізімі
-- =====================================================

SELECT
    r.room_name,
    e.equipment_name,
    re.quantity
FROM room_equipment re
INNER JOIN rooms r
    ON re.room_id = r.room_id
INNER JOIN equipment e
    ON re.equipment_id = e.equipment_id
ORDER BY r.room_name, e.equipment_name;


-- =====================================================
-- END OF SQL QUERIES
-- =====================================================
