-- netflix project
CREATE TABLE TABLE netflix
(
show_id VARCHAR(6),
type VARCHAR(10),
title VARCHAR(150),
director VARCAHR(210),	
cast VARCHAR(1000),
country	VARCHAR(125),
date_added VARCHAR(50),
release_year INT,	
rating VARCHAR(10),	
duration VARCHAR(15),
listed_in VARCHAR(100),
description VARCHAR(250)
);

Select * from netflix;

select count(*) as total_content from netflix;

select Distinct type from netflix;


--15 Business Problems

--1. count the number of Movies vs TV shows
select type,count(type) as total_content from netflix
group by type;

--2. find the most common rating for Movies and TV shows
select type,rating from(
select type,rating,count(rating),
rank() over(partition by type order by count(*) desc) as ranking
from netflix 
group by 1,2)
as t1 where ranking=1

--3. list all movies released in a specific year(e.g., 2020)
select title from netflix where type='Movie' and release_year = 2020;

--4. find the top 5 countries with the most content on netflix
select 
unnest(string_to_array(country,',')) as new_country,
count(show_id) as total_content
from netflix
group by 1
order by 2 desc
limit 5

--5. identify the longest movie
select * from netflix 
where type='Movie'
and
duration=(select max
(duration) from netflix)

--6. find content added in the last 5 years
select * from netflix
where to_date(date_added,'month DD,YYYY')>=current_Date-Interval '5 years'

--7. find all the movies/TV shows by director 'Rajiv Chilaka'
select * from netflix
where director ilike 'Rajiv Chilaka%'

--8. list all TV shows with more than 5 seasons
select *
from netflix
where
	type='TV Show'
	and
	Split_part(duration,' ',1)::numeric > 5 

--9. count the number of content items in each genre
select 
unnest(string_to_array(listed_in,',')) as genre,
count(show_id) as total_content from netflix
group by genre

--10. find each year and the average numbers of content released by India on netflix.
--return top 5 year with highest avg content release
SELECT 
	extract(YEAR FROM to_date(date_added,'Month DD,YYYY')) as date,
	count(*),
	round(count(*)::numeric/(select count(*) from netflix where country='India') *100,2) as avg_content_per_year
FROM netflix
WHERE country ILIKE '%India%'
group by 1
order by 3 desc
limit 5

--11. list all movies that are documentaries
select
	title
from netflix
where type='Movie'
	and 
	listed_in ilike '%documentaries%'
--ilike also checks for the elements without case sensitivity

--12. find all content without a director
select *
from netflix
where director is Null

--13. find how many movies actor 'Salman Khan' appeared in last 10 years
select *
from netflix
where casts ilike '%salman khan%'
and release_year>=extract(year from current_date)-10

--14. find the top 10 actors who have appeared in the highest number of movies produced in india
select 
	unnest(string_to_array(casts,',')) as actors,
	count(*) as movies_done
from netflix 
where country ilike '%india%'
group by 1
order by 2 desc
limit 10

--15. categorize the content based on the presence of the keywords 'kill' and 'violence' in the description
--field. label content containing these keywords as 'bad' and all other content as 'good' . count how many items fall into each category.
with new_table as 
(select 
* ,case when
description ilike '%violence%'
  or description ilike '%kill%'
  then 'bad_content'
  else 'good_content'
  end category
from netflix
)
select category,count(category) as content
from new_table
group by 1
