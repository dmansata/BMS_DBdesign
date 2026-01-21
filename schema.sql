-- BookMyShow Database Schema and Queries

-- ==========================================
-- Part 1: Table Creation (DDL)
-- ==========================================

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
    duration_minutes INT
);

-- 4. Screens Table
CREATE TABLE Screens (
    screen_id INT PRIMARY KEY,
    theatre_id INT,
    name VARCHAR(50) NOT NULL,
    capacity INT,
    FOREIGN KEY (theatre_id) REFERENCES Theatres(theatre_id)
);

-- 5. Shows Table
CREATE TABLE Shows (
    show_id INT PRIMARY KEY,
    movie_id INT,
    screen_id INT,
    show_date DATE NOT NULL,
    start_time TIME NOT NULL,
    FOREIGN KEY (movie_id) REFERENCES Movies(movie_id),
    FOREIGN KEY (screen_id) REFERENCES Screens(screen_id)
);

-- ==========================================
-- Part 1 (cont.): Sample Data (DML)
-- ==========================================

-- ==========================================
-- Part 1 (cont.): Sample Data (DML)
-- Data derived from the provided UI screenshot
-- Date: Tuesday, 25 April (Assuming 2023 based on movie releases)
-- Theatre: PVR: Nexus
-- ==========================================

INSERT INTO Cities (city_id, name, state) VALUES 
(1, 'Hyderabad', 'Telangana'); -- Assuming location based on movie selection (Dasara/Telugu)

INSERT INTO Theatres (theatre_id, name, address, city_id) VALUES 
(1, 'PVR: Nexus', 'Kukatpally, Hyderabad', 1);

INSERT INTO Movies (movie_id, title, language, genre, duration_minutes) VALUES 
(1, 'Dasara', 'Telugu', 'Action/Drama', 156),
(2, 'Kisi Ka Bhai Kisi Ki Jaan', 'Hindi', 'Action/Comedy', 145),
(3, 'Tu Jhoothi Main Makkaar', 'Hindi', 'Rom-Com', 164),
(4, 'Avatar: The Way of Water', 'English', 'Sci-Fi/Adventure', 192);

-- Creating multiple screens to accommodate overlapping shows
INSERT INTO Screens (screen_id, theatre_id, name, capacity) VALUES 
(1, 1, 'Screen 1', 200),
(2, 1, 'Screen 2', 250),
(3, 1, 'Screen 3', 150),
(4, 1, 'Screen 4', 300);

-- Inserting Shows for 25th April
-- Format: (show_id, movie_id, screen_id, show_date, start_time)

-- 1. Dasara (12:15 PM)
INSERT INTO Shows VALUES (1, 1, 1, '2023-04-25', '12:15:00');

-- 2. Kisi Ka Bhai Kisi Ki Jaan (Multiple timings: 01:00 PM, 04:10 PM, 06:20 PM, 07:20 PM, 10:30 PM)
-- Distributing across screens to allow valid scheduling
INSERT INTO Shows VALUES (2, 2, 2, '2023-04-25', '13:00:00');
INSERT INTO Shows VALUES (3, 2, 2, '2023-04-25', '16:10:00');
INSERT INTO Shows VALUES (4, 2, 3, '2023-04-25', '18:20:00'); -- Overlaps, put on Screen 3
INSERT INTO Shows VALUES (5, 2, 2, '2023-04-25', '19:20:00');
INSERT INTO Shows VALUES (6, 2, 2, '2023-04-25', '22:30:00');

-- 3. Tu Jhoothi Main Makkaar (01:15 PM)
INSERT INTO Shows VALUES (7, 3, 3, '2023-04-25', '13:15:00');

-- 4. Avatar: The Way of Water (01:20 PM)
INSERT INTO Shows VALUES (8, 4, 4, '2023-04-25', '13:20:00');

-- ==========================================
-- Part 2: Query for Listing Shows
-- "List down all the shows on a given date at a given theatre"
-- ==========================================

-- Variables: Theatre ID = 1 ('PVR: Nexus'), Date = '2023-04-25'

SELECT 
    M.title AS Movie_Name,
    M.language,
    -- Formatting time to AM/PM format for readability matching the UI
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
