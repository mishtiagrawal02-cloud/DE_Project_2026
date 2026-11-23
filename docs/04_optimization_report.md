# Query Optimization Report

## 1. Environment
- Database: instagram_db
- PostgreSQL: 16.14
- Dataset: 1,198,446 rows across 9 tables
- Benchmark: EXPLAIN (ANALYZE, BUFFERS)
- Runs per query: 3

## 2. Indexes introduced
- idx_posts_user_created ON posts (user_id, created_at DESC)
- idx_likes_post ON likes (post_id)
- idx_comments_post ON comments (post_id)
- idx_comments_parent ON comments (parent_comment_id)
- idx_follows_accepted_followee ON follows (followee_id) WHERE status = 'ACCEPTED'

## 3. Baseline vs optimized timings
| Query | Type | Baseline avg (ms) | Optimized avg (ms) | Speedup |
|---|---|---:|---:|---:|
| R01 | READ | 13.238 | 1.399 | 9.46x |
| R02 | READ | 7.718 | 0.171 | 45.13x |
| R03 | READ | 0.082 | 0.083 | 0.99x |
| R04 | READ | 16.883 | 0.342 | 49.37x |
| R05 | READ | 18.693 | 22.909 | 0.82x |
| R06 | READ | 13.563 | 18.873 | 0.72x |
| R07 | READ | 9.882 | 0.205 | 48.20x |
| R08 | READ | 0.217 | 0.367 | 0.59x |
| R09 | READ | 14.692 | 14.487 | 1.01x |
| R10 | READ | 7.262 | 6.960 | 1.04x |
| R11 | READ | 12.055 | 7.586 | 1.59x |
| R12 | READ | 6.806 | 9.135 | 0.75x |
| R13 | READ | 44.938 | 0.200 | 224.69x |
| R14 | READ | 6.527 | 0.339 | 19.25x |
| R15 | READ | 37.225 | 45.098 | 0.83x |
| R16 | READ | 7.033 | 7.838 | 0.90x |
| R17 | READ | 15.914 | 15.699 | 1.01x |
| R18 | READ | 7.658 | 7.371 | 1.04x |
| R19 | READ | 8296.419 | 12.004 | 691.14x |
| R20 | READ | 21.322 | 8.489 | 2.51x |
| R21 | READ | 10.277 | 2.698 | 3.81x |
| R22 | READ | 7.650 | 15.784 | 0.48x |
| R23 | READ | 0.031 | 0.123 | 0.25x |
| R24 | READ | 4.182 | 6.064 | 0.69x |
| W01 | WRITE | 1.778 | 1.962 | 0.91x |
| W02 | WRITE | 2.248 | 2.505 | 0.90x |
| W03 | WRITE | 0.659 | 0.672 | 0.98x |
| W04 | WRITE | 122.686 | 118.502 | 1.04x |
| W05 | WRITE | 8.743 | 28.375 | 0.31x |
| W06 | WRITE | 4.302 | 4.102 | 1.05x |

## 4. Overall result
- Sum of baseline query averages: 8720.683 ms
- Sum of optimized query averages: 360.342 ms
- Overall reduction: 95.87%
- Aggregate speedup: 24.20x

## 5. Correctness issue: R13 and NULL
- Original R13 used NOT IN with a subquery returning nullable parent_comment_id values.
- The comments table contains 125,840 NULL parent_comment_id values and 24,160 replies.
- For post 59689, the original query returned 0 rows while the corrected NOT EXISTS query returned 12.
- Replacing NOT IN with NOT EXISTS fixed the incorrect result.
- The corrected R13 returned 12 rows and its optimized average was measured separately.

## 6. Interpretation
- Indexes substantially improved several queries, especially R19.
- R19 decreased from 8,296.419 ms at baseline to 12.004 ms optimized.
- Some queries became slower, showing that indexes do not benefit every workload.
- Indexes also consume storage and add write-maintenance overhead; these costs should be considered.

## 7. Limitations
- Timings are from a local MacBook Pro and may vary with cache state and system load.
- The sum of query averages is an aggregate comparison, not a single end-to-end workload runtime.
- Index storage overhead should be measured separately.

## 8. Index storage overhead

Measured using pg_relation_size on PostgreSQL 16.14:

| Index | Size |
|---|---:|
| idx_likes_post | 4272 kB |
| idx_follows_accepted_followee | 2408 kB |
| idx_comments_post | 2232 kB |
| idx_posts_user_created | 1856 kB |
| idx_comments_parent | 1392 kB |
| **Total** | **12160 kB (approximately 11.88 MiB)** |

These five indexes use additional disk storage. They can also increase the cost of INSERT, UPDATE and DELETE operations because PostgreSQL must maintain the indexes.
