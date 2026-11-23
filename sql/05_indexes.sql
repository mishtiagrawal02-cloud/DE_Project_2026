SET search_path TO instagram, public;

-- R19: Find a user's latest posts efficiently
CREATE INDEX idx_posts_user_created
ON posts (user_id, created_at DESC);

-- R19: Find likes received on a user's posts
CREATE INDEX idx_likes_post
ON likes (post_id);

-- R13: Find comments belonging to a post
CREATE INDEX idx_comments_post
ON comments (post_id);

-- R13: Find replies to a comment
CREATE INDEX idx_comments_parent
ON comments (parent_comment_id);

-- R15: Count accepted followers efficiently
CREATE INDEX idx_follows_accepted_followee
ON follows (followee_id)
WHERE status = 'ACCEPTED';

