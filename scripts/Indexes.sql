-- Indexes on columns that we often use to access tables

CREATE INDEX ind_list_fl_id ON AIR_TICKETS.List_of_flights (flight_id);

CREATE INDEX ind_orders_fl_id ON AIR_TICKETS.Orders (client_id);