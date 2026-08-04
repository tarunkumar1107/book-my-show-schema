-- Sample data, based on the PVR: Nexus (Forum) screen shared in the assignment

INSERT INTO THEATRE (Theatre_ID, Theatre_Name, Location, City) VALUES
(1, 'PVR: Nexus (Forum)', 'Koramangala', 'Bangalore');

INSERT INTO SCREEN (Screen_ID, Theatre_ID, Screen_Number, Sound_Type, Seating_Capacity) VALUES
(1, 1, '1', '4K Dolby Atmos', 180),
(2, 1, '2', 'Dolby 7.1', 150),
(3, 1, '3', 'Playhouse 4K', 200);

INSERT INTO MOVIE (Movie_ID, Title, Language, Genre, Certificate, Duration_Min) VALUES
(1, 'Dasara', 'Telugu', 'Drama', 'UA', 154),
(2, 'Kisi Ka Bhai Kisi Ka Jaan', 'Hindi', 'Action', 'UA', 155),
(3, 'Tu Jhoothi Main Makkaar', 'Hindi', 'Romance', 'UA', 155),
(4, 'Avatar: The Way of Water', 'English', 'Sci-Fi', 'UA', 192);

INSERT INTO SHOW (Movie_ID, Screen_ID, Show_Date, Show_Time, Format) VALUES
(1, 2, '2026-04-25', '12:15:00', '2D'),
(2, 1, '2026-04-25', '01:00:00', '2D'),
(2, 1, '2026-04-25', '04:10:00', '2D'),
(2, 2, '2026-04-25', '07:20:00', '2D'),
(2, 2, '2026-04-25', '10:30:00', '2D'),
(3, 2, '2026-04-25', '01:15:00', '2D'),
(4, 3, '2026-04-25', '01:20:00', '3D');