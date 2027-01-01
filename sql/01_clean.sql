-- Step 1: clean the data and add the three risk factors.
-- 1,284 rows repeat a show + episode number already in the file. Keep the first one only.
DROP TABLE IF EXISTS episodes;
CREATE TABLE episodes AS
WITH numbered AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY show_id, episode_number ORDER BY row_id) AS copy_no
    FROM raw_episodes
)
SELECT row_id, show_id, title, platform, genre, episode_number,
       pacing_score, hook_strength, dialogue_density, cognitive_load,
       avg_watch_percentage, pause_count, skip_intro,
       drop_off, drop_off_probability,
       CASE WHEN pacing_score     <= 4      THEN 1 ELSE 0 END AS slow_pacing,
       CASE WHEN dialogue_density  = 'high' THEN 1 ELSE 0 END AS heavy_dialogue,
       CASE WHEN hook_strength    <= 4      THEN 1 ELSE 0 END AS weak_hook
FROM numbered
WHERE copy_no = 1;
