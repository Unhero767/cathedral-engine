import os
import pytest

@pytest.fixture(autouse=True)
def isolate_test_ledger(monkeypatch):
    """Force ephemeral in-memory database for all test runs."""
    monkeypatch.setenv("MLAOS_CANONICAL_DB", ":memory:")
    import api.server as s
    from core.kernel import MerkleAshArchive
    s.archive = MerkleAshArchive(":memory:")
    yield
