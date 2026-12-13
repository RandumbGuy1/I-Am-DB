CREATE VIEW top100Movies AS
SELECT m.title, m.releaseYear, m.genre, m.gross, i.rating, i.numVotes
FROM Movie AS m
LEFT JOIN IMDb_Metrics AS i
ON m.id = i.id
ORDER BY i.rating
LIMIT 100;
