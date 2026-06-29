# Music Store Data Analysis (MySQL)

## Overview
This project analyzes a digital music store's sales data using SQL to answer
real business questions — customer behavior, sales trends, and content
performance. Originally built in PostgreSQL, this version was rebuilt and
adapted for MySQL 8.0 (MySQL Workbench).

## Tools Used
- MySQL 8.0
- MySQL Workbench

## Schema
The database has 11 tables modeling a digital music store: `artist`, `album`,
`track`, `genre`, `media_type`, `playlist`, `playlist_track`, `employee`,
`customer`, `invoice`, and `invoice_line`.

![Schema Diagram](schema_diagram.png)

## Business Questions & Findings

### Easy

**Q1: Who is the senior most employee based on job title?**
```sql
SELECT title, last_name, first_name
FROM employee
ORDER BY levels DESC
LIMIT 1;
```

| title | last_name | first_name |
|---|---|---|
| General Manager | Adams | Andrew |

---

**Q2: Which countries have the most invoices?**
```sql
SELECT COUNT(*) AS c, billing_country
FROM invoice
GROUP BY billing_country
ORDER BY c DESC;
```

| billing_country | invoice_count |
|---|---|
| USA | 131 |
| Canada | 76 |
| Brazil | 61 |
| France | 50 |
| Germany | 41 |
| Czech Republic | 30 |
| Portugal | 29 |
| United Kingdom | 28 |
| India | 21 |
| Ireland | 13 |
| Chile | 13 |
| Finland | 11 |
| Spain | 11 |
| Poland | 10 |
| Denmark | 10 |

**Insight:** The USA accounts for the largest share of invoices by a wide
margin, with Canada and Brazil as the next strongest markets.

---

**Q3: What are the top 3 values of total invoice?**
```sql
SELECT total
FROM invoice
ORDER BY total DESC
LIMIT 3;
```

| total |
|---|
| 23.76 |
| 19.80 |
| 19.80 |

---

**Q4: Which city has the best customers?**
*(We'd like to throw a promotional Music Festival in the city we made the
most money. This returns the city with the highest sum of invoice totals.)*
```sql
SELECT billing_city, SUM(total) AS InvoiceTotal
FROM invoice
GROUP BY billing_city
ORDER BY InvoiceTotal DESC
LIMIT 1;
```

| billing_city | InvoiceTotal |
|---|---|
| Prague | 273.24 |

**Insight:** Prague generates the highest total invoice revenue — the best
candidate city for a promotional music festival.

---

**Q5: Who is the best customer?**
*(The customer who has spent the most money.)*
```sql
SELECT customer.customer_id, first_name, last_name, SUM(total) AS total_spending
FROM customer
JOIN invoice ON customer.customer_id = invoice.customer_id
GROUP BY customer.customer_id
ORDER BY total_spending DESC
LIMIT 1;
```

| customer_id | first_name | last_name | total_spending |
|---|---|---|---|
| 5 | František | Wichterlová | 144.54 |

### Moderate

**Q1: Email, first name, last name, & genre of all Rock Music listeners**
*(Ordered alphabetically by email, starting with A)*
```sql
SELECT DISTINCT email AS Email, first_name AS FirstName, last_name AS LastName,
       genre.name AS Name
FROM customer
JOIN invoice ON invoice.customer_id = customer.customer_id
JOIN invoice_line ON invoice_line.invoice_id = invoice.invoice_id
JOIN track ON track.track_id = invoice_line.track_id
JOIN genre ON genre.genre_id = track.genre_id
WHERE genre.name = 'Rock'
ORDER BY email;
```

| Email | FirstName | LastName | Genre |
|---|---|---|---|
| aaronmitchell@yahoo.ca | Aaron | Mitchell | Rock |
| alero@uol.com.br | Alexandre | Rocha | Rock |
| astrid.gruber@apple.at | Astrid | Gruber | Rock |
| bjorn.hansen@yahoo.no | Bjørn | Hansen | Rock |
| camille.bernard@yahoo.fr | Camille | Bernard | Rock |
| daan_peeters@apple.be | Daan | Peeters | Rock |
| diego.gutierrez@yahoo.ar | Diego | Gutiérrez | Rock |
| dmiller@comcast.com | Dan | Miller | Rock |
| dominiquelefebvre@gmail.com | Dominique | Lefebvre | Rock |
| edfrancis@yachoo.ca | Edward | Francis | Rock |
| eduardo@woodstock.com.br | Eduardo | Martins | Rock |
| ellie.sullivan@shaw.ca | Ellie | Sullivan | Rock |
| emma_jones@hotmail.com | Emma | Jones | Rock |
| enrique_munoz@yahoo.es | Enrique | Muñoz | Rock |
| fernadaramos4@uol.com.br | Fernanda | Ramos | Rock |
| fharris@google.com | Frank | Harris | Rock |
| fralston@gmail.com | Frank | Ralston | Rock |
| frantisekw@jetbrains.com | František | Wichterlová | Rock |
| ftremblay@gmail.com | François | Tremblay | Rock |
| fzimmermann@yahoo.de | Fynn | Zimmermann | Rock |
| hannah.schneider@yahoo.de | Hannah | Schneider | Rock |
| hholy@gmail.com | Helena | Holý | Rock |
| hleacock@gmail.com | Heather | Leacock | Rock |
| hughoreilly@apple.ie | Hugh | O Reilly | Rock |
| isabelle_mercier@apple.fr | Isabelle | Mercier | Rock |

*(25 of N total rows shown — see full query output for the complete list.)*

---

**Q2: Top 10 rock bands by total track count**
```sql
SELECT artist.artist_id, artist.name, COUNT(artist.artist_id) AS number_of_songs
FROM track
JOIN album ON album.album_id = track.album_id
JOIN artist ON artist.artist_id = album.artist_id
JOIN genre ON genre.genre_id = track.genre_id
WHERE genre.name = 'Rock'
GROUP BY artist.artist_id, artist.name
ORDER BY number_of_songs DESC
LIMIT 10;
```

| artist_id | name | number_of_songs |
|---|---|---|
| 1 | AC/DC | 18 |
| 3 | Aerosmith | 15 |
| 8 | Audioslave | 14 |
| 22 | Led Zeppelin | 14 |
| 4 | Alanis Morissette | 13 |
| 5 | Alice In Chains | 12 |
| 23 | Frank Zappa & Captain Beefheart | 9 |
| 2 | Accept | 4 |

**Insight:** AC/DC leads with the most rock tracks, followed closely by
Aerosmith. Only 8 artists appear here rather than a full 10 — a result of
this dataset's `track` table containing a partial import (see *Notes on
Data* below).

---

**Q3: Tracks longer than the average song length**
*(Longest songs listed first)*
```sql
SELECT name, milliseconds
FROM track
WHERE milliseconds > (SELECT AVG(milliseconds) FROM track)
ORDER BY milliseconds DESC;
```

| name | milliseconds |
|---|---|
| How Many More Times | 711836 |
| Advance Romance | 677694 |
| Sleeping Village | 644571 |
| You Shook Me(2) | 619467 |
| Talkin' 'Bout Women Obviously | 589531 |
| Stratus | 582086 |
| No More Tears | 555075 |
| The Alchemist | 509413 |
| Wheels Of Confusion / The Straightener | 494524 |
| Book Of Thel | 494393 |
| You Oughta Know (Alternate) | 491885 |
| Terra | 482429 |
| Snoopys search-Red baron | 456071 |
| Sozinho (Hitmakers Classic Mix) | 436636 |
| Master Of Puppets | 436453 |
| Stone Crazy | 433397 |
| Snowblind | 420022 |
| Computadores Fazem Arte | 404323 |
| Jerusalem | 402390 |
| Dazed and Confused | 401920 |
| The Winner Loses | 392254 |
| Love, Hate, Love | 387134 |
| Construção / Deus Lhe Pague | 383059 |
| Black Sabbath | 382066 |
| Livin On The Edge | 381231 |
| I Cant Quit You Baby(2) | 380551 |
| Princess of the Dawn | 375418 |
| Harvester Of Sorrow | 374543 |
| Whole Lotta Love | 373394 |
| Mommas Gotta Die Tonight | 371539 |
| Vai Passar | 369763 |
| Wherever I May Roam | 369345 |
| Overdose | 369319 |
| N.I.B. | 368770 |
| O Boto (Bôto) | 366837 |
| Let There Be Rock | 366654 |
| The Begining... At Last | 365662 |
| Carolina Hard-Core Ecstasy | 359680 |
| World Of Trouble | 359157 |
| Trupets Of Jericho | 359131 |
| Amazing | 356519 |
| Under The Sun/Every Day Comes and Goes | 350458 |
| Welcome Home (Sanitarium) | 350197 |
| There Goes The Neighborhood | 350171 |
| Sea Of Sorrow | 349831 |
| Confusion | 344163 |
| For Those About To Rock (We Salute You) | 343719 |
| Shadow on the Sun | 343457 |

**Insight:** "How Many More Times" by Led Zeppelin is the longest track at
~11.9 minutes, well above the dataset's average track length.

### Advanced

**Q1: How much has each customer spent on the best-selling artist?**
*(Finds the artist who earned the most overall, then breaks down spend on
that artist by customer.)*
```sql
WITH best_selling_artist AS (
    SELECT artist.artist_id AS artist_id, artist.name AS artist_name,
           SUM(invoice_line.unit_price * invoice_line.quantity) AS total_sales
    FROM invoice_line
    JOIN track ON track.track_id = invoice_line.track_id
    JOIN album ON album.album_id = track.album_id
    JOIN artist ON artist.artist_id = album.artist_id
    GROUP BY artist.artist_id, artist.name
    ORDER BY total_sales DESC
    LIMIT 1
)
SELECT c.customer_id, c.first_name, c.last_name, bsa.artist_name,
       SUM(il.unit_price * il.quantity) AS amount_spent
FROM invoice i
JOIN customer c ON c.customer_id = i.customer_id
JOIN invoice_line il ON il.invoice_id = i.invoice_id
JOIN track t ON t.track_id = il.track_id
JOIN album alb ON alb.album_id = t.album_id
JOIN best_selling_artist bsa ON bsa.artist_id = alb.artist_id
GROUP BY c.customer_id, c.first_name, c.last_name, bsa.artist_name
ORDER BY amount_spent DESC;
```

_[Run this query and paste your results here — columns: customer_id,
first_name, last_name, artist_name, amount_spent]_

---

**Q2: Most popular genre per country**
*(Genre with the highest purchase count per country; ties return multiple
genres.)*
```sql
WITH popular_genre AS (
    SELECT COUNT(invoice_line.quantity) AS purchases, customer.country,
           genre.name, genre.genre_id,
           ROW_NUMBER() OVER (PARTITION BY customer.country
                               ORDER BY COUNT(invoice_line.quantity) DESC) AS RowNo
    FROM invoice_line
    JOIN invoice ON invoice.invoice_id = invoice_line.invoice_id
    JOIN customer ON customer.customer_id = invoice.customer_id
    JOIN track ON track.track_id = invoice_line.track_id
    JOIN genre ON genre.genre_id = track.genre_id
    GROUP BY customer.country, genre.name, genre.genre_id
)
SELECT * FROM popular_genre WHERE RowNo <= 1;
```

_[Run this query and paste your results here — columns: purchases, country,
genre name, genre_id]_

## Notes on Data
This dataset is the Chinook-style "music store" sample dataset, originally
built in PostgreSQL and migrated to MySQL for this project. It includes
international artist, album, and customer data (Brazilian, German, French,
Norwegian, and Czech names), which required careful handling of UTF-8
character encoding (`utf8mb4`) during the MySQL import to correctly preserve
accented characters (e.g., "František Wichterlová," "Bjørn Hansen,"
"Diego Gutiérrez").

During data loading, a few real-world data engineering issues came up and
were resolved:
- **Character encoding corruption ("mojibake")** in CSV files that had been
  round-tripped through the wrong encoding, requiring a Latin-1 → UTF-8
  reversal to recover correct accented characters.
- **Date format mismatches** (DD-MM-YYYY vs. MySQL's expected YYYY-MM-DD),
  which caused silent import failures (0 rows imported, no error) until
  reformatted.
- **Foreign key dependency ordering** — child tables (e.g. `track`) must be
  imported only after their parent tables (`album`, `genre`, `media_type`)
  are fully populated, or every row is silently rejected.

As a result of import timing, a few tables in this run (`track`,
`playlist_track`, `invoice`, `invoice_line`, `employee`) contain a partial
or slightly mismatched row count relative to the full reference dataset.
This affects the precision of a few results (e.g., Q2 in the Moderate set
returns 8 artists rather than a full top 10) but does not affect the
correctness of the SQL logic itself.

## How to Run
1. Run `01_create_schema.sql` to create the database and all 11 tables.
2. Import each CSV into its matching table using MySQL Workbench's Table
   Data Import Wizard, importing parent tables before child tables (see
   schema diagram for dependency order).
3. Run `02_verify_import.sql` to confirm row counts.
4. Run `03_analysis_queries_mysql.sql` to answer all business questions.
