-- Spotify Analysis

--create table
DROP TABLE IF EXISTS spotify;
CREATE TABLE spotify (
    artist VARCHAR(255),
    track VARCHAR(255),
    album VARCHAR(255),
    album_type VARCHAR(50),
    danceability FLOAT,
    energy FLOAT,
    loudness FLOAT,
    speechiness FLOAT,
    acousticness FLOAT,
    instrumentalness FLOAT,
    liveness FLOAT,
    valence FLOAT,
    tempo FLOAT,
    duration_min FLOAT,
    title VARCHAR(255),
    channel VARCHAR(255),
    views FLOAT,
    likes BIGINT,
    comments BIGINT,
    licensed BOOLEAN,
    official_video BOOLEAN,
    stream BIGINT,
    energy_liveness FLOAT,
    most_played_on VARCHAR(50)
);

-- EDA

/*
		Easy Level
		----------
		
		Retrieve the names of all tracks that have more than 1 billion streams.
		List all albums along with their respective artists.
		Get the total number of comments for tracks where licensed = TRUE.
		Find all tracks that belong to the album type single.
		Count the total number of tracks by each artist.
*/
-- Data Cleaning Part


-- 1.Retrieve the names of all tracks that have more than 1 billion streams.
select track , stream from spotify
where stream >= 100000000
order by stream desc;

-- 2.List all albums along with their respective artists
select album, artist from spotify;

-- 3.Get the total number of comments for tracks where licensed = TRUE.
select sum(comments) as total_comments from spotify
where licensed = TRUE ;

-- 4.Find all tracks that belong to the album type single.
select track from spotify
where album_type ilike 'single' ;

-- 5.Count the total number of tracks by each artist.
select artist,count(track) from spotify
group by 1 ;


 /*
		 Medium Level
		 -------------
		Calculate the average danceability of tracks in each album.
		Find the top 5 tracks with the highest energy values.
		List all tracks along with their views and likes where official_video = TRUE.
		For each album, calculate the total views of all associated tracks.
		Retrieve the track names that have been streamed on Spotify more than YouTube.
*/

-- 1. Calculate the average danceability of tracks in each album.
SELECT
    album,
    avg(danceability) AS avg_danceability
FROM spotify
GROUP BY 1
ORDER BY 2 DESC;


-- 2.Find the top 5 tracks with the highest energy values.
SELECT
    track,
    MAX(energy)
FROM spotify
GROUP BY 1
ORDER BY 2 DESC
LIMIT 5;

-- 3.List all tracks along with their views and likes where official_video = TRUE.
SELECT
    track,
    SUM(views) AS total_views,
    SUM(likes) AS total_likes
FROM spotify
WHERE official_video = 'true'
GROUP BY 1
ORDER BY 2 DESC
LIMIT 5;


-- 4.For each album, calculate the total views of all associated tracks.
SELECT
    album,
    track,
    SUM(views)
FROM spotify
GROUP BY 1, 2
ORDER BY 3 DESC;

-- 5.Retrieve the track names that have been streamed on Spotify more than YouTube.
SELECT *
FROM (
    SELECT
        track,
        -- most_played_on,
        COALESCE(SUM(CASE WHEN most_played_on = 'Youtube' THEN stream END), 0) AS streamed_on_youtube,
        COALESCE(SUM(CASE WHEN most_played_on = 'Spotify' THEN stream END), 0) AS streamed_on_spotify
    FROM spotify
    GROUP BY 1
) as t1
WHERE
    streamed_on_spotify > streamed_on_youtube
    AND
    streamed_on_youtube <> 0;

/*

	Advanced Level
	--------------
		1.Find the top 3 most-viewed tracks for each artist using window functions.
		2. Write a query to find tracks where the liveness score is above the average.
		3. Use a WITH clause to calculate the difference between the highest and lowest energy values for tracks in each album.
		4. Find tracks where the energy-to-liveness ratio is greater than 1.2.
		5. Calculate the cumulative sum of likes for tracks ordered by the number of views. 
*/

-- 1.Find the top 3 most-viewed tracks for each artist using window functions.

WITH ranked_tracks AS (
    SELECT
        track,
        artist,
        views,
        ROW_NUMBER() OVER (
            PARTITION BY artist
            ORDER BY views DESC
        ) AS rank_num
    FROM spotify
)

SELECT
    track,
    artist,
    views
FROM ranked_tracks
WHERE rank_num <= 3
ORDER BY artist, views DESC;

-- 2. Write a query to find tracks where the liveness score is above the average.
select track, liveness from spotify
where liveness > (
select avg(liveness)
from spotify
); 

-- 3. Use a WITH clause to calculate the difference between the highest and lowest energy values for tracks in each album.
WITH cte
			AS
			(SELECT 
				album,
				MAX(energy) as highest_energy,
				MIN(energy) as lowest_energery
			FROM spotify
			GROUP BY 1
			)
			SELECT 
				album,
				highest_energy - lowest_energery as energy_diff
			FROM cte
			ORDER BY 2 DESC ;

-- 4. Find tracks where the energy-to-liveness ratio is greater than 1.2.
select track, energy_liveness from spotify
where energy_liveness > 1.2 ;

-- 5. Calculate the cumulative sum of likes for tracks ordered by the number of views. 
SELECT
    track,
    views,
    likes,
    SUM(likes) OVER (
        ORDER BY views
    ) AS cumulative_likes
FROM spotify;