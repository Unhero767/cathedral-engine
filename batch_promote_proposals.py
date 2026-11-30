#!/usr/bin/env python3
"""Atomic batch promoter for governance staging proposals into canonical Ash Archive."""
import argparse
import sys
from pathlib import Path
import sqlite3

ROOT = Path(__file__).resolve().parent
GOV = ROOT / "governance"
for p in [str(ROOT), str(GOV)]:
    if p not in sys.path:
        sys.path.insert(0, p)

try:
    from promote_staged_proposal import promote_proposal
except ImportError:
    from governance.promote_staged_proposal import promote_proposal

def main() -> int:
    parser = argparse.ArgumentParser(description="Batch promote staged proposals")
    parser.add_argument("--spectral", default="Violet", help="Spectral dominant constant")
    args = parser.parse_args()

    staging_db = GOV / "governance_staging.db"
    if not staging_db.exists():
        staging_db = ROOT / "governance_staging.db"
    if not staging_db.exists():
        print(f"[ERROR] governance_staging.db not found.")
        return 1

    with sqlite3.connect(str(staging_db)) as conn:
        conn.row_factory = sqlite3.Row
        proposals = conn.execute(
            "SELECT proposal_id FROM change_proposals WHERE review_status IN ('scarred', 'pending') ORDER BY created_at ASC"
        ).fetchall()

    if not proposals:
        print("[INFO] No pending or scarred proposals found to promote.")
        return 0

    print(f"[INFO] Found {len(proposals)} proposal(s) to promote in batch.")
    for row in proposals:
        prop_id = row["proposal_id"]
        print(f"\n--- Promoting Proposal: {prop_id} ---")
        try:
            promote_proposal(prop_id=prop_id, spectral_dominant=args.spectral, dry_run=False)
            print(f"[PASS] Successfully promoted {prop_id}")
        except Exception as e:
            print(f"[FAIL] Error promoting {prop_id}: {e}")
            return 1

    print("\n[SUCCESS] Batch promotion complete across all staged proposals.")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
