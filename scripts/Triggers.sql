/* A trigger that will add flights marked as FALSE (ticket purchase time expired) to the table 
   of upcoming flights. */

CREATE TABLE AIR_TICKETS.Departure_soon (
    flight_id INTEGER UNIQUE,
    dep_airport_id INTEGER,
    arriv_airport_id INTEGER,
    dep_time TIMESTAMP,
    arriv_time TIMESTAMP,
    plane_id INTEGER,
    purchased_seats INTEGER
);

CREATE OR REPLACE FUNCTION Filling_dep_soon() RETURNS TRIGGER AS $$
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
            NEW.purchased_seats)
    ON CONFLICT (flight_id) DO NOTHING;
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


/* The airline has updated its rules, and now anyone who purchased a ticket outside
   of the airline's website, nebex.ru, will lose their participation in the BONUS program.
   We'll write a corresponding trigger.
*/

CREATE OR REPLACE FUNCTION Kick_from_bonus() RETURNS TRIGGER AS $$
BEGIN
    UPDATE AIR_TICKETS.Clients
    SET bonus_prg = FALSE
    WHERE NEW.client_id = AIR_TICKETS.Clients.client_id;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER Kick_from_bonus_trig
    AFTER INSERT ON AIR_TICKETS.Orders
    FOR EACH ROW
    WHEN (NOT NEW.website = 'nebex.ru')
EXECUTE FUNCTION Kick_from_bonus();

--

INSERT INTO AIR_TICKETS.Orders (order_id, client_id, flight_id, time, website)
VALUES
(9999, 2, 419, '2025-02-17 11:10:00', 'fly.ru'),
(9998, 6, 444, '2025-02-18 19:20:50', 'aviasales.ru');

/*
SELECT * FROM AIR_TICKETS.Clients;
 client_id |   name    |   surname   | age | bonus_prg
-----------+-----------+-------------+-----+-----------
         1 | Глеб      | Третьяков   |  27 | f
         3 | Илья      | Лукин       |  19 | f
         4 | Дамир     | Зубарев     |  21 | f
         5 | Егор      | Куликов     |  17 | f
         7 | Даниил    | Агеев       |  23 | f
         8 | Роман     | Ильяшенко   |  56 | f
         9 | Наталья   | Куракина    |  31 | f
        10 | Василий   | Цветков     |  49 | f
        11 | Максим    | Белов       |  23 | t
        12 | Импостер  | Евдокимов   |  43 | f
        13 | Мефодий   | Лавочкин    |  47 | f
        14 | Юрий      | Гончаров    |  30 | f
        15 | Леопольд  | Старозубов  |  74 | t
        16 | Гордей    | Лукьянцев   |  24 | f
        17 | Мария     | Кожевникова |  18 | f
        18 | Елизар    | Третьяков   |  43 | t
        19 | Евсей     | Баруков     |  35 | f
        20 | Ярослав   | Вешняков    |  28 | f
        21 | Александр | Абдуллаев   |  32 | f
        22 | Игнат     | Павлов      |  47 | f
        23 | Макар     | Беднягин    |  20 | f
        24 | Роман     | Батразов    |  23 | f
        25 | Дамир     | Юденков     |  19 | f
         2 | Дмитрий   | Пономарёв   |  44 | f <- здесь было t
         6 | Эмиль     | Атакишиев   |  35 | f <- здесь было t
*/


/* A trigger that, when an aircraft model is added to the Aircraft_models table,
   also adds the corresponding aircraft to the Airplanes table with NULL values
   ​​at the start and end times.
*/

CREATE OR REPLACE FUNCTION Upd_Airplanes() RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO AIR_TICKETS.Airplanes (plane_id, model_name, expl_start_date, expl_end_date)
    VALUES ((SELECT MAX(plane_id) FROM AIR_TICKETS.Airplanes) + 1, NEW.model_name, NULL, NULL);
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER Upd_Airplanes_trig
    AFTER INSERT ON AIR_TICKETS.Aircraft_models
    FOR EACH ROW
EXECUTE FUNCTION Upd_Airplanes();

INSERT INTO AIR_TICKETS.Aircraft_models (model_name, flight_range, number_of_seats, country_of_origin)
VALUES
('Boeing 747-8', 14815, 364, 'USA');

SELECT *
FROM AIR_TICKETS.Airplanes
ORDER BY plane_id DESC
LIMIT 5;

/*
 plane_id |       model_name        |   expl_start_date   |    expl_end_date
----------+-------------------------+---------------------+---------------------
       26 | Boeing 747-8            |                     |
       25 | Airbus A350-900         | 2017-10-20 00:00:00 | 2042-10-20 00:00:00
       24 | Boeing 787-9 Dreamliner | 2015-08-01 00:00:00 | 2040-08-01 00:00:00
       23 | Airbus A380-800         | 2009-05-15 00:00:00 | 2034-05-15 00:00:00
       22 | Boeing 777-300ER        | 2014-03-01 00:00:00 | 2039-03-01 00:00:00
*/