-- 1.1
-- Рейтинг рейсов по количеству подтверждённых билетов внутри каждого аэропорта вылета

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


-- 1.2
-- Интервалы между последовательными бронированиями

SELECT
    p.passenger_id,
    p.full_name,
    b.booking_id,
    b.booked_at,
    LAG(b.booked_at) OVER (
        PARTITION BY p.passenger_id
        ORDER BY b.booked_at, b.booking_id
    ) AS previous_booking,
    b.booked_at - LAG(b.booked_at) OVER (
        PARTITION BY p.passenger_id
        ORDER BY b.booked_at, b.booking_id
    ) AS booking_interval
FROM bookings b
JOIN passengers p ON b.passenger_id = p.passenger_id
ORDER BY p.passenger_id, b.booked_at, b.booking_id;


-- 1.3
-- Доля каждого платежа в общей сумме платежей пассажира
SELECT 
    p.passenger_id,
    p.full_name,
    pay.payment_id,
    pay.amount,
    SUM(pay.amount) OVER (
        PARTITION BY p.passenger_id
    ) AS total_paid,
    ROUND(100.0 * pay.amount / SUM(pay.amount) OVER (PARTITION BY p.passenger_id), 2) as payment_share
FROM payments pay
JOIN bookings b ON pay.booking_id = b.booking_id
JOIN passengers p ON b.passenger_id = p.passenger_id;