CREATE VIEW top100Movies AS
SELECT m.title, m.release_year, m.genre, m.gross, i.rating, i.numVotes
FROM Movies AS m
LEFT JOIN IMDb_Metrics AS i
ON m.id = i.id
ORDER BY i.rating
LIMIT 100;
