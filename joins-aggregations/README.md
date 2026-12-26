# PostgreSQL · Joins and aggregations

## Run the nine exercises

With the seeded course database, skip 00_demo.sql. Run **01_setup.sql** to add the two examples without orders. Run **02_exercises.sql** one statement at a time in DBeaver to see each answer in sequence.

For a standalone demonstration, open a fresh PostgreSQL session and run all three scripts in numerical order on the same connection. The temporary tables disappear when you disconnect. From this folder with a configured psql connection, use the following command.

```sh
psql -X -v ON_ERROR_STOP=1 -f 00_demo.sql -f 01_setup.sql -f 02_exercises.sql
```

## Check the demo results

| Question | Rows | Expected result |
|---|---:|---|
| 1 | 85 | Each order appears once with email, product and quantity |
| 2 | 85 | Earliest day first, then order ID within each day |
| 3 | 1 | never_ordered@example.com |
| 4 | 5 | Four statuses with 21 orders each and one cancelled order |
| 5 | 3 | Furniture 4200.00, Electronics 1820.00, Office 2.00 |
| 6 | 5 | Buyer 3 leads with 50 items in a single order |
| 7 | 1 | Electronics, including the prototype in the average |
| 8 | 1 | Buyer 1 has 41 orders. Buyer 2 has exactly 40 and is excluded |
| 9 | 1 | Unreleased Prototype. The Pen has a cancelled order, so it counts as ordered |

The course data will give different totals. Question 5 uses the assignment definition of revenue, which includes pending and cancelled orders. Question 2 uses the connection's time zone to determine the calendar day.
