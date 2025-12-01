/* Let's say the operator needs to get information about tickets already ordered
   for flight 444, but he should not be interested in which sites the tickets were ordered from. */

CREATE VIEW Orders_with_no_website AS
SELECT order_id, client_id, flight_id, time
FROM Orders
WHERE flight_id = 444;

SELECT * from Orders_with_no_website;

/*
 order_id | client_id | flight_id |        time
----------+-----------+-----------+---------------------
     1602 |        11 |       444 | 2025-02-12 05:48:14
     8638 |        19 |       444 | 2025-02-08 05:10:21
     9646 |         7 |       444 | 2025-02-21 18:31:19
     9066 |         2 |       444 | 2025-02-09 17:24:57
     6729 |         7 |       444 | 2025-02-25 20:53:50
*/


/*
   A marketer needs to assess which flights are still available for sale in order to promote them.

   To do this, he need to know when the sales end, the departure and arrival times
   of the flights, and how many seats have been purchased.

   He doesn't need to know anything else. Let's sort by the end of sales time
   and the number of tickets sold.
*/

CREATE VIEW Flights_for_marketer AS
SELECT flight_id, dep_airport_id, arriv_airport_id, end_of_sales_time, (SELECT COUNT(*) FROM AIR_TICKETS.Orders o
       WHERE l.flight_id = o.flight_id) AS tickets_sold
FROM List_of_flights l
WHERE on_sale = TRUE
ORDER BY end_of_sales_time ASC, tickets_sold ASC;

SELECT * FROM Flights_for_marketer;

/*
 flight_id | dep_airport_id | arriv_airport_id |  end_of_sales_time  | tickets_sold
-----------+----------------+------------------+---------------------+--------------
       402 |           8945 |             9078 | 2025-02-28 12:00:00 |            5
       123 |           6679 |             8755 | 2025-02-28 16:00:00 |            2
       963 |           2555 |             7645 | 2025-02-28 19:00:00 |            3
       633 |           7660 |             9961 | 2025-02-28 23:00:00 |            8
       585 |           9396 |             9158 | 2025-03-01 11:00:00 |            5
       587 |           7668 |             9830 | 2025-03-01 18:00:00 |            3
       238 |           6114 |             8494 | 2025-03-01 22:00:00 |            1
       883 |           4928 |             4204 | 2025-03-02 13:00:00 |            2
       959 |           1292 |             7159 | 2025-03-02 20:00:00 |            2
       918 |           9659 |             8912 | 2025-03-03 02:00:00 |            1
       655 |           9749 |             3913 | 2025-03-03 14:00:00 |            2
       428 |           4239 |             5809 | 2025-03-03 21:00:00 |            3
       153 |           9645 |             8945 | 2025-03-04 03:00:00 |            4
         7 |           9078 |             6679 | 2025-03-04 13:00:00 |            3
       106 |           8755 |             2555 | 2025-03-04 19:00:00 |            4
       283 |           7645 |             7660 | 2025-03-05 12:00:00 |            2
       576 |           9961 |             9396 | 2025-03-05 18:00:00 |            3
       114 |           9158 |             7668 | 2025-03-06 00:00:00 |            2
       688 |           9830 |             6114 | 2025-03-06 11:00:00 |            3
        17 |           8494 |             4928 | 2025-03-06 17:00:00 |            1
       462 |           4204 |             1292 | 2025-03-06 23:00:00 |            5
       686 |           7159 |             9659 | 2025-03-07 12:00:00 |            3
       743 |           8912 |             9749 | 2025-03-07 19:00:00 |            3
       665 |           3913 |             4239 | 2025-03-08 01:00:00 |            2
       758 |           5809 |             9645 | 2025-03-08 13:00:00 |            6
       143 |           8945 |             9078 | 2025-03-08 20:00:00 |            7
         8 |           6679 |             8755 | 2025-03-09 15:00:00 |            3
       116 |           2555 |             7645 | 2025-03-09 18:00:00 |            4
       419 |           7660 |             9961 | 2025-03-09 22:00:00 |            3
       444 |           9396 |             9158 | 2025-03-10 00:00:00 |            5
*/