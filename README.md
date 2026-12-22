# SQL Server query tuning demo

One million synthetic orders, one slow report query, two fixes:

1. Replace `YEAR(CreatedAt) = 2026` with a date range so the predicate can use an index.
2. Add a covering index on `(CustomerId, CreatedAt) INCLUDE (Amount)`.

Run `demo.sql` in an empty test database and compare the logical reads and elapsed time of the two queries.

## Results

Measured with SQL Server 2022 Developer (CU28), x64 container emulated on an Apple Silicon Mac, warm cache, 5 runs each.

| | Before | After |
|---|---|---|
| Logical reads | 29,957 | 3 |
| CPU time | 64-71 ms (parallel scan) | under 1 ms |
| Elapsed time | 17-18 ms | under 1 ms |

Both queries return the same result (45 rows, 19,422.42). Data is random, so counts differ on each new run of `demo.sql`; timings depend on hardware. The two changes were measured together, not separately.
