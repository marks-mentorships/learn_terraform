DROP TABLE IF EXISTS bookings;
CREATE TABLE bookings (id integer, user_id integer, listing_id integer, created_at timestamp, nights integer, amount numeric(10,2));
\copy bookings FROM '/load/bookings.csv' WITH (FORMAT csv, HEADER true)
