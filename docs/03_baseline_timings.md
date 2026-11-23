# Phase 3: Baseline Query Performance

## Benchmark methodology

- Database: `instagram_db`
- PostgreSQL: 16.14 (Homebrew)
- Dataset: Seed dataset (1,198,446 rows across 9 tables)
- Runs per query: 3
- Measurement: `EXPLAIN (ANALYZE, BUFFERS)`
- No additional optimization indexes were created before this benchmark.

## Baseline timings

| Query | Type | Average (ms) | Median (ms) | Min (ms) | Max (ms) | Scan nodes |
|---|---|---:|---:|---:|---:|---|
| R01 | READ | 13.238 | 14.277 | 9.618 | 15.819 | Seq Scan on posts | Index Scan using follows_pkey on follows |
| R02 | READ | 7.718 | 7.343 | 7.315 | 8.497 | Seq Scan on posts |
| R03 | READ | 0.082 | 0.080 | 0.049 | 0.117 | Index Scan using users_username_key on users |
| R04 | READ | 16.883 | 14.571 | 11.648 | 24.430 | Seq Scan on comments |
| R05 | READ | 18.693 | 17.898 | 17.031 | 21.151 | Seq Scan on post_hashtags | Seq Scan on hashtags | Index Scan using posts_pkey on posts |
| R06 | READ | 13.563 | 13.250 | 13.181 | 14.258 | Seq Scan on users |
| R07 | READ | 9.882 | 9.604 | 8.539 | 11.502 | Seq Scan on likes | Index Scan using users_pkey on users | Index Scan using follows_pkey on follows |
| R08 | READ | 0.217 | 0.185 | 0.146 | 0.319 | Index Scan using follows_pkey on follows | Index Only Scan using follows_pkey on follows |
| R09 | READ | 14.692 | 15.539 | 8.155 | 20.383 | Seq Scan on follows | Index Scan using users_pkey on users |
| R10 | READ | 7.262 | 6.361 | 5.054 | 10.372 | Seq Scan on stories | Index Scan using follows_pkey on follows |
| R11 | READ | 12.055 | 10.872 | 8.670 | 16.623 | Seq Scan on posts | Seq Scan on users |
| R12 | READ | 6.806 | 7.062 | 4.973 | 8.384 | Seq Scan on posts | Index Only Scan using post_hashtags_pkey on post_hashtags | Seq Scan on hashtags |
| R13 | READ | 44.938 | 42.601 | 38.181 | 54.032 | Seq Scan on comments |
| R14 | READ | 6.527 | 6.629 | 6.174 | 6.779 | Seq Scan on follows | Index Only Scan using follows_pkey on follows |
| R15 | READ | 37.225 | 37.691 | 33.557 | 40.426 | Seq Scan on follows | Seq Scan on users |
| R16 | READ | 7.033 | 6.803 | 6.328 | 7.968 | Seq Scan on posts |
| R17 | READ | 15.914 | 14.715 | 13.353 | 19.673 | Seq Scan on posts | Index Scan using users_pkey on users | Index Scan using post_media_pkey on post_media |
| R18 | READ | 7.658 | 6.105 | 6.036 | 10.833 | Seq Scan on posts |
| R19 | READ | 8296.419 | 8388.481 | 8003.824 | 8496.953 | Seq Scan on users | Seq Scan on posts | Seq Scan on likes |
| R20 | READ | 21.322 | 21.537 | 19.878 | 22.552 | Seq Scan on comments | Seq Scan on posts |
| R21 | READ | 10.277 | 9.874 | 9.475 | 11.482 | Seq Scan on follows | Index Only Scan using likes_pkey on likes | Index Scan using posts_pkey on posts |
| R22 | READ | 7.650 | 7.649 | 7.588 | 7.712 | Seq Scan on comments |
| R23 | READ | 0.031 | 0.031 | 0.031 | 0.031 | Index Only Scan using likes_pkey on likes |
| R24 | READ | 4.182 | 4.243 | 3.658 | 4.644 | Seq Scan on stories |
| W01 | WRITE | 1.778 | 1.715 | 1.342 | 2.276 | (no scan) |
| W02 | WRITE | 2.248 | 2.161 | 1.781 | 2.802 | (no scan) |
| W03 | WRITE | 0.659 | 0.643 | 0.413 | 0.921 | Index Scan using posts_pkey on posts |
| W04 | WRITE | 122.686 | 120.450 | 111.996 | 135.612 | Seq Scan on users | Seq Scan on follows | Index Only Scan using users_pkey on users |
| W05 | WRITE | 8.743 | 7.854 | 7.786 | 10.589 | Seq Scan on stories |
| W06 | WRITE | 4.302 | 3.851 | 3.307 | 5.749 | Index Scan using follows_pkey on follows |

## Initial observations

- **R19**: 8296.419 ms average; scan nodes: Seq Scan on users | Seq Scan on posts | Seq Scan on likes.
- **W04**: 122.686 ms average; scan nodes: Seq Scan on users | Seq Scan on follows | Index Only Scan using users_pkey on users.
- **R13**: 44.938 ms average; scan nodes: Seq Scan on comments.
- **R15**: 37.225 ms average; scan nodes: Seq Scan on follows | Seq Scan on users.
- **R20**: 21.322 ms average; scan nodes: Seq Scan on comments | Seq Scan on posts.

These results represent the pre-optimization baseline. They will be compared against the optimized workload in Phase 4.
