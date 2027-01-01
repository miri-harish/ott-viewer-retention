# OTT Viewer Retention Analysis

Why do viewers drop off during Season 1, which content choices matter most, and what should a streaming platform fix first? This project answers these questions with SQL and a little Python. No machine learning.

The case is from Winter Consulting 2025 by the Consulting & Analytics Club, IIT Guwahati. I first worked on it in December 2025. This is a rebuilt version from January 2027, made with Claude as an AI coding agent.

> **The data is synthetic.** Show names and platforms are real, but the viewing numbers are generated, not taken from real users. The results describe this dataset only. See [Limits](#limits).

## Main findings

Based on 31,887 episodes of 489 shows, where 14.4% of episodes have drop-off.

1. **Problems hurt when they come together.** I marked three risk factors: slow pacing, heavy dialogue and a weak hook. Episodes with none or one have almost no drop-off. With two, 53.9% have drop-off. With all three, every episode does.
2. **A small group causes almost all of it.** Episodes with two or three risk factors are 23% of the total but 97% of all drop-off.
3. **Drama's problem is mostly pacing.** Drama has the highest drop-off (24.1%), but half of its episodes are slow. At the same pacing score, Drama (41.2%) is close to the other genres (38% to 49%).
4. **Episode 2 is the first weak point.** Drop-off rises from 3.7% in episode 1 to 17.3% in episode 2, while the average hook score falls from 7.6 to 5.5.

![Drop-off by number of risk factors](charts/risk_factors.png)

## What to fix first

For the 7,427 high-risk episodes, I changed one thing at a time and looked up the drop-off of existing episodes that already have that combination.

| Change | Expected drop-off |
|---|---|
| Today | 59.8% |
| Hook one point stronger | 36.8% |
| Dialogue from high to medium | 25.8% |
| **Pacing one point faster** | **19.2%** |

![Expected drop-off after one change](charts/what_if.png)

| Priority | Action | Why | Risk and how to handle it |
|---|---|---|---|
| 1 | Check every episode before release and flag those with two or more risk factors. Tighten the pacing of flagged ones first. | 97% of drop-off is in this group, and pacing helps most. | Faster cuts can hurt the story. Edit only flagged episodes and let the creator approve. |
| 2 | Reduce long dialogue scenes, or add a short recap or "previously on" for heavy episodes. | Second-largest effect. A recap is cheap and does not touch the creative work. | The data does not measure recaps, so test on a few shows first. |
| 3 | Give episode 2 an opening as strong as episode 1. | Drop-off rises most between these two episodes. | A strong opening alone gives the smallest gain, so combine it with pacing. |

These are ideas to test, not proven results.

## How it works

| File | Question |
|---|---|
| `sql/01_clean.sql` | Remove 1,284 repeated episodes and add the three risk factors |
| `sql/02_overview.sql` | How big is the problem? |
| `sql/03_single_factors.sql` | Which factor goes with more drop-off? |
| `sql/04_segments.sql` | What happens as risk factors add up? |
| `sql/05_combinations.sql` | Which combinations are worst? |
| `sql/06_genre.sql` | Is it the genre or the pacing? |
| `sql/07_first_episodes.sql` | What changes after episode 1? |
| `sql/08_what_if.sql` | Which single change helps most? |

`run_analysis.py` loads the data into SQLite, runs these files, saves the tables in `outputs/` and draws the charts.

**Risk factor rules:** slow pacing = pacing score 3 or 4. Weak hook = hook score 3 or 4. Heavy dialogue = dialogue density "high".

## Run it

1. Download the dataset from the [case's Drive link](https://drive.google.com/file/d/1Gc4-cNirWZIxz-GZ0pPWujs5kOZRrnPI/view) and unzip it.
2. Save the CSV as `data/ott_episodes.csv`.
3. Run:

```bash
pip install -r requirements.txt
python run_analysis.py
python -m pytest
```

The 5 tests recalculate the main numbers with pandas and compare them with the SQL results.

## Limits

- **Drop-off here is a formula.** I found that the given drop-off probability is exactly `0.6 - 0.0045 x watch % + 0.03 x cognitive load + 0.01 x pauses - 0.015 x hook`, and an episode is marked as drop-off at 0.60 or more. So the patterns show how the data was built. They do not prove what real viewers do, and a prediction model would only learn this formula back.
- **I left out watch percentage, pauses and skip-intro as causes.** They are signs that a viewer is losing interest, not things a creator can change.
- **The three changes are not equal in effort.** One point of pacing and one level of dialogue may not cost the same.
- **Long-running shows dominate.** Ten shows hold 44% of the episodes. The pattern also holds when only the first ten episodes of each show are used.
- **The repeated episodes had different values.** I kept the first copy of each. Using all rows gives almost the same rates.
