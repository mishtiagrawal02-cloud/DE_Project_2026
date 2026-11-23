# Phase 5: Scalability and Large Dataset Analysis

## 1. Objective

The objective of Phase 5 is to evaluate the Instagram Social Media database using a dataset approximately 20 times larger than the original seed dataset. This phase measures query performance at scale, examines index usage and storage, and demonstrates range partitioning and partition pruning.

## 2. Environment and Dataset

| Property | Details |
|---|---|
| Database | PostgreSQL 16.14 |
| Platform | macOS, Apple Silicon |
| Dataset | Official Phase 5 large dataset |
| Database name | instagram_large_db |
| Benchmark workload | sql/06_optimized_queries.sql |
| Runs per query | 3 |
| Total workload queries | 30 |
| Total executions | 90 |

### Dataset size

The large dataset contains 23,996,713 data rows across nine tables.

| Table | Rows |
|---|---:|
| users | 600,000 |
| hashtags | 50 |
| posts | 1,200,000 |
| follows | 5,195,968 |
| post_hashtags | 3,000,000 |
| post_media | 1,800,749 |
| likes | 8,399,946 |
| comments | 3,000,000 |
| stories | 800,000 |
| **Total** | **23,996,713** |

The original seed dataset was approximately 20 times smaller. The large dataset was loaded into a separate database so that the original database and its benchmark results remained unchanged.

## 3. Benchmark Methodology

The optimized workload was executed against `instagram_large_db` using:

```bash
bash benchmarks/run_benchmark.sh instagram_large_db large 3 sql/06_optimized_queries.sql
```

Each of the 30 queries was executed three times. The benchmark script recorded average, median, minimum and maximum execution times, along with scan-node information from the execution plans.

The benchmark generated:
- `benchmarks/results/large/summary.csv`
- Raw execution plans in `benchmarks/results/large/`

The benchmark uses `EXPLAIN ANALYZE` and buffer information to inspect query execution. Write queries are executed using transaction rollback in the benchmark script.

## 4. Large Dataset Benchmark Results

The following table contains the measured average execution times from `benchmarks/results/large/summary.csv`.

| Query | Type | Average (ms) |
|---|---|---:|
| R01 | READ | 83.183 |
| R02 | READ | 0.817 |
| R03 | READ | 0.340 |
| R04 | READ | 0.195 |
| R05 | READ | 115.529 |
| R06 | READ | 87.415 |
| R07 | READ | 0.232 |
| R08 | READ | 0.653 |
| R09 | READ | 69.789 |
| R10 | READ | 22.727 |
| R11 | READ | 78.730 |
| R12 | READ | 34.343 |
| R13 | READ | 0.033 |
| R14 | READ | 3.193 |
| R15 | READ | 254.223 |
| R16 | READ | 47.113 |
| R17 | READ | 167.565 |
| R18 | READ | 41.515 |
| R19 | READ | 109.618 |
| R20 | READ | 62.404 |
| R21 | READ | 6.497 |
| R22 | READ | 49.031 |
| R23 | READ | 0.116 |
| R24 | READ | 24.343 |
| W01 | WRITE | 0.568 |
| W02 | WRITE | 0.851 |
| W03 | WRITE | 0.706 |
| W04 | WRITE | 5592.424 |
| W05 | WRITE | 1425.900 |
| W06 | WRITE | 100.174 |

### 4.1 Performance observations

- R02, R03, R04, R07, R08, R13 and R23 have very low average execution times.
- R15 is the slowest read query, averaging 254.223 ms. Its plan includes sequential scans on follows and users.
- R17 averages 167.565 ms and includes a sequential scan on posts.
- R05 averages 115.529 ms and scans posts while using an index-only scan on post_hashtags.
- R19 averages 109.618 ms and combines scans on users, posts and likes.
- W04 is the slowest query overall, averaging 5592.424 ms (approximately 5.59 seconds).
- W05 averages 1425.900 ms (approximately 1.43 seconds).

W04 and W05 are important write-workload bottlenecks at this dataset size. Their execution plans indicate that operations involving large numbers of rows can become expensive even when indexes are available.

### 4.2 Aggregate timing observations

| Workload | Sum of individual query averages |
|---|---:|
| 24 read queries | 1259.604 ms |
| 6 write queries | 7120.623 ms |
| All 30 queries | 8380.227 ms |

These figures are sums of the individual query averages. They are not a single end-to-end workload runtime.

The write queries account for most of this summed execution time, primarily because of W04 and W05.

## 5. Indexing and Storage Analysis

The same five secondary indexes used in the optimized workload were created in the large database using:

```bash
psql -d instagram_large_db -f sql/05_indexes.sql
```

The five secondary indexes and their measured sizes were:

| Index | Size |
|---|---:|
| idx_likes_post | 83 MB |
| idx_follows_accepted_followee | 46 MB |
| idx_comments_post | 43 MB |
| idx_posts_user_created | 36 MB |
| idx_comments_parent | 27 MB |
| **Total** | **Approximately 235 MB** |

These indexes improve lookup and join performance for several workload queries, but require additional disk space and increase the work PostgreSQL must perform when maintaining indexes during INSERT, UPDATE and DELETE operations.

The large database's primary-key and unique indexes also consume storage. The measurements above specifically list the five secondary indexes added for optimization, not every index in the database.

## 6. Range Partitioning of Likes

### 6.1 Partitioning design

A separate partitioned demonstration table, `instagram.likes_partitioned`, was created using RANGE partitioning on `created_at`.

The date range in the original likes table was measured as:

- Minimum: 2025-01-01 00:01:39 (+05:30)
- Maximum: 2026-06-30 23:59:20 (+05:30)

Eighteen monthly partitions were created, covering January 2025 through June 2026.

The original `instagram.likes` table was retained unchanged. The demonstration table uses a composite primary key:

```sql
PRIMARY KEY (user_id, post_id, created_at)
```

The partition key must be included in a partitioned table's primary-key or unique constraint.

The partitioning implementation is available in:

`sql/08_partitioning.sql`

### 6.2 Data verification

The original and partitioned tables were compared using row counts.

| Table | Rows |
|---|---:|
| instagram.likes | 8,399,946 |
| instagram.likes_partitioned | 8,399,946 |

Both tables contain exactly the same number of rows, confirming that all likes were copied into the partitioned table.

### 6.3 Partition pruning verification

Partition pruning was tested using:

```sql
EXPLAIN (ANALYZE, BUFFERS)
SELECT COUNT(*)
FROM instagram.likes_partitioned
WHERE created_at >= '2025-03-01'::timestamptz
  AND created_at < '2025-04-01'::timestamptz;
```

The execution plan contained:

```text
Parallel Seq Scan on likes_2025_03 likes_partitioned
```

Only the March 2025 partition was scanned for this date-restricted query, rather than scanning all 18 partitions.

Measured results:

| Metric | Result |
|---|---:|
| Partitions created | 18 |
| Partitions scanned | 1 |
| Planning time | 3.604 ms |
| Execution time | 35.680 ms |

This confirms that PostgreSQL successfully applied partition pruning.

### 6.4 Partition storage

The measured storage values were:

| Structure | Total storage |
|---|---:|
| Original likes table | 754 MB |
| All 18 partitioned child tables, including their indexes | 744 MB |

The partitioned parent table itself reported 0 bytes because the actual data is stored in its child partitions. The combined child-partition storage was therefore measured separately.

The two storage measurements are not a perfectly equivalent comparison because the original and partitioned tables have different index layouts. The observed difference should not be interpreted as proof that partitioning inherently reduces storage.

## 7. Scalability Recommendations

### 7.1 Sharding

For a much larger deployment, the database could be horizontally sharded using `user_id` as a shard key.

- Users with different shard-key ranges or hash values would be distributed across database shards.
- Queries scoped to a user could be routed to the relevant shard.
- Cross-shard joins and global aggregations would require additional coordination.
- Consistent shard-key design and globally unique identifiers would be important.

Sharding is a proposed future architecture and was not implemented or benchmarked in this project.

### 7.2 Read replicas

Read replicas could distribute read-heavy traffic across multiple PostgreSQL instances.

- The primary database would handle writes.
- Replicas could serve read-only queries.
- Replicas can reduce read pressure on the primary.
- Asynchronous replication can introduce replication lag, so applications must account for potentially stale reads.

Read replicas were not configured or benchmarked in this project.

### 7.3 Caching

Frequently requested information, such as user profiles, post metadata and popular feed results, could be cached using a system such as Redis.

- Frequently accessed results could be served without repeatedly querying PostgreSQL.
- Cache expiration and invalidation would be needed when underlying records change.
- Cache consistency must be considered when displaying likes, comments and feed updates.

Caching was not implemented or benchmarked in this project.

### 7.4 VACUUM and ANALYZE

PostgreSQL maintenance is important as the database grows.

- VACUUM reclaims space occupied by dead tuples for reuse.
- ANALYZE updates table statistics used by the query planner.
- Autovacuum should be monitored and configured appropriately for high-write tables.
- Large tables should be monitored for dead tuples, table growth and index growth.

`ANALYZE` was executed after loading the large dataset and after populating the partitioned table. A separate VACUUM performance experiment was not conducted.

## 8. Limitations

1. Benchmark timings are specific to the local PostgreSQL 16.14 environment and the machine used for testing.
2. Only three runs were recorded per query. Execution times can vary due to caching, system load and background activity.
3. The large workload was benchmarked using the optimized query file. The results should not be treated as a direct comparison against the original unoptimized workload.
4. The partitioning experiment used a separate copy of the likes table. The original application schema was not replaced.
5. Sharding, read replicas and caching are architectural recommendations, not implemented experiments.
6. Partitioned and original likes storage measurements use different index layouts.
7. The write queries W04 and W05 remain relatively expensive and may require further query and schema optimization.

## 9. Conclusion

The Phase 5 experiment successfully loaded 23,996,713 rows into a separate PostgreSQL database and executed all 30 optimized workload queries three times each.

The results show that many indexed lookup queries remain fast on the larger dataset, while queries involving broad sequential scans and large write operations become more expensive.

Range partitioning was demonstrated on the likes table using 18 monthly partitions. All 8,399,946 rows were copied successfully, and an execution-plan test confirmed that PostgreSQL scanned only the relevant March 2025 partition for a date-restricted query.

The experiment demonstrates the importance of indexing, partitioning, query-plan analysis and database maintenance as data volume increases. Sharding, read replicas and caching are identified as possible next steps for a production-scale system.
