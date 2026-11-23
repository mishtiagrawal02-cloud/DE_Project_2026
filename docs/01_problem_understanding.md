# Phase 1: Problem Understanding

## Project context

Instagram is a social media platform built around a social graph. Users follow accounts, publish photos, videos, carousels and reels, and interact through likes and comments. Posts can contain hashtags and media, while stories expire after 24 hours. Private accounts require approval for follow requests.

The database must support fast user-facing interactions as well as accurate analytics and reporting. The existing data exports have no documented schema, so the project involves reconstructing a reliable relational design and improving query performance without changing query results.

## Business problems and stakeholders

| Problem | Business need | Affected stakeholder | Classification |
|---|---|---|---|
| P1: Slow home feed and profile grid | Retrieve recent posts from followed accounts and a user's own posts quickly. | End users, Feed team | Customer-facing / real-time |
| P2: Slow post pages | Load comments, reply counts, liked-by information and like-button state efficiently, even for popular posts. | End users, Post page team | Customer-facing / real-time |
| P3: Slow Explore and Search | Support responsive hashtag, location and account discovery, including type-ahead searches. | End users, Explore and Search teams | Customer-facing / real-time |
| P4: Slow suggested accounts and follow requests | Find relevant accounts and retrieve accepted or pending follow relationships efficiently. | End users, Social graph team | Customer-facing / real-time |
| P5: Creator insights are slow | Calculate engagement, ghost followers, follow-back relationships and reel performance. | Creators, Creator tools team | Reporting / analytics |
| P6: Comments without replies returns nothing | Correctly identify comments that have not received any replies. | Creators, Creator tools team | Customer-facing / real-time |
| P7: Profile counters are inaccurate and recounting is slow | Keep follower, following, like and comment counters consistent with the underlying records. | End users, Data quality team | Reporting / analytics |
| P8: Stories and moderation are slow | Retrieve story information, support insights and cleanup, and help moderation teams inspect content efficiently. | End users, Trust & Safety team | Customer-facing / real-time |
| P9: Analytics reports time out as data grows | Keep content analytics queries usable as the dataset grows by approximately 20 times. | Growth analytics team | Reporting / analytics |

## Assumptions

1. Each user, post, comment, story and hashtag has a stable unique identifier.
2. A user can follow another user only once; a user cannot follow themselves.
3. A follow relationship can be either accepted or pending.
4. A post can contain multiple media items and multiple hashtags.
5. A comment may be a reply to another comment, and replies belong to the same post as their parent comment.
6. A like is unique for each user-post pair.
7. Stories have a creation time and an expiry time; the intended lifetime is 24 hours.
8. Stored profile and post counters are denormalized values and must be maintained consistently with the underlying relationships.
9. Customer-facing queries need low response times, while analytics queries may process larger amounts of data but must remain scalable and accurate.
10. Query optimization must preserve the intended results. Any correction to an existing query's incorrect logic must be documented separately.
