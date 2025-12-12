USE imdb;

/* Now that you have imported the data sets, let’s explore some of the tables. 
 To begin with, it is beneficial to know the shape of the tables and whether any column has null values.
 Further in this segment, you will take a look at 'movies' and 'genre' tables.*/

-- Segment 1:

-- Q1. Find the total number of rows in each table of the schema?
SELECT 'director_mapping' AS table_name, COUNT(*) AS total_rows FROM director_mapping
UNION ALL
SELECT 'genre', COUNT(*) FROM genre
UNION ALL
SELECT 'movie', COUNT(*) FROM movie
UNION ALL
SELECT 'names', COUNT(*) FROM names
UNION ALL
SELECT 'ratings', COUNT(*) FROM ratings
UNION ALL
SELECT 'role_mapping', COUNT(*) FROM role_mapping;

-- Q2. Which columns in the movie table have null values?
SELECT 
    COUNT(*) AS total_rows,
    SUM(CASE WHEN id IS NULL THEN 1 ELSE 0 END) AS id_nulls,
    SUM(CASE WHEN title IS NULL THEN 1 ELSE 0 END) AS title_nulls,
    SUM(CASE WHEN year IS NULL THEN 1 ELSE 0 END) AS year_nulls,
    SUM(CASE WHEN date_published IS NULL THEN 1 ELSE 0 END) AS date_published_nulls,
    SUM(CASE WHEN duration IS NULL THEN 1 ELSE 0 END) AS duration_nulls,
    SUM(CASE WHEN country IS NULL THEN 1 ELSE 0 END) AS country_nulls,
    SUM(CASE WHEN worlwide_gross_income IS NULL THEN 1 ELSE 0 END) AS worlwide_gross_income_nulls,
    SUM(CASE WHEN languages IS NULL THEN 1 ELSE 0 END) AS languages_nulls,
    SUM(CASE WHEN production_company IS NULL THEN 1 ELSE 0 END) AS production_company_nulls
FROM movie;


-- Now as you can see four columns of the movie table has null values. Let's look at the at the movies released each year. 
-- Q3. Find the total number of movies released each year? How does the trend look month wise? (Output expected)

/* Output format for the first part:

+---------------+-------------------+
| Year			|	number_of_movies|
+-------------------+----------------
|	2017		|	2134			|
|	2018		|		.			|
|	2019		|		.			|
+---------------+-------------------+


Output format for the second part of the question:
+---------------+-------------------+
|	month_num	|	number_of_movies|
+---------------+----------------
|	1			|	 134			|
|	2			|	 231			|
|	.			|		.			|
+---------------+-------------------+ */
SELECT 
    YEAR(date_published) AS year,
    COUNT(*) AS number_of_movies
FROM movie
WHERE date_published IS NOT NULL
GROUP BY YEAR(date_published)
ORDER BY year;

SELECT 
    MONTH(date_published) AS month_num,
    COUNT(*) AS number_of_movies
FROM movie
WHERE date_published IS NOT NULL
GROUP BY MONTH(date_published)
ORDER BY month_num;


/*The highest number of movies is produced in the month of March.
So, now that you have understood the month-wise trend of movies, let’s take a look at the other details in the movies table. 
We know USA and India produces huge number of movies each year. Lets find the number of movies produced by USA or India for the last year.*/
  
-- Q4. How many movies were produced in the USA or India in the year 2019??
SELECT 
    COUNT(*) AS number_of_movies
FROM movie
WHERE year = 2019
  AND (country LIKE '%USA%' OR country LIKE '%India%');


/* USA and India produced more than a thousand movies(you know the exact number!) in the year 2019.
Exploring table Genre would be fun!! 
Let’s find out the different genres in the dataset.*/

-- Q5. Find the unique list of the genres present in the data set?
SELECT DISTINCT genre
FROM genre;


/* So, RSVP Movies plans to make a movie of one of these genres.
Now, wouldn’t you want to know which genre had the highest number of movies produced in the last year?
Combining both the movie and genres table can give more interesting insights. */

-- Q6.Which genre had the highest number of movies produced overall?
SELECT 
    g.genre,
    COUNT(m.id) AS number_of_movies
FROM genre AS g
JOIN movie AS m
    ON g.movie_id = m.id
GROUP BY g.genre
ORDER BY number_of_movies DESC
LIMIT 1;


/* So, based on the insight that you just drew, RSVP Movies should focus on the ‘Drama’ genre. 
But wait, it is too early to decide. A movie can belong to two or more genres. 
So, let’s find out the count of movies that belong to only one genre.*/

-- Q7. How many movies belong to only one genre?
SELECT 
    COUNT(*) AS movies_with_one_genre
FROM (
    SELECT 
        movie_id
    FROM genre
    GROUP BY movie_id
    HAVING COUNT(genre) = 1
) AS single_genre_movies;


/* There are more than three thousand movies which has only one genre associated with them.
So, this figure appears significant. 
Now, let's find out the possible duration of RSVP Movies’ next project.*/

-- Q8.What is the average duration of movies in each genre? 
-- (Note: The same movie can belong to multiple genres.)


/* Output format:

+---------------+-------------------+
| genre			|	avg_duration	|
+-------------------+----------------
|	thriller	|		105			|
|	.			|		.			|
|	.			|		.			|
+---------------+-------------------+ */
SELECT 
    g.genre,
    ROUND(AVG(m.duration), 2) AS avg_duration
FROM genre AS g
JOIN movie AS m
    ON g.movie_id = m.id
WHERE m.duration IS NOT NULL
GROUP BY g.genre
ORDER BY avg_duration DESC;


/* Now you know, movies of genre 'Drama' (produced highest in number in 2019) has the average duration of 106.77 mins.
Lets find where the movies of genre 'thriller' on the basis of number of movies.*/

-- Q9.What is the rank of the ‘thriller’ genre of movies among all the genres in terms of number of movies produced? 
-- (Hint: Use the Rank function)


/* Output format:
+---------------+-------------------+---------------------+
| genre			|		movie_count	|		genre_rank    |	
+---------------+-------------------+---------------------+
|drama			|	2312			|			2		  |
+---------------+-------------------+---------------------+*/
SELECT 
    genre,
    movie_count,
    genre_rank
FROM (
    SELECT 
        g.genre,
        COUNT(m.id) AS movie_count,
        RANK() OVER (ORDER BY COUNT(m.id) DESC) AS genre_rank
    FROM genre AS g
    JOIN movie AS m
        ON g.movie_id = m.id
    GROUP BY g.genre
) AS ranked_genres
WHERE genre = 'Thriller';


/*Thriller movies is in top 3 among all genres in terms of number of movies
 In the previous segment, you analysed the movies and genres tables. 
 In this segment, you will analyse the ratings table as well.
To start with lets get the min and max values of different columns in the table*/

-- Segment 2:


-- Q10.  Find the minimum and maximum values in  each column of the ratings table except the movie_id column?
/* Output format:
+---------------+-------------------+---------------------+----------------------+-----------------+-----------------+
| min_avg_rating|	max_avg_rating	|	min_total_votes   |	max_total_votes 	 |min_median_rating|max_median_rating|
+---------------+-------------------+---------------------+----------------------+-----------------+-----------------+
|		0		|			5		|	       177		  |	   2000	    		 |		0	       |	8			 |
+---------------+-------------------+---------------------+----------------------+-----------------+-----------------+*/
SELECT
    MIN(avg_rating) AS min_avg_rating,
    MAX(avg_rating) AS max_avg_rating,
    MIN(total_votes) AS min_total_votes,
    MAX(total_votes) AS max_total_votes,
    MIN(median_rating) AS min_median_rating,
    MAX(median_rating) AS max_median_rating
FROM ratings;


/* So, the minimum and maximum values in each column of the ratings table are in the expected range. 
This implies there are no outliers in the table. 
Now, let’s find out the top 10 movies based on average rating.*/

-- Q11. Which are the top 10 movies based on average rating?
/* Output format:
+---------------+-------------------+---------------------+
| title			|		avg_rating	|		movie_rank    |
+---------------+-------------------+---------------------+
| Fan			|		9.6			|			5	  	  |
|	.			|		.			|			.		  |
|	.			|		.			|			.		  |
|	.			|		.			|			.		  |
+---------------+-------------------+---------------------+*/
SELECT 
    m.title,
    r.avg_rating,
    RANK() OVER (ORDER BY r.avg_rating DESC) AS movie_rank
FROM movie AS m
JOIN ratings AS r
    ON m.id = r.movie_id
ORDER BY r.avg_rating DESC
LIMIT 10;

-- Keep in mind that multiple movies can be at the same rank. You only have to find out the top 10 movies (if there are more than one movies at the 10th place, consider them all.)


/* Do you find you favourite movie FAN in the top 10 movies with an average rating of 9.6? If not, please check your code again!!
So, now that you know the top 10 movies, do you think character actors and filler actors can be from these movies?
Summarising the ratings table based on the movie counts by median rating can give an excellent insight.*/

-- Q12. Summarise the ratings table based on the movie counts by median ratings.
/* Output format:

+---------------+-------------------+
| median_rating	|	movie_count		|
+-------------------+----------------
|	1			|		105			|
|	.			|		.			|
|	.			|		.			|
+---------------+-------------------+ */
SELECT 
    median_rating,
    COUNT(movie_id) AS movie_count
FROM ratings
GROUP BY median_rating
ORDER BY median_rating;

-- Order by is good to have


/* Movies with a median rating of 7 is highest in number. 
Now, let's find out the production house with which RSVP Movies can partner for its next project.*/

-- Q13. Which production house has produced the most number of hit movies (average rating > 8)??
/* Output format:
+------------------+-------------------+---------------------+
|production_company|movie_count	       |	prod_company_rank|
+------------------+-------------------+---------------------+
| The Archers	   |		1		   |			1	  	 |
+------------------+-------------------+---------------------+*/
SELECT 
    m.production_company,
    COUNT(r.movie_id) AS movie_count,
    DENSE_RANK() OVER (ORDER BY COUNT(r.movie_id) DESC) AS prod_company_rank
FROM movie AS m
JOIN ratings AS r 
    ON m.id = r.movie_id
WHERE r.avg_rating > 8
GROUP BY m.production_company
ORDER BY movie_count DESC;

-- It's ok if RANK() or DENSE_RANK() is used too
-- Answer can be Dream Warrior Pictures or National Theatre Live or both

-- Q14. How many movies released in each genre during March 2017 in the USA had more than 1,000 votes?
/* Output format:

+---------------+-------------------+
| genre			|	movie_count		|
+-------------------+----------------
|	thriller	|		105			|
|	.			|		.			|
|	.			|		.			|
+---------------+-------------------+ */
SELECT 
    g.genre,
    COUNT(m.id) AS movie_count
FROM movie AS m
JOIN genre AS g 
    ON m.id = g.movie_id
JOIN ratings AS r 
    ON m.id = r.movie_id
WHERE 
    MONTH(m.date_published) = 3          -- March
    AND YEAR(m.date_published) = 2017    -- Year 2017
    AND m.country LIKE '%USA%'           -- Released in USA
    AND r.total_votes > 1000             -- More than 1000 votes
GROUP BY g.genre
ORDER BY movie_count DESC;

-- Lets try to analyse with a unique problem statement.
-- Q15. Find movies of each genre that start with the word ‘The’ and which have an average rating > 8?
/* Output format:
+---------------+-------------------+---------------------+
| title			|		avg_rating	|		genre	      |
+---------------+-------------------+---------------------+
| Theeran		|		8.3			|		Thriller	  |
|	.			|		.			|			.		  |
|	.			|		.			|			.		  |
|	.			|		.			|			.		  |
+---------------+-------------------+---------------------+*/
SELECT 
    m.title,
    ROUND(AVG(r.avg_rating), 1) AS avg_rating,
    g.genre
FROM 
    movie m
JOIN 
    genre g ON m.id = g.movie_id
JOIN 
    ratings r ON m.id = r.movie_id
WHERE 
    m.title LIKE 'The%'            -- Title starts with 'The'
GROUP BY 
    m.title, g.genre
HAVING 
    AVG(r.avg_rating) > 8          -- Average rating > 8
ORDER BY 
    g.genre, avg_rating DESC;


-- You should also try your hand at median rating and check whether the ‘median rating’ column gives any significant insights.
-- Q16. Of the movies released between 1 April 2018 and 1 April 2019, how many were given a median rating of 8?
SELECT COUNT(*) AS movie_count
FROM movie m
JOIN ratings r ON m.id = r.movie_id
WHERE m.date_published BETWEEN '2018-04-01' AND '2019-04-01'
AND r.median_rating = 8;

-- Once again, try to solve the problem given below.
-- Q17. Do German movies get more votes than Italian movies? 
-- Hint: Here you have to find the total number of votes for both German and Italian movies.
SELECT 
    m.country,
    SUM(r.total_votes) AS total_votes
FROM movie m
JOIN ratings r ON m.id = r.movie_id
WHERE m.country IN ('Germany', 'Italy')
GROUP BY m.country;

-- Answer is Yes

/* Now that you have analysed the movies, genres and ratings tables, let us now analyse another table, the names table. 
Let’s begin by searching for null values in the tables.*/


-- Segment 3:

-- Q18. Which columns in the names table have null values??
/*Hint: You can find null values for individual columns or follow below output format
+---------------+-------------------+---------------------+----------------------+
| name_nulls	|	height_nulls	|date_of_birth_nulls  |known_for_movies_nulls|
+---------------+-------------------+---------------------+----------------------+
|		0		|			123		|	       1234		  |	   12345	    	 |
+---------------+-------------------+---------------------+----------------------+*/
SELECT 
    SUM(CASE WHEN name IS NULL THEN 1 ELSE 0 END) AS name_nulls,
    SUM(CASE WHEN height IS NULL THEN 1 ELSE 0 END) AS height_nulls,
    SUM(CASE WHEN date_of_birth IS NULL THEN 1 ELSE 0 END) AS date_of_birth_nulls,
    SUM(CASE WHEN known_for_movies IS NULL THEN 1 ELSE 0 END) AS known_for_movies_nulls
FROM names;

/* There are no Null value in the column 'name'.
The director is the most important person in a movie crew. 
Let’s find out the top three directors in the top three genres who can be hired by RSVP Movies.*/

-- Q19. Who are the top three directors in the top three genres whose movies have an average rating > 8?
-- (Hint: The top three genres would have the most number of movies with an average rating > 8.)
/* Output format:

+---------------+-------------------+
| director_name	|	movie_count		|
+---------------+-------------------|
|James Mangold	|		4			|
|	.			|		.			|
|	.			|		.			|
+---------------+-------------------+ */
WITH HighRatedMovies AS (
    -- Step 1: Select movies with avg_rating > 8
    SELECT g.movie_id, g.genre
    FROM genre g
    JOIN ratings r ON g.movie_id = r.movie_id
    WHERE r.avg_rating > 8
),
TopGenres AS (
    -- Step 2: Identify top 3 genres by count of high-rated movies
    SELECT genre
    FROM HighRatedMovies
    GROUP BY genre
    ORDER BY COUNT(*) DESC
    LIMIT 3
),
GenreDirectors AS (
    -- Step 3: Count high-rated movies per director in top genres
    SELECT 
        g.genre,
        n.name AS director_name,
        COUNT(*) AS movie_count
    FROM HighRatedMovies g
    JOIN director_mapping dm ON g.movie_id = dm.movie_id
    JOIN names n ON dm.name_id = n.id
    WHERE g.genre IN (SELECT genre FROM TopGenres)
    GROUP BY g.genre, n.name
),
RankedDirectors AS (
    -- Step 4: Rank directors within each genre
    SELECT 
        genre,
        director_name,
        movie_count,
        RANK() OVER (PARTITION BY genre ORDER BY movie_count DESC, director_name) AS director_rank
    FROM GenreDirectors
)
-- Step 5: Select top 3 directors per genre
SELECT 
    director_name,
    movie_count
FROM RankedDirectors
WHERE director_rank <= 3
ORDER BY genre, movie_count DESC, director_name;


/* James Mangold can be hired as the director for RSVP's next project. Do you remeber his movies, 'Logan' and 'The Wolverine'. 
Now, let’s find out the top two actors.*/

-- Q20. Who are the top two actors whose movies have a median rating >= 8?
/* Output format:

+---------------+-------------------+
| actor_name	|	movie_count		|
+-------------------+----------------
|Christain Bale	|		10			|
|	.			|		.			|
+---------------+-------------------+ */
WITH HighRatedMovies AS (
    -- Step 1: Select movies with median_rating >= 8
    SELECT movie_id
    FROM ratings
    WHERE median_rating >= 8
),
ActorMovies AS (
    -- Step 2: Get actors for high-rated movies
    SELECT 
        n.name AS actor_name,
        COUNT(*) AS movie_count
    FROM HighRatedMovies hm
    JOIN role_mapping rm ON hm.movie_id = rm.movie_id
    JOIN names n ON rm.name_id = n.id
    WHERE rm.category = 'actor'
    GROUP BY n.name
),
RankedActors AS (
    -- Step 3: Rank actors by movie count
    SELECT 
        actor_name,
        movie_count,
        RANK() OVER (ORDER BY movie_count DESC, actor_name) AS actor_rank
    FROM ActorMovies
)
-- Step 4: Select top 2 actors
SELECT 
    actor_name,
    movie_count
FROM RankedActors
WHERE actor_rank <= 2
ORDER BY movie_count DESC, actor_name;

/* Have you find your favourite actor 'Mohanlal' in the list. If no, please check your code again. 
RSVP Movies plans to partner with other global production houses. 
Let’s find out the top three production houses in the world.*/

-- Q21. Which are the top three production houses based on the number of votes received by their movies?
/* Output format:
+------------------+--------------------+---------------------+
|production_company|vote_count			|		prod_comp_rank|
+------------------+--------------------+---------------------+
| The Archers		|		830			|		1	  		  |
|	.				|		.			|			.		  |
|	.				|		.			|			.		  |
+-------------------+-------------------+---------------------+*/
WITH ProductionVotes AS (
    -- Step 1: Sum total votes for each production company
    SELECT 
        m.production_company,
        SUM(r.total_votes) AS vote_count
    FROM movie m
    JOIN ratings r ON m.id = r.movie_id
    WHERE m.production_company IS NOT NULL
    GROUP BY m.production_company
),
RankedProductions AS (
    -- Step 2: Rank production companies by vote count
    SELECT 
        production_company,
        vote_count,
        RANK() OVER (ORDER BY vote_count DESC) AS prod_comp_rank
    FROM ProductionVotes
)
-- Step 3: Select top 3 production companies
SELECT 
    production_company,
    vote_count,
    prod_comp_rank
FROM RankedProductions
WHERE prod_comp_rank <= 3
ORDER BY prod_comp_rank;

/*Yes Marvel Studios rules the movie world.
So, these are the top three production houses based on the number of votes received by the movies they have produced.

Since RSVP Movies is based out of Mumbai, India also wants to woo its local audience. 
RSVP Movies also wants to hire a few Indian actors for its upcoming project to give a regional feel. 
Let’s find who these actors could be.*/

-- Q22. Rank actors with movies released in India based on their average ratings. Which actor is at the top of the list?
-- Note: The actor should have acted in at least five Indian movies. 
-- (Hint: You should use the weighted average based on votes. If the ratings clash, then the total number of votes should act as the tie breaker.)

/* Output format:
+---------------+-------------------+---------------------+----------------------+-----------------+
| actor_name	|	total_votes		|	movie_count		  |	actor_avg_rating 	 |actor_rank	   |
+---------------+-------------------+---------------------+----------------------+-----------------+
|	Yogi Babu	|			3455	|	       11		  |	   8.42	    		 |		1	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
+---------------+-------------------+---------------------+----------------------+-----------------+*/
WITH IndianMovies AS (
    -- Step 1: Select movies released in India
    SELECT m.id AS movie_id, r.avg_rating, r.total_votes
    FROM movie m
    JOIN ratings r ON m.id = r.movie_id
    WHERE m.country LIKE '%India%'
),
ActorStats AS (
    -- Step 2: Get actor stats for Indian movies
    SELECT 
        n.name AS actor_name,
        SUM(r.total_votes) AS total_votes,
        COUNT(*) AS movie_count,
        SUM(r.avg_rating * r.total_votes) / NULLIF(SUM(r.total_votes), 0) AS actor_avg_rating
    FROM IndianMovies r
    JOIN role_mapping rm ON r.movie_id = rm.movie_id
    JOIN names n ON rm.name_id = n.id
    WHERE rm.category IN ('actor', 'actress') -- Including both actor and actress
    GROUP BY n.name
    HAVING COUNT(*) >= 5 -- At least 5 movies
),
RankedActors AS (
    -- Step 3: Rank actors by weighted average rating and total votes
    SELECT 
        actor_name,
        total_votes,
        movie_count,
        ROUND(actor_avg_rating, 2) AS actor_avg_rating,
        RANK() OVER (ORDER BY actor_avg_rating DESC, total_votes DESC) AS actor_rank
    FROM ActorStats
)
-- Step 4: Select all ranked actors and identify the top one
SELECT 
    actor_name,
    total_votes,
    movie_count,
    actor_avg_rating,
    actor_rank
FROM RankedActors
ORDER BY actor_rank, actor_name;

-- Top actor is Vijay Sethupathi

-- Q23.Find out the top five actresses in Hindi movies released in India based on their average ratings? 
-- Note: The actresses should have acted in at least three Indian movies. 
-- (Hint: You should use the weighted average based on votes. If the ratings clash, then the total number of votes should act as the tie breaker.)
/* Output format:
+---------------+-------------------+---------------------+----------------------+-----------------+
| actress_name	|	total_votes		|	movie_count		  |	actress_avg_rating 	 |actress_rank	   |
+---------------+-------------------+---------------------+----------------------+-----------------+
|	Tabu		|			3455	|	       11		  |	   8.42	    		 |		1	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
+---------------+-------------------+---------------------+----------------------+-----------------+*/
WITH HindiIndianMovies AS (
    -- Step 1: Select Hindi movies released in India
    SELECT m.id AS movie_id, r.avg_rating, r.total_votes
    FROM movie m
    JOIN ratings r ON m.id = r.movie_id
    WHERE m.country LIKE '%India%' 
    AND m.languages LIKE '%Hindi%'
),
ActressStats AS (
    -- Step 2: Get actress stats for Hindi Indian movies
    SELECT 
        n.name AS actress_name,
        SUM(r.total_votes) AS total_votes,
        COUNT(*) AS movie_count,
        SUM(r.avg_rating * r.total_votes) / NULLIF(SUM(r.total_votes), 0) AS actress_avg_rating
    FROM HindiIndianMovies r
    JOIN role_mapping rm ON r.movie_id = rm.movie_id
    JOIN names n ON rm.name_id = n.id
    WHERE rm.category = 'actress'
    GROUP BY n.name
    HAVING COUNT(*) >= 3 -- At least 3 movies
),
RankedActresses AS (
    -- Step 3: Rank actresses by weighted average rating and total votes
    SELECT 
        actress_name,
        total_votes,
        movie_count,
        ROUND(actress_avg_rating, 2) AS actress_avg_rating,
        RANK() OVER (ORDER BY actress_avg_rating DESC, total_votes DESC) AS actress_rank
    FROM ActressStats
)
-- Step 4: Select top 5 actresses
SELECT 
    actress_name,
    total_votes,
    movie_count,
    actress_avg_rating,
    actress_rank
FROM RankedActresses
WHERE actress_rank <= 5
ORDER BY actress_rank, actress_name;

/* Taapsee Pannu tops with average rating 7.74. 
Now let us divide all the thriller movies in the following categories and find out their numbers.*/


/* Q24. Consider thriller movies having at least 25,000 votes. Classify them according to their average ratings in
   the following categories:  

			Rating > 8: Superhit
			Rating between 7 and 8: Hit
			Rating between 5 and 7: One-time-watch
			Rating < 5: Flop
	
    Note: Sort the output by average ratings (desc).
--------------------------------------------------------------------------------------------*/
/* Output format:
+---------------+-------------------+
| movie_name	|	movie_category	|
+---------------+-------------------+
|	Get Out		|			Hit		|
|		.		|			.		|
|		.		|			.		|
+---------------+-------------------+*/

SELECT 
    m.title AS movie_name,
    CASE 
        WHEN r.avg_rating > 8 THEN 'Superhit'
        WHEN r.avg_rating BETWEEN 7 AND 8 THEN 'Hit'
        WHEN r.avg_rating BETWEEN 5 AND 7 THEN 'One-time-watch'
        ELSE 'Flop'
    END AS movie_category
FROM movie m
JOIN ratings r ON m.id = r.movie_id
JOIN genre g ON m.id = g.movie_id
WHERE g.genre = 'Thriller'
AND r.total_votes >= 25000
ORDER BY r.avg_rating DESC;

/* Until now, you have analysed various tables of the data set. 
Now, you will perform some tasks that will give you a broader understanding of the data in this segment.*/

-- Segment 4:

-- Q25. What is the genre-wise running total and moving average of the average movie duration? 
-- (Note: You need to show the output table in the question.) 
/* Output format:
+---------------+-------------------+---------------------+----------------------+
| genre			|	avg_duration	|running_total_duration|moving_avg_duration  |
+---------------+-------------------+---------------------+----------------------+
|	comdy		|			145		|	       106.2	  |	   128.42	    	 |
|		.		|			.		|	       .		  |	   .	    		 |
|		.		|			.		|	       .		  |	   .	    		 |
|		.		|			.		|	       .		  |	   .	    		 |
+---------------+-------------------+---------------------+----------------------+*/
WITH GenreAvgDuration AS (
    -- Step 1: Calculate average duration per genre
    SELECT 
        g.genre,
        ROUND(AVG(m.duration), 2) AS avg_duration
    FROM genre g
    JOIN movie m ON g.movie_id = m.id
    WHERE m.duration IS NOT NULL
    GROUP BY g.genre
),
RunningTotalAndMovingAvg AS (
    -- Step 2: Calculate running total and moving average
    SELECT 
        genre,
        avg_duration,
        SUM(avg_duration) OVER (ORDER BY genre ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total_duration,
        ROUND(AVG(avg_duration) OVER (ORDER BY genre ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW), 2) AS moving_avg_duration
    FROM GenreAvgDuration
)
-- Step 3: Select final output
SELECT 
    genre,
    avg_duration,
    running_total_duration,
    moving_avg_duration
FROM RunningTotalAndMovingAvg
ORDER BY genre;

-- Round is good to have and not a must have; Same thing applies to sorting


-- Let us find top 5 movies of each year with top 3 genres.

-- Q26. Which are the five highest-grossing movies of each year that belong to the top three genres? 
-- (Note: The top 3 genres would have the most number of movies.)

/* Output format:
+---------------+-------------------+---------------------+----------------------+-----------------+
| genre			|	year			|	movie_name		  |worldwide_gross_income|movie_rank	   |
+---------------+-------------------+---------------------+----------------------+-----------------+
|	comedy		|			2017	|	       indian	  |	   $103244842	     |		1	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
+---------------+-------------------+---------------------+----------------------+-----------------+*/
WITH TopGenres AS (
    -- Step 1: Identify top 3 genres by movie count
    SELECT genre
    FROM genre
    GROUP BY genre
    ORDER BY COUNT(*) DESC
    LIMIT 3
),
GenreMovies AS (
    -- Step 2: Get movies from top genres with cleaned gross income
    SELECT 
        g.genre,
        m.year,
        m.title AS movie_name,
        CAST(
            REGEXP_REPLACE(m.worlwide_gross_income, '[^0-9]', '') AS DECIMAL(15, 2)
        ) AS worldwide_gross_income
    FROM movie m
    JOIN genre g ON m.id = g.movie_id
    WHERE g.genre IN (SELECT genre FROM TopGenres)
    AND m.worlwide_gross_income IS NOT NULL
    AND m.year IS NOT NULL
),
RankedMovies AS (
    -- Step 3: Rank movies within each genre and year
    SELECT 
        genre,
        year,
        movie_name,
        worldwide_gross_income,
        ROW_NUMBER() OVER (PARTITION BY genre, year ORDER BY worldwide_gross_income DESC) AS movie_rank
    FROM GenreMovies
)
-- Step 4: Select top 5 movies per genre per year
SELECT 
    genre,
    year,
    movie_name,
    CONCAT('$ ', FORMAT(worldwide_gross_income, 0)) AS worldwide_gross_income,
    movie_rank
FROM RankedMovies
WHERE movie_rank <= 5
ORDER BY genre, year, movie_rank;

-- Top 3 Genres based on most number of movies

-- Finally, let’s find out the names of the top two production houses that have produced the highest number of hits among multilingual movies.
-- Q27.  Which are the top two production houses that have produced the highest number of hits (median rating >= 8) among multilingual movies?
/* Output format:
+-------------------+-------------------+---------------------+
|production_company |movie_count		|		prod_comp_rank|
+-------------------+-------------------+---------------------+
| The Archers		|		830			|		1	  		  |
|	.				|		.			|			.		  |
|	.				|		.			|			.		  |
+-------------------+-------------------+---------------------+*/
WITH MultilingualHits AS (
    -- Step 1: Identify multilingual hit movies
    SELECT m.id, m.production_company
    FROM movie m
    JOIN ratings r ON m.id = r.movie_id
    WHERE m.languages LIKE '%,%'  -- Multilingual: contains comma in languages
    AND r.median_rating >= 8
    AND m.production_company IS NOT NULL
),
ProdCounts AS (
    -- Step 2: Count hits per production company
    SELECT 
        production_company,
        COUNT(*) AS movie_count
    FROM MultilingualHits
    GROUP BY production_company
),
RankedProds AS (
    -- Step 3: Rank by movie count
    SELECT 
        production_company,
        movie_count,
        RANK() OVER (ORDER BY movie_count DESC) AS prod_comp_rank
    FROM ProdCounts
)
-- Step 4: Select top 2
SELECT 
    production_company,
    movie_count,
    prod_comp_rank
FROM RankedProds
WHERE prod_comp_rank <= 2
ORDER BY prod_comp_rank;

-- Multilingual is the important piece in the above question. It was created using POSITION(',' IN languages)>0 logic
-- If there is a comma, that means the movie is of more than one language


-- Q28. Who are the top 3 actresses based on the number of Super Hit movies (Superhit movie: average rating of movie > 8) in 'drama' genre?

-- Note: Consider only superhit movies to calculate the actress average ratings.
-- (Hint: You should use the weighted average based on votes. If the ratings clash, then the total number of votes
-- should act as the tie breaker. If number of votes are same, sort alphabetically by actress name.)

/* Output format:
+---------------+-------------------+---------------------+----------------------+-----------------+
| actress_name	|	total_votes		|	movie_count		  |	  actress_avg_rating |actress_rank	   |
+---------------+-------------------+---------------------+----------------------+-----------------+
|	Laura Dern	|			1016	|	       1		  |	   9.6000		     |		1	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
|		.		|			.		|	       .		  |	   .	    		 |		.	       |
+---------------+-------------------+---------------------+----------------------+-----------------+*/

WITH SuperHitDramaMovies AS (
    -- Step 1: Identify Super Hit Drama movies (avg_rating > 8)
    SELECT m.id AS movie_id, m.title, r.avg_rating, r.total_votes
    FROM movie m
    JOIN ratings r ON m.id = r.movie_id
    JOIN genre g ON m.id = g.movie_id
    WHERE g.genre = 'Drama'
    AND r.avg_rating > 8
),
ActressStats AS (
    -- Step 2: Calculate stats for actresses in Super Hit Drama movies
    SELECT 
        n.name AS actress_name,
        SUM(r.total_votes) AS total_votes,
        COUNT(*) AS movie_count,
        ROUND(SUM(r.avg_rating * r.total_votes) / NULLIF(SUM(r.total_votes), 0), 4) AS actress_avg_rating
    FROM SuperHitDramaMovies r
    JOIN role_mapping rm ON r.movie_id = rm.movie_id
    JOIN names n ON rm.name_id = n.id
    WHERE rm.category = 'actress'
    GROUP BY n.name
),
RankedActresses AS (
    -- Step 3: Rank actresses by movie count, avg rating, total votes, and name
    SELECT 
        actress_name,
        total_votes,
        movie_count,
        actress_avg_rating,
        RANK() OVER (
            ORDER BY 
                movie_count DESC, 
                actress_avg_rating DESC, 
                total_votes DESC, 
                actress_name
        ) AS actress_rank
    FROM ActressStats
)
-- Step 4: Select top 3 actresses
SELECT 
    actress_name,
    total_votes,
    movie_count,
    actress_avg_rating,
    actress_rank
FROM RankedActresses
WHERE actress_rank <= 3
ORDER BY actress_rank, actress_name;

/* Q29. Get the following details for top 9 directors (based on number of movies)
Director id
Name
Number of movies
Average inter movie duration in days
Average movie ratings
Total votes
Min rating
Max rating
total movie durations

Format:
+---------------+-------------------+---------------------+----------------------+--------------+--------------+------------+------------+----------------+
| director_id	|	director_name	|	number_of_movies  |	avg_inter_movie_days |	avg_rating	| total_votes  | min_rating	| max_rating | total_duration |
+---------------+-------------------+---------------------+----------------------+--------------+--------------+------------+------------+----------------+
|nm1777967		|	A.L. Vijay		|			5		  |	       177			 |	   5.65	    |	1754	   |	3.7		|	6.9		 |		613		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
|	.			|		.			|			.		  |	       .			 |	   .	    |	.		   |	.		|	.		 |		.		  |
+---------------+-------------------+---------------------+----------------------+--------------+--------------+------------+------------+----------------+

--------------------------------------------------------------------------------------------*/
WITH DirectorMovies AS (
    SELECT 
        n.id AS director_id,
        n.name AS director_name,
        m.id AS movie_id,
        m.date_published,
        m.duration,
        r.avg_rating,
        r.total_votes
    FROM director_mapping dm
    JOIN names n ON dm.name_id = n.id
    JOIN movie m ON dm.movie_id = m.id
    JOIN ratings r ON m.id = r.movie_id
    WHERE m.date_published IS NOT NULL 
    AND m.duration IS NOT NULL
),
DirectorMovieDates AS (
    SELECT 
        director_id,
        director_name,
        movie_id,
        date_published,
        duration,
        avg_rating,
        total_votes,
        DATEDIFF(
            date_published,
            (SELECT MAX(date_published) 
             FROM DirectorMovies prev 
             WHERE prev.director_id = DirectorMovies.director_id 
             AND prev.date_published < DirectorMovies.date_published)
        ) AS inter_movie_days
    FROM DirectorMovies
),
DirectorStats AS (
    SELECT 
        director_id,
        director_name,
        COUNT(*) AS number_of_movies,
        ROUND(AVG(inter_movie_days), 0) AS avg_inter_movie_days,
        ROUND(SUM(avg_rating * total_votes) / NULLIF(SUM(total_votes), 0), 2) AS avg_rating,
        SUM(total_votes) AS total_votes,
        MIN(avg_rating) AS min_rating,
        MAX(avg_rating) AS max_rating,
        SUM(duration) AS total_duration
    FROM DirectorMovieDates
    WHERE inter_movie_days IS NOT NULL
    GROUP BY director_id, director_name
    HAVING COUNT(*) >= 2
),
RankedDirectors AS (
    SELECT 
        director_id,
        director_name,
        number_of_movies,
        avg_inter_movie_days,
        avg_rating,
        total_votes,
        min_rating,
        max_rating,
        total_duration,
        RANK() OVER (ORDER BY number_of_movies DESC, director_name) AS director_rank
    FROM DirectorStats
)
SELECT 
    director_id,
    director_name,
    number_of_movies,
    avg_inter_movie_days,
    avg_rating,
    total_votes,
    min_rating,
    max_rating,
    total_duration
FROM RankedDirectors
WHERE director_rank <= 9
ORDER BY director_rank, director_name;







