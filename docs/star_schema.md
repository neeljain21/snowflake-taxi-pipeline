# Star Schema — Gold Layer

Single fact table at trip grain with four dimensions. All FKs from the fact
table point to the corresponding dim's PK.

## fact_trips

One row per cleaned taxi trip.

| column                  | type     | notes                                |
|-------------------------|----------|--------------------------------------|
| trip_key                | NUMBER   | surrogate PK, autoincrement          |
| pickup_date_key         | INTEGER  | FK → dim_date.date_key (yyyymmdd)    |
| pickup_hour             | INTEGER  | 0–23, kept on the fact for fast hour aggregations |
| pickup_zone_id          | INTEGER  | FK → dim_zone.zone_id                |
| dropoff_zone_id         | INTEGER  | FK → dim_zone.zone_id                |
| vendor_id               | INTEGER  | FK → dim_vendor.vendor_id            |
| payment_id              | INTEGER  | FK → dim_payment.payment_id          |
| passenger_count         | INTEGER  |                                      |
| trip_distance           | FLOAT    | miles                                |
| trip_duration_minutes   | FLOAT    | dropoff − pickup                     |
| fare_amount             | FLOAT    | meter fare only                      |
| tip_amount              | FLOAT    | usually $0 for cash trips            |
| tolls_amount            | FLOAT    |                                      |
| total_amount            | FLOAT    | fare + tip + tolls + surcharges      |

## dim_date

One row per distinct pickup date in the data.

`date_key` is `yyyymmdd` integer for join-friendliness.

## dim_zone

TLC zone lookup — borough + zone name for each location id used in pickup
and dropoff.

## dim_vendor

Two rows in practice: Creative Mobile Technologies (1) and Curb Mobility (2).

## dim_payment

Six payment types: Credit Card, Cash, No Charge, Dispute, Unknown, Voided.

## Why this shape

- One fact, multiple dims = a true star (not a snowflake), simple to query.
- Date is its own dim because we want time-based slicing without parsing
  timestamps in every analytical query.
- Pickup and dropoff both point at the same `dim_zone` — role-playing
  dimension — so the fact has two FKs to one dim.
