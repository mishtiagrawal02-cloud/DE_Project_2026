# Phase 2: Database Schema Design

## 1. Overview

The Instagram database was reconstructed from the nine CSV files supplied with the project. It uses PostgreSQL and contains nine relational tables in the `instagram` schema.

The design separates users, posts, media, hashtags, follows, likes, comments and stories to reduce duplication and maintain referential integrity.

The database contains the following tables:

1. `users`
2. `follows`
3. `hashtags`
4. `posts`
5. `post_hashtags`
6. `post_media`
7. `likes`
8. `comments`
9. `stories`

## 2. Relationships and cardinalities

| Relationship | Cardinality | Explanation |
|---|---|---|
| Users → Posts | 1:N | One user can publish multiple posts. |
| Users → Follows | 1:N | A user can follow multiple accounts and be followed by multiple accounts. |
| Users → Likes | 1:N | A user can like multiple posts. |
| Posts → Likes | 1:N | A post can receive likes from multiple users. |
| Users → Comments | 1:N | A user can write multiple comments. |
| Posts → Comments | 1:N | A post can contain multiple comments. |
| Comments → Comments | 1:N | A comment can have multiple replies. |
| Users → Stories | 1:N | A user can publish multiple stories. |
| Posts → Post Media | 1:N | A post can contain multiple media items. |
| Posts ↔ Hashtags | M:N | A post can use multiple hashtags, and a hashtag can appear on multiple posts. |

The `follows` table represents a self-referencing many-to-many relationship between users. The `likes` table represents the many-to-many relationship between users and posts. `post_hashtags` represents the many-to-many relationship between posts and hashtags.

## 3. Data dictionary

### 3.1 users

| Column | Type | Constraints | Purpose |
|---|---|---|---|
| user_id | BIGINT | PK, NOT NULL | Unique account identifier. |
| username | VARCHAR(50) | UNIQUE, NOT NULL | Unique account handle. |
| full_name | VARCHAR(150) | NOT NULL | Display name. |
| email | VARCHAR(255) | UNIQUE, NOT NULL | Unique email address. |
| bio | TEXT | NULL allowed | Optional profile description. |
| account_type | VARCHAR(20) | NOT NULL, CHECK | BUSINESS, CREATOR or PERSONAL. |
| is_private | BOOLEAN | NOT NULL, DEFAULT FALSE | Whether the account is private. |
| is_verified | BOOLEAN | NOT NULL, DEFAULT FALSE | Verification status. |
| followers_count | INTEGER | NOT NULL, DEFAULT 0, CHECK >= 0 | Stored follower counter. |
| following_count | INTEGER | NOT NULL, DEFAULT 0, CHECK >= 0 | Stored following counter. |
| created_at | TIMESTAMPTZ | NOT NULL | Account creation time. |

### 3.2 follows

| Column | Type | Constraints | Purpose |
|---|---|---|---|
| follower_id | BIGINT | PK (composite), FK → users | Account initiating the follow. |
| followee_id | BIGINT | PK (composite), FK → users | Account being followed. |
| status | VARCHAR(20) | NOT NULL, CHECK | ACCEPTED or PENDING. |
| created_at | TIMESTAMPTZ | NOT NULL | Time of follow request. |

The composite primary key `(follower_id, followee_id)` prevents duplicate follow relationships. A CHECK constraint prevents users from following themselves.

### 3.3 hashtags

| Column | Type | Constraints | Purpose |
|---|---|---|---|
| hashtag_id | BIGINT | PK, NOT NULL | Unique hashtag identifier. |
| tag | VARCHAR(100) | UNIQUE, NOT NULL | Hashtag text. |

### 3.4 posts

| Column | Type | Constraints | Purpose |
|---|---|---|---|
| post_id | BIGINT | PK, NOT NULL | Unique post identifier. |
| user_id | BIGINT | FK → users, NOT NULL | Post owner. |
| post_type | VARCHAR(20) | NOT NULL, CHECK | CAROUSEL, PHOTO, REEL or VIDEO. |
| caption | TEXT | NULL allowed | Optional post caption. |
| location_name | VARCHAR(255) | NULL allowed | Optional location. |
| like_count | INTEGER | NOT NULL, DEFAULT 0, CHECK >= 0 | Stored like counter. |
| comment_count | INTEGER | NOT NULL, DEFAULT 0, CHECK >= 0 | Stored comment counter. |
| is_archived | BOOLEAN | NOT NULL, DEFAULT FALSE | Archive status. |
| created_at | TIMESTAMPTZ | NOT NULL | Post creation time. |

### 3.5 post_hashtags

| Column | Type | Constraints | Purpose |
|---|---|---|---|
| post_id | BIGINT | PK (composite), FK → posts | Related post. |
| hashtag_id | BIGINT | PK (composite), FK → hashtags | Related hashtag. |

The composite primary key prevents the same hashtag from being linked to the same post more than once.

### 3.6 post_media

| Column | Type | Constraints | Purpose |
|---|---|---|---|
| post_id | BIGINT | PK (composite), FK → posts | Parent post. |
| position | INTEGER | PK (composite), CHECK > 0 | Position of media within the post. |
| media_type | VARCHAR(20) | NOT NULL, CHECK | IMAGE or VIDEO. |
| media_url | TEXT | NOT NULL | Media location. |
| width | INTEGER | CHECK > 0, NULL allowed | Optional media width. |
| height | INTEGER | CHECK > 0, NULL allowed | Optional media height. |
| duration_sec | NUMERIC(8,2) | CHECK >= 0, NULL allowed | Optional media duration. |

The composite primary key `(post_id, position)` gives each media item a unique position within its post.

### 3.7 likes

| Column | Type | Constraints | Purpose |
|---|---|---|---|
| user_id | BIGINT | PK (composite), FK → users | User who liked the post. |
| post_id | BIGINT | PK (composite), FK → posts | Liked post. |
| created_at | TIMESTAMPTZ | NOT NULL | Time of the like. |

The composite primary key `(user_id, post_id)` ensures that a user can like a particular post only once.

### 3.8 comments

| Column | Type | Constraints | Purpose |
|---|---|---|---|
| comment_id | BIGINT | PK, NOT NULL | Unique comment identifier. |
| post_id | BIGINT | FK → posts, NOT NULL | Post being commented on. |
| user_id | BIGINT | FK → users, NOT NULL | Comment author. |
| parent_comment_id | BIGINT | Self-referencing FK, NULL allowed | Parent comment for a reply. |
| body | TEXT | NOT NULL | Comment text. |
| is_hidden | BOOLEAN | NOT NULL, DEFAULT FALSE | Moderation visibility status. |
| created_at | TIMESTAMPTZ | NOT NULL | Comment creation time. |

A NULL `parent_comment_id` represents a top-level comment. A non-NULL value represents a reply.

### 3.9 stories

| Column | Type | Constraints | Purpose |
|---|---|---|---|
| story_id | BIGINT | PK, NOT NULL | Unique story identifier. |
| user_id | BIGINT | FK → users, NOT NULL | Story owner. |
| media_type | VARCHAR(20) | NOT NULL, CHECK | IMAGE or VIDEO. |
| created_at | TIMESTAMPTZ | NOT NULL | Story creation time. |
| expires_at | TIMESTAMPTZ | NOT NULL, CHECK | Story expiry time; must be later than creation. |
| view_count | INTEGER | NOT NULL, DEFAULT 0, CHECK >= 0 | Stored view counter. |

## 4. Keys and referential integrity

- Primary keys uniquely identify rows in every table.
- Foreign keys connect child records to their parent records.
- `username`, `email` and `hashtags.tag` have UNIQUE constraints.
- Composite keys are used in `follows`, `likes`, `post_hashtags` and `post_media`.
- Foreign keys use `ON DELETE CASCADE`, so dependent records are removed when their referenced parent is deleted.
- `comments.parent_comment_id` references `comments.comment_id` to represent nested replies.

PostgreSQL automatically creates indexes for primary key and UNIQUE constraints. Additional performance indexes are created separately in Phase 4.

## 5. Functional dependencies and normalization

The following functional dependencies hold for the declared keys and unique constraints.

| Table | Functional dependencies |
|---|---|
| users | user_id → all other columns; username → user_id and other attributes; email → user_id and other attributes |
| follows | (follower_id, followee_id) → status, created_at |
| hashtags | hashtag_id → tag; tag → hashtag_id |
| posts | post_id → all other columns |
| post_hashtags | (post_id, hashtag_id) → no additional non-key attributes |
| post_media | (post_id, position) → media_type, media_url, width, height, duration_sec |
| likes | (user_id, post_id) → created_at |
| comments | comment_id → post_id, user_id, parent_comment_id, body, is_hidden, created_at |
| stories | story_id → user_id, media_type, created_at, expires_at, view_count |

### Normal form analysis

**First Normal Form (1NF):** All tables have atomic column values and no repeating groups. Multiple media items and hashtags are stored in separate rows rather than as lists inside a post.

**Second Normal Form (2NF):** Tables with composite primary keys have no non-key attributes dependent on only part of the key. For example, `likes.created_at` depends on the complete `(user_id, post_id)` key.

**Third Normal Form (3NF):** Non-key attributes depend on the key, the whole key and nothing but the key. User details, post details, hashtag details and media details are separated into their respective tables to avoid unnecessary duplication.

**BCNF:** Based on the declared functional dependencies, each listed determinant is a candidate key in its table. The relations therefore satisfy BCNF under these dependencies.

### Derived and redundant attributes

Some stored counters are derived from related records:

- `users.followers_count` can be derived from accepted rows in `follows`.
- `users.following_count` can be derived from accepted rows in `follows`.
- `posts.like_count` can be derived from `likes`.
- `posts.comment_count` can be derived from `comments`.

These counters are retained to support fast profile and post-page reads. They introduce a consistency responsibility: inserts, deletes and status changes must keep the counters synchronized.

`stories.expires_at` is also derivable if every story has a fixed 24-hour lifetime. It is retained as an explicit timestamp for convenient expiry filtering. The current schema enforces `expires_at > created_at`, but does not enforce an exact 24-hour interval.

## 6. Integrity checks performed

The following checks were executed against the loaded seed database (`instagram_db`).

| Check | SQL validation | Result |
|---|---|---:|
| Replies belong to the same post as their parent comment | Compared each reply's `post_id` with its parent comment's `post_id`. | 0 violations |
| Stored post like counts match actual likes | Compared `posts.like_count` with the count of matching rows in `likes`. | 0 mismatches |
| Every carousel has at least two media items | Counted media rows for every post with `post_type = 'CAROUSEL'`. | 0 violations |

All three checks passed on the loaded seed dataset.

## 7. Data loading and row-count verification

The nine CSV files were loaded using `\copy` in parent-before-child order.

| Table | Loaded rows |
|---|---:|
| users | 30,000 |
| hashtags | 50 |
| posts | 60,000 |
| follows | 258,588 |
| post_hashtags | 150,000 |
| post_media | 89,854 |
| likes | 419,954 |
| comments | 150,000 |
| stories | 40,000 |
| **Total** | **1,198,446** |

The data was analyzed using PostgreSQL `ANALYZE` after loading.

## 8. Design limitations and assumptions

1. The schema uses the CSV columns and observed data as its starting point.
2. The current schema does not enforce the business rule that stories expire exactly 24 hours after creation; it only checks that expiry is later than creation.
3. The schema does not enforce that every VIDEO media item has a duration or that every CAROUSEL has at least two media rows. The supplied seed data passed the carousel integrity check.
4. The schema does not enforce that business accounts must be public.
5. Stored counters are maintained as denormalized values; the integrity checks above validate post like counts, but do not prove that every counter will remain correct after future writes.
6. The three integrity checks are validations of the loaded dataset, not additional database constraints.

## 9. Conclusion

The database contains nine related tables with primary keys, foreign keys, uniqueness rules, NOT NULL requirements and CHECK constraints. Many-to-many relationships are represented using junction tables, while comments use a self-referencing foreign key for replies.

The design separates independent entities, supports the required query workload and provides a documented foundation for benchmarking, indexing, optimization and scalability testing.
