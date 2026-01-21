# BookMyShow Database Assignment Solution

## Part 1: Entities, Attributes, and Table Structure

Based on the requirements, we need to handle Movies, Theatres, and Shows. To ensure the database is scalable and normalized, we will identify the following entities:

1.  **Movies**: Represents the films available.
2.  **Cities**: Locations where theatres are present (good for normalization).
3.  **Theatres**: The physical locations where movies are shown.
4.  **Screens**: Specific halls within a theatre (since a theatre can show multiple movies at once).
5.  **Shows**: A specific instance of a movie playing at a specific screen and time.

### Entity Relationship Diagram (Conceptual)
*   A **City** has many **Theatres**.
*   A **Theatre** has many **Screens**.
*   A **Movie** can have many **Shows**.
*   A **Screen** has many **Shows**.

### Normalization Check
*   **1NF (First Normal Form)**: All attributes are atomic (no list of show times in a single cell). Each row is unique.
*   **2NF (Second Normal Form)**: All non-key attributes are fully dependent on the primary key. We broke down `Shows` so it refers to `screen_id` and `movie_id` rather than composite keys that might mix contexts.
*   **3NF (Third Normal Form)**: No transitive dependencies. For example, `City Name` is moved to a `Cities` table referenced by `city_id` in `Theatres`, rather than storing `City Name` and `State` directly in the `Theatres` table.
*   **BCNF (Boyce-Codd Normal Form)**: Our tables are simple enough that 3NF effectively covers BCNF here. Every determinant is a candidate key.

---

## SQL Queries: DDL (Create Tables)

```sql
-- 1. Cities Table
CREATE TABLE Cities (
    city_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    state VARCHAR(100) NOT NULL
);

-- 2. Theatres Table
CREATE TABLE Theatres (
    theatre_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    address VARCHAR(255),
    city_id INT,
    FOREIGN KEY (city_id) REFERENCES Cities(city_id)
);

-- 3. Movies Table
CREATE TABLE Movies (
    movie_id INT PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    language VARCHAR(50),
    genre VARCHAR(50),
    duration_minutes INT -- Storing duration to calculate end times if needed
);

-- 4. Screens Table
-- Each theatre can have multiple screens (Screen 1, Screen 2, etc.)
CREATE TABLE Screens (
    screen_id INT PRIMARY KEY,
    theatre_id INT,
    name VARCHAR(50) NOT NULL, -- e.g., "Screen 1", "Audi 2", "IMAX Screen"
    capacity INT,
    FOREIGN KEY (theatre_id) REFERENCES Theatres(theatre_id)
);

-- 5. Shows Table
-- The core transactional table connecting movies, screens, and time.
CREATE TABLE Shows (
    show_id INT PRIMARY KEY,
    movie_id INT,
    screen_id INT,
    show_date DATE NOT NULL,
    start_time TIME NOT NULL,
    FOREIGN KEY (movie_id) REFERENCES Movies(movie_id),
    FOREIGN KEY (screen_id) REFERENCES Screens(screen_id)
);
```

---

## Sample Data Entry

-- Inserting Cities
INSERT INTO Cities (city_id, name, state) VALUES 
(1, 'Hyderabad', 'Telangana');

-- Inserting Theatres
INSERT INTO Theatres (theatre_id, name, address, city_id) VALUES 
(1, 'PVR: Nexus', 'Kukatpally, Hyderabad', 1);

-- Inserting Movies
INSERT INTO Movies (movie_id, title, language, genre, duration_minutes) VALUES 
(1, 'Dasara', 'Telugu', 'Action/Drama', 156),
(2, 'Kisi Ka Bhai Kisi Ki Jaan', 'Hindi', 'Action/Comedy', 145),
(3, 'Tu Jhoothi Main Makkaar', 'Hindi', 'Rom-Com', 164),
(4, 'Avatar: The Way of Water', 'English', 'Sci-Fi/Adventure', 192);

-- Inserting Screens
INSERT INTO Screens (screen_id, theatre_id, name, capacity) VALUES 
(1, 1, 'Screen 1', 200),
(2, 1, 'Screen 2', 250),
(3, 1, 'Screen 3', 150),
(4, 1, 'Screen 4', 300);

-- Inserting Shows (For April 25th)
INSERT INTO Shows (show_id, movie_id, screen_id, show_date, start_time) VALUES 
(1, 1, 1, '2023-04-25', '12:15:00'), -- Dasara
(2, 2, 2, '2023-04-25', '13:00:00'), -- KKBKKJ
(3, 2, 2, '2023-04-25', '16:10:00'), -- KKBKKJ
(4, 2, 3, '2023-04-25', '18:20:00'), -- KKBKKJ
(5, 2, 2, '2023-04-25', '19:20:00'), -- KKBKKJ
(6, 2, 2, '2023-04-25', '22:30:00'), -- KKBKKJ
(7, 3, 3, '2023-04-25', '13:15:00'), -- TJMM
(8, 4, 4, '2023-04-25', '13:20:00'); -- Avatar
```

---

## Part 2: Query for Listing Shows

**Requirement**: Write a query to list down all the shows on a given date at a given theatre along with their respective show timings.

**Logic**:
1.  Join `Shows` with `Movies` to get the movie name.
2.  Join `Shows` with `Screens` to ensure we are filtering by the correct screen's theatre.
3.  Filter by `theatre_id` (or name) and `show_date`.

```sql
-- Variables: Theatre ID = 1 ('PVR: Nexus'), Date = '2023-04-25'

SELECT 
    M.title AS Movie_Name,
    M.language,
    FORMAT(S.start_time, 'hh:mm tt') AS Show_Time,
    SC.name AS Screen_Name
FROM 
    Shows S
JOIN 
    Movies M ON S.movie_id = M.movie_id
JOIN 
    Screens SC ON S.screen_id = SC.screen_id
WHERE 
    SC.theatre_id = 1
    AND S.show_date = '2023-04-25'
ORDER BY 
    M.title, S.start_time;
