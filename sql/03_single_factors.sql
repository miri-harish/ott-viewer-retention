-- Which content choice goes with more drop-off, looking at one factor at a time?
SELECT 'Slow pacing (score 3-4)' AS factor,
       ROUND(100.0 * AVG(CASE WHEN slow_pacing = 1 THEN drop_off END), 1)    AS drop_pct_with,
       ROUND(100.0 * AVG(CASE WHEN slow_pacing = 0 THEN drop_off END), 1)    AS drop_pct_without,
       SUM(slow_pacing) AS episodes_with
FROM episodes
UNION ALL
SELECT 'Heavy dialogue (high)',
       ROUND(100.0 * AVG(CASE WHEN heavy_dialogue = 1 THEN drop_off END), 1),
       ROUND(100.0 * AVG(CASE WHEN heavy_dialogue = 0 THEN drop_off END), 1),
       SUM(heavy_dialogue)
FROM episodes
UNION ALL
SELECT 'Weak hook (score 3-4)',
       ROUND(100.0 * AVG(CASE WHEN weak_hook = 1 THEN drop_off END), 1),
       ROUND(100.0 * AVG(CASE WHEN weak_hook = 0 THEN drop_off END), 1),
       SUM(weak_hook)
FROM episodes
ORDER BY drop_pct_with DESC;
