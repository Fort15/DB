-- 3
-- Ежемесячная статистика бронирований

CREATE MATERIALIZED VIEW monthly_booking_stats AS
SELECT
    DATE_TRUNC('month', booked_at)::DATE AS booking_month,
    COUNT(*) AS total_bookings,
    COUNT(*) FILTER (WHERE status = 'confirmed') AS confirmed_bookings,
    COUNT(*) FILTER (WHERE status = 'pending') AS pending_bookings,
    COUNT(*) FILTER (WHERE status = 'cancelled') AS cancelled_bookings,
    COALESCE(
        SUM(total_price) FILTER (WHERE status = 'confirmed'), 0
    ) AS confirmed_value
FROM bookings
GROUP BY DATE_TRUNC('month', booked_at)::DATE;

SELECT * FROM monthly_booking_stats
ORDER BY booking_month;