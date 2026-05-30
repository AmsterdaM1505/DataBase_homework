-- ЗАДАЧА 1

SELECT v.maker, m.model
FROM Motorcycle as m
JOIN Vehicle as v ON m.model = v.model
WHERE m.horsepower > 150 AND m.price < 20000 AND m.type = 'Sport'
ORDER BY m.horsepower DESC;

-- ЗАДАЧА 2

SELECT v.maker, c.model, c.horsepower, c.engine_capacity, 'Car' as vehicle_type
FROM Car as c
JOIN Vehicle as v ON c.model = v.model
WHERE c.horsepower > 150 AND c.engine_capacity < 3 AND c.price < 35000

UNION ALL

SELECT v.maker, m.model, m.horsepower, m.engine_capacity, 'Motorcycle' as vehicle_type
FROM Motorcycle as m
JOIN Vehicle as v ON m.model = v.model
WHERE m.horsepower > 150 AND m.engine_capacity < 1.5 AND m.price < 20000

UNION ALL

SELECT v.maker, b.model, NULL, NULL, 'Bicycle' as vehicle_type
FROM Bicycle as b
JOIN Vehicle as v ON b.model = v.model
WHERE b.gear_count > 18 AND b.price < 4000

ORDER BY horsepower DESC;
