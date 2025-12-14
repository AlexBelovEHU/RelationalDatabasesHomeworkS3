--1)most popular is the one with most rentals i guess pretty cheeks task cos the only release year is 2006
with film_rentals as 
(
	select f.release_year, f.title, count(*) as rentals from rental as r
	join inventory as i on r.inventory_id = i.inventory_id 
	join film as f on f.film_id = i.film_id
	group by f.title, f.release_year
)
SELECT DISTINCT ON (release_year) release_year, title, rentals
FROM film_rentals
ORDER BY release_year, rentals DESC;

--2)
with comedy_films as (
	select f.film_id, f.title, c.category_id, c.name  from film as f 
	join film_category as fc on f.film_id = fc.film_id --only one category per film
	join category as c on fc.category_id = c.category_id 
	where c.name = 'Comedy'
)

select first_name, last_name, count(*) from comedy_films as c
join film_actor as fa on fa.film_id = c.film_id
join actor as a on fa.actor_id = a.actor_id
group by first_name,last_name
order by count desc
limit 5;

--3)

with action_films as (
	select f.film_id, f.title, c.category_id, c.name  from film as f 
	join film_category as fc on f.film_id = fc.film_id --only one category per film
	join category as c on fc.category_id = c.category_id 
	where c.name = 'Action'
),
action_actors as (select first_name, last_name, a.actor_id from action_films as af
join film_actor as fa on fa.film_id = af.film_id
join actor as a on fa.actor_id = a.actor_id
group by first_name, last_name, a.actor_id
)

select a.first_name, a.last_name
from actor as a
left join action_actors as aa on aa.actor_id = a.actor_id
where aa.actor_id is null;

--4)

with genre_films as (
	select f.film_id, f.title, c.category_id, c.name  from film as f 
	join film_category as fc on f.film_id = fc.film_id --only one category per film
	join category as c on fc.category_id = c.category_id 
), genre_film_rentals as 
(
	select  f.title, f.name, count(*) as rentals from rental as r
	join inventory as i on r.inventory_id = i.inventory_id 
	join genre_films as f on f.film_id = i.film_id
	group by f.title, f.name
	order by name, rentals DESC
) 
select DISTINCT ON (name) title, name, rentals from genre_film_rentals

--5)

select count(*), release_year from film group by release_year -----> 2006 <------

--6)

with genre_films as (
	select f.film_id, f.title, c.category_id, c.name  from film as f 
	join film_category as fc on f.film_id = fc.film_id --only one category per film
	join category as c on fc.category_id = c.category_id 
), animation_film_rentals as 
(
	select  count(*), extract(month from r.rental_date) as month,  extract(year from r.rental_date) as year from rental as r
	join inventory as i on r.inventory_id = i.inventory_id 
	join genre_films as f on f.film_id = i.film_id
	where f.name = 'Animation'
	group by month, year
) ,film_rentals as 
(
	select  count(*), extract(month from r.rental_date) as month,  extract(year from r.rental_date) as year from rental as r
	join inventory as i on r.inventory_id = i.inventory_id 
	join genre_films as f on f.film_id = i.film_id
	group by month, year
) 
select  to_char(afr.count ::decimal /fr.count:: decimal *100,'999D99%') as percentage, fr.year, fr.month
from film_rentals as fr
join animation_film_rentals as afr on fr.month = afr.month and fr.year = afr.year
order by fr.year, fr.month

--7)

with genre_films as (
    select f.film_id, c.name
    from film f
    join film_category fc on f.film_id = fc.film_id
    join category c on c.category_id = fc.category_id
    where c.name in ('Action', 'Drama')
),
actor_genre_counts as (
    select a.actor_id, a.first_name, a.last_name,
		sum(case when gf.name = 'Action' then 1 else 0 end) as action_count,
        sum(case when gf.name = 'Drama' then 1 else 0 end) as drama_count
    from actor a
    join film_actor fa on fa.actor_id = a.actor_id
    join genre_films gf on gf.film_id = fa.film_id
    group by a.actor_id, a.first_name, a.last_name
)
select first_name, last_name, action_count, drama_count
from actor_genre_counts
where action_count > drama_count;

--8)

with comedy_films as (
    select f.film_id
    from film f
    join film_category fc on f.film_id = fc.film_id
    join category c on c.category_id = fc.category_id
    where c.name = 'Comedy'
),
comedy_rentals as (
    select r.rental_id, r.customer_id
    from rental r
    join inventory i on i.inventory_id = r.inventory_id
    join comedy_films cf on cf.film_id = i.film_id
),
customer_comedy_spending as (
    select c.customer_id, c.first_name, c.last_name, sum(p.amount) as total_spent
    from comedy_rentals cr
    join payment p on p.rental_id = cr.rental_id
    join customer c on c.customer_id = cr.customer_id
    group by c.customer_id, c.first_name, c.last_name
)
select first_name, last_name, total_spent
from customer_comedy_spending
order by total_spent desc
limit 5;

--9)

select
    regexp_replace(address, '^.*\s', '') as street_type,
    count(*) as address_count
from address
group by street_type
order by address_count desc;

--10)
with rating_category_counts as (
    select
        f.rating,
        c.name as category_name,
        count(*) as film_count
    from film f
    join film_category fc on fc.film_id = f.film_id
    join category c on c.category_id = fc.category_id
    group by f.rating, c.name
),
ranked_categories as (
    select
        rating,
        category_name,
        film_count,
        sum(film_count) over (partition by rating) as total_films,
        dense_rank() over (
            partition by rating
            order by film_count desc
        ) as rnk
    from rating_category_counts
)
select
    rating || ': ' || total_films as rating_amount,
    max(case when rnk = 1 then category_name || ': ' || film_count end) as category1,
    max(case when rnk = 2 then category_name || ': ' || film_count end) as category2,
    max(case when rnk = 3 then category_name || ': ' || film_count end) as category3
from ranked_categories
where rnk <= 3
group by rating, total_films
order by rating;
