select count(*) from netflix_new;
select * from netflix_new;

-- 15 Business Problems & Solutions

-- 1. Count the number of Movies vs TV Shows

select sum(
	case 
		when type = 'TV Show' then 1 else 0 end) as NoOfTVShows,
	sum(
	case 
		when type = 'Movie' then 1 else 0 end) as NoOfMovie
		
from netflix_new

-- OR --

select type, count(*)
from netflix_new
group by type

-- 2. Find the most common rating for movies and TV shows

with countRatings as(
	select type, rating,  count(*) as rating_count
	from netflix_new n1
	group by type, rating
),

rankedRating as(
	select type, rating, rating_count,
		rank() over(partition by type order by rating_count desc) as ranking
	from countRatings
)

select type, rating as most_frequent_rating
from rankedRating
where ranking = 1;

-- 3. List all movies released in a specific year (e.g., 2020)
select * from netflix_new;

select title as Movie_Release_In_2020
from netflix_new
where release_year = '2020'
	and type = 'Movie'

-- 4. Find the top 5 countries with the most content on Netflix

select top 5 TRIM(value) as country,
	count(*) as total_content
from netflix_new 
cross apply string_split(country, ',')
where country is not null
group by trim(value)
order by total_content desc;

-- 5. Identify the longest movie

select top 1 *             --CHARINDEX(' ', duration)  --Finds position of space.
from netflix_new           --Example: 120 min. So, space position = 4
where type = 'Movie'       --LEFT(duration, position - 1)  Takes left part before space.
order by                   --Example: 120
	cast(left(duration, charindex(' ', duration) - 1) as int) desc;

-- 6. Find content added in the last 5 years

select *
from netflix_new
where date_added >= dateadd(year, -5, getdate());

-- 7. Find all the movies/TV shows by director 'Rajiv Chilaka'!

select type, director, title
from netflix_new
where director like '%Rajiv Chilaka%';

-- OR --

select trim(value) as director, type, title
from netflix_new
cross apply string_split(director, ',')
where trim(value) = 'Rajiv Chilaka';

-- 8. List all TV shows with more than 5 seasons

select *
from netflix_new
where type = 'TV Show' and
cast(left(duration, charindex(' ', duration) - 1) as int) > 5;

-- 9. Count the number of content items in each genre

select trim(value) as genre, count(*) as total_content
from netflix_new
cross apply string_split(listed_in, ',')
group by trim(value)
order by total_content desc;

-- 10. Find each year and the average numbers of content release by India on netflix. 
-- return top 5 year with highest avg content release !

 select year(date_added) as yrs,
	cast(count(*) * 100 / (select count(*) from netflix_new
		where country = 'India') as decimal (10, 2)) as avg_content_release
from netflix_new
where country = 'India' 
group by year(date_added)
order by avg_content_release desc;

-- 11. List all movies that are documentaries

select title
from netflix_new
cross apply string_split(listed_in, ',')
where trim(value) = 'Documentaries';

-- OR --
select title
from netflix_new
where listed_in like '%Documentaries%';

-- 12. Find all content without a director

select *
from netflix_new
where director is null;

-- 13. Find how many movies actor 'Salman Khan' appeared in last 10 years!

select count(*) as no_of_movies
from netflix_new
cross apply string_split(cast_members, ',')
where trim(value) = 'Salman Khan'
	and date_added >= DATEADD(year, -10, GETDATE());

-- OR --
select *
from netflix_new
where cast_members like '%Salman Khan%'
	and date_added >= DATEADD(year, -10, GETDATE());

-- 14. Find the top 10 actors who have appeared in the highest number of movies produced in India.

select top 10 trim(value) as cast_members, count(*) as no_of_movies
from netflix_new
cross apply string_split(cast_members, ',') 
where country like '%India%'
group by trim(value)
order by no_of_movies desc;

-- OR --
select top 10 trim(c.value) as cast_members, count(*) as no_of_movies
from netflix_new
cross apply string_split(cast_members, ',') c
cross apply string_split(country, ',') c2
where trim(c2.value) = 'India'
group by trim(c.value)
order by no_of_movies desc;


/*
Question 15:
Categorize the content based on the presence of the keywords 'kill' and 'violence' in 
the description field. Label content containing these keywords as 'Bad' and all other 
content as 'Good'. Count how many items fall into each category.
*/

select 
	case 
		when description like '%kill%' 
			or description like '%violence%'
		then 'bad' 
		else 'good'
	end as content_category,
	count(*) as total_content
from netflix_new
group by 
	case 
		when description like '%kill%' 
			or description like '%violence%'
		then 'bad' 
		else 'good'
	end;

