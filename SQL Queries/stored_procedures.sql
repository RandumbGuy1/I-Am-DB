
DELIMITER //
CREATE PROCEDURE getAverageMovieRating()
BEGIN
    SELECT i.id, i.rating, t.rating, m.title, ((i.rating * 10) + t.rating / 2) AS average_rating
    FROM IMDb_Metrics AS i
    INNER JOIN Tomato_Meter_Metrics AS t
    ON i.id = t.id
    INNER JOIN Movie AS m
    ON m.id = i.id;
END //
DELIMITER ;