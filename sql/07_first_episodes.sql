-- What changes between episode 1 and the next episodes?
SELECT episode_number,
       COUNT(*)                            AS episodes,
       ROUND(100.0 * AVG(drop_off), 1)     AS drop_off_pct,
       ROUND(AVG(hook_strength), 2)        AS avg_hook,
       ROUND(AVG(avg_watch_percentage), 1) AS avg_watch_pct
FROM episodes
WHERE episode_number <= 10
GROUP BY episode_number
ORDER BY episode_number;
