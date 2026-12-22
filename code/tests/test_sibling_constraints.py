"""Tests of the sibling gate. Run from the repository root:

    python -m unittest discover -s code/tests -p "test_sibling_constraints.py"
"""

import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from sibling_constraints import ROOT, Edge, admits, check, edges, read_manifest  # noqa: E402

SDK = "code/packages/modular_cli_sdk"
DATAJACK = "code/packages/datajack"


class Constraints(unittest.TestCase):
    def test_caret_on_zero_minor_stops_at_next_minor(self):
        self.assertTrue(admits("^0.11.0", "0.11.3"))
        self.assertFalse(admits("^0.11.0", "0.12.0"))
        self.assertFalse(admits("^0.11.0", "0.10.9"))

    def test_caret_on_major_stops_at_next_major(self):
        self.assertTrue(admits("^1.2.0", "1.9.0"))
        self.assertFalse(admits("^1.2.0", "2.0.0"))

    def test_explicit_range(self):
        self.assertTrue(admits(">=0.11.0 <0.13.0", "0.12.0"))
        self.assertTrue(admits("'>=0.11.0 <0.13.0'", "0.11.0"))
        self.assertFalse(admits(">=0.11.0 <0.13.0", "0.13.0"))

    def test_unreadable_constraint_is_refused(self):
        with self.assertRaises(ValueError):
            admits("any", "0.12.0")


class DependentLeftBehind(unittest.TestCase):
    """modular_cli_sdk is released as 0.12.0; datajack depends on it and is not released."""

    manifest = {SDK: "0.12.0", DATAJACK: "0.3.0"}

    def run_gate(self, constraint, released=frozenset({SDK})):
        return check([Edge(DATAJACK, SDK, constraint)], self.manifest, set(released))

    def test_caret_that_excludes_the_new_version_fails(self):
        oks, failures = self.run_gate("^0.11.0")
        self.assertEqual(oks, [])
        self.assertEqual(len(failures), 1)
        for expected in (DATAJACK, "'^0.11.0'", "0.12.0", "fix(deps)", "same Release PR"):
            self.assertIn(expected, failures[0])

    def test_widened_range_passes(self):
        oks, failures = self.run_gate(">=0.11.0 <0.13.0")
        self.assertEqual(failures, [])
        self.assertEqual(len(oks), 1)

    def test_unreadable_constraint_fails_loudly(self):
        _, failures = self.run_gate("any")
        self.assertEqual(len(failures), 1)

    def test_nothing_released_checks_nothing(self):
        self.assertEqual(self.run_gate("^0.11.0", released=frozenset()), ([], []))

    def test_unrelated_release_does_not_check_the_edge(self):
        other = "code/packages/preview_executor"
        manifest = {**self.manifest, other: "0.1.1"}
        result = check([Edge(DATAJACK, SDK, "^0.11.0")], manifest, {other})
        self.assertEqual(result, ([], []))


class ReleasedDependent(unittest.TestCase):
    def test_released_dependent_with_stale_constraint_fails(self):
        manifest = {SDK: "0.12.0", DATAJACK: "0.3.1"}
        _, failures = check([Edge(DATAJACK, SDK, "^0.11.0")], manifest, {DATAJACK})
        self.assertEqual(len(failures), 1)
        self.assertIn("excluded", failures[0])


class ThisRepository(unittest.TestCase):
    """The edges are read from the pubspecs, not listed by hand."""

    def test_finds_the_known_edges(self):
        manifest = read_manifest(None)
        found = {(e.package, e.sibling) for e in edges({p: ROOT / p for p in manifest})}
        self.assertIn((SDK, "code/packages/cli_router"), found)
        self.assertIn((SDK, "code/packages/preview_executor"), found)
        self.assertIn((DATAJACK, SDK), found)


if __name__ == "__main__":
    unittest.main()
