WITH flight_load AS (
    SELECT
        f.flight_id,
        f.flight_number,
        ac.model AS aircraft_model,
        ac.total_seats,
        COUNT(t.ticket_id) AS sold_tickets,
        ROUND((COUNT(t.ticket_id)::NUMERIC / ac.total_seats) * 100, 2) AS load_percent
    FROM flights f
    JOIN aircraft ac ON f.aircraft_id = ac.aircraft_id
    LEFT JOIN tickets t ON f.flight_id = t.flight_id
    GROUP BY f.flight_id, f.flight_number, ac.model, ac.total_seats
)

SELECT
    flight_number,
    aircraft_model,
    sold_tickets,
    total_seats,
    load_percent,
    (SELECT ROUND(AVG(load_percent), 2) FROM flight_load) AS avg_load
FROM flight_load
WHERE load_percent >= 10
ORDER BY load_percent DESC;