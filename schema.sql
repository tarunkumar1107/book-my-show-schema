-- BookMyShow theatre & shows schema
-- Normalized to 1NF / 2NF / 3NF / BCNF (see README.md for the derivation)

CREATE TABLE THEATRE (
    Theatre_ID   INT PRIMARY KEY AUTO_INCREMENT,
    Theatre_Name VARCHAR(100) NOT NULL,
    Location     VARCHAR(150),
    City         VARCHAR(50) NOT NULL
);

CREATE TABLE SCREEN (
    Screen_ID        INT PRIMARY KEY AUTO_INCREMENT,
    Theatre_ID       INT NOT NULL,
    Screen_Number    VARCHAR(10) NOT NULL,
    Sound_Type       VARCHAR(50) NOT NULL,      -- e.g. '4K Dolby Atmos', 'Dolby 7.1', 'Playhouse 4K'
    Seating_Capacity INT,
    FOREIGN KEY (Theatre_ID) REFERENCES THEATRE(Theatre_ID),
    UNIQUE (Theatre_ID, Screen_Number)
);

CREATE TABLE MOVIE (
    Movie_ID     INT PRIMARY KEY AUTO_INCREMENT,
    Title        VARCHAR(150) NOT NULL,
    Language     VARCHAR(50) NOT NULL,
    Genre        VARCHAR(50),
    Certificate  VARCHAR(10),                   -- 'U', 'UA', 'A'
    Duration_Min INT
);

CREATE TABLE SHOW (
    Show_ID    INT PRIMARY KEY AUTO_INCREMENT,
    Movie_ID   INT NOT NULL,
    Screen_ID  INT NOT NULL,
    Show_Date  DATE NOT NULL,
    Show_Time  TIME NOT NULL,
    Format     VARCHAR(10) NOT NULL,             -- '2D' or '3D'
    FOREIGN KEY (Movie_ID)  REFERENCES MOVIE(Movie_ID),
    FOREIGN KEY (Screen_ID) REFERENCES SCREEN(Screen_ID),
    UNIQUE (Screen_ID, Show_Date, Show_Time)      -- a screen can't run two shows at once
);