-- Drama looks worst. Is it the genre, or is it the pacing?
-- The last column compares genres only on episodes with the same pacing score (4).
SELECT genre,
       COUNT(*)                                                             AS episodes,
       ROUND(100.0 * AVG(drop_off), 1)                                      AS drop_off_pct,
       ROUND(100.0 * AVG(slow_pacing), 1)                                   AS slow_pacing_pct,
       ROUND(100.0 * AVG(CASE WHEN pacing_score = 4 THEN drop_off END), 1)  AS drop_off_pct_at_pacing_4
FROM episodes
GROUP BY genre
HAVING COUNT(*) >= 500
ORDER BY drop_off_pct DESC;
