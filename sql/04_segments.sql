-- Group episodes by how many of the three risk factors they have.
WITH seg AS (
    SELECT slow_pacing + heavy_dialogue + weak_hook AS risk_factors, drop_off, avg_watch_percentage
    FROM episodes
)
SELECT risk_factors,
       COUNT(*)                                                   AS episodes,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)         AS pct_of_episodes,
       SUM(drop_off)                                              AS drop_off_episodes,
       ROUND(100.0 * AVG(drop_off), 1)                            AS drop_off_pct,
       ROUND(100.0 * SUM(drop_off) / SUM(SUM(drop_off)) OVER (), 1) AS pct_of_all_drop_off,
       ROUND(AVG(avg_watch_percentage), 1)                        AS avg_watch_pct
FROM seg
GROUP BY risk_factors
ORDER BY risk_factors;
