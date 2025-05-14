/* Напишем триггер, который будет заносить рейсы, помеченные как FALSE (время покупки билетов закончилось),
   в таблицу скоро вылетающих рейсов */

CREATE TABLE AIR_TICKETS.Departure_soon (
    flight_id INTEGER,
    dep_airport_id INTEGER,
    arriv_airport_id INTEGER,
    dep_time TIMESTAMP,
    arriv_time TIMESTAMP,
    plane_id INTEGER,
    purchased_seats INTEGER
);

CREATE FUNCTION Filling_dep_soon() RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO Departure_soon (flight_id,
                                dep_airport_id,
                                arriv_airport_id,
                                dep_time,
                                arriv_time,
                                plane_id,
                                purchased_seats)
    VALUES (NEW.flight_id,
            NEW.dep_airport_id,
            NEW.arriv_airport_id,
            NEW.dep_time,
            NEW.arriv_time,
            NEW.plane_id,
            NEW.purchased_seats);
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER Filling_dep_soon_trig
    AFTER UPDATE ON List_of_flights
    FOR EACH ROW
    WHEN (NEW.on_sale = FALSE)
EXECUTE FUNCTION Filling_dep_soon();

--

CALL On_sale_actual('2025-03-03 21:00:00'::TIMESTAMP);

SELECT * FROM AIR_TICKETS.Departure_soon;

/*
 flight_id | dep_airport_id | arriv_airport_id |      dep_time       |     arriv_time      | plane_id | purchased_seats
-----------+----------------+------------------+---------------------+---------------------+----------+-----------------
       402 |           8945 |             9078 | 2025-03-01 08:00:00 | 2025-03-01 09:30:00 |       17 |              50
       123 |           6679 |             8755 | 2025-03-01 12:00:00 | 2025-03-01 18:00:00 |        6 |             120
       963 |           2555 |             7645 | 2025-03-01 15:00:00 | 2025-03-01 18:00:00 |       18 |              80
       633 |           7660 |             9961 | 2025-03-01 19:00:00 | 2025-03-02 04:00:00 |       14 |             150
       585 |           9396 |             9158 | 2025-03-02 07:00:00 | 2025-03-02 09:00:00 |       10 |              30
       587 |           7668 |             9830 | 2025-03-02 14:00:00 | 2025-03-03 00:00:00 |        9 |             100
       238 |           6114 |             8494 | 2025-03-02 18:00:00 | 2025-03-03 06:00:00 |        8 |              75
       883 |           4928 |             4204 | 2025-03-03 09:00:00 | 2025-03-04 01:00:00 |       22 |             180
       959 |           1292 |             7159 | 2025-03-03 16:00:00 | 2025-03-03 19:00:00 |        1 |              60
       918 |           9659 |             8912 | 2025-03-03 22:00:00 | 2025-03-04 04:00:00 |       15 |              90
       655 |           9749 |             3913 | 2025-03-04 10:00:00 | 2025-03-04 16:00:00 |        6 |             110
(11 rows)
*/


/* Авиакомпания обновила свои правила, и теперь каждый, кто купил билет не с сайта авиакомпании nebex.ru,
   лишается участия в программе BONUS. Напишем соответствующий триггер.
*/

CREATE FUNCTION Kick_from_bonus() RETURNS TRIGGER AS $$
BEGIN
    UPDATE AIR_TICKETS.Clients
    SET bonus_prg = FALSE
    WHERE NEW.client_id = AIR_TICKETS.Clients.client_id;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER Kick_from_bonus_trig
    AFTER INSERT ON AIR_TICKETS.Orders
    FOR EACH ROW
    WHEN (NOT NEW.website = 'nebex.ru')
EXECUTE FUNCTION Filling_dep_soon();

--

INSERT INTO AIR_TICKETS.Orders (order_id, client_id, flight_id, time, website)
VALUES
(9999, 2, 688, '2025-02-17 11:10:00', 'fly.ru'),
(9998, 6, 716, '2025-02-18 19:20:50', 'aviasales.ru');