# I-Am-DB Project Report

## Contents
1. [Project overview](#1-project-title-team-members-and-project-overview)
2. [Dataset and preparation](#2-dataset-and-preparation)
3. [Tools and technologies](#3-tools-and-technologies)
4. [Database design](#4-database-design)
5. [Database implementation](#5-database-implementation)
6. [SQL operations and results](#6-sql-operations-and-results)
7. [Advanced features and integration](#7-advanced-features-and-integration)
8. [Testing and challenges](#8-testing-and-challenges)
9. [Changes, conclusions, and future work](#9-changes-from-proposal-conclusions-and-possible-future-improvements)
10. [Team contributions](#10-team-contributions)
11. [References](#11-references)

---

## 1. Project overview
**Team members:**
* Jonathan, GitHub: `RandumbGuy1`
* Mohammed Abdulmahdi, GitHub: `mohammedarts`

### The problem
* Finding movies can be pretty hard. 
* Movie data is scattered across various sources such as IMDb, Rotten tomatoes, etc.
* So you'd have to switch between various sites to get the necessary analytics to make decisions.

### Purpose
Centralize data across various datasets to answer users questions such as:
* Which movies score well on **both** IMDb and Tomatometer?
* Which directors on average make high rated films?
* Which studios have the best critic scores?

### Intended users
* The general audience that wants to make smarter movie decisions
* Movie enthusiasts who want to explore specific studios, directors, and actors

### Why?
We like movies, we don't like picking them. We saw a real problem to solve here, and alot
of work had to be done to merge this data into cleaned datasets and queries.

---

## 2. Dataset and preparation
### Sources
`rotten_tomatoes.csv`
* URL: https://www.kaggle.com/datasets/subhajournal/movie-rating/data
* License: https://creativecommons.org/licenses/by/4.0/
* File Format: CSV

| Field | Description |
|---|---|
| `movie_title` | Title of movie |
| `movie_info` | Information of movie |
| `critics_consensus` | Comments of critics |
| `rating` | Age certificate |
| `genre` | Comma-separated genres |
| `directors` | Director names |
| `writers` | Writer names |
| `cast` | Movie casting names |
| `in_theaters_date` | Theater release date  |
| `on_streaming_date` | Streaming release date |
| `runtime_in_minutes` | Length in minutes |
| `studio_name` | Sometimes multiple studios seperated by '/' |
| `tomatometer_status` | Rotten, Fresh, or Certified Fresh |
| `tomatometer_rating` | Critic score 0-100 |
| `tomatometer_count` | Number of critic reviews |
| `audience_rating` | Audience score 0-100 |
| `audience_count` | Number of audience ratings |

| movie_title | rating | directors | in_theaters_date | runtime | studio_name | tomatometer_rating | audience_count |
|---|---|---|---|---|---|---|---|
| Percy Jackson & the Olympians: The Lightning Thief | PG | Chris Columbus | 2010-02-12 | 83 | 20th Century Fox | 49 | 254287 |
| Please Give | R | Nicole Holofcener | 2010-04-30 | 90 | Sony Pictures Classics | 86 | 11567 |
| 10 | R | Blake Edwards | 1979-10-05 | 118 | Waner Bros. | 68 | 14670 |

---

`imdb_top_1000.csv`
* URL: https://www.kaggle.com/datasets/debanganghosh/imdb-dataset
* License: https://www.mit.edu/~amini/LICENSE.md
* File Format: CSV

| Field | Description |
|---|---|
| `Poster_Link` | Poster image URL |
| `Series_Title` | Movie title |
| `Released_Year` | Release year |
| `Certificate` | Age certificate |
| `Runtime` | Length in minutes |
| `Genre` | Comma-separated genres |
| `IMDB_Rating` | IMDb user rating 0.0-10.0 |
| `Overview` | Short summary |
| `Meta_score` | Metacritic score |
| `Director` | Director's name |
| `Star1` to `Star4`| 4 leading stars |
| `No_of_Votes` | Number of IMDb votes |
| `Gross` | Gross earnings |

| Series_Title | Released_Year | Certificate | Runtime | IMDB_Rating | Director | No_of_Votes | Gross |
|---|---|---|---|---:|---|---:|---|
| The Shawshank Redemption | 1994 | A | 142 min | 9.3 | Frank Darabont | 2343110 | 28,341,469 |
| The Godfather | 1972 | A | 175 min | 9.2 | Francis Ford Coppola | 1620367 | 134,966,411 |
| The Dark Knight | 2008 | UA | 152 min | 9 | Christopher Nolan | 2303232 | 534,858,444 |

---

`celebrity_data.csv`
* URL: https://www.kaggle.com/datasets/lakshayjain611/imdb-top100-celebrities-dataset
* License: https://opendatacommons.org/licenses/dbcl/1-0/
* File Format: CSV

| Field | Description |
|---|---|
| `Rank` | Rank out of 100 on IMDb |
| `Name` | Full name |
| `Date_of_birth` | Text formatted date |
| `height` | Text formatted height |
| `Role` | List formatted roles |
| `Awards` | Number of win and nomination totals |
| `Famous_for` | Movie celebrity is famous for |
| `Birth_place` | City and country |

| Rank | Name | Date_of_birth | height | Role |
|---:|---|---|---|---|
| 1 | Sofia Boutella | April 3, 1982 | 5′ 5″ (1.65 m) | ['Actress', 'Soundtrack'] |
| 2 | Ed Skrein | March 29, 1983 | 6′ 1″ (1.85 m) | ['Actor', 'Director', 'Writer'] |
| 3 | Barry Keoghan | October 18, 1992 | 5′ 8″ (1.73 m) | ['Actor'] |

---

### Cleaning
We wrote four pandas scripts in [`automations/`](automations/). They all use the `pandas` library to import the csv's into dataframes to perform custom table operations on them.
* They require the datasets to be imported into `raw_datasets/` with the following names
* They can be run in any order
* Copies the raw data and cleans it, sending it to `final_datasets/`.
* All cleaning procedures strip any doubble quotes  and write the output using the `cp1252` encoding, as that's the only encoding that would succesfully import through the "import wizard".

[`clean_celebrities.py`](automations/clean_celebrities.py)
* Creates `celebrity_data_final.csv`
* Adds the `gender` column derived from the `Role` list where Actress means Female and Actor means Male. 
* Converts birth dates into `YYYY-MM-DD` format: `October 18, 1992` -> `1992-10-18`
* Converts height text to only include the meters decimal: `5′ 5″ (1.65 m)` -> `1.65`

[`clean_imdb.py`](automations/clean_imdb.py)
* Creates `imdb_top_1000_final.csv`
* Adds an auto incremented `imdb_id` column for imdb rating rows
* Fixed *Apollo 13* row as its release year was listed as `PG`, changed to `1995`
* Strips `min` from runtimes text: `195 min` -> `195`
* Removes commas from `Gross` `28,341,469` -> `28341469`

---

**Why add an auto incremented id column here?**
Let's say there was no `imdb_id` column here, to map `Movie` to `IMDb_Metrics` we would need to join `Movie` onto `imdb_top_1000_final` by `title`, and then join onto `IMDb_Metrics` by... what exactly? 

We cannot join directly from `Movie` to `IMDb_Metrics` because there is no column to effectively join on, we have to join through `imdb_top_1000_final` since that's the only table with columns from `IMDb_Metrics`.

With `imdb_id` already on `imdb_top_1000_final`, we can easily map a movie title and release date to its corresponding `imdb_id`.

For handling Rotten Tomatoes
* Insert into `Movie` from `rotten_tomatoes_final`
* Insert into `IMDb_Metrics` from `imdb_top_1000_final`, `id` will come from `imdb_id`
* Join `Movie` on `imdb_top_1000_final` and update the movie's `IMDBId` accordingly

For handling IMDb
* Insert into `Movie` from `imdb_top_1000_final`, `IMDBId` will come from `imdb_id`
* Insert into `IMDb_Metrics` from `imdb_top_1000_final`, `id` will come from `imdb_id` which already matches what's in `Movie`
* No further joining work needs to be done

---

[`clean_rotten_tomatoes.py`](automations/clean_rotten_tomatoes.py)
* Creates `rotten_tomatoes_final.csv`
* Adds an auto incremented `tm_id` column
* Dropped `directors`, `writers`, `cast`, and `movie_info` columns as they are uneeded and bloat the file size.
* Splits multiple studios into one row per studio: `studio/studio` -> `studio` `studio`
* Strips leading and trailing whitespace, as well as trailing periods, from each `studio_name` after the split: `Waner Bros.` -> `Waner Bros`
* Adds a `studio_country`, mapping `studio_name` to countries using regex
* Converts theater dates from `YYYY-MM-DD` to `YYYY` format and renames the col to `release_year`
* Some rows had `PG-13)` as the certificate, so we strip `)` from certificates

---

**Why add an auto incremented id column here?**
Similar story as with `imdb_id`. With one addition:

To split the entries with multiple studios celebrated by `/`, first we converted `studio_name` entries like `studio/studio` into a list `[studio, studio]`. Then we performed `df.explode` on `studio_name` where each element in the list would get its own row with all other columns duplicated. So to ensure these essentially duplicated columns were still tied to the same tomato meter metric, we added a `tm_id` column before exploding, so duplicate rows had the same `tm_id`.

**Why convert theater dates to `YYYY`**
The IMDb dataset only has`Released_Year`. Since we match Rotten Tomatoes movies to IMDb movies by title and release year, we reduce the theater date to just the year so the two columns are directly comparable.

**Whats the JSON for?**
We built [`studio_country_map.json`](automations/studio_country_map.json) and import it into `clean_rotten_tomatoes.py`. This is just to keep the long dictionary outside of the python script itself. We use all lowercase names with no accents and simple names to make name matching as easy as possible.

**Why regex to match studio names to countries?**
First we load the JSON and convert every studio name key into a regex pattern, which is just the key surrounded by `\b`
What this allows for is a studio name such as `bbc news` to match against the key `bbc` but not for example `bbc` to match `chubbco`. `\b` stands for "Word break" and requires a matching substring to be an entire word itself, not just a part of a full name that could be an entirely different name.

---

[`create_rt_credits.py`](automations/create_rt_credits.py) 
* Creates `rotten_tomatoes_credits.csv` a brand new csv derived from `rotten_tomatoes.csv` 
* Has a `name` column where the `directors` and `writers` lists from the original csv get converted into one row per person
* Has a `tm_id` column so each person gets mapped to a movie they worked on
* has a  `is_director` column so each person has atleast a vague label of how they contributed to the movie
* We also keeps suffixes like `Jr.` attached to each name
* Strips leading and trailing whitespace from each `name` after splitting the `directors` and `writers` lists on commas, and skips any entries that are empty

**Why a seperate table?**
If we were to run explode again on the director and writers columns, then the cleaned CSV would be ginormous, that would be 3 explosion operations stacked on top of eachother (studio_name, directors, writers), growing the row count to something we don't even want to think about.

### Imported data
TODO: Jonathan, Add Screenshots

---

## 3. Tools and technologies
| Tool | Version | Used for |
|---|---|---|
| MySQL Community Server | 8.0 | Database server |
| MySQL Workbench | 8.0 CE | Schema work, CSV import, running SQL |
| Python | 3.14 | Cleaning scripts |
| pandas | 3.1.1 | Modifying CSVs as dataframes |
| Python standard library | `ast`, `json`, `re`, `unicodedata`, `pathlib` | Parsing list text, studio matching, accent removal, paths |
| Java | [TODO: Mohammed fill here] | Frontend application |
| Java Swing | [TODO: Mohammed fill here] | Frontend application library |
| Git and GitHub | | Version control |
| Kaggle | N/A | Datasets source |
| Visual Studio Code | N/A | IDE |

---

## 4. Database design
### Entities and attributes
| Entity | Attributes | Primary key |
|---|---|---|
| `Movie` | id, title, releaseYear, certificate, runtime, genre, overview, gross, IMDBId, tmId | `id` |
| `Studio` | id, name, country | `id` |
| `Celebrity` | id, celebrity_rank, full_name, gender, date_of_birth, height | `id` |
| `IMDb_Metrics` | id, rating, numVotes, metaScore | `id` |
| `Tomato_Meter_Metrics` | id, rating, ratingCount, reviewCount | `id` |
| `workedOn` | movieId, studioId | (movieId, studioId) |
| `credits` | movieId, celebrityId, isDirector | (movieId, celebrityId) |

### ER diagram
TODO: Jonathan, Add Screenshots

### Relationships
| Relationship | Type | Why |
|---|---|---|
| Movie to IMDb_Metrics | Optional 1:1 | Movies should only have one imdb stat entry or none. |
| Movie to Tomato_Meter_Metrics | Optional 1:1 | Movies should only have one tomato meter stat entry or none. |
| Movie to Studio | Optional n:m | Many movies could be made by many or zero studios (some movies are made independent from a studio entity) |
| Movie to Celebrity | Optional n:m | Many movies may have zero or many celebrities who've worked on it |

### Important design choices
* `IMDb_Metrics` and `Tomato_Meter_Metrics` are their own seperate tables for metrics. We decided to do this to lean down the `Movie` table, as well as not force every movie to be required to have metric data for both of these. Not every movie from our datasets will have imdb or tomato meter metrics, so to have those attributes in the first place should be optional.
* We `JOIN` across sources using **title** plus **release year**. There's no shared key, so this is the best natural match available. Unfortunately we cannot always account for slight variances in movie spellings, or release years that might be off by 1 or just plain incorrect.

---

## 5. Database implementation
### Table definitions and constraints
**Studio**
| Column | Type | Constraints |
|---|---|---|
| id | INT | PK, AUTO_INCREMENT |
| name | VARCHAR(255) | NOT NULL |
| country | VARCHAR(100) | |

**Celebrity**
| Column | Type | Constraints |
|---|---|---|
| id | INT | PK, AUTO_INCREMENT |
| celebrity_rank | INT | |
| full_name | VARCHAR(255) | NOT NULL |
| gender | VARCHAR(20) | |
| date_of_birth | DATE | |
| height | DECIMAL(5,2) | |

**IMDb_Metrics**
| Column | Type | Constraints |
|---|---|---|
| id | INT | PK |
| rating | DECIMAL(3,1) | |
| numVotes | INT | |
| metaScore | INT | |

**Tomato_Meter_Metrics**
| Column | Type | Constraints |
|---|---|---|
| id | INT | PK |
| rating | INT | |
| ratingCount | INT | |
| reviewCount | INT | |

**Movie**
| Column | Type | Constraints |
|---|---|---|
| id | INT | PK, AUTO_INCREMENT |
| title | VARCHAR(255) | NOT NULL |
| releaseYear | INT | |
| certificate | VARCHAR(10) | |
| runtime | INT | |
| genre | VARCHAR(150) | |
| overview | VARCHAR(2500) | |
| gross | DECIMAL(15,2) | |
| IMDBId | INT | UNIQUE, FK -> IMDb_Metrics(id) |
| tmId | INT | UNIQUE, FK -> Tomato_Meter_Metrics(id) |

**workedOn**
| Column | Type | Constraints |
|---|---|---|
| movieId | INT | PK, NOT NULL, FK -> Movie(id) |
| studioId | INT | PK, NOT NULL, FK -> Studio(id) |

**credits**
| Column | Type | Constraints |
|---|---|---|
| movieId | INT | PK, NOT NULL, FK -> Movie(id) |
| celebrityId | INT | PK, NOT NULL, FK -> Celebrity(id) |
| isDirector | BOOLEAN | DEFAULT FALSE |

TODO: Jonathan, Add Screenshots of schema tree

### How the dataset was loaded
1. Run the four cleaning scripts from the project root.
2. Run `schema/initial-schema.sql` to load the initial schema.
3. Import the four cleaned CSVs into `iam_db` with the Workbench Table Data Import Wizard into staging tables
4. Run [`migrations/set_blank_to_null.sql`](migrations/set_blank_to_null.sql) to turn empty strings into `NULL` so they can be cleanly converted into attribute types other than text.
5. Run [`migrations/load_tables.sql`](migrations/load_tables.sql) to move data from the staging tables into the final schema.

`load_tables.sql`:
TODO: Explain in detail how each entity is inserted, how we decided to match, join, etc.

### Sample records
TODO: Jonathan, Add Screenshots of sample records

---

## 6. SQL operations and results
TODO: Mohammed

---

## 7. Advanced features and integration
TODO: Mohammed

---

## 8. Testing and challenges
### Tests
TODO: Mohammed

### Problems we solved
TODO: Jonathan

### Limitations
Some movies won't be able to have a studio by nature of insufficient datasets

TODO: Jonathan

---

## 9. Changes, conclusions, and future work
### Conclusions
TODO: Jonathan and Mohammed

### Changes from the Proposal
We didn't anticipate using python to clean the databases initially, however with prior python experience, this proved the cleanest method. We were already forced to do so to add the `studio_country` column, so we figured we should carry out the rest of the cleaning here as well so importing into work bench remains as smooth as possible.

The initial `Movie` schema from the proposal had a `directorId` and `studioId` those aren't necessarry with our `credits` and `workedOn` tables already describing the relationship, so those 2 columns were removed.

The initial `credits` schema had a `role` attribute for celebrities, that would prove too difficult to parse cleanly since in many cases we would need to append roles based on which column a celebrity name appears in, wether they appear in the directors column of a specific movie, or a writers column, etc. Then we would need to standardize the naming conventions, we felt it was best to simplify it to an `isDirector` column.

### Future improvements
1. Switch the whole pipeline to UTF-8
2. Script the import with `LOAD DATA` so the setup no longer depends on the "import wizard"
3. Improve movie matching as we still rely on title and release year lining up between different datasets
4. Have a more descriptive column than `isDirector` that separates director, writer, and actor

---

## 10. Team contributions

| Member | Contributions |
|---|---|
| Jonathan | Repository setup and setup instructions, initial schema design and later cleanup (removing the redundant foreign keys from `Movie`), all four python cleaning scripts (including `create_rt_credits.py`, which produces the Rotten Tomatoes credits CSV), studio country map json, the setting blank entries to null script, and the loading tables script (including the final `workedOn` and `credits` loading) |
| Mohammed Abdulmahdi | First draft of the `workedOn` and `credits` inserts, indexes, queries, view, stored procedure, grants, database user accounts, and Java application frontend |
| Both | This report, the final slideshow, and testing |

---

## 11. References

**Datasets**
* Cyber Cop. (2024). *Rotten Tomatoes dataset* [Data set]. Kaggle. https://www.kaggle.com/datasets/subhajournal/movie-rating
* Ghosh, D. (2026). *IMDb movies dataset* [Data set]. Kaggle. https://www.kaggle.com/datasets/debanganghosh/imdb-dataset
* Jain, L. (2023). *IMDb celebrities dataset* [Data set]. Kaggle. https://www.kaggle.com/datasets/lakshayjain611/imdb-top100-celebrities-dataset

**Software**
* Oracle. (n.d.-a). *Java* [Computer software]. https://www.oracle.com/java/
* Oracle. (n.d.-b). *MySQL Community Server* (Version 8.0) [Computer software]. https://dev.mysql.com/downloads/mysql/
* Oracle. (n.d.-c). *MySQL Workbench* (Version 8.0 CE) [Computer software]. https://dev.mysql.com/downloads/workbench/
* Python Software Foundation. (n.d.). *Python* (Version 3.14) [Computer software]. https://www.python.org/
* The pandas development team. (n.d.). *pandas* (Version 3.1.1) [Computer software]. Zenodo. https://doi.org/10.5281/zenodo.3509134

**Documentation and websites consulted in the code**
* GeeksforGeeks. (n.d.-a). *How to remove string accents using Python 3*. https://www.geeksforgeeks.org/python/how-to-remove-string-accents-using-python-3/
* GeeksforGeeks. (n.d.-b). *Python pandas DataFrame*. https://www.geeksforgeeks.org/pandas/python-pandas-dataframe/
* GeeksforGeeks. (n.d.-c). *Python regex*. https://www.geeksforgeeks.org/python/python-regex/
* *How to convert string representation of list to a list*. (n.d.). Stack Overflow. Retrieved December 5, 2026, from https://stackoverflow.com/questions/1894269/how-to-convert-string-representation-of-list-to-a-list
* Oracle. (n.d.-d). *Creating a GUI with Swing*. The Java Tutorials. https://docs.oracle.com/javase/tutorial/uiswing/
* Python Software Foundation. (n.d.). *datetime: Basic date and time types* (strftime and strptime behavior). Python documentation. https://docs.python.org/3/library/datetime.html#strftime-and-strptime-behavior
* The pandas development team. (n.d.-a). *pandas.DataFrame.explode*. pandas documentation. https://pandas.pydata.org/pandas-docs/stable/reference/api/pandas.DataFrame.explode.html
* The pandas development team. (n.d.-b). *pandas.to_datetime*. pandas documentation. https://pandas.pydata.org/pandas-docs/stable/reference/api/pandas.to_datetime.html
* TutorialsPoint. (n.d.). *Python re.escape() method*. https://www.tutorialspoint.com/python/python_re_escape_method.htm
