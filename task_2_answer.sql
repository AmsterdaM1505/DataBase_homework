-- ЗАДАЧА 1

WITH car_stats as (
    SELECT c.name  as car_name, c.class as car_class,
        AVG(r.position)  as average_position,
        COUNT(r.race)    as race_count
    FROM Cars as c
    JOIN Results r ON c.name = r.car
    GROUP BY c.name, c.class
),
class_min as (
    SELECT car_class, MIN(average_position) as min_avg
    FROM car_stats
    GROUP BY car_class
)
SELECT cs.car_name, cs.car_class, cs.average_position, cs.race_count
FROM car_stats as cs
JOIN class_min as cm ON cs.car_class = cm.car_class AND cs.average_position = cm.min_avg
ORDER BY cs.average_position;

-- ЗАДАЧА 2

WITH car_stats as (
    SELECT c.name  as car_name, c.class as car_class,
        AVG(r.position) as average_position,
        COUNT(r.race) as race_count
    FROM Cars as c
    JOIN Results as r ON c.name = r.car
    GROUP BY c.name, c.class
)
SELECT cs.car_name, cs.car_class, cs.average_position, cs.race_count,
    cl.country as car_country
FROM car_stats as cs
JOIN Classes cl ON cs.car_class = cl.class
WHERE cs.average_position = (SELECT MIN(average_position) FROM car_stats)
ORDER BY cs.car_name
LIMIT 1;

-- ЗАДАЧА 3

WITH car_stats as (
    SELECT c.name as car_name, c.class as car_class,
        AVG(r.position) as average_position,
        COUNT(r.race) as race_count
    FROM Cars as c
    JOIN Results as r ON c.name = r.car
    GROUP BY c.name, c.class
),
class_avg as (
    SELECT car_class, AVG(average_position) as class_avg_pos
    FROM car_stats
    GROUP BY car_class
),
best_classes as (
    SELECT car_class
    FROM class_avg
    WHERE class_avg_pos = (SELECT MIN(class_avg_pos) FROM class_avg)
),
class_total_races as (
    SELECT c.class as car_class, COUNT(r.race) as total_races
    FROM Cars as c
    JOIN Results as r ON c.name = r.car
    GROUP BY c.class
)
SELECT cs.car_name, cs.car_class, cs.average_position, cs.race_count, cl.country as car_country, ctr.total_races
FROM car_stats as cs
JOIN best_classes as bc ON cs.car_class = bc.car_class
JOIN Classes as cl ON cs.car_class = cl.class
JOIN class_total_races as ctr ON cs.car_class = ctr.car_class;

-- ЗАДАЧА 4

WITH car_stats as (
    SELECT c.name as car_name, c.class as car_class,
        AVG(r.position) as average_position,
        COUNT(r.race) as race_count
    FROM Cars as c
    JOIN Results as r ON c.name = r.car
    GROUP BY c.name, c.class
),
class_stats as (
    SELECT car_class,
        AVG(average_position) as class_avg,
        COUNT(*) as car_count
    FROM car_stats
    GROUP BY car_class
)
SELECT cs.car_name, cs.car_class, cs.average_position, cs.race_count,
    cl.country as car_country
FROM car_stats as cs
JOIN class_stats as cst ON cs.car_class = cst.car_class
JOIN Classes cl ON cs.car_class = cl.class
WHERE cst.car_count >= 2
  AND cs.average_position < cst.class_avg
ORDER BY cs.car_class, cs.average_position;

-- ЗАДАЧА 5

WITH car_stats as (
    SELECT c.name as car_name, c.class as car_class,
        AVG(r.position) as average_position,
        COUNT(r.race) as race_count
    FROM Cars as c
    JOIN Results as r ON c.name = r.car
    GROUP BY c.name, c.class
),
class_low_count as (
    SELECT car_class, COUNT(*) as low_position_count
    FROM car_stats
    WHERE average_position >= 3.0
    GROUP BY car_class
),
class_total_races as (
    SELECT c.class as car_class, COUNT(r.race) as total_races
    FROM Cars as c
    JOIN Results as r ON c.name = r.car
    GROUP BY c.class
)
SELECT cs.car_name, cs.car_class, cs.average_position, cs.race_count,
 cl.country as car_country, ctr.total_races, clc.low_position_count FROM car_stats cs
JOIN Classes cl ON cs.car_class = cl.class
JOIN class_low_count clc ON cs.car_class = clc.car_class
JOIN class_total_races ctr ON cs.car_class = ctr.car_class
WHERE cs.average_position > 3.0
ORDER BY clc.low_position_count DESC, cs.average_position;
