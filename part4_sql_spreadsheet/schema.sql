DROP TABLE IF EXISTS trending_records;
DROP TABLE IF EXISTS videos;
DROP TABLE IF EXISTS categories;

CREATE TABLE categories (
    category_id   INTEGER      NOT NULL PRIMARY KEY,
    category_name VARCHAR(50)  NOT NULL
);

CREATE TABLE videos (
    video_id      VARCHAR(20)  NOT NULL PRIMARY KEY,
    title         VARCHAR(200) NOT NULL,
    channel_title VARCHAR(100) NOT NULL,
    category_id   INTEGER      NOT NULL,
    publish_time  VARCHAR(20)  NOT NULL,
    FOREIGN KEY (category_id) REFERENCES categories (category_id)
);

CREATE TABLE trending_records (
    record_id      INTEGER     NOT NULL PRIMARY KEY,
    video_id       VARCHAR(20) NOT NULL,
    country        VARCHAR(5)  NOT NULL,
    trending_date  VARCHAR(10) NOT NULL,
    views          INTEGER     NOT NULL,
    likes          INTEGER     NOT NULL,
    dislikes       INTEGER     NOT NULL,
    comment_count  INTEGER     NOT NULL,
    FOREIGN KEY (video_id) REFERENCES videos (video_id)
);
