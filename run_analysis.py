"""Load the data into SQLite, run every SQL file, save the tables and draw the charts."""
import sqlite3
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import pandas as pd

ROOT = Path(__file__).parent
OUT = ROOT / "outputs"
CHARTS = ROOT / "charts"


def build_database():
    con = sqlite3.connect(":memory:")
    raw = pd.read_csv(ROOT / "data" / "ott_episodes.csv")
    raw.insert(0, "row_id", range(1, len(raw) + 1))
    raw.to_sql("raw_episodes", con, index=False)
    con.executescript((ROOT / "sql" / "01_clean.sql").read_text())
    return con


def run_queries(con):
    tables = {}
    for path in sorted((ROOT / "sql").glob("0[2-8]_*.sql")):
        tables[path.stem] = pd.read_sql(path.read_text(), con)
    return tables


def formula_check(con):
    """Show that drop_off in this dataset comes from a fixed formula, not from real viewers."""
    d = pd.read_sql("SELECT * FROM episodes", con)
    rebuilt = (0.6 - 0.0045 * d.avg_watch_percentage + 0.03 * d.cognitive_load
               + 0.01 * d.pause_count - 0.015 * d.hook_strength)
    return pd.DataFrame([{
        "episodes": len(d),
        "largest_gap_to_given_probability": round((rebuilt - d.drop_off_probability).abs().max(), 4),
        "lowest_probability_with_drop_off": d.loc[d.drop_off == 1, "drop_off_probability"].min(),
        "highest_probability_without_drop_off": d.loc[d.drop_off == 0, "drop_off_probability"].max(),
    }])


def bar(labels, values, title, xlabel, path, color="#2f6fb0"):
    fig, ax = plt.subplots(figsize=(7.5, 3.6))
    bars = ax.bar([str(x) for x in labels], values, color=color, width=0.6)
    ax.bar_label(bars, fmt="%.1f%%", padding=3)
    ax.set_title(title, loc="left", fontsize=12)
    ax.set_xlabel(xlabel)
    ax.set_ylabel("Episodes with drop-off (%)")
    ax.set_ylim(0, max(values) * 1.18)
    ax.spines[["top", "right"]].set_visible(False)
    fig.tight_layout()
    fig.savefig(path, dpi=150)
    plt.close(fig)


def draw(tables):
    s = tables["04_segments"]
    bar(s.risk_factors, s.drop_off_pct, "Drop-off jumps once an episode has two risk factors",
        "Risk factors in the episode (slow pacing, heavy dialogue, weak hook)", CHARTS / "risk_factors.png")
    w = tables["08_what_if"]
    bar(w.plan, w.expected_drop_off_pct, "High-risk episodes: expected drop-off after one change",
        "", CHARTS / "what_if.png")
    e = tables["07_first_episodes"]
    bar(e.episode_number, e.drop_off_pct, "Drop-off rises after a strong first episode",
        "Episode number", CHARTS / "first_episodes.png")


def main():
    OUT.mkdir(exist_ok=True)
    CHARTS.mkdir(exist_ok=True)
    con = build_database()
    tables = run_queries(con)
    tables["09_formula_check"] = formula_check(con)
    for name, table in tables.items():
        table.to_csv(OUT / f"{name}.csv", index=False)
        print(f"\n== {name}\n{table.to_string(index=False)}")
    draw(tables)


if __name__ == "__main__":
    main()
