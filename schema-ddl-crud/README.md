# PostgreSQL practice · Schema design, DDL and CRUD

[Open the nine answers](01_exercises.sql) in question order.

## Start with the temporary demo

Use one fresh connection in DBeaver with auto-commit enabled. Execute **00_demo.sql** as a script, then **01_exercises.sql** in the same session. Keep each DO block intact. The demo sets the search path to the temporary schema. Disconnect to discard the tables and reset the search path.

Alternatively, run from this folder with a configured psql connection.

```sh
psql -X -v ON_ERROR_STOP=1 -f 00_demo.sql -f 01_exercises.sql
```

## Using the seeded course database

Open a separate connection to a disposable course copy. Skip the demo and run **01_exercises.sql** once, in order. These changes persist. Repeating an update can raise prices again or place another order. The verification queries assume sequence-generated IDs (serial or identity). Stop before adding the quantity constraint if existing rows exceed 10. The final exercise needs user 1 and at least two units of product 1. If execution stops inside an aborted transaction, run `ROLLBACK` before continuing.

## Results on the temporary dataset

| Exercise | What to check |
|---|---|
| 1 | The composite primary key identifies each review. Two foreign keys and the rating check protect the data. |
| 2 | The existing user has a null phone number. |
| 3 | The new upper bound complements the existing positive quantity check. |
| 4 | Lamp ID 3 has price 45.50 and stock 25. |
| 5 | The desk goes from 100.00 to 110.00. |
| 6 | Order 1 is cancelled. The recent pending order and older paid order stay unchanged. |
| 7 | The notice reports SQLSTATE 23503. Product 1 remains linked to order 1. |
| 8 | The index starts with status and then created_at. PostgreSQL may still scan a tiny table. |
| 9 | Order 4 adds two units to the order history and stock falls from 8 to 6. |

### Why question 7 reports an error

PostgreSQL returned the following message, which the script catches and displays as a notice so the next exercise can run.

```text
ERROR: update or delete on table "products" violates foreign key constraint "orders_product_id_fkey" on table "orders"
DETAIL: Key (id)=(1) is still referenced from table "orders".
```

The foreign key preserves referential integrity by preventing an order from referencing a deleted product.

### Transaction checks

Two additional runs tested failure cases. With one unit in stock, the transaction left one unit and three orders. With a temporary test constraint rejecting the new order, PostgreSQL rolled back the stock change, leaving eight units and three orders.
