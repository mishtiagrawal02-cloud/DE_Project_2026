SET search_path TO instagram, public;

-- Create a partitioned demonstration table.
CREATE TABLE likes_partitioned (
    user_id BIGINT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    post_id BIGINT NOT NULL REFERENCES posts(post_id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ NOT NULL,
    PRIMARY KEY (user_id, post_id, created_at)
) PARTITION BY RANGE (created_at);

-- Monthly partitions: January 2025 to June 2026.
CREATE TABLE likes_2025_01 PARTITION OF likes_partitioned
FOR VALUES FROM ('2025-01-01') TO ('2025-02-01');

CREATE TABLE likes_2025_02 PARTITION OF likes_partitioned
FOR VALUES FROM ('2025-02-01') TO ('2025-03-01');

CREATE TABLE likes_2025_03 PARTITION OF likes_partitioned
FOR VALUES FROM ('2025-03-01') TO ('2025-04-01');

CREATE TABLE likes_2025_04 PARTITION OF likes_partitioned
FOR VALUES FROM ('2025-04-01') TO ('2025-05-01');

CREATE TABLE likes_2025_05 PARTITION OF likes_partitioned
FOR VALUES FROM ('2025-05-01') TO ('2025-06-01');

CREATE TABLE likes_2025_06 PARTITION OF likes_partitioned
FOR VALUES FROM ('2025-06-01') TO ('2025-07-01');

CREATE TABLE likes_2025_07 PARTITION OF likes_partitioned
FOR VALUES FROM ('2025-07-01') TO ('2025-08-01');

CREATE TABLE likes_2025_08 PARTITION OF likes_partitioned
FOR VALUES FROM ('2025-08-01') TO ('2025-09-01');

CREATE TABLE likes_2025_09 PARTITION OF likes_partitioned
FOR VALUES FROM ('2025-09-01') TO ('2025-10-01');

CREATE TABLE likes_2025_10 PARTITION OF likes_partitioned
FOR VALUES FROM ('2025-10-01') TO ('2025-11-01');

CREATE TABLE likes_2025_11 PARTITION OF likes_partitioned
FOR VALUES FROM ('2025-11-01') TO ('2025-12-01');

CREATE TABLE likes_2025_12 PARTITION OF likes_partitioned
FOR VALUES FROM ('2025-12-01') TO ('2026-01-01');

CREATE TABLE likes_2026_01 PARTITION OF likes_partitioned
FOR VALUES FROM ('2026-01-01') TO ('2026-02-01');

CREATE TABLE likes_2026_02 PARTITION OF likes_partitioned
FOR VALUES FROM ('2026-02-01') TO ('2026-03-01');

CREATE TABLE likes_2026_03 PARTITION OF likes_partitioned
FOR VALUES FROM ('2026-03-01') TO ('2026-04-01');

CREATE TABLE likes_2026_04 PARTITION OF likes_partitioned
FOR VALUES FROM ('2026-04-01') TO ('2026-05-01');

CREATE TABLE likes_2026_05 PARTITION OF likes_partitioned
FOR VALUES FROM ('2026-05-01') TO ('2026-06-01');

CREATE TABLE likes_2026_06 PARTITION OF likes_partitioned
FOR VALUES FROM ('2026-06-01') TO ('2026-07-01');

-- Copy the large dataset into the partitioned table.
INSERT INTO likes_partitioned (user_id, post_id, created_at)
SELECT user_id, post_id, created_at
FROM likes;

ANALYZE likes_partitioned;
