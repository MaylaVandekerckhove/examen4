-- Examen Data en backend, deel 2: praktijk
-- Naam: Mayla Vandekerckhove
-- Datum: 17/12/26
--
-- Hernoem dit bestand naar examen-data-deel2-voornaam-familienaam.sql
-- Schrijf onder elke vraag je query. Elke query eindigt met een puntkomma.
-- Uitvoeren in psql:  \i examen-data-deel2-voornaam-familienaam.sql

-- Deze regel zorgt dat je het bestand meerdere keren kan uitvoeren. Laat ze staan.
DROP TABLE IF EXISTS filmrecensie;

-- ============================================================
-- Deel A: Opvragen en groeperen
-- ============================================================
-- A1
select
	title,
	length
from
	film
where
	rating = 'PG-13'
	and length >= 180
order by
	length DESC,
	title;

-- A2
select
	first_name,
	last_name,
	email
from
	customer
where
	last_name ILIKE 'mc%'
order by
	last_name;

-- A3
select
	rating,
	count(*) AS aantal,
	round(avg(length), 1) as gemiddelde_duur
from
	film
group by
	rating
order by
	aantal DESC;

-- A4 !
select
	customer_id,
	count(*) AS betalingen,
	sum(amount) AS totaal
from
	payment
group by
	customer_id
having
	sum(amount) > 180
order by
	totaal DESC; 

-- ============================================================
-- Deel B: Joins en subqueries
-- ============================================================
-- B1
select
	a.first_name,
	a.last_name
from
	actor a
	join film_actor fa ON fa.actor_id = a.actor_id
	join film f ON f.film_id = fa.film_id
where
	f.title = 'ACADEMY DINOSAUR'
order by
	a.last_name;

-- B2 !
select
	c.name AS categorie,
	count(*) AS aantal_films,
	round(avg(f.rental_rate), 2) AS gemiddelde_huurprijs
from
	category c
	join film_category fc on fc.category_id = c.category_id
	join film f ON f.film_id = fc.film_id
group by
	c.category_id
order by
	aantal_films DESC
limit
	5;

-- B3
select
	f.film_id,
	f.title
from
	film f
	left join inventory i ON i.film_id = f.film_id
where
	i.film_id is NULL
order by
	f.film_id;

-- B4 !
select
	co.country AS land,
	count(*) AS aantal_klanten
from
	country co
	join city ci ON ci.country_id = co.country_id
	join address a ON a.city_id = ci.city_id
	join customer cu ON cu.address_id = a.address_id
group by
	co.country_id
having
	count(*) >= 20
order by
	aantal_klanten DESC,
	co.country;

-- B5 !
WITH
	totaal_per_klant AS (
		select
			customer_id,
			sum(amount) as totaal
		from
			payment
		group by
			customer_id
	)
select
	c.first_name,
	c.last_name,
	t.totaal
from
	customer c
	join totaal_per_klant t ON t.customer_id = c.customer_id
where
	t.totaal > (
		select
			avg(totaal)
		from
			totaal_per_klant
	)
order by
	t.totaal DESC
limit
	5;

-- ============================================================
-- Deel C: Tabellen maken en gegevens wijzigen
-- ============================================================
-- C1
create table filmrecensie (
	recensie_id integer generated always as IDENTITY PRIMARY KEY,
	film_id integer NOT NULL REFERENCES film (film_id) ON DELETE CASCADE,
	costumer_id integer NOT NULL REFERENCES costumer (costumer_id),
	score INTEGER NOT NULL CHECK (score BETWEEN 1 and 5),
	tekst text,
	datum date NOT NULL DEFAULT current_date,
	UNIQUE (film_id, costumer_id)
);
-- C2
INSERT INTO
	filmrecensie (film_id, costumer_id, score, tekst)
VALUES
	(1, 1, 5, 'topfilm'),
	(1, 2, 3, NULL),
	(2, 1, 4, 'spannend')
returning
	recensie_id,
	film_id,
	score;

insert INTO
	filmrecensie (film_id, costumer_id, score)
values
	(3, 1, 7);
--foutmelding = ERROR: new row for relation "filmrecensie violates check constraint " filmrecensie_score_check |= detail: failing row contains (4, 3, 1, 7, null, 2026-12-17)
-- de score 7 schendt de check-regel op de kolom score (score between 1 and 5) waardoor volledige opdracht weigert
	
-- C3
begin;
update film
set
	rental_rate = rental_rate + 0.50
where
	rating = 'G'
	AND rental_rate < 1;
select
	count(*) AS aantal_films
from
	film
where
	rating = 'G'
	and rental_rate = 1.49;
rollback;
select
	count(*) as aantal_films
from
	film
where
	rating = 'G'
	and rental_rate = 1.49
	
	-- ============================================================
	-- Deel D: Toelichting (schrijf je antwoorden als commentaar)
	-- ============================================================
	-- D1:
	-- omdat met een INNER join je de tabellen met niets weg neemt en het zijn juist deze die we proberen op te vragen.
	-- D2:
	-- sum(amount) is niet toegestaan in WHERE. Where kijkt naar individuele rijen en having naar samengevatte groepen
	-- where -> group by -> having