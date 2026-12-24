# PostgreSQL practice · Filtering, sorting and pagination

Open **exercises.sql** for answers 1–9 in order. Each SELECT runs independently. The final answer is a comment explaining the foreign key.

## With the course database

1. Start the existing container with `docker start pg`.
2. In DBeaver, connect to the seeded course database and open **exercises.sql**.
3. Place the cursor inside each query and press Ctrl+Enter, working from top to bottom.

In psql, connect to the course database and run `\i exercises.sql` from this folder.

## Practice without the course data

In a fresh PostgreSQL connection, run **demo.sql** once, then **exercises.sql** in the same session. The sample tables temporarily hide any course tables of the same names. Disconnect to remove the samples.

From a terminal with a configured PostgreSQL connection, run:

```sh
psql -X -v ON_ERROR_STOP=1 -f demo.sql -f exercises.sql
```

## Check your results

| Exercise | Demo rows | What to check |
|---|---:|---|
| 1. Admins | 2 | Only user1 and user12 |
| 2. Electronics | 2 | Mouse first, $50 excluded |
| 3. Newest accounts | 10 | user12 through user3 |
| 4. Keyboards | 2 | Compact Keyboard before USB Keyboard |
| 5. Names beginning with A | 2 | Asha and Arun |
| 6. Furniture | 5 | Stool first, Sofa excluded |
| 7. Price band | 4 | Both $200 and $100 included |
| 8. Second page | 5 | Desk, Shelf, Bench, Chair, Compact Keyboard |

The course data may produce different rows. For equal prices, the smaller product ID comes first so pagination stays consistent. LIKE is case-sensitive here.
