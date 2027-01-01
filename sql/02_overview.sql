-- How big is the problem?
SELECT COUNT(*)                              AS episodes,
       COUNT(DISTINCT show_id)               AS shows,
       SUM(drop_off)                         AS drop_off_episodes,
       ROUND(100.0 * AVG(drop_off), 1)       AS drop_off_pct,
       ROUND(AVG(avg_watch_percentage), 1)   AS avg_watch_pct
FROM episodes;
