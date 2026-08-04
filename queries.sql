-- P2: List all shows on a given date at a given theatre, with show timings

SELECT
    t.Theatre_Name,
    m.Title        AS Movie_Title,
    m.Language,
    m.Certificate,
    s.Format,
    sc.Sound_Type,
    s.Show_Time
FROM SHOW s
JOIN MOVIE  m  ON s.Movie_ID  = m.Movie_ID
JOIN SCREEN sc ON s.Screen_ID = sc.Screen_ID
JOIN THEATRE t ON sc.Theatre_ID = t.Theatre_ID
WHERE t.Theatre_Name = 'PVR: Nexus (Forum)'
  AND s.Show_Date = '2026-04-25'
ORDER BY m.Title, s.Show_Time;