
CREATE SCHEMA IF NOT EXISTS instagram;
SET search_path TO instagram, public;

-- 1. USERS
CREATE TABLE users (
    user_id          BIGINT PRIMARY KEY,
    username         VARCHAR(50) NOT NULL UNIQUE,
    full_name        VARCHAR(150) NOT NULL,
    email            VARCHAR(255) NOT NULL UNIQUE,
    bio              TEXT,
    account_type     VARCHAR(20) NOT NULL
                     CHECK (account_type IN ('BUSINESS', 'CREATOR', 'PERSONAL')),
    is_private       BOOLEAN NOT NULL DEFAULT FALSE,
    is_verified      BOOLEAN NOT NULL DEFAULT FALSE,
    followers_count  INTEGER NOT NULL DEFAULT 0 CHECK (followers_count >= 0),
    following_count  INTEGER NOT NULL DEFAULT 0 CHECK (following_count >= 0),
    created_at       TIMESTAMPTZ NOT NULL
);

-- 2. FOLLOWS
CREATE TABLE follows (
    follower_id BIGINT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    followee_id BIGINT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    status      VARCHAR(20) NOT NULL
                CHECK (status IN ('ACCEPTED', 'PENDING')),
    created_at  TIMESTAMPTZ NOT NULL,
    PRIMARY KEY (follower_id, followee_id),
    CHECK (follower_id <> followee_id)
);

-- 3. HASHTAGS
CREATE TABLE hashtags (
    hashtag_id BIGINT PRIMARY KEY,
    tag        VARCHAR(100) NOT NULL UNIQUE
);

-- 4. POSTS
CREATE TABLE posts (
    post_id       BIGINT PRIMARY KEY,
    user_id       BIGINT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    post_type     VARCHAR(20) NOT NULL
                  CHECK (post_type IN ('CAROUSEL', 'PHOTO', 'REEL', 'VIDEO')),
    caption       TEXT,
    location_name VARCHAR(255),
    like_count    INTEGER NOT NULL DEFAULT 0 CHECK (like_count >= 0),
    comment_count INTEGER NOT NULL DEFAULT 0 CHECK (comment_count >= 0),
    is_archived   BOOLEAN NOT NULL DEFAULT FALSE,
    created_at    TIMESTAMPTZ NOT NULL
);

-- 5. POST_HASHTAGS
CREATE TABLE post_hashtags (
    post_id    BIGINT NOT NULL REFERENCES posts(post_id) ON DELETE CASCADE,
    hashtag_id BIGINT NOT NULL REFERENCES hashtags(hashtag_id) ON DELETE CASCADE,
    PRIMARY KEY (post_id, hashtag_id)
);

-- 6. POST_MEDIA
CREATE TABLE post_media (
    post_id      BIGINT NOT NULL REFERENCES posts(post_id) ON DELETE CASCADE,
    position     INTEGER NOT NULL CHECK (position > 0),
    media_type   VARCHAR(20) NOT NULL CHECK (media_type IN ('IMAGE', 'VIDEO')),
    media_url    TEXT NOT NULL,
    width        INTEGER CHECK (width > 0),
    height       INTEGER CHECK (height > 0),
    duration_sec NUMERIC(8,2) CHECK (duration_sec >= 0),
    PRIMARY KEY (post_id, position)
);

-- 7. LIKES
CREATE TABLE likes (
    user_id    BIGINT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    post_id    BIGINT NOT NULL REFERENCES posts(post_id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ NOT NULL,
    PRIMARY KEY (user_id, post_id)
);

-- 8. COMMENTS
CREATE TABLE comments (
    comment_id        BIGINT PRIMARY KEY,
    post_id           BIGINT NOT NULL REFERENCES posts(post_id) ON DELETE CASCADE,
    user_id           BIGINT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    parent_comment_id BIGINT REFERENCES comments(comment_id) ON DELETE CASCADE,
    body              TEXT NOT NULL,
    is_hidden         BOOLEAN NOT NULL DEFAULT FALSE,
    created_at        TIMESTAMPTZ NOT NULL
);

-- 9. STORIES
CREATE TABLE stories (
    story_id   BIGINT PRIMARY KEY,
    user_id    BIGINT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    media_type VARCHAR(20) NOT NULL CHECK (media_type IN ('IMAGE', 'VIDEO')),
    created_at TIMESTAMPTZ NOT NULL,
    expires_at TIMESTAMPTZ NOT NULL,
    view_count INTEGER NOT NULL DEFAULT 0 CHECK (view_count >= 0),
    CHECK (expires_at > created_at)
);

