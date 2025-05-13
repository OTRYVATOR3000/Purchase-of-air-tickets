-- Создадим индексы на столбцы, по которым часто обращаемся к таблицам

CREATE INDEX ind_list_fl_id ON AIR_TICKETS.List_of_flights (flight_id);

CREATE INDEX ind_orders_fl_id ON AIR_TICKETS.Orders (client_id);