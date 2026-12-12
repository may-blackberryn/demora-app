#!/usr/bin/env python3
"""Source checks for the LEVEL perk (Latch/LevelPerk.swift, LEVEL's
docs/demora-perk.md):

- LEVEL's TestFlight link is written once, as `LevelPerk.getLevelURL`, so it
  can switch to the App Store URL at LEVEL's launch in one place.
- The claim sends only the perk's name over the existing App Attest path
  (`postAttested("perk/claim", ["perk": perkID])`): no usage, rules or ids.
- The code shape matches LEVEL's (`src/domain/perks/demora-perk.ts`) and the
  link is LEVEL's `/perk/demora?t=` Universal Link.
- `level` is in LSApplicationQueriesSchemes (only to ask if LEVEL is there).
- The first-open card hangs off the tabs only (never setup or the welcome),
  is skipped in demo mode and is marked seen before it shows.
- Every new key is in all language tables (AppLanguagesHarness covers the
  full rules; this names the perk keys if one is missing).

Reads source files only; no build, network or saved state.
"""
from pathlib import Path
import plistlib
import re
import sys

sys.dont_write_bytecode = True
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'Tests'))
import app_languages as L  # noqa: E402

failures = []


def check(ok, message):
    if not ok:
        failures.append(message)


perk = (ROOT / 'Latch/LevelPerk.swift').read_text()
TESTFLIGHT = 'https://testflight.apple.com/join/TJ3m6wm9'

sources = list((ROOT / 'Latch').rglob('*.swift')) + list((ROOT / 'Shared').rglob('*.swift'))
hits = [p for p in sources if TESTFLIGHT in p.read_text()]
check([p.name for p in hits] == ['LevelPerk.swift'],
      f'TestFlight link outside LevelPerk.swift: {[p.name for p in hits]}')
check(perk.count(TESTFLIGHT) == 1, 'TestFlight link written more than once')
check(f'static let getLevelURL = URL(string: "{TESTFLIGHT}")!' in perk,
      'getLevelURL is not the single TestFlight constant')
check('getLevelURL.host == "testflight.apple.com"' in perk,
      'isBeta no longer follows getLevelURL')

calls = re.findall(r'postAttested\(([^)]*)\)', perk)
check(calls == ['"perk/claim", ["perk": perkID]'],
      f'the claim sends more than the perk name: {calls}')
check('static let perkID = "time_wizard"' in perk, 'perk id changed')
check('"^[A-Za-z0-9_-]{20,300}\\\\.[A-Za-z0-9_-]{86}$"' in perk,
      'code shape differs from LEVEL (demora-perk.ts CODE)')
check('static let claimPage = "https://levelfitness.app/perk/demora"' in perk,
      'claim link is not LEVEL\'s /perk/demora')
check('URLQueryItem(name: "t", value: code)' in perk, 'code is not sent as ?t=')

contacts = (ROOT / 'Latch/ContactsService.swift').read_text()
check('private static func postAttested' not in contacts
      and '    static func postAttested(' in contacts,
      'postAttested must be internal for the perk')

with open(ROOT / 'Latch/Info.plist', 'rb') as f:
    info = plistlib.load(f)
check(info.get('LSApplicationQueriesSchemes') == ['level'],
      'LSApplicationQueriesSchemes must be exactly ["level"]')

app = (ROOT / 'Latch/LatchApp.swift').read_text()
check(app.count('LevelPerkFirstOpen()') == 1, 'first-open card mounted more than once')
tabs = app.index('} else if model.state.isSetUp {\n                mainTabView')
check(tabs < app.index('LevelPerkFirstOpen()') < app.index('} else {\n                OnboardingView()'),
      'first-open card is not on the tabs branch')
first_open = perk[perk.index('struct LevelPerkFirstOpen'):perk.index('// MARK: - The sheet')]
check('if DemoMode.isOn { return }' in first_open, 'card shows in demo mode')
check(first_open.index('shows += 1') < first_open.index('showing = true'),
      'card is shown before it is counted')

# The gate itself, compiled and run (owner, 2026-12-12: once; after a
# "Not now" once more 7 days later; never after a claim).
gate = perk[perk.index('enum LevelPerkCardGate'):perk.index('/// Shows the LEVEL gift card')]
day = 24 * 3600
probe = gate + f"""
let t0: Double = 1_800_000_000
let cases: [(Int, Double, Bool, Double, Bool)] = [
    (0, 0, false, t0, true),
    (0, 0, true, t0, false),
    (1, t0, false, t0 + {6 * day}, false),
    (1, t0, false, t0 + {7 * day}, true),
    (1, t0, true, t0 + {30 * day}, false),
    (2, t0, false, t0 + {400 * day}, false),
    (1, 0, false, t0, false),
    (1, t0, false, t0 - {30 * day}, false),
]
var bad = 0
for (i, c) in cases.enumerated() where LevelPerkCardGate.shouldShow(
    shows: c.0, lastShown: c.1, claimed: c.2, now: c.3) != c.4 {{
    print("gate case", i, "wrong"); bad += 1
}}
exit(bad == 0 ? 0 : 1)
"""
import subprocess, tempfile
with tempfile.NamedTemporaryFile('w', suffix='.swift', delete=False) as f:
    f.write('import Foundation\n' + probe)
run = subprocess.run(['swift', f.name], capture_output=True, text=True)
check(run.returncode == 0, 'card gate: ' + (run.stdout + run.stderr).strip()[-400:])

keys = sorted(set(re.findall(r'tr\("((?:[^"\\]|\\.)*)"\)', perk)))
# The feature list passes its keys through tr(key).
keys = sorted(set(keys) | set(re.findall(r'\("[a-z.0-9]+", "((?:[^"\\]|\\.)*)"\)', perk)))
spanish = dict(L.entries('es'))
for code, _suffix, _table, name in L.TABLES:
    table = dict(L.entries(code))
    missing = [k for k in keys if L.decode(k) not in table]
    check(not missing, f'{name}: missing {missing}')
check(len(keys) == 26, f'expected 23 perk keys + Close, Later, Not now; found {len(keys)}')
check(all(L.decode(k) in spanish for k in keys), 'Spanish reference lacks a perk key')

if failures:
    for f in failures:
        print('FAIL', f)
    sys.exit(1)
print(f'ok   LevelPerkHarness: {len(keys)} keys in {len(L.TABLES)} tables, one TestFlight constant')
