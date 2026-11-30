-- 2.1
-- Подробная информация о забронированных авиабилетах

CREATE OR REPLACE VIEW ticket_details AS
SELECT
    t.ticket_id,
    b.booking_id,
    p.full_name,
    f.flight_number,
    dep.iata_code AS departure_airport,
    arr.iata_code AS arrival_airport,
    t.seat_number,
    t.price,
    b.status AS booking_status
FROM tickets t
JOIN bookings b ON t.booking_id = b.booking_id
JOIN passengers p ON b.passenger_id = p.passenger_id
JOIN flights f ON t.flight_id = f.flight_id
JOIN airports dep ON f.departure_airport_id = dep.airport_id
JOIN airports arr ON f.arrival_airport_id = arr.airport_id;

-- Проверка актуальности представления
BEGIN;

SELECT * FROM ticket_details
WHERE booking_id = 3;

UPDATE bookings
SET status = 'confirmed'
WHERE booking_id = 3;

SELECT * FROM ticket_details
WHERE booking_id = 3;

ROLLBACK;

-- 2.2
-- Аналитическое представление рейтинга рейсов

CREATE OR REPLACE VIEW flight_rating AS
SELECT
    f.flight_id,
    f.flight_number,
    a.iata_code,
    COUNT(b.booking_id) AS confirmed_tickets,
    DENSE_RANK() OVER (
        PARTITION BY a.iata_code
        ORDER BY COUNT(b.booking_id) DESC
    ) AS flight_rank
FROM flights f
JOIN airports a ON f.departure_airport_id = a.airport_id
LEFT JOIN tickets t ON f.flight_id = t.flight_id
LEFT JOIN bookings b ON t.booking_id = b.booking_id AND b.status = 'confirmed'
GROUP BY f.flight_id, f.flight_number, a.iata_code;

SELECT * FROM flight_rating
WHERE flight_rank <= 2 AND confirmed_tickets > 0
ORDER BY iata_code, flight_rank;

-- 2.3
-- Представление для редактирования неподтверждённых бронирований

CREATE OR REPLACE VIEW pending_bookings AS
SELECT * FROM bookings
WHERE status = 'pending'
WITH CHECK OPTION;

SELECT * FROM pending_bookings;

-- Проверка допустимого изменения
BEGIN;

SELECT * FROM pending_bookings
WHERE booking_id = 3;

UPDATE pending_bookings
SET total_price = total_price + 50
WHERE booking_id = 3;

SELECT * FROM pending_bookings
WHERE booking_id = 3;

ROLLBACK;

-- Проверка недопустимого изменения
BEGIN;

UPDATE pending_bookings
SET status = 'confirmed'
WHERE booking_id = 3;

ROLLBACK;