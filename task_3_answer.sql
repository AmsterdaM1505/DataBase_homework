-- ЗАДАЧА 1

SELECT c.name, c.email, c.phone,
    COUNT(b.ID_booking) as total_bookings,
    GROUP_CONCAT(DISTINCT h.name ORDER BY h.name SEPARATOR ', ') as hotels,
    AVG(DATEDIFF(b.check_out_date, b.check_in_date)) as avg_stay_duration
FROM Customer as c
JOIN Booking as b ON c.ID_customer = b.ID_customer
JOIN Room as r ON b.ID_room = r.ID_room
JOIN Hotel as h ON r.ID_hotel = h.ID_hotel
GROUP BY c.ID_customer, c.name, c.email, c.phone
HAVING COUNT(b.ID_booking) > 2
   AND COUNT(DISTINCT h.ID_hotel) > 1
ORDER BY total_bookings DESC;

-- ЗАДАЧА 2

WITH part1 as (
    SELECT c.ID_customer, c.name,
        COUNT(b.ID_booking) as total_bookings,
        COUNT(DISTINCT h.ID_hotel) as unique_hotels,
        SUM(r.price) as total_spent
    FROM Customer as c
    JOIN Booking as b ON c.ID_customer = b.ID_customer
    JOIN Room as r ON b.ID_room = r.ID_room
    JOIN Hotel as h ON r.ID_hotel = h.ID_hotel
    GROUP BY c.ID_customer, c.name
    HAVING COUNT(b.ID_booking) > 2
       AND COUNT(DISTINCT h.ID_hotel) > 1
),
part2 as (
    SELECT c.ID_customer,
        SUM(r.price) as total_spent
    FROM Customer c
    JOIN Booking as b ON c.ID_customer = b.ID_customer
    JOIN Room as r ON b.ID_room = r.ID_room
    GROUP BY c.ID_customer
    HAVING SUM(r.price) > 500
)
SELECT p1.ID_customer, p1.name, p1.total_bookings, p1.total_spent, p1.unique_hotels
FROM part1 as p1
JOIN part2 as p2 ON p1.ID_customer = p2.ID_customer
ORDER BY p1.total_spent asC;

-- ЗАДАЧА 3

WITH hotel_category as (
    SELECT h.ID_hotel, h.name as hotel_name,
        CASE
            WHEN AVG(r.price) < 175  THEN 'Дешевый'
            WHEN AVG(r.price) <= 300 THEN 'Средний'
            ELSE 'Дорогой'
        END as category
    FROM Hotel as h
    JOIN Room as r ON h.ID_hotel = r.ID_hotel
    GROUP BY h.ID_hotel, h.name
),
customer_visits as (
    SELECT c.ID_customer, c.name, hc.category, hc.hotel_name
    FROM Customer as c
    JOIN Booking as b ON c.ID_customer = b.ID_customer
    JOIN Room as r ON b.ID_room = r.ID_room
    JOIN hotel_category hc ON r.ID_hotel = hc.ID_hotel
),
customer_preference as (
    SELECT ID_customer,
        name,
        CASE
            WHEN MAX(CASE WHEN category = 'Дорогой' THEN 1 ELSE 0 END) = 1 THEN 'Дорогой'
            WHEN MAX(CASE WHEN category = 'Средний' THEN 1 ELSE 0 END) = 1 THEN 'Средний'
            ELSE 'Дешевый'
        END as preferred_hotel_type
    FROM customer_visits
    GROUP BY ID_customer, name
)
SELECT cp.ID_customer, cp.name, cp.preferred_hotel_type,
    GROUP_CONCAT(DISTINCT cv.hotel_name ORDER BY cv.hotel_name SEPARATOR ',') as visited_hotels
FROM customer_preference as cp
JOIN customer_visits cv ON cp.ID_customer = cv.ID_customer
GROUP BY cp.ID_customer, cp.name, cp.preferred_hotel_type
ORDER BY
    CASE cp.preferred_hotel_type
        WHEN 'Дешевый' THEN 1
        WHEN 'Средний' THEN 2
        WHEN 'Дорогой' THEN 3
    END,
    cp.ID_customer;
