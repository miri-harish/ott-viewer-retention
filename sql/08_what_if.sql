-- If we could fix only one thing in the high-risk episodes (2 or 3 risk factors), which one helps most?
-- Method: change one factor by one step, then look up the average drop-off of
-- existing episodes that already have that combination. No model is used.
-- Scores of 8 or more are left as they are, because almost no episodes score higher.
WITH rates AS (
    SELECT pacing_score, hook_strength, dialogue_density, AVG(drop_off) AS rate
    FROM episodes
    GROUP BY pacing_score, hook_strength, dialogue_density
),
risky AS (
    SELECT * FROM episodes WHERE slow_pacing + heavy_dialogue + weak_hook >= 2
),
plans AS (
    SELECT 'Today' AS plan, pacing_score AS p, hook_strength AS h, dialogue_density AS d FROM risky
    UNION ALL
    SELECT 'Pacing one point faster', CASE WHEN pacing_score < 8 THEN pacing_score + 1 ELSE pacing_score END, hook_strength, dialogue_density FROM risky
    UNION ALL
    SELECT 'Hook one point stronger', pacing_score, CASE WHEN hook_strength < 8 THEN hook_strength + 1 ELSE hook_strength END, dialogue_density FROM risky
    UNION ALL
    SELECT 'Dialogue high to medium', pacing_score, hook_strength,
           CASE WHEN dialogue_density = 'high' THEN 'medium' ELSE dialogue_density END FROM risky
)
SELECT plan,
       COUNT(*)                        AS high_risk_episodes,
       COUNT(r.rate)                   AS episodes_matched,
       ROUND(100.0 * AVG(r.rate), 1)   AS expected_drop_off_pct
FROM plans
LEFT JOIN rates r ON r.pacing_score = p AND r.hook_strength = h AND r.dialogue_density = d
GROUP BY plan
ORDER BY expected_drop_off_pct DESC;
