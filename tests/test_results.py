"""Recalculate the main numbers with pandas only and compare them with the SQL results."""
import sys
from pathlib import Path

import pandas as pd
import pytest

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))
DATA = ROOT / "data" / "ott_episodes.csv"
pytestmark = pytest.mark.skipif(not DATA.exists(), reason="download the dataset first (see README)")


@pytest.fixture(scope="module")
def tables():
    import run_analysis
    con = run_analysis.build_database()
    result = run_analysis.run_queries(con)
    result["formula"] = run_analysis.formula_check(con)
    return result


@pytest.fixture(scope="module")
def df():
    d = pd.read_csv(DATA).drop_duplicates(["show_id", "episode_number"], keep="first")
    d["risk"] = ((d.pacing_score <= 4).astype(int) + (d.dialogue_density == "high").astype(int)
                 + (d.hook_strength <= 4).astype(int))
    return d


def test_overview(tables, df):
    row = tables["02_overview"].iloc[0]
    assert row.episodes == len(df)
    assert row.shows == df.show_id.nunique()
    assert row.drop_off_episodes == df.drop_off.sum()


def test_segments(tables, df):
    seg = tables["04_segments"].set_index("risk_factors")
    assert seg.episodes.sum() == len(df)
    for k, group in df.groupby("risk"):
        assert seg.loc[k, "episodes"] == len(group)
        assert seg.loc[k, "drop_off_pct"] == pytest.approx(100 * group.drop_off.mean(), abs=0.06)


def test_what_if_today_matches_real_rate(tables, df):
    plan = tables["08_what_if"].set_index("plan")
    risky = df[df.risk >= 2]
    assert plan.loc["Today", "expected_drop_off_pct"] == pytest.approx(100 * risky.drop_off.mean(), abs=0.06)
    assert (plan.episodes_matched == len(risky)).all()


def test_pattern_holds_in_first_ten_episodes(df):
    """Ten long-running shows hold about 44% of rows, so check the result without their later episodes."""
    early = df[df.episode_number <= 10]
    assert early[early.risk <= 1].drop_off.mean() < 0.02
    assert early[early.risk == 2].drop_off.mean() > 0.5


def test_drop_off_is_a_formula(tables):
    row = tables["formula"].iloc[0]
    assert row.largest_gap_to_given_probability <= 0.0006
    assert row.lowest_probability_with_drop_off >= 0.6 > row.highest_probability_without_drop_off
