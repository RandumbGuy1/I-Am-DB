SELECT full_name, celebrity_rank
FROM Celebrity
ORDER BY celebrity_rank;

SELECT m.title, m.releaseYear, i.rating
FROM Movie AS m
INNER JOIN IMDb_Metrics AS i
ON i.id = m.id
WHERE i.rating >= 7.0;

SELECT s.name, s.country, s.id, m.title
FROM Studio AS s
LEFT JOIN Movie AS m
ON s.id = m.studioID
ORDER BY s.name DESC;

SELECT i.rating, i.numVotes
FROM IMDb_Metrics AS i
WHERE i.numVotes > 500000 AND i.rating >= 6.4;

SELECT t.rating, t.reviewCount, s.name, s.country
FROM Tomato_Meter_Metrics AS t
LEFT JOIN workedOn AS w
ON t.id = w.movieID
INNER JOIN Studio AS s
ON s.id = w.studioID
WHERE t.rating > 87
ORDER BY t.rating;
