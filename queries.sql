-- Query 1: Booking history
-- Show every booking, including cancelled ones, with attendee and event details.
SELECT
  b.id AS booking_id,
  u.name AS attendee_name,
  b.event_id,
  e.title AS event_title,
  b.tickets_booked,
  b.total_price,
  b.status
FROM bookings b
INNER JOIN users u ON b.attendee_id = u.id
INNER JOIN events e ON b.event_id = e.id
ORDER BY b.id ASC;



-- Query 2: Events with no booking history
-- List events that have never been booked (including events whose bookings were all cancelled).
SELECT
  e.id AS event_id,
  e.title,
  e.category
FROM events e
WHERE NOT EXISTS (
  SELECT 1
  FROM bookings b
  WHERE b.event_id = e.id
)


ORDER BY e.id ASC;

-- Query 3: Available tech Evnts
-- List tech events that still have seats and start on or after 2027-02-01 09:00:00+06.
SELECT
  e.id AS event_id,
  e.title,
  e.available_seats,
  e.price
FROM events e
WHERE e.category = 'tech'
  AND e.available_seats > 0
  AND e.date >= TIMESTAMPTZ '2027-02-01 09:00:00+06'
ORDER BY e.date ASC, e.id ASC;

-- Query 4: Ticket sales and revenue
-- For events with more than two confirmed bookings, show confirmed booking count, tickets sold, and revenue.
SELECT
  e.id AS event_id,
  e.title,
  COUNT(*) AS confirmed_bookings,
  SUM(b.tickets_booked) AS tickets_sold,
  SUM(b.total_price) AS revenue
FROM bookings b
INNER JOIN events e ON b.event_id = e.id
WHERE b.status = 'confirmed'
GROUP BY e.id, e.title
HAVING COUNT(*) > 2
ORDER BY revenue DESC, e.id ASC;
