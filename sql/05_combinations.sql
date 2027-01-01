-- Which combinations of risk factors are the most dangerous?
SELECT slow_pacing, heavy_dialogue, weak_hook,
       COUNT(*)                        AS episodes,
       SUM(drop_off)                   AS drop_off_episodes,
       ROUND(100.0 * AVG(drop_off), 1) AS drop_off_pct
FROM episodes
GROUP BY slow_pacing, heavy_dialogue, weak_hook
ORDER BY drop_off_pct DESC;
