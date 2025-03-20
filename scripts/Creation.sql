CREATE SCHEMA AIR_TICKETS;

CREATE TABLE AIR_TICKETS.Clients (
    client_id INTEGER PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    surname VARCHAR(200) NOT NULL,
    age INTEGER NOT NULL,
    bonus_prg BOOLEAN NOT NULL
);

CREATE TABLE AIR_TICKETS.Orders (
    order_id INTEGER PRIMARY KEY,
    client_id INTEGER REFERENCES AIR_TICKETS.Clients(client_id),
    flight_id INTEGER REFERENCES AIR_TICKETS.List_of_flights(flight_id),
    time TIMESTAMP NOT NULL,
    website VARCHAR(200) NOT NULL
);

CREATE TABLE AIR_TICKETS.List_of_flights (
    flight_id INTEGER PRIMARY KEY,
    dep_airport_id INTEGER REFERENCES AIR_TICKETS.Airports(airport_id),
    arriv_airport_id INTEGER REFERENCES AIR_TICKETS.Airports(airport_id),
    dep_time TIMESTAMP NOT NULL,
    arriv_time TIMESTAMP NOT NULL,
    plane_id INTEGER REFERENCES AIR_TICKETS.Airplanes(plane_id),
    end_of_sales_time TIMESTAMP NOT NULL,
    purchased_seats INTEGER NOT NULL,
    on_sale BOOLEAN NOT NULL
);

CREATE TABLE AIR_TICKETS.Airports (
    airport_id INTEGER PRIMARY KEY,
    loc_city VARCHAR(200) NOT NULL,
    capacity_planes INTEGER NOT NULL
);

CREATE TABLE AIR_TICKETS.Airplanes (
    plane_id INTEGER PRIMARY KEY,
    model_name VARCHAR(200) NOT NULL REFERENCES AIR_TICKETS.Aircraft_models(model_name),
    expl_start_date TIMESTAMP NOT NULL,
    expl_end_date TIMESTAMP NOT NULL
);

CREATE TABLE AIR_TICKETS.Aircraft_models (
    model_name VARCHAR(200) PRIMARY KEY,
    flight_range INTEGER NOT NULL,
    number_of_seats INTEGER NOT NULL,
    country_of_origin VARCHAR(200) NOT NULL
);