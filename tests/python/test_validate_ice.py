"""CSA-07 ICE (CONSISTENCY-001a): tests for tools/csa/validate_ice.py, the ice.json validator.

    python3 -m unittest tests/python/test_validate_ice.py -v

Each negative test breaks one thing in a copy of the live file and checks the validator names it.
"""
import copy, json, os, subprocess, sys, tempfile, unittest

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(ROOT, "tools", "csa"))
import validate_ice as V

with open(V.DEFAULT, encoding="utf-8") as f:
    LIVE = json.load(f)


class ValidateIce(unittest.TestCase):
    def run_on(self, data=None, raw=None):
        with tempfile.NamedTemporaryFile("w", suffix=".json", delete=False, encoding="utf-8") as f:
            f.write(raw if raw is not None else json.dumps(data, ensure_ascii=False))
        try:
            return V.validate(f.name)
        finally:
            os.unlink(f.name)

    def broken(self, change, expect):
        data = copy.deepcopy(LIVE)
        change(data)
        errors = self.run_on(data)
        self.assertTrue(any(expect in e for e in errors), "expected %r in %s" % (expect, errors))

    def test_live_file_is_valid(self):
        self.assertEqual(V.validate(), [])

    def test_cli_exit_codes(self):
        ok = subprocess.run([sys.executable, os.path.join(ROOT, "tools", "csa", "validate_ice.py")], capture_output=True, text=True)
        self.assertEqual(ok.returncode, 0, ok.stdout + ok.stderr)

    def test_duplicate_id_rejected(self):
        text = json.dumps(LIVE, ensure_ascii=False)
        first = text.index('"CAPTCHA": {')
        dup = text[:first] + '"CAPTCHA": {"name": "X"}, ' + text[first:]
        self.assertTrue(any("duplicate key 'CAPTCHA'" in e for e in self.run_on(raw=dup)))

    def test_schema(self):
        self.broken(lambda d: d.update(schema="panopticon.ice/0"), "schema must be")

    def test_missing_field(self):
        self.broken(lambda d: d["ice"]["CAPTCHA"].pop("recharge"), "ICE CAPTCHA: missing 'recharge'")

    def test_unknown_field(self):
        self.broken(lambda d: d["ice"]["CAPTCHA"].update(strength=7), "unknown field 'strength'")

    def test_float(self):
        self.broken(lambda d: d["ice"]["CAPTCHA"].update(str=6.5), "is not a whole number")

    def test_bad_type_and_tier(self):
        self.broken(lambda d: d["ice"]["CAPTCHA"].update(type="SENTRY"), "unknown type 'SENTRY'")
        self.broken(lambda d: d["ice"]["CAPTCHA"].update(tier="T3"), "unknown tier 'T3'")

    def test_unknown_effect_and_parameter(self):
        self.broken(lambda d: d["ice"]["CAPTCHA"]["subs"][0].append({"k": "ZAP", "v": 1}), "unknown effect 'ZAP'")
        self.broken(lambda d: d["ice"]["CAPTCHA"]["subs"][0][0].update(value=2), "DISCARD has unknown parameter 'value'")
        self.broken(lambda d: d["ice"]["CAPTCHA"]["subs"][0][0].pop("v"), "DISCARD needs 'v'")

    def test_modes(self):
        self.broken(lambda d: d["ice"]["SMART_LOCK"]["subs"][0][0].update(pulp_mode="RANDOM"), "unknown pulp_mode 'RANDOM'")
        self.broken(lambda d: d["ice"]["FREE_TRIAL"]["subs"][0][0].update(trace_mode="LOUD"), "unknown trace_mode 'LOUD'")

    def test_slots(self):
        self.broken(lambda d: d["ice"]["CAPTCHA"].update(slots=9), "slots 9 outside 1..6")
        self.broken(lambda d: d["ice"]["COOKIE_WALL"].update(slots=1), "only a TUMBLER has slots")

    def test_guard_link(self):
        self.broken(lambda d: d["ice"]["THERMOSTAT"]["subs"][1][0].update(link="NOPE"), "GUARD links unknown ICE 'NOPE'")
        self.broken(lambda d: d["ice"]["THERMOSTAT"]["subs"][1][0].update(link_sub=4), "GUARD link_sub 4 is not a printed key of THE_HEARTH")

    def test_amplify_link(self):
        self.broken(lambda d: d["ice"]["PZ01B_AMPLIFIER"]["subs"][0][0].update(link="CAPTCHA"), "AMPLIFY must boost a FORTRESS")

    def test_insert_card(self):
        self.broken(lambda d: d["ice"]["PANIC_BUTTON"]["subs"][0][0].update(card="SPAMM"), "INSERT names unknown card 'SPAMM'")
        self.broken(lambda d: d["ice"]["PANIC_BUTTON"]["subs"][0][0].update(to="pocket"), "INSERT to 'pocket'")

    def test_rider(self):
        self.broken(lambda d: d["ice"]["COOKIE_WALL"]["subs"][0][0]["then"][0].update(then=[{"k": "PULP", "v": 1}]),
                    "a rider may not have its own rider")

    def test_status_and_decisions(self):
        self.broken(lambda d: d["ice"]["CAPTCHA"]["status"].update(design="APPROVED"), "status.design must be one of")
        self.broken(lambda d: d["ice"]["CAPTCHA"].update(decisions=[]), "ICE CAPTCHA: cites no decision")
        self.broken(lambda d: d["ice"]["CAPTCHA"].update(decisions=["CAPTCHA-999"]), "decision CAPTCHA-999 is not recorded")
        self.broken(lambda d: d["ice"]["CAPTCHA"].update(decisions=["captcha"]), "'captcha' is not a decision ID")

    def test_signature(self):
        self.broken(lambda d: d["ice"]["MEMORY_LANE"]["signature_params"].pop("cards"), "FOND_MEMORIES needs signature_params")

    def test_black_ice(self):
        self.broken(lambda d: d["ice"]["HOUSE_CALL"].update(tier="T2"), "Black ICE must have tier BLACK")

    def test_rosters(self):
        self.broken(lambda d: d["corporations"]["HALCYON"]["tier2"].append("GHOST"), "tier2 names unknown ICE 'GHOST'")
        self.broken(lambda d: d["corporations"]["HALCYON"]["tier1"].append("SMART_LOCK"), "SMART_LOCK is tier T2, expected T1")
        self.broken(lambda d: d["corporations"]["HALCYON"]["tier2"].append("PATTERN_ANALYSIS"), "PATTERN_ANALYSIS is experimental")
        self.broken(lambda d: d["corporations"]["HALCYON"]["tier2"].append("SMART_LOCK"), "tier2 lists an ICE twice")
        self.broken(lambda d: d["corporations"]["HALCYON"].update(miniboss="CAPTCHA"), "CAPTCHA is tier T1, expected MINIBOSS")
        self.broken(lambda d: d["corporations"]["HALCYON"]["boss"]["ice"].append("NOPE"), "boss names unknown ICE 'NOPE'")

    def test_encounters(self):
        self.broken(lambda d: d["encounters"]["slice_map"][1][0]["layers"][0]["ice"].append("NOPE"), "names unknown ICE 'NOPE'")
        self.broken(lambda d: d["encounters"]["slice_map"][1][0].update(next=[0, 5]), "next 5 is not a node on the following row")
        self.broken(lambda d: d["encounters"]["starts"]["ECHO"]["layers"][0].update(ice=["CAPTCHA"]), "expected OPENING")
        self.broken(lambda d: d["encounters"]["puzzle_01"][0].update(ice=["CAPTCHA"]), "CAPTCHA is not a puzzle fixture")

    def test_playtest_rules(self):
        # PLAYTEST-ICE-001: STR ranges, a DEADLOCK shares its key with a threat, new primitives, formations.
        self.broken(lambda d: d["ice"]["WATCHLIST"].update(str=13), "outside the playtest range 5-12")
        self.broken(lambda d: d["ice"]["SKY_EYE"]["subs"][1].pop(0), "a DEADLOCK must share its key with a threat")
        self.broken(lambda d: d["ice"]["WATCHLIST"]["subs"][0][0].pop("per"), "pulp_mode TRACER needs a whole 'per'")
        self.broken(lambda d: d["ice"]["PRIVACY_POLICY"]["subs"][1][0].update(per=2), "PULP 'per' needs pulp_mode")
        self.broken(lambda d: d["ice"]["PRIVACY_POLICY"]["subs"][1][0].update(per_penetration=2), "per_penetration is a whole number > 0 on a TRACE rider only")
        self.broken(lambda d: d["ice"]["DATA_BROKER"]["subs"][0][0].update(per="RUSTLER"), "CRED_LOSS per must be 'TRACER'")
        self.broken(lambda d: d["ice"]["REMOTE_WIPE"]["subs"][0][0].update(trace_mode="LOUD"), "unknown trace_mode 'LOUD'")
        self.broken(lambda d: d["corporations"]["HALCYON"]["playtest"]["T1"].append(["SIREN"]), "links SECURITY_PANEL, not in the formation")
        self.broken(lambda d: d["corporations"]["HALCYON"]["playtest"]["T1"].append(["COMPLIANCE_BOT", "TERMS_UPDATE"]), "AMEND needs an ICE on its right")
        self.broken(lambda d: d["corporations"]["HALCYON"]["playtest"]["T1"].append(["WATCHLIST"]), "WATCHLIST is tier T2, expected T1")
        self.broken(lambda d: d["corporations"]["HALCYON"]["playtest"]["T2"].append(["SKY_EYE", "ENFORCER", "WATCHLIST"]), "a formation is 1 or 2 ICE")

    def test_copy_guard(self):
        self.broken(lambda d: d["ice"]["CAPTCHA"].update(name="ARCHIPELAGO GATE"), "copy guard")


if __name__ == "__main__":
    unittest.main()
