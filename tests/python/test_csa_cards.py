"""CSA-03 (CONSISTENCY-001a): tests for tools/csa/validate_cards.py, the cards.json validator.

    python3 -m unittest tests/python/test_csa_cards.py -v
"""
import copy, json, os, subprocess, sys, tempfile, unittest

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(ROOT, "tools", "csa"))
import validate_cards as V
from card_text import rules_text

with open(V.DEFAULT, encoding="utf-8") as f:
    LIVE = json.load(f)


# CSA-04h: cards with no traceable decision ID after the backfill. Shrink this list as IDs are found;
# a new card record without a decision fails test_every_card_cites_a_decision.
NO_DECISION_YET = set()   # DSY-CARDS-001 (2026-11-28) approved the last six; every card now cites a decision

# TRACE-003 (designer assignment 2026-12-02): the 18 corporate TRACERs, written out from the assignment, not read from
# cards.json. ID -> (corporation, display name, experimental effect after "DEAD CODE. PERSISTENT.").
TRACE_003 = {
    "TRACER_HALCYON_IDENTITY_CHECK": ("HALCYON", "IDENTITY CHECK", "If this is in your hand at the end of your turn: lose 10 CRED."),
    "TRACER_HALCYON_HOUSE_CALL": ("HALCYON", "HOUSE CALL", "If this is in your hand at the end of your turn: Black ICE joins the encounter if none is present."),
    "TRACER_HALCYON_ACTIVITY_REPORT": ("HALCYON", "ACTIVITY REPORT", "If this is in your hand at the end of your turn: gain 3 TRACE. This TRACE never adds a TRACER."),
    "TRACER_HALCYON_ACCOUNT_FREEZE": ("HALCYON", "ACCOUNT FREEZE", "If this is in your hand at the end of your turn: Extractors do not pay this turn."),
    "TRACER_HALCYON_ACCESS_DENIED": ("HALCYON", "ACCESS DENIED", "If this is in your hand at the end of your turn: lose 1 BW next turn."),
    "TRACER_HALCYON_PRIVACY_UPDATE": ("HALCYON", "PRIVACY UPDATE", "If this is in your hand at the end of your turn: discard 2 random cards from your next hand."),
    "TRACER_IRONWATCH_ENFORCEMENT_ORDER": ("IRONWATCH", "ENFORCEMENT ORDER", "Suffer 5 PULP."),
    "TRACER_IRONWATCH_EMP_BURST": ("IRONWATCH", "EMP BURST", "Lose all SHIELD."),
    "TRACER_IRONWATCH_EQUIPMENT_SEIZURE": ("IRONWATCH", "EQUIPMENT SEIZURE", "Unload a random Program."),
    "TRACER_IRONWATCH_REINFORCEMENTS": ("IRONWATCH", "REINFORCEMENTS", "Black ICE joins the encounter if none is present."),
    "TRACER_IRONWATCH_FORTIFICATION": ("IRONWATCH", "FORTIFICATION", "All ICE gain 1 STR."),
    "TRACER_IRONWATCH_SUPPRESSION": ("IRONWATCH", "SUPPRESSION", "Lose 2 BW next turn."),
    "TRACER_LUCIDA_MEMORY_LAPSE": ("LUCIDA", "MEMORY LAPSE", "Discard 2 random cards."),
    "TRACER_LUCIDA_BRAIN_FOG": ("LUCIDA", "BRAIN FOG", "Reduce next DRAW by 2."),
    "TRACER_LUCIDA_SLEEP_PARALYSIS": ("LUCIDA", "SLEEP PARALYSIS", "Reduce available BW next turn."),
    "TRACER_LUCIDA_INTRUSIVE_THOUGHT": ("LUCIDA", "INTRUSIVE THOUGHT", "Shuffle a MEMORY into your draw pile."),
    "TRACER_LUCIDA_MEMORY_LEAK": ("LUCIDA", "MEMORY LEAK", "Temporarily reduce maximum RAM by 1."),
    "TRACER_LUCIDA_NIGHT_TERROR": ("LUCIDA", "NIGHT TERROR", "Black ICE joins the encounter if none is present."),
}
# Points the assignment says need the designer (TRACE-003 §10), beyond every card's activation timing.
# PLAYTEST-ICE-001 (designer 2026-12-02) settled HALCYON's: timing END TURN in hand, HOUSE CALL keeps its name, ACTIVITY
# REPORT's TRACE can reach 40 like any TRACE. HALCYON's six are built; IRONWATCH and LUCIDA's twelve stay unbuilt.
TRACE_003_OPEN = {"TRACER_LUCIDA_SLEEP_PARALYSIS": {"amount"},
                  "TRACER_LUCIDA_MEMORY_LEAK": {"duration", "ram_overflow"}, "TRACER_IRONWATCH_FORTIFICATION": {"duration"}}
BUILT = {cid for cid, spec in TRACE_003.items() if spec[0] == "HALCYON"}


class StrategicCoverage(unittest.TestCase):
    def setUp(self):
        self.data = {
            "cards": {
                "MULTI": {"strategy": {"recursion": ["payoff"], "momentum": ["support", "enabler"]}},
                "MISSING": {"status": {"design": "approved"}, "decisions": ["DSY-004"]},
                "EMPTY": {"strategy": {}},
                "GENERAL": {"strategy": {}},
            },
            "caps": {"SINGLE": {"strategy": {"momentum": ["enabler"]}}},
        }
        self.reviewed = {("CARDS", "MULTI"), ("CARDS", "GENERAL"), ("CARDS", "MISSING")}

    def test_metadata_validation(self):
        self.assertEqual(V.strategy_errors({"momentum": ["enabler"]}), [])
        self.assertEqual(V.strategy_errors(self.data["cards"]["MULTI"]["strategy"]), [])
        for strategy, message in [
            (None, "must be an object"),
            ([], "must be an object"),
            ({"other": ["enabler"]}, "unknown strategy family"),
            ({"momentum": ["other"]}, "unknown strategy role"),
            ({"momentum": [{}]}, "unknown strategy role"),
            ({"momentum": ["support", "support"]}, "duplicate strategy role"),
            ({"momentum": "enabler"}, "non-empty array"),
            ({"momentum": []}, "non-empty array"),
        ]:
            with self.subTest(strategy=strategy):
                self.assertIn(message, " ".join(V.strategy_errors(strategy)))

    def test_projection_and_diagnostic(self):
        matrix, report = V.strategic_coverage(self.data, reviewed=self.reviewed)
        self.assertEqual(report["canonical_totals"], {"CARDS": 4, "CAPS": 1, "GHOSTWARE": None})
        self.assertEqual(report["classification_counts"], {
            "reviewed": 1, "general_purpose": 1, "provisional": 1, "unreviewed": 2, "invalid": 0,
        })
        self.assertEqual(report["reviewed_records"], 2)
        self.assertEqual(report["unreviewed_records"], 3)
        self.assertEqual(report["classified_records"], 2)
        self.assertEqual(report["result"], "PASS")
        self.assertIn("CSA-07", " ".join(report["outstanding_dependencies"]))
        self.assertEqual(len(report["coverage_gaps"]), 29)
        self.assertEqual(len(matrix["cells"]), 32)
        self.assertEqual({(cell["family"], cell["role"]) for cell in matrix["cells"]},
                         {(family, role) for family in V.STRATEGY_FAMILIES for role in V.STRATEGY_ROLES})
        self.assertEqual({
            (cell["family"], cell["role"]): [(item["category"], item["id"], item["state"])
                                           for item in cell["entries"]]
            for cell in matrix["cells"] if cell["entries"]
        }, {
            ("momentum", "enabler"): [("CARDS", "MULTI", "reviewed"), ("CAPS", "SINGLE", "provisional")],
            ("momentum", "support"): [("CARDS", "MULTI", "reviewed")],
            ("recursion", "payoff"): [("CARDS", "MULTI", "reviewed")],
        })
        records = {record["id"]: record for record in matrix["records"]}
        self.assertIsNone(records["MISSING"]["strategy"])
        self.assertEqual(records["EMPTY"]["strategy"], {})
        self.assertEqual(records["EMPTY"]["state"], "unreviewed")
        self.assertEqual(records["GENERAL"]["state"], "general_purpose")
        matrix["cells"][0]["entries"].pop()
        self.assertFalse(V.matrix_is_consistent(matrix["cells"], matrix["records"]))
        fixture_only, _ = V.strategic_coverage(self.data)
        self.assertEqual(fixture_only["cells"][0]["entries"][0]["state"], "provisional")

    def test_determinism(self):
        matrix, report = V.strategic_coverage(self.data, reviewed=self.reviewed)
        reordered = json.loads(json.dumps(self.data, sort_keys=True))
        reordered["cards"]["MULTI"]["strategy"]["momentum"].reverse()
        next_matrix, next_report = V.strategic_coverage(reordered, reviewed=self.reviewed)
        self.assertEqual(json.dumps((matrix, report)), json.dumps((next_matrix, next_report)))
        self.assertEqual(V.render_strategy_markdown(matrix, report),
                         V.render_strategy_markdown(next_matrix, next_report))

    def test_missing_sources_and_invalid_metadata(self):
        del self.data["caps"]
        self.data["cards"]["MULTI"]["strategy"] = None
        matrix, report = V.strategic_coverage(self.data)
        self.assertEqual(report["result"], "FAIL")
        self.assertEqual(set(report["checks"].values()), {"FAIL"})
        self.assertIn("CAPS", report["source_errors"][0])
        self.assertEqual(report["invalid_metadata"], [
            {"category": "CARDS", "id": "MULTI", "errors": ["strategy must be an object"]},
        ])
        self.assertTrue(all(not cell["entries"] for cell in matrix["cells"]))

    def test_future_ghostware_source(self):
        self.data["ghostware"] = {"SINGLE": {"strategy": {"recursion": ["bridge"]}}}
        matrix, report = V.strategic_coverage(self.data, reviewed={("GHOSTWARE", "SINGLE")})
        self.assertEqual(report["canonical_totals"]["GHOSTWARE"], 1)
        self.assertEqual(report["classification_counts"]["reviewed"], 1)
        self.assertNotIn("CSA-07", " ".join(report["outstanding_dependencies"]))
        self.assertEqual(matrix["cells"][15]["entries"], [
            {"category": "GHOSTWARE", "id": "SINGLE", "state": "reviewed"},
        ])

    def test_cli_and_live_data(self):
        command = [sys.executable, V.__file__]
        result = subprocess.run([*command, "--strategy-report"], capture_output=True, text=True)
        report = json.loads(result.stdout)
        self.assertEqual(result.returncode, int(report["result"] == "FAIL"))
        self.assertEqual(report["canonical_totals"]["CARDS"], len(LIVE["cards"]))
        self.assertEqual(report["canonical_totals"]["CAPS"], len(LIVE["caps"]))
        for output in ("markdown", "json"):
            result = subprocess.run([*command, "--strategy-matrix", output],
                                    capture_output=True, text=True)
            if output == "json":
                self.assertEqual(len(json.loads(result.stdout)["cells"]), 32)
            else:
                self.assertEqual(sum(result.stdout.count(f"| {family} |")
                                     for family in V.STRATEGY_FAMILIES), 32)
        with tempfile.TemporaryDirectory() as directory:
            path = os.path.join(directory, "missing.json")
            result = subprocess.run([*command, "--strategy-report", path], capture_output=True, text=True)
            self.assertEqual(result.returncode, 1)
            self.assertIn("cannot read", json.loads(result.stdout)["source_errors"][0])
            with open(path, "w", encoding="utf-8") as source:
                source.write('{"cards": {}, "cards": {}}')
            result = subprocess.run([*command, "--strategy-report", path], capture_output=True, text=True)
            self.assertEqual(result.returncode, 1)
            self.assertIn("duplicate key", json.loads(result.stdout)["source_errors"][0])
            with open(path, "w", encoding="utf-8") as source:
                self.data["caps"]["SINGLE"]["strategy"] = {"momentum": []}
                json.dump(self.data, source)
            result = subprocess.run([*command, "--strategy-report", path], capture_output=True, text=True)
            self.assertEqual(result.returncode, 1)
            report = json.loads(result.stdout)
            self.assertEqual(report["checks"]["strategy_metadata"], "FAIL")
            self.assertEqual(report["checks"]["canonical_sources"], "PASS")
            self.assertEqual(report["invalid_metadata"][0]["id"], "SINGLE")


class LiveFile(unittest.TestCase):
    def test_live_cards_json_is_valid(self):
        self.assertEqual(V.validate(), [])

    def test_every_card_cites_a_decision(self):
        missing = {k for k, c in LIVE["cards"].items() if not c.get("decisions")}
        self.assertEqual(missing, NO_DECISION_YET)   # fewer is progress: update the list

    def test_counts(self):
        self.assertEqual(len(LIVE["cards"]), 160)   # 112 engine cards + 10 SYNERGY-PLAYTEST-002 + 5 CSA-04f pool records (pending) + MEMORY (MEMORY-LANE-001) + 14 SUSPEND cards (SUSPEND-003) + 18 TRACERs (TRACE-003, pending)
        self.assertEqual(len(LIVE["caps"]), 12)   # 5 common (CAPS-TEST-001) + the 7 remaining UPL-002 CAPS (CAPS-002)

    def test_register(self):
        reg = V.register()
        # CSA-04f: KEYLOGGER, STASH, QUANTUM CORE, HOT SWAP, JACK OF ALL TRADES (UI-PROTOCOL-001 built the ten playtest cards);
        # TRACE-003: the corporate TRACERs recorded but not built (HALCYON's six were built by PLAYTEST-ICE-001).
        self.assertEqual(sorted(reg["pending"]), sorted(["KEYLOGGER", "STASH", "QUANTUM_CORE", "HOT_SWAP", "JACK_OF_ALL_TRADES"] + sorted(set(TRACE_003) - BUILT)))
        # CARD-REVIEW-002 (designer 2026-12-05): ZERO FOOTPRINT and SMASH AND GRAB approved; the five other experimental
        # cards rejected (historical, never rewards) with BATTERING RAM, GHOST STEP, DECOY SIGNAL, VANISH, SIDE CHANNEL, ROLLING RESTART.
        self.assertEqual(sorted(reg["experimental"]), sorted(TRACE_003))
        self.assertEqual(sorted(c for c, r in LIVE["cards"].items() if r["status"]["design"] == "historical"), sorted(
            ["BATTERING_RAM", "GHOST_STEP", "DECOY_SIGNAL", "VANISH", "SIDE_CHANNEL", "ROLLING_RESTART", "COVER_FIRE", "KILL_CHAIN", "HANDOFF", "SCALPEL", "MINIMALIST"]))
        for c in ["REACTIVE_ARMOUR", "COUNTERINTELLIGENCE", "OVERCLOCK", "FEEDBACK_LOOP", "SALVAGE", "ADAPTIVE_DEFENCE", "FOLLOW_THROUGH", "ESCALATION", "AFTERBURN", "REPRISE", "ZERO_FOOTPRINT", "SMASH_AND_GRAB"]:
            self.assertEqual(LIVE["cards"][c]["status"]["design"], "approved", c)
        # CSA-04d aligned PIVOT; CARD-REVIEW-001's REPRISE, STACK SMASH, TASER and VOID ICEPICK were built on 2026-11-28.
        self.assertEqual(reg["divergent"], [])
        self.assertNotIn("PROBE", [c for c, _ in reg["divergent"]])   # CSA-04b: PROBE aligned
        self.assertEqual(LIVE["starters"]["RIOT"].count("PROBE"), 4)   # RIOT-006
        self.assertIn("SKELETON_KEY", LIVE["starters"]["RIOT"])         # SKELETON-KEY-001 (added, 16 cards)
        self.assertIn("GHOST_SIGNAL", LIVE["starters"]["GENERALIST"])   # kept (designer 2026-11-29)
        self.assertNotIn("SMASH_AND_GRAB", LIVE["starters"]["RIOT"])


class CatchesMistakes(unittest.TestCase):
    """Each broken copy must be reported; the live file is never edited."""
    def errors(self, mutate=None, raw=None):
        with tempfile.NamedTemporaryFile("w", suffix=".json", delete=False, encoding="utf-8") as f:
            if raw is not None:
                f.write(raw)
            else:
                d = copy.deepcopy(LIVE); mutate(d); json.dump(d, f, ensure_ascii=False)
            path = f.name
        try:
            return " | ".join(V.validate(path))
        finally:
            os.unlink(path)

    def test_wrong_schema(self):
        self.assertIn("schema", self.errors(lambda d: d.update(schema="cards/0")))

    def test_duplicate_id(self):
        text = json.dumps(LIVE, ensure_ascii=False)
        dup = text.replace('"cards": {', '"cards": {"PROBE": {"name": "X"}, ', 1)
        self.assertIn("duplicate key 'PROBE'", self.errors(raw=dup))

    def test_missing_field(self):
        self.assertIn("missing 'text'", self.errors(lambda d: d["cards"]["PROBE"].pop("text")))

    def test_wrong_type(self):
        self.assertIn("'bw' must be int", self.errors(lambda d: d["cards"]["PROBE"].update(bw="0")))

    def test_decimal_number(self):
        self.assertIn("not a whole number", self.errors(lambda d: d["cards"]["PROBE"].update(bw=0.5)))

    def test_unknown_rarity_and_type(self):
        e = self.errors(lambda d: d["cards"]["PROBE"].update(rarity="EPIC", type="SPELL"))
        self.assertIn("unknown rarity", e); self.assertIn("unknown type", e)

    def test_invalid_reference(self):
        self.assertIn("unknown card 'PR0BE'", self.errors(lambda d: d["starters"]["RIOT"].append("PR0BE")))
        self.assertIn("core_pool names unknown card", self.errors(lambda d: d["core_pool"].append("NOPE")))
        self.assertIn("pool_extra ECHO names unknown card", self.errors(lambda d: d["pool_extra"]["ECHO"].update(NOPE="COMMON")))

    def test_invalid_status(self):
        self.assertIn("status must be", self.errors(lambda d: d["cards"]["PROBE"]["status"].update(design="final")))

    def test_experimental_card_in_starter_deck(self):
        def add(d):
            d["cards"]["SMASH_AND_GRAB"]["status"]["design"] = "experimental"
            d["starters"]["RIOT"].append("SMASH_AND_GRAB")
        self.assertIn("starter cards must be current", self.errors(add))

    def test_historical_card_in_starter_deck(self):
        self.assertIn("starter cards must be current", self.errors(lambda d: d["starters"]["RIOT"].append("GHOST_STEP")))

    def test_pending_card_as_reward(self):
        self.assertIn("cannot be a reward", self.errors(lambda d: d["pool_extra"]["ECHO"].update(KEYLOGGER="RARE")))

    def test_experimental_card_in_core_pool(self):
        def add(d):
            d["cards"]["ZERO_FOOTPRINT"]["status"]["design"] = "experimental"
            d["core_pool"].append("ZERO_FOOTPRINT")
        self.assertIn("core_pool holds experimental", self.errors(add))

    def test_historical_card_in_core_pool(self):
        self.assertIn("core_pool holds historical", self.errors(lambda d: d["core_pool"].append("SCALPEL")))

    @staticmethod
    def make_divergent(d, card="DEFRAG"):
        """No live card is divergent since CSA-04d, so the negative tests build one."""
        r = d["cards"][card]
        r["status"]["implementation"] = "divergent"
        r["approved_text"] = r["text"] + " (approved)"
        r["divergence"] = "test fixture"
        return r

    def test_divergent_fixture_is_valid(self):
        self.assertEqual(self.errors(lambda d: self.make_divergent(d)), "")

    def test_divergent_without_reason(self):
        self.assertIn("must say why", self.errors(lambda d: self.make_divergent(d).pop("divergence")))

    def test_divergence_on_implemented_record(self):
        self.assertIn("only for divergent", self.errors(lambda d: d["cards"]["DEFRAG"].update(divergence="x")))

    def test_approved_text_matching_text(self):
        def mutate(d):
            r = self.make_divergent(d)
            r["text"] = r["approved_text"]
        self.assertIn("no longer divergent", self.errors(mutate))

    def test_decisions(self):
        self.assertIn("not a decision ID", self.errors(lambda d: d["cards"]["PROBE"].update(decisions=["probe four"])))
        self.assertIn("not recorded", self.errors(lambda d: d["cards"]["PROBE"].update(decisions=["NOSUCH-999"])))

    def test_banned_wording(self):
        self.assertIn("banned wording", self.errors(lambda d: d["cards"]["REPRISE"].update(text="Back to the Archipelago.")))

    def test_bad_id_case(self):
        self.assertIn("UPPER_SNAKE_CASE", self.errors(lambda d: d["cards"].update(probe=d["cards"]["PROBE"])))


class Trace003Tracers(unittest.TestCase):
    """TRACE-003 (designer 2026-12-02; Core Rules §7): the 18 corporate TRACER records and their pools."""
    cards = LIVE["cards"]

    def test_exactly_the_eighteen_assigned_tracers(self):
        tagged = {cid for cid, c in self.cards.items() if "TRACER" in c.get("tags", [])}
        self.assertEqual(tagged, set(TRACE_003))
        for corp in ("HALCYON", "IRONWATCH", "LUCIDA"):
            with self.subTest(corp=corp):
                want = [cid for cid, spec in TRACE_003.items() if spec[0] == corp]
                self.assertEqual(V.tracer_pool(self.cards, corp), want)   # six each, in the assignment's order
                self.assertEqual(len(want), 6)
        self.assertEqual(len(set(TRACE_003)), 18)

    def test_names_and_experimental_effects_as_assigned(self):
        for cid, (corp, name, effect) in TRACE_003.items():
            with self.subTest(cid=cid):
                c = self.cards[cid]
                self.assertEqual((c["corp"], c["name"]), (corp, name))
                self.assertEqual(rules_text(c), "DEAD CODE. PERSISTENT. " + effect)

    def test_universal_properties(self):
        for cid in TRACE_003:
            with self.subTest(cid=cid):
                c = self.cards[cid]
                self.assertEqual((c["type"], c["rarity"], c["tags"]), ("BLOATWARE", "BLOAT", ["TRACER"]))
                self.assertIs(c["unplayable"], True)    # DEAD CODE: not playable
                self.assertIs(c["persistent"], True)    # PERSISTENT: never BURNED; may be discarded
                self.assertNotIn("pool", c)
                self.assertIn("TRACE-003", c["decisions"])

    def test_experimental_and_not_built(self):
        for cid in TRACE_003:
            with self.subTest(cid=cid):
                built = "implemented" if cid in BUILT else "pending"
                self.assertEqual(self.cards[cid]["status"], {"design": "experimental", "implementation": built})

    def test_open_points_recorded_not_invented(self):
        for cid in TRACE_003:
            with self.subTest(cid=cid):
                c = self.cards[cid]
                if cid in BUILT:   # PLAYTEST-ICE-001: the designer's answers, nothing left open
                    self.assertEqual(c.get("timing"), "END_TURN_IN_HAND")
                    self.assertNotIn("unresolved", c)
                    self.assertIn("PLAYTEST-ICE-001", c["decisions"])
                    continue
                self.assertNotIn("timing", c)             # no timing assumed, END TURN included
                self.assertIn("timing", c["unresolved"])
                self.assertTrue(TRACE_003_OPEN.get(cid, set()) <= set(c["unresolved"]))

    def test_never_rewards_starters_or_uplink(self):
        tracers = set(TRACE_003)
        self.assertFalse(tracers & {cid for deck in LIVE["starters"].values() for cid in deck})
        self.assertFalse(tracers & set(LIVE["core_pool"]))
        self.assertFalse(tracers & {cid for extra in LIVE["pool_extra"].values() for cid in extra})
        self.assertNotIn("BLOAT", LIVE["uplink"]["card_prices"])   # the Uplink prices (and stocks) reward rarities only

    def test_legacy_tracer_kept_unchanged(self):
        # Migration (TRACE-003 §9): the engine still deals TRACER at TRACE 40 and from PANIC BUTTON until the pools are built.
        t = self.cards["TRACER"]
        self.assertEqual(t["status"], {"design": "approved", "implementation": "implemented"})
        self.assertEqual(t["tags"], [])
        self.assertNotIn("corp", t)

    def test_distinct_from_house_call_ice(self):
        with open(os.path.join(ROOT, "godot", "data", "ice.json"), encoding="utf-8") as f:   # CSA-07: the ICE source
            ice = f.read()
        self.assertIn('"HOUSE_CALL"', ice)                   # the HALCYON Black ICE keeps its own ID and name
        self.assertNotIn("TRACER_HALCYON_HOUSE_CALL", ice)
        self.assertNotIn("HOUSE_CALL", self.cards)


class CatchesTracerMistakes(unittest.TestCase):
    """TRACE-003: broken TRACER records are reported (copies only)."""
    ID = "TRACER_IRONWATCH_ENFORCEMENT_ORDER"   # an unbuilt TRACER (HALCYON's are built, PLAYTEST-ICE-001)
    errors = CatchesMistakes.errors

    def tracer(self, d):
        return d["cards"][self.ID]

    def test_marked_implemented_while_unresolved(self):
        self.assertIn("cannot be implemented", self.errors(lambda d: self.tracer(d)["status"].update(implementation="implemented")))

    def test_timing_assumed_silently(self):
        self.assertIn("list 'timing' in unresolved", self.errors(lambda d: self.tracer(d)["unresolved"].remove("timing")))

    def test_missing_or_unknown_corp(self):
        self.assertIn("must name its corporation", self.errors(lambda d: self.tracer(d).pop("corp")))
        self.assertIn("unknown corp", self.errors(lambda d: self.tracer(d).update(corp="OMNICORP")))
        self.assertIn("only TRACER records name a corp", self.errors(lambda d: d["cards"]["PROBE"].update(corp="HALCYON")))

    def test_universal_properties_enforced(self):
        self.assertIn("BLOATWARE of rarity BLOAT", self.errors(lambda d: self.tracer(d).update(rarity="COMMON")))
        self.assertIn("unplayable (DEAD CODE) and persistent", self.errors(lambda d: self.tracer(d).pop("persistent")))
        self.assertIn("text must begin", self.errors(lambda d: self.tracer(d).update(text="Suffer 5 PULP.")))
        self.assertIn("never in a reward pool", self.errors(lambda d: self.tracer(d).update(pool="SHARED")))

    def test_tracer_in_a_starter_deck_or_reward_list(self):
        self.assertIn("starter deck RIOT holds TRACER", self.errors(lambda d: d["starters"]["RIOT"].append(self.ID)))
        self.assertIn("core_pool holds TRACER", self.errors(lambda d: d["core_pool"].append(self.ID)))
        self.assertIn("pool_extra ECHO holds TRACER", self.errors(lambda d: d["pool_extra"]["ECHO"].update({self.ID: "RARE"})))

    def test_bad_unresolved_list(self):
        self.assertIn("distinct field names", self.errors(lambda d: self.tracer(d)["unresolved"].append("timing")))
        self.assertIn("distinct field names", self.errors(lambda d: self.tracer(d).update(unresolved="timing")))

    def test_unknown_timing(self):
        self.assertIn("unknown timing", self.errors(lambda d: d["cards"]["TRACER_HALCYON_HOUSE_CALL"].update(timing="WHENEVER")))

    def test_historical_designs_still_cannot_be_pending(self):
        self.assertIn("can be pending", self.errors(lambda d: self.tracer(d)["status"].update(design="historical")))


if __name__ == "__main__":
    unittest.main()
