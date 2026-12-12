# Demora iOS full redesign — review

## Start here
- **2.0.1 blocking fixes (2026-11-17, branch `fix/blocking-2.0.1`):** the
  owner reported much less reliable blocking in 2.0 (a spent limit not blocked
  with the app open; "Background blocking may be incomplete" with a small
  setup). Full review of the blocking code (seven areas), then the owner said
  "implement the full sweep of fixes". Spec and root causes:
  `docs/blocking-fixes-2.0.1.md`; decisions and checks in "2.0.1 blocking
  fixes" at the end. Not seen on a phone yet.
- **When & where is complete (step 6, 2026-11-12):** block rules and their
  check-in (`8318ebe` + review fixes `a01c8c6`): blocks save (chosen apps; a
  place or country; under any of only times run on their own); a met block
  goes Review → receipt → your stricter wait, like Block now; doubt counts as
  met for blocks only (approximate location, near a border); free time is
  proven unchanged against step 5. **Read "When & where: start here"
  (further down in this Start here) first**: what the feature is, the decisions worth your eye, and the
  phone test list for all six steps with your three examples end to end.
  Website privacy section drafted in `docs/website-privacy-location-draft.md`
  (not deployed). Nothing seen on a screen or with a real location.
- **When & where step 5 (2026-11-12):** countries from bundled offline
  borders (`a525219` + review fixes `53cef19`, `9141b00`): Natural Earth
  1:10m v5.1.2 (public domain), 946,468 bytes, decided on the iPhone with no network; a
  country counts only beyond ~3 km + the fix's accuracy from a border
  (disputed areas and missing enclaves: "can't tell"). Add condition →
  Country opens a searchable picker with iOS's names and "Use the country
  I'm in"; You → Credits. Nothing seen on a screen or tried with a real
  location. See "When & where step 5" at the end for decisions, review
  fixes, phone checks and what step 6 needs.
- **When & where step 4 (2026-11-12):** places and the one-shot location
  check (`f4aa920` + review fixes `ab2c566`, `3387a4d`): Add condition → Place opens a
  place sheet (centre from where you are now, 100 m–2 km, copy from another
  rule); Check in reads one foreground fix only when a place could change the
  answer (`3387a4d` adds: and uses are left), after an in-app card the first time; the iOS prompts are translated
  in all eight languages. Countries (step 5) and block check-ins (step 6) are
  still later; block rules can't be saved yet. Nothing seen on a screen or
  tried with a real location. See "When & where step 4" at the end for
  decisions, phone checks, privacy notes and what step 5 needs.
- **When & where step 3 (2026-11-12):** check-in and Today rows (`bf2d2ed` +
  review fixes `4784fe8`): Check in is on; the check-in sheet checks day,
  time and dates (no location yet), shows ✓/✗/? with reasons and starts free
  time with a hold; Today lists "Check in" rows under your limits; a running
  check-in session lives on its rule with End early. See "When & where
  step 3" at the end for decisions, phone checks and what step 4 needs.
- **When & where step 2 (2026-11-11):** editor, Rules card and summary sheet
  (`79e51ba` + review fixes `af71cf8`): When & where section after Schedules,
  New rule row, one-page editor (days, time, dates; place/country explained
  as later), summary sheet with Edit/Remove and Check in switched off. Block
  rules can't be saved until places arrive. See "When & where step 2" at the
  end for decisions, phone checks and what step 3 needs.
- **When & where step 1 (2026-11-11):** engine only (model, evaluator,
  check-in starts, per-day uses, capacity, `Tests/WhenWhereHarness.py`),
  `9151393` + review fixes `da7fe64`. No UI or location yet. See "When &
  where step 1" at the end for decisions worth the owner's eye and what
  step 2 needs.
- **State (2026-11-11):** every redesign build is now on `design/full-redesign`,
  ending with the **four-tab switch** (`748c488..afcf685`; see
  "Four-tab switch" below). Nothing pushed. Verify passes: all 34
  `Tests/*Harness.py`, both Swift harnesses, both localization checks,
  `git diff --check`, unsigned arm64 Debug and Release, then signed Debug.
- **Install:** signed Debug (**dev demora**, `may.latch.dev`) built and passed
  `codesign --verify --deep --strict`, but **it is not installed**: devicectl
  reported "iphone de may" as *unavailable* (error 4016), not locked. Connect
  or unlock the phone on the same network, then run the install command in
  `CLAUDE.md`. No simulator runtime is installed, so **nothing in the switch
  was seen on a screen**.
- **What to try on the phone, in order (four tabs):**
  1. Open dev demora. The bar shows **Today · Rules · Insights · You** (sun,
     list, chart, person). No Delays/Limits/Schedules/Settings tabs. Make
     text very large in iOS Settings once: labels wrap, they don't shrink.
  2. **Today**: no Insights/Help links at the bottom any more. Tap **Full
     day** next to "Today": the Calendar opens as a sheet with **Done**. Tap
     a day, then an item → its summary sheet. If it has a waiting change, **See
     in Changes** must close the Calendar and land on that change.
  3. Still in Calendar from Today: open a limit with extra time ready → **Get
     extra time on Today**. Both sheets must close and leave Today showing.
  4. **Rules**: Calendar and Conflicts in the header; New rule at the bottom.
     Open the Calendar there and repeat step 2 (it pushes inside Rules).
  5. **Insights**: opens the report directly as a tab. Switch to another tab
     and back: it must not reload from scratch. Open ⓘ About this data, then
     tap a widget: it lands on Today with the About sheet gone.
  6. **You**: as before (Ways to skip a wait, Approving for others,
     Notifications, App). Change **Language** in You → Appearance: every tab
     must switch language and You must stay on the Appearance page.
  7. **Dots**: ask someone to send you an approval request — Today's tab shows
     a dot (also while you are on Rules/You, within ~30 s). Approve or deny on
     Today: the dot goes. An invite to be someone's contact puts the dot on
     You instead. With VoiceOver the tab reads "…, Approval request waiting".
     Turn on Airplane mode: existing dots and rows stay, they don't flicker off.
  8. With a contact request already sent for a change, cold-launch the app
     offline: Changing soon must still show "Waiting for …" right away.
  9. Widgets: tap Now & next and Changing soon from Rules, Insights and You;
     each lands on Today / Changes with no stale sheet.
  10. Upgrade welcome (only if you reset the welcome marker or use **You →
      Developer → Setup demos (debug)** → migration): the card is "Four tabs
      now" with one line per tab, and day/night says "Rules → Day & night".
- **Decisions most worth your eye:** a language change still rebuilds the
  tabs (and so re-queries the private reports) — I kept this from before the
  switch so every string follows the language; the welcome's four tab lines
  show once instead of name + "Name — …"; the Day & night and Group wake-up
  list pages are gone (their rules are on Rules and the summary sheet);
  "Developer → Reset app (debug)" stays, DEBUG only.
- **Known limits:** nothing seen on a phone; no live contact/invite round
  trip; ~380 catalog keys are no longer used literally in source (some are
  used through variables), not pruned here.

### When & where: start here (all six steps, 2026-11-12)
**What it is.** Rules → New rule → **When & where**: up to four conditions
(Place, Country, Days, Time, Dates) joined by **all of** or **any of**, and
one outcome: **free time** (up to N min, N times a day) or a **block**
(chosen apps, until a time or for a length). Creating, editing or removing a
rule goes through the receipt and waits like any change. Using it is **Check
in** (rule sheet or a Today row): day/time/dates on the guarded clock, then
one foreground location reading only if it can change the answer, ✓/✗/? per
condition. Met free time starts with a hold, at once, capped and counted;
a met block goes Review → receipt → your **stricter** wait, like Block now.
Nothing about where you were is kept or sent; countries come from borders
built into the app.

**Commits.** Engine `9151393..da7fe64`; editor/card/sheet `79e51ba..af71cf8`;
check-in + Today `bf2d2ed..4784fe8`; places + location `f4aa920..3387a4d`;
countries `a525219..9141b00`; blocks `8318ebe`, `a01c8c6`; docs in the commit after.
Each step was freshly reviewed and verified (harnesses, both Swift
harnesses, localization checks, unsigned Debug + Release). **Nothing has
been seen on a screen or tried with a real location**; no simulator runtime
on this Mac.

**Decisions most worth your eye** (details in the step sections below):
blocks count what a reading can't rule out (San Ysidro counts for "In
Mexico"; Approximate Location ~12 km from a border); free time needs ~3 km +
accuracy from a border (Tijuana centre reads "can't tell"); a time change of
zone in the last 12 h must hold in both zones, uses too; block v1 is chosen
apps only and, under any of, only times run on their own; `sourceInformation
== nil` counts as a real fix; disputed areas follow Natural Earth (Simferopol
reads Russia); "Show on map" deferred; an older build can't read a state
with a *pending* When & where change (recovery, nothing lost).

**Before you start.** Install dev demora (signed Debug; command in
`CLAUDE.md`). Set **Rules → Your waits** to something short you can live
with for testing (e.g. Stricter: right away, Looser: 5 min), or use **Skip
delay (dev)** in Changes. Location tests need the real place; you can make a
test place where you are.

**Your three examples, end to end**
1. **"In Mexico AND Sunday → one free session a day, 1 hour max."**
   New rule → When & where → name "Sunday in Mexico" → **Add condition →
   Country** → search "mex" → México → Use this country → **Add condition →
   Days** → Sunday only → Then **Free time**, Everything, Up to 1 hr, Times a
   day 1 → **Review change**: "Looser change", "Add When & where rule: Sunday
   in Mexico. If in Mexico and on Sun: 60 min free, once a day." Hold. The card
   shows "Added in …"; after it lands, "In Mexico, on Sun · 1 hr free" and, on
   a Sunday, **1 left today**; Today shows "Sunday in Mexico · 1 left today ·
   Check in ›".
   - Not in Mexico (most tests): Check in → the first time the card "Demora
     checks where you are once…" → **Allow location** → iOS asks → "Checking
     where you are" → ✗ "You're not in Mexico" → **Not right now.** with Try
     again / Done. No Skip, no password, nothing to override.
   - To see it pass, make the same rule with **your** country. On Sunday:
     ✓ "You're in …", ✓ "It's Sunday", **You can have free time now.**, How
     long ≤ 60, "Ends at … · 1 of 1 today", **Hold to start free time** →
     "Free time is on until …"; Today's Now card shows the free period; the
     card chip "Free until …". After it ends: **You've used today's free
     time.** A Monday: ✗ "It's Monday" and **no location read at all**.
   - Within ~3 km of a border (or with Precise Location off, ~12 km): "?" **Too
     close to a border to tell**; nothing starts.
2. **"At my house (radius) OR after 22:00 → Instagram is blocked."**
   New rule → name "Instagram at home" → **Add condition → Place** → Home →
   **Set to where I am now** → 250 m → Use this place → **Add condition →
   Time** → **After 22:00**, drag To to 06:00 → **Any of these** → Then
   **Block** → Apps → Instagram → Until 07:00. The note says "From 22:00 this
   blocks on its own. At Home it starts when you check in." Review change:
   **Stricter change** (your stricter wait). After it lands:
   - **On its own:** at 22:00 Instagram is blocked until 06:00 without any
     check-in (the card chip "On until 06:00"); it appears in Calendar /
     Today's day thread under the rule's name and is **not** listed under
     Schedules (it changes only with its rule).
   - **At home, any time:** Today shows "Instagram at home · starts a block ·
     Check in ›". Check in → ✓ "You're at Home" → **Block 1 app until 07:00?**
     → **Review** → receipt "Stricter change · Start block: Instagram at
     home", Takes effect (now, or after your stricter wait), "Then runs until
     07:00." → **Confirm**. With "Stricter: right away": "The block is on
     until 07:00." With a stricter wait: "The block starts at …" and the card
     shows **Starts in …**; the rule's sheet shows the waiting change with See
     in Changes.
   - **Away at 23:00:** Check in → ✗ "You're not at Home", ✓ "Until 06:00" →
     **This block is on until 06:00.** "Its time blocks on its own, without a
     check-in." Nothing to start.
   - **Leaving home doesn't end it**; checking in again says it's on;
     **End early** (rule sheet) is a looser change that waits your looser
     delay.
   - **Doubt counts for a block:** Precise Location off → Check in at home: no
     precise-location prompt; ✓ "Close enough to Home to count for a block".
3. **"At school AND weekend → two free sessions of 30 minutes a day."**
   New rule → "School weekend" → Place School (set it while you're there, or
   use a test place where you are) → Days → **Weekend** → Free time,
   Everything, Up to 30 min, Times a day 2 → Review change (looser) → Hold.
   On a Saturday at the place: Check in → ✓ ✓ → hold → 30 min; after it ends,
   Check in again → **2 of 2 today**; a third time → **You've used today's free
   time.** Ending early doesn't give a use back. With Precise Location off iOS
   asks once for precise for this check; decline → "Needs precise location".
   Near the edge of the place: "?" "Location isn't precise enough here".

**Then, once each**
4. Editor: Add condition at four → off ("You can add up to four
   conditions."); five rules → New rule row off. A block without a place:
   "Use a repeating block for rules without a place."; any of + Days on a
   block: "With “any of”, a block can use times, places and countries, not
   days or dates."; no apps: "Choose at least one app."
5. Edit a rule (any change, including moving a place) → always **Looser
   change**; the card says "Loosens in …"; **Check in keeps working** with the
   old rule until the edit lands. Remove free time → stricter; remove a block
   → looser.
6. Settings → Demora → Location → **Never**: check-in shows "?" "Location is
   off for Demora. You can turn it on in Settings." — no prompt, no jump to
   Settings. Day/time-only free rules keep working.
7. Leave a check-in open 2 minutes, then hold / Confirm: it reads once more
   and starts only if still met; otherwise "Checked again. …". Close the sheet
   while "Checking where you are" spins: the location arrow goes away.
8. Change the iPhone's time by hand: "?" "Your clock was changed recently";
   nothing starts (free time or block).
9. Airplane mode: everything above works the same (no network involved).
10. VoiceOver: rows read "Met, In Mexico, You're in Mexico"; the hold becomes
    one "Start free time now?" confirmation; Large text wraps, never cuts the
    ✓/✗.
11. Languages (German, Polish, Hindi): iOS's location prompts are translated;
    country names follow the app language; long block lines wrap.
12. You → **Credits**: word list and Natural Earth borders.
13. Tell me if every check-in says **"This location looks simulated"** (the
    `sourceInformation == nil` decision) or if a reading near home is often
    "?" for free time.

### You: what to try on the phone (2026-11-08)
- **State:** foundations, Today, Rules, Insights and now the You build
  (`docs/you-redesign.md`) are on `design/full-redesign`; the You build is
  the commits after `d7dd92e` (see Sessions). Nothing is pushed. Verify
  passes: every `Tests/*Harness.py`, the two Swift harnesses, the
  localization check, `git diff --check`, and unsigned arm64 Debug and
  Release builds of the Latch scheme.
- **Install / run:** open `Latch.xcodeproj`, scheme **Latch**, Debug, on your
  iPhone. No simulator runtime is installed on this Mac, so nothing in the
  You build was looked at on a screen, and no live contact, email or relay
  round trip was made.
- **What to try on the phone, in order (You):**
  1. Tap the last tab (still labelled **Settings** until the four-tab
     switch). It opens **You**: Ways to skip a wait, Approving for others,
     Notifications, App, and a footer with the version, Privacy and Word list
     credits. With no ways yet the card says "Nothing can skip a wait yet."
  2. **Add a way to skip a wait → A password.** Name it, type it twice, tick
     only **Limits**, Continue. The receipt is the last step inside the same
     sheet: "Looser change", the landing time, **Hold to confirm**. Hold. The
     row appears dimmed with "Added …"; tapping it opens Changes on that
     change.
  3. Add **Someone you trust** with a friend's Demora code (Your code is
     shown under Approving for others). Without email configured there is no
     Email/Demora switch. If contacts were paused, the receipt has a second
     line, "Also turns on contact approvals". The row then reads "Waiting to
     accept" until they accept.
  4. Once a way exists (or skip the wait with **Skip delay (dev)**), open its
     row: the checklist shows what it may skip **now**. Change it, **Save
     changes** → receipt. Narrowing a contact is a stricter, one-tap
     Confirm; a password or phrase edit stays "Looser change" (owner answer
     1). The page then shows "From …: …" above the unchanged checklist,
     with **See in Changes**.
  5. On a password, **Change the password**: current, new, confirm, **Change
     now**. It changes right away; what it may skip doesn't. A wrong current
     password says so.
  6. **Remove…** on any row → receipt with a plain **Confirm** (stricter).
  7. With a looser change waiting and a way that may skip it, tap **Apply
     now…** in Changes (Today → All, or a rule's pending line). One sheet
     opens: the change on top, then only the allowed ways. With exactly one
     usable way it opens straight on it. Type the password: wrong clears the
     field and says so; right closes the sheet and the change lands.
  8. Phrase: the word-by-word entry shows "Word 1 of 50" and mistakes left;
     paste is not offered.
  9. Contact: send a request, close the sheet, then tap "Waiting for …" on
     the change: it reopens on "Sent · waiting". Apply now on the same change
     still lists your password and phrase. Approve on the other phone.
  10. Extra time on Today with a password/phrase/contact step opens the same
      sheet on that step ("Extra time · Games · +15 min").
  11. **Contacts can approve · On** row → receipt: off is Confirm, on is Hold.
      While off, contact rows say "Paused" and Apply now lists no contacts.
  12. Ask someone to add you as their contact: an invite card appears at the
      top of You (the tab shows a dot). **Block** asks once.
  13. Notifications: the two toggles sit on You. **Appearance**: theme tiles,
      Blue/Brick swatches, Regular/lowercase and week start apply at once;
      the preview card follows. **Prevent disabling**: one page; Request
      access goes through the receipt; "Enter passcode" stays immediate.
  14. **Help & guide → How Demora works**: four pages. The Guide now names
      Today, Rules, Insights and You.
  15. The **Delays** tab still has its delay rows; its override part is one
      row that opens You.
- **Decisions most worth your eye:** the "Changes to your ways can never be
  skipped" line was false and now reads "Changes to passwords, phrases and
  what anyone may skip can never be skipped early." — adding, removing or
  pausing **contacts** can be skipped early by a way allowed "Trusted
  contacts", which new contacts are by default (engine unchanged; see the You
  review fixes); tapping one contact in the skip sheet checks only that
  contact; the tab label stays "Settings" until the switch.
- **Known limits:** nothing checked on a phone; no contact/email round trip;
  the walkthrough's remaining branches and the legacy Limits/Schedules
  screens go at the four-tab switch (list in "You build").
- **Housekeeping:** build products are in the session scratchpad, outside the
  repo.

### Insights: what to try on the phone (2026-11-04)
- **State:** foundations, Today, Rules and now the Insights build
  (`docs/insights-redesign.md`) are on `design/full-redesign`; the Insights
  build is the commits after `32abd2a` (see Sessions). Nothing is pushed.
  Verify passes: every `Tests/*Harness.py`, the two Swift harnesses, the
  localization check, `git diff --check`, and unsigned arm64 Debug and Release
  builds of the Latch scheme.
- **Install / run:** open `Latch.xcodeproj`, scheme **Latch**, Debug, on your
  iPhone. No simulator runtime is installed on this Mac, so nothing here was
  looked at on a phone screen; the report was only rendered as synthetic macOS
  pictures.
- **What to try on the phone, in order (Insights):**
  1. On Today, scroll to the bottom and tap **Insights** (still a link there
     until the four-tab switch). The page opens with **Insights**, a refresh
     arrow and an ⓘ. While iOS draws the report you should briefly see
     "Loading your usage…"; once the report appears it must be gone. If the
     line stays visible *behind* drawn charts, tell me: that drops decision I9.
  2. **Day** (selected first): the big total says "Today so far", with "Your
     daily average last week" under it when last week is fully reported. The
     chart card pages with ‹ ›; tap a bar to see that day. A day iOS only
     partly reported shows a "Partly reported" chip; full days show nothing.
  3. **Week**: "LAST 7 FULL DAYS · dates", the total, "… a day", and one
     sentence such as "↓ 2 h 10 min less than the week before (−9%)" in plain
     ink. Tap an older bar in **Four weeks**: the title switches to its dates,
     and the oldest says "No earlier week to compare."
  4. **Trends**: the same Four weeks card on top, then Compared with the week
     before, Day by day (tap a day for both figures), Highs and lows, Weekday
     patterns, Biggest app changes, Your starting point and How complete this
     is (the calendar of dots and the three counts). Pick another week above:
     every card follows it. There is no "Back to usage" any more.
  5. In **Most used apps** (Day or Week) tap an app: the whole view scopes to
     it (name + **All apps** under the switch), Most used disappears, and
     Day/Week/Trends all stay on that app. **All apps** returns.
  6. Tap ⓘ **About this data**: five short sections, then **Your starting
     point** with Add or Edit. Add an estimate, Save, close the sheet: Trends →
     Your starting point shows it ("You estimated 21 h a week…"). Edit again and
     switch it off to remove it; Trends then shows the one-line hint instead.
  7. Tap the refresh arrow a few times quickly: one light tap each, the report
     refreshes without blinking away or looping.
  8. Change appearance (dark), accent (red) and language (try Deutsch and
     हिन्दी) and come back: report colours and words follow; long German lines
     wrap, numbers never truncate.
  9. Largest text size: the switch spans the width, bars scroll sideways with
     big targets, figures stack. VoiceOver: switch → scope → hero (one element)
     → chart bars (date, value, "Partly reported" only when it applies).
  10. Debug build without Screen Time access (or after revoking it): Insights
      shows "Insights needs Screen Time access." with **Go to Today**.
  11. Onboarding/welcome estimate step and the Guide's **Insights** entry now
      point to "Insights → About this data".
- **Decisions most worth your eye:** "Insights" is translated as a stats word
  (Estadísticas, Einblicke, Statistiques…); "The week before" is translated as
  "the 7 days before" so it can't read as a calendar week; under a minute
  reads "0 min"; a change under 1 % drops the percentage; Today's link now
  reads "Insights"; About this data keeps the approved "Demora can't read,
  save or send it." (the reviewer suggested softer wording).
- **Known limits:** nothing checked on a phone; the loading line's behaviour
  needs the device check (I9); `canRefresh` still uses Today's tab until the
  four-tab switch; highs-and-lows weekdays aren't bold.
- **Housekeeping:** build products and preview pictures are in the session
  scratchpad, outside the repo.

## Sessions
| Session | Scope | Commits | Status |
| --- | --- | --- | --- |
| Foundations build | Tokens, type, components, text case, tab bar; three review fixes | `7af8f65`, `46181bc`, `b15b244`, `d448215`, `5fad6e0`; fixes `3d25eda`, `23ba309`, `a59969f` | Done, reviewed and fixed |
| Today build | Pure logic, change receipt, Changes ledger, Today layout, report restyle, extra time moved | `82181d3`, `f3cbd3f`, `2548ac8`, `e16fe23`, `3180864`, `f38951e`; review fix `d2f8329` | Done, self-reviewed and fixed; awaiting the main session's review |
| Rules build | Pure logic, Rules tab, summary sheet, editors, receipts and Changes copy, dead editor removed | `90e5f42`, `660ec07`, `b4345ae`, `f5d7e54`, `ea16ed1`, `c79d334`; review fixes `61681ee` | Done, reviewed and fixed; awaiting the main session's review |
| Insights build | Pure logic, host header/loading line/About sheet, Day · Week · Trends report, copy elsewhere, README/status | `46eb366`, `680d09e`, `619a77d`, `a20433e`, `d065979`; review fixes `ec80259` | Done, reviewed and fixed; awaiting the main session's review |
| You build | Pure logic, You page, Skip the wait sheet, add/edit/remove with receipts, Help and Guide copy, duplicate screens removed | `4492d82`, `562bc69`, `f8994c9`, `41e7d00`, `b62f699`, `e86f704`; review fixes `17ec17f` | Done, reviewed and fixed; awaiting the main session's review |
| Four-tab switch | Dead beta/language screens, four tabs + tutorial retirement + Calendar restyle, dead list pages, copy; started by Codex, finished by Claude | `748c488`, `9a7d236`, `f061030`, `5cc01b1`; review fixes `afcf685` | Done, reviewed and fixed; signed build not yet installed (phone unavailable) |
| When & where step 2 | Editor, Rules card and section, summary sheet, owned windows, copy, presentation harness | `79e51ba`; review fixes `af71cf8` | Done, reviewed and fixed; nothing seen on a screen |

## Foundations build (2026-11-02)
| Decision | Why | Done? |
| --- | --- | --- |
| Palette lives in `InkPalette` as plain hex pairs; `Ink` builds colours from it | One place to edit, and the contrast harness reads the same numbers the app uses | Yes |
| Dark tint 12 % (spec: 22 %) | At 22 %, red text on its tint is 3.81:1 and ochre 4.33:1, under the 4.5:1 body target; 12 % passes all 92 pairs (tightest 4.56:1) | Yes |
| `faint`, `rule`, `surface` alias the new `inkSoft`, `hairline`, `card` | Spec: thin aliases. `inkSoft` and `hairline` differ slightly from the old values (darker secondary text for contrast; slightly lighter rules) | Yes |
| `danger`, `hero*`, `buttonText` keep their old values | They're retired in the spec but still drawn by current screens; changing them now would restyle screens outside this step | Yes — remove when screens move |
| `loosen` follows the accent through `@AppLoosen` | Same reactive pattern as `@AppAccent`, so changing the accent updates views without a defaults read | Yes |
| Contrast harness also checks paper labels on full-strength fills and large serif ≥ 3:1 | Buttons and the HoldButton fill put paper-coloured text on accent/loosen; every pair meets 4.5:1, so 3:1 large is implied but kept explicit | Yes |
| `DemoraType` is an enum of styles with `.demoraType(_:)` applying font and tracking | Tracking (−0.6 page title, +0.6 label) can't live in a `Font` | Yes |
| SF Pro styles name `design: .default` explicitly | The app root applies `.fontDesign(.serif)`; an explicit design is needed to get SF Pro. Not checked on screen | Yes — confirm on device |
| Components go in a new `Latch/DemoraComponents.swift`, tokens and type stay in `Theme.swift` | Keeps `Theme.swift` readable; spec §8 names `Theme.swift` for both | Yes |
| `DemoraPrimaryButtonStyle` and `EmptyStateView` moved into the components file | One home for the shared components; their names and call sites are unchanged | Yes |
| `CountdownProjection` is a pure enum; `CountdownText(to:style:)` uses it; `style: nil` leaves the font to the caller | `PendingChangeRow` keeps its exact title2 serif look; the projection is tested natively | Yes |
| `CountdownText` reads `Date.now` once instead of twice | Both ends of the interval share one system instant; the old code's two reads differed by microseconds | Yes |
| `CountdownText` holds at 0:01 and leaves the due state to the caller; `CountdownRing` shows the existing "Applying…" when due | Matches the row's current behaviour and reuses a translated string | Yes |
| `HoldButton`: VoiceOver or Reduce Motion → a plain button with one alert; Switch/Voice Control get the alert through an accessibility action | Spec §9 and today §5.10; people who can't hold still get a deliberate step | Yes |
| `HoldButton` takes the confirmation question from the caller | The question depends on the change ("Confirm looser change?" belongs to the receipt, built with Today) | Yes |
| `StateChip`: active = accent, blocked/loosening = loosen, free = free, upcoming/neutral = inkSoft with a hairline outline | Spec §4 colour rules; inkSoft has no tint pair, so an outline keeps it quiet | Yes |
| `DayChips` uses `Set<Int>` (1 = Sunday … 7 = Saturday) and the user's first weekday; the last day can't be cleared unless `allowsEmpty` | Matches the saved rule models (`weekdays: Set<Int>`) and their non-empty validation | Yes |
| Day chip circles inscribe in their cell (44 pt where there's room) | On the narrowest phones seven 44 pt circles plus gutters don't fit; the cell keeps a 44 pt height. Not checked on an SE | Yes — check on SE |
| Buttons (primary, HoldButton, empty-state action) use SF Pro semibold | The spec gives sentences to SF Pro and lists no button style | Yes — owner may prefer serif |
| `EmptyStateView` is now a paper card with an optional action, at all three current call sites | Spec: restyled into a PaperCard with one action. Home's "No limits yet" still sits inside its old ruled section until Today is built | Yes |
| Only "Confirm" was added to the string tables | Other component strings reuse "Cancel" and "Applying…"; screen copy comes with each screen | Yes |
| Text case: default is regular via `TextCasing.fallback`; unreadable stored values also fall back to regular | `@AppStorage` never writes its default, so a stored value is a real choice and is kept (F3). A corrupt value isn't a choice | Yes |
| Tab bar restyled in place: SF labels, accent selected, inkSoft others, equal 18 pt icons, hairline, selection bar removed, badge dot in `loosen` | Visual only: same five items, order, bindings, lock, badge counts and accessibility; a source guard checks that | Yes |
| Four-tab switch not done | Out of scope (spec §7: last integration step) | Follow-up |
| Report extension palette copy not done | Brief: don't touch `LatchReport/`; spec §8 asks for it | Follow-up |
| No fade-in on cards (spec §9 "cards appear with a 0.2 s fade") | That's a screen transition; it belongs with each screen's build | Follow-up |
| No visual check of anything | No iOS Simulator runtime on this Mac and no device in this session | Limit |

## Foundations review fixes
| Bug | Fix | Test |
| --- | --- | --- |
| `CountdownText` read the clocks only in `body`; with an unchanged deadline SwiftUI could skip it and keep a stale projection (e.g. 0:00 after a clock change while not yet due) | The projection is taken in `init` (runs on every parent redraw) and stored as the view's input; `CountdownRing` passes its tick's clocks so ring and text agree (`3d25eda`) | `FoundationsComponentsHarness`: compiles the real `CountdownText` and checks a redraw after the guarded clock moves re-projects; guards that `body` doesn't read the clocks |
| `DayChips` used the device calendar for week order and day names, ignoring the in-app "week starts on Monday" setting and the in-app language | Pure `DayChipsCalendar` builds the calendar from the environment locale with `firstWeekday` from `weekStartMonday`, as the month calendar does (`23ba309`) | `FoundationsComponentsHarness`: natively checks order for both week starts and Spanish/German names; guards against `Calendar.current` in `DayChips` |
| Home's "No limits yet" card was still wrapped in `demoraSurface()`, drawing a second rule and extra padding | Removed the wrapper (`a59969f`) | `FoundationsComponentsHarness`: fails if any screen wraps `EmptyStateView` in another surface (confirmed it catches the old code) |

## Today build (2026-11-02)
| Decision | Why | Done? |
| --- | --- | --- |
| Pure decisions live in `Latch/TodayPresentation.swift` (Foundation only): `NowSummary`, `DayThread`, `LedgerGrouping`, `ReceiptPlan`, `TodayTimeText` | `TodayPresentationHarness` compiles the file as it is, with no stubs; the views only translate and draw | Yes |
| The spec's `NowSummary.make(state:blockedLimitIDs:wakes:now:)` is a thin adapter in `HomeView.swift` over a pure `make(items:spentLimitNames:wakes:now:)` | The adapter needs `LatchState`; the priority logic doesn't, so it can be tested natively | Yes |
| A running free period outranks spent limits (table row 6 before row 5) | Limits don't block in a free period, so "Games is used up" would be wrong there. Active blocks still lead | Yes — owner may check |
| "and N more" is used on row 4 (three names, then "and 2 more"); row 3 shows only the time left | Row 3 is exactly one block, so "and 2 more" can only belong to the several-blocks list | Yes |
| "Your apps open at" uses the latest of the running wake waits | Some apps open earlier, but the sentence says when your apps (all of them) open | Yes |
| A wake group with a 0-minute wait shows no "wait" fact | A 0-minute wait opens on the tap; "wait 1 minute" would be invented | Yes |
| Unblock sessions are their own item kind: on the day thread, but neither a block nor a free period in the Now card | An unblock session lifts blocks on chosen apps; calling it a free period would overstate it | Yes |
| The Now card drops blocks under an active free rule on a higher layer (sleep 0, recurring 1, planned 2, session 3); on the same layer, and for schedule priorities you chose, it keeps the block | Matches how the shield plan layers them without re-implementing per-app precedence, which depends on opaque selections | Limit — same-layer ranks and promotions not resolved |
| "Used up" mirrors the shield's baseline, read in event callbacks: the monitor's blocked list and 0-minute limits, minus limits with extra time running; a blocked split portion reads "used up for now" with no "Resets at midnight" | Same sets `ShieldController.apply` uses; the host never sees usage | Yes |
| Sleep blocks join the day sources: global sleep from its start to the wake hour (as the shield plan reads it); day & night groups mirror `sleepIsActive` | Spec lists sleep in rows 3 and in the thread; the old day line had no sleep, so this reuses the existing rule logic as intervals | Yes |
| Times on another day carry their weekday ("until Tue 07:00"); a week or more away carries the date | Otherwise a block past midnight reads "until 07:00", which looks like this morning | Yes |
| Tapping the Now card opens Schedules (blocks, free periods) or Limits (used up) | The Rules summary sheets don't exist yet; wake states aren't tappable | Interim — Rules build |
| Now-card countdowns use `Text(timerInterval:)`; extra-time waits use `CountdownText` | Block ends and projected wake releases are wall-clock; the extra-time release is a TimeGuard deadline | Yes |
| Day thread: at most 5 items, keeping everything on now and upcoming first, then the most recent past; "now" sits before the first upcoming item; "Full day" always shows and opens Schedules | Today is about now and next; the calendar lives on Schedules until Rules exists | Interim — Rules build |
| Ledger groups and landing times use the stored `appliesAt` (spec); the countdown keeps its TimeGuard projection; "Later" starts 7 days ahead; due changes count as "Within the hour" | Spec §5.9 and §5.10; the two only differ after a clock change | Yes |
| Receipt: looser changes always hold to confirm, even with no wait; stricter removals (a contact, a recurring free period) confirm with one tap | T3 and plan D9's 2026-11-02 correction; a 0-minute looser wait is still a loosening | Yes — owner may check |
| Receipt never says "about" | The preview uses the same policy and clock offset as the queue, so it can't differ from the stored time by a minute | Yes |
| Receipt refreshes its "Takes effect" each minute while open; a refusal (already pending, monitoring limit) shows on the receipt and clears the app-wide alert | §5.10: keep the sheet and show the message inline | Yes |
| The legacy tutorial keeps queueing directly from the limit editor and recurring list, and keeps its inline delay hints | Its steps advance on the queued change and highlight specific buttons; a receipt sheet would break the scripted flow | Yes |
| Receipt copy says "You can cancel it from Today" while the tab is still labelled Home; the app-wide "already pending" notice still says "Home tab" | Approved copy; the tab rename comes with the four-tab switch, when both should be reread | Flag for owner |
| HoldButton's success haptic and `model.queue`'s success haptic both fire on a held confirm | Changing `AppModel.queue` would change every other editor's feedback | Limit |
| `ChangeRow` takes `PendingChangeRow`'s inputs plus the waiting request; the legacy tutorial Home keeps `PendingChangeRow` | The tutorial Home must render unchanged | Yes — retire with the tutorial |
| Bulk cancel in the ledger asks once ("Cancel these changes?"); a single Cancel stays immediate | Spec §5.9 | Yes |
| "Waiting for Alex" uses the saved contact names on the sent request (joined with commas); with no name it says "Waiting for approval…" | The request stores contact IDs; the stored name is what the app already shows | Yes |
| The ledger owns its override and contact sheets | Sheets attached to Today's root don't reliably present over a pushed page | Yes |
| The ledger shipped unwired in its own commit and was wired into Today in the next | Steps were built and verified in the brief's order | Yes |
| Legacy Home now keeps only what it showed during the tutorial; the old wake button, usage card, sessions list and 24-hour bar (`HomeDayTimeline`, segment helpers) are gone | Those branches never rendered in the tutorial and are replaced on Today. `HomePresentationHarness` drops the segment checks and now checks the Now card's Wake up and the wait each tap starts | Yes |
| Attention card holds the Screen Time permission and background-monitoring banners | Recovery is handled at the app root, which doesn't show Home | Yes |
| No "Usage isn't available right now" state | The host can't tell a missing report from an empty one without a readiness signal, which the privacy rules forbid; the report's own note covers it | Limit |
| Inbox card reads "A contact asks to apply …" when the requester has no name | Never show an empty name | Yes |
| Usage report card: no header or refresh arrow (Amendment I6), "Your limits" header above it, paper card, note now says "pull down to refresh" | The old note pointed at the removed Refresh button | Yes |
| Extra-time gate routing moved into `ExtraTimeRoute`; a pending contact request shows "Waiting for a trusted contact" and reopens it | Same steps and gates as the Limits tab had | Yes |
| Report rows: "No data yet" when none of the limit's apps or categories appear in today's data; spent rows are a full `loosen` bar with "Used up"; a 0-minute limit reads "Used up" | Missing is unknown, not zero. A site-only limit was never counted by this report, so it now says "No data yet" instead of "0 of 30 min" | Yes |
| `LatchReport/ReportTheme.swift` copies only the seven `InkPalette` pairs the report draws with; the harness fails if any drifts | The extension doesn't import the app (foundations §8) | Yes |
| The report localization generator now also scans `LimitsUsageView.swift` | Its copy ("No limits yet", "Blocked") was never translated | Yes |
| Home's bulk-apply notice is now translated | Its key had no entry in any table (the tables held an older wording) | Yes |
| No visual check of anything | No iOS Simulator runtime on this Mac and no device in this session | Limit |

## Today review fixes
A fresh reviewer read the whole Today diff. Fixed (`d2f8329`), each with a regression check in `TodayPresentationHarness`:

| Bug | Fix | Test |
| --- | --- | --- |
| Extra-time rows read the sent contact request (which decodes saved state and reads TimeGuard) while drawing | Today reads it in `refreshSnapshot` and passes a set to the rows | Source guard: no `ContactsRelay.` in `ExtraTimeRows` |
| A free session over a recurring block still said "<block> is on until …" | Items carry their effect layer; an active free rule on a higher layer clears lower blocks | Native: free session over recurring → free period; later-layer block survives a planned free window; same layer keeps the block; a finished free session clears nothing |
| A limit with extra time running still read "used up for today"; a blocked split portion read "Nothing is blocked" | Spent sets mirror `ShieldController.apply`; portions read "used up for now" | Native: portion only / day wins over portion / mixed; source guard on the snapshot reads |
| "Add a daily time limit." (first-limit card) had no translation in any table | Added in all seven | Every `tr()` key in the Today files is checked in all seven tables |

Not changed: removing a contact or a free period confirms with one tap (plan D9 correction); the ledger groups by the stored `appliesAt` (spec §5.9), so after a clock change its group can disagree with the countdown — logged above.

## Rules build (2026-11-02)
| Decision | Why | Done? |
| --- | --- | --- |
| Steps built in the brief's order, one commit each: pure logic, Rules tab, summary sheet, editors, receipts/copy, dead editor removal | Each verified before the next | Yes |
| Pure decisions in `Latch/RulesPresentation.swift`; `RulesPresentationHarness` compiles it with the real `SharedModels` and `SchedulePrecedence` | §7 names these functions; only opaque tokens and the guarded clock are stood in | Yes |
| Next start, window activity and the four editors' validity were lifted and checked for equivalence against frozen copies of the old view code (23k time comparisons, 1,152 limit and 512 repeating drafts, every planned and session case) | §7/§8: no logic moves except pure lifts with equivalence tests | Yes |
| Pure Rules logic takes a `translate` closure instead of calling `tr` | The harness then checks the exact English lines ("30 min a day · 4 apps, 1 category") with no app | Yes |
| Counts say "1 website" / "%d websites", not the spec's "%d sites" | The existing German "%d sites" entry reads "%d-Standorte" (locations); a new key avoids it | Yes |
| Polish counts read "Aplikacje: %d" | Polish needs three plural forms; the app's tables have one entry per key | Yes — native speaker may refine |
| Fixed "OK" in German, French, Polish and Turkish (was "- Ich bin nicht mehr da.", "Très bien.", "Dobrze.", "iyi") | Machine-translation slips; Rules' recheck alert shows this button | Yes |
| Tab 1 keeps its "Limits" label and icon until the four-tab switch | The tab bar is part of that switch (foundations §7) and FoundationsComponentsHarness guards the five tabs | Flag for owner |
| The Blocked chip uses the same sets as Today's Now card: spent for the day unless extra time is running, plus split portions blocked for now | Spec says `loadBlockedLimitIDs()` or 0 minutes; the Today review fix (d2f8329) showed that set disagrees with the shield when extra time runs | Yes |
| No read-only "recovery" Rules | The app root already replaces every tab with "Your setup is safe" while state can't be read, so Rules never shows then | Yes |
| The ledger's `scrollTo:` came with the Rules tab (spec step 5) | Card pending lines need it from the first Rules commit | Yes |
| The Conflicts dot and the editor's overlap note use `SchedulePrecedence.conflicts` | Same definition as the Conflicts page: two blocks of the same kind on the same apps don't conflict | Yes |
| Rules reads sent contact requests for the ledger but doesn't clear finished ones | Clearing stays with Today, which already does it on each load | Yes |
| A queued "Block now" is its own card (`RuleRef.queuedSession`, by change ID) | A session only gets its ID when it starts | Yes |
| Queued planned windows and sessions show as dashed cards at the end of Planned | Spec §5.4 shows queued additions; §5.3's Planned row didn't list them | Yes |
| `EmptyStateView` gained an optional second action | Rules' first use offers "Add a daily limit" and "Repeating block" (§6); default unchanged | Yes |
| Day & night chip: "Opens 7:42" only while a wait runs; a group waiting for its tap has no chip | Wake up lives on Today; a chip saying "Opens" without a time would be invented | Yes |
| Your waits pending line reads "Changes in …" | The spec's pending verbs are about rules; a delay-policy change is neither looser nor stricter on a rule | Yes |
| Now card: one block or a free period opens that rule's sheet; several blocks, or more than one used-up limit, switch to Rules | The sentence names one rule only in those cases; a list of rules belongs to Rules | Yes |
| Today items map to rules by their existing IDs (`RuleRef(todayItemID:)`, tested) | No new identity is stored; the thread already carries each rule's ID | Yes |
| Calendar items open the sheet outside the tutorial; on the Schedules tab "See in Changes" goes to Today | The Schedules tab has no ledger of its own until the four-tab switch | Interim — four-tab switch |
| "Get extra time on Today" switches to Today but doesn't scroll to the extra-time row | Scrolling another tab needs new cross-tab state; the row sits right under Your limits near the top | Limit |
| The summary sheet's per-limit wake-up row pushes the existing group wake editor inside the sheet | R7: only limits that already use it, kept editable | Yes |
| The legacy tutorial keeps the old limit and recurring editors (`TutorialLimitEditorView`, `TutorialScheduleEditorView`) | Its steps highlight the old Remove button and expect a direct queue (R10); both go at the four-tab switch | Interim — four-tab switch |
| The first-problem line shows only after something in the draft changed | A fresh "New daily limit" would otherwise open with "Give it a name." before you've typed; Review change is disabled either way | Yes |
| Sheet editors with an edited draft can't be swiped away | Cancel asks "Discard your changes?"; a swipe would skip that question | Yes |
| Pushed editors (Your waits, priority, per-limit wake-up, legacy wake/sleep from the Schedules tab) have no Cancel or discard question | The back button leaves them; a custom back button would replace the system one | Yes |
| DurationControl: − / + snap to 5 minutes, hold repeats on iOS 17+, tapping the value shows the existing wheels | iOS 16 has no repeat behaviour for buttons; the wheels still reach any value | Yes |
| The wake wait uses DurationControl everywhere `WakeTimingEditor` is used (day & night, per-limit, onboarding) | Spec §5.7 lists the wake wait as a DurationControl user; one control for durations | Yes |
| `WakeTimingEditor` weekdays use DayChips | Replaces seven toggles; same `Set<Int>`; DayChips can't clear the last day, which an empty set would have made invalid anyway | Yes |
| Plan a block's three types are a check list, not a segmented control | "Only these apps / All except these / Free period" overflow a segmented control in German and Hindi | Yes |
| New repeating block keeps the old defaults: "All except these", 22:00–07:00, every day | Behaviour unchanged; the overlap note and receipt show what it will do | Yes — owner may prefer "Only these apps" |
| Legacy wake/sleep: an invalid app scope reads "Choose at least one app." | The old editor only disabled its button; the scope can fail for several reasons, this is the common one | Yes |
| The day & night editor's first problem reuses its existing error sentences verbatim, in the old order | Category-wide fallback errors must stay exactly as they were | Yes |
| ChangeReceiptRequest gained `note` (session length) and `canQueue` (re-check before queueing) | Spec §5.7 D asks for the session line; §5.7 E asks for guards before the receipt and again before `queue` | Yes |
| Conflicts page and priority editor restyled with the new page; the bounded list of 40 kept | §5.8, §5.7 J | Yes |
| Calendar itself is not restyled beyond its items opening the summary sheet | Visual-only work outside the critical path; kept for a later pass | Follow-up |
| The Schedules tab's Sessions list and Day & night page stay until the four-tab switch, but their End early and Remove group now use the receipt | §8: Schedules keeps working until then; §5.9 site 18 and D9 | Yes |
| The tutorial's own limit and recurring editors keep their inline delay hints (`TutorialLimitEditorView`, `TutorialScheduleEditorView`) | Today build decision: the scripted steps rely on them; they go with the tutorial | Interim — four-tab switch |
| The old "…Cancel it on the Home tab first…" key stays in the tables, unused | Spec §8/§10 removes orphaned keys only after the You build | Follow-up |
| `PreventDisablingView`'s "Home tab" copy is untouched | It belongs to the You spec, not §8's list | Follow-up (You) |

## Rules review fixes
A fresh reviewer read the whole Rules diff (5aa9c3d..c79d334). Fixed in `61681ee`, each with a guard in `RulesPresentationHarness`:

| Bug | Fix | Test |
| --- | --- | --- |
| Today's "Set your first limit" card lost its "Add a daily limit" button: `EmptyStateView`'s new `secondaryAction` captured the unlabelled trailing closure (backward matching), leaving `action` nil | Label `action:` at the call | Every `EmptyStateView` with `actionTitle:` must label `action:` and take no trailing closure (confirmed it catches the old call) |
| The summary sheet refreshed from the state about to be replaced (`$state` publishes before the change), so chips and the extra-time row lagged one refresh | `refresh($0)` with the published state, as Rules does | Source guard on `.onReceive(model.$state) { refresh($0) }` |
| An open sheet for a queued Block now said "This rule has been removed." the moment the session started (it gets a new ID) | The sheet remembers the queued change and follows it to its session (same name, kind, apps, started after queueing) | Native: follows when applied; unchanged while waiting; ignores an older same-named session; nothing remembered → unchanged |
| Removing an extra-time use read `steps[index]` from rows that can outlive the removal for one update | Bounds-checked `step(_:)`, `update(_:)` and `field(_:_:)` | Source guard: no other `steps[index]` reads on that page |
| Legacy wake/sleep said "Choose at least one app." for any invalid rule | Wake names a bad latest time; sleep names a start equal to the wake-up hour | Source guards on both messages |
| Websites: a site could be queued twice ("www.reddit.com" vs "reddit.com"), a waiting row showed the raw text, and a waiting add read "Tightens in" | Queue the normalized address (the engine saves it normalized anyway), check waiting adds in `canAdd`, label "Added in" / "Removed in" | Source guards on the normalized queue and `canAdd` |
| A harness check ("each editor uses its lifted validity") passed if the call appeared anywhere in the file | Check only inside each editor | The check itself |

## Insights build (2026-11-04)
| Decision | Why | Done? |
| --- | --- | --- |
| Steps built in the brief's order, one commit each: pure logic, host, report, copy, docs | Each verified before the next | Yes |
| Pure display logic in a new `LatchReport/UsageFormat.swift` (`UsageFormat`, `UsageComparisonText`, `UsageWeekComparison`, `UsageCoverageLabel`, `UsagePeriodName`); the segment model `UsageInsightsSelection` sits with `UsageDashboardPresentation` | Foundation only, so the harnesses compile the real files with no stubs; the views only draw | Yes |
| Pure text takes a `translate` closure (the views pass `insightsText`) | The harnesses check the exact English sentences; same pattern as the Rules build | Yes |
| The localization generator also scans `UsageFormat.swift` and `UsageDashboardPresentation.swift` for `translate(…)`, `format(…)`, returned and assigned literals; SF Symbol names are skipped | Keys that live in pure logic would otherwise go untranslated in the report | Yes |
| The generator's `--patch` output is applied with a small checker (`apply_report_patch.py`, scratchpad) that refuses unless every `-` line matches the file | No `apply_patch` tool on this Mac; the snapshot is still never hand-edited | Yes |
| Durations: whole minutes, "%@ h" for exact hours ("21 h"), "%@ h %@ min" otherwise; under a minute reads "0 min" | Spec examples ("21 h a week"); floor matches the old helpers and the shield's minute accounting | Yes — owner may prefer "<1 min" |
| Missing durations read "No data yet" in sentences and VoiceOver, "—" in tight chart captions | Spec §5.4 / §6; a dash is never a zero | Yes |
| Comparison: within one minute either way is "About the same as the week before"; the percentage is omitted when the week before was zero or when it rounds to under 1 % | "(0%)" next to "3 min less" reads as a contradiction | Yes |
| Signed values use the real minus sign (−) | Typography; VoiceOver reads it as minus | Yes |
| "Daily average: 3 h 6 min (−19 min)" uses a signed duration, not an arrow | An arrow character inside text is read as "down arrow"; the main sentence keeps the SF Symbol hidden from VoiceOver | Yes |
| Estimate comparison within a minute reads "%@: about the same as your estimate." (new key) | Spec gives only less/more; "0 min less" would be odd | Yes |
| `baselineDifference(for:)` replaces `baselineDifferenceMinutes`; nil without an estimate, for an incomplete or non-seven-day period; app scopes never carry an estimate (`configuration(baseline: nil)`) | One rule for Trends and the model; any complete selected week compares, not just the latest | Yes |
| Week hero without a total: "No full week yet" until any past day has data, then "No data yet" | The spec's "No full week yet" is for a new install; for an old empty week it would be wrong | Yes |
| "Last 7 full days" names the latest period; "The week before" names the period right before the picked one; others use their dates | Spec I10; the review showed a fixed "The week before" clashed with the sentence once an older week was picked | Yes |
| Heaviest weekday: only weekdays with two or more full days; ties keep the first weekday in calendar order | Spec §5.7.5 and §7 | Yes |
| The segment control's pill is 36 pt inside a 44 pt track (56 in a 64 pt track at accessibility sizes); the whole 44/64 pt row is the tap target | Spec's 44 pt height with a visible track around the pill | Yes |
| Day bars and day-by-day pairs drop their gaps (each bar keeps a 44 pt target) | Seven 44 pt targets plus gaps overflowed a 390 pt phone and clipped the first bar (seen in the synthetic render) | Yes |
| Day bars show the short weekday ("Wed") under each bar; the date range sits between the ‹ › buttons | Spec: weekday label; the full date is in VoiceOver | Yes |
| Highs and lows: plain sentences, weekday not bold | Bold inside a translated format string needs per-language markup | Yes |
| Highs and lows with one full day shows only the heaviest sentence | "Heaviest" and "lightest" on the same day reads oddly | Yes |
| Trends: the Four weeks card is the parent's, shared with Week; `UsageTrendsView` is now cards only, with no scroll, header, back button or `onBack` | I1: Trends is a segment; the report can't drive host navigation | Yes |
| Host header: page title, Refresh and About as 44 pt icon buttons in `inkSoft`; Refresh is hidden without Screen Time access | Nothing to refresh then; About still explains the data | Yes |
| Refresh goes through the Today report's coalescing (`HomeReportRefreshPolicy`: one request, 2 s apart, one soft retry); `refresh()` keeps its name and body | Spec §5.1; `UsageNavigationHarness` parses `refresh()` | Yes |
| `canRefresh` still checks `model.selectedTab == 0` | Insights is pushed from Today until the four-tab switch, which must swap in the Insights tab identity (spec §5.1) | Interim — four-tab switch |
| The "Loading your usage…" line sits behind the report and is hidden from VoiceOver | VoiceOver would otherwise read it under a drawn report; needs the device check from I9 | Limit — confirm on device |
| About this data: Starting point row pushes the unchanged estimate editor inside the sheet; Cancel and Save return to the sheet (system back hidden) | Owner's answer 1; same save/verify/remove/"Couldn't save" behaviour | Yes |
| Go to Today: sets tab 0 and pops the pushed page | Works pushed (today) and as a tab (after the switch) | Yes |
| Today's link now reads "Insights" | The page is called Insights; the link stays until the four-tab switch | Yes |
| 65 retired keys removed from all seven tables (the spec's list plus the old report and host strings), each only after no Swift source used it; "Expanded"/"Compact" stay (Today uses them) | Spec §10 | Yes |
| Translations: "Insights" as a stats word (Estadísticas, Einblicke, Statistiques, Estatísticas, Statystyki, İstatistikler, आँकड़े); "The week before" as "the 7 days before"; "Partly reported" reuses each table's "partial data" wording | A rolling period must not read as a calendar week; same terms as the existing tables | Yes — native speakers may refine |
| Polish/Turkish/Hindi "%d of %d days have full data." reorder as "Full data: %d of %d" | Their grammar can't keep the English order with one plural form | Yes |
| German abbreviations ("Min.") before a sentence's full stop collapse to one "." in `UsageFormat.format` | Seen in the synthetic German render ("42 Min..") | Yes |
| Turkish "Week" fixed to "Hafta" (was lowercase) | It's now a segment label | Yes |
| "Private by design" copy kept as approved ("Demora can't read, save or send it.") | The reviewer noted the app stores limit-reached flags; those come from threshold events, not the measured usage the sentence is about. Owner may prefer softer wording | Flag for owner |
| Synthetic preview fixtures: `initialSegment:` replaces `initiallyWeekly`/`initiallyShowingTrends`; modes added: noestimate, onlytoday, redaccent | Spec §8 fixtures for the three segments, app scope, no estimate and partial | Yes |
| Synthetic macOS renders (light/dark, English/German/Hindi, Day/Week/Trends, app scope, partial, empty, large type) | No iOS simulator runtime; renders check layout only, not iOS or report delivery | Limit |
| No visual check on a phone | No device in this session | Limit |

## Insights review fixes
A fresh reviewer read the whole Insights diff (32abd2a..d065979) with no conclusions from the build. Fixed in `ec80259`, each with a regression check:

| Bug | Fix | Test |
| --- | --- | --- |
| With an older week picked, the hero and Trends called the picked week "The week before" while the sentence compared it with the week before it | "The week before" now names the period right before the picked one | `UsageTrendsHarness`: picked week is never "The week before", its predecessor is, latest keeps "Last 7 full days", oldest has none (fails on the old naming) |
| Today's bar was drawn with the complete fill and no notch, and VoiceOver read only the minutes | `drawsComplete` uses `isComplete` (false for today); VoiceOver adds "Today so far" | `UsageTrendsHarness` native checks; `UsageDashboardHarness` source guard |
| Weekday names started sentences lowercase in Spanish, French, Portuguese and Polish ("jueves suele ser…") | Standalone weekday symbols, first letter capitalised | Native `sentenceStart` check and a source guard |
| Turkish segment label read "hafta" | "Hafta" | Localization check (regenerated snapshot) |

Not changed: the approved "Private by design" sentence (logged above for the owner).

## You build (2026-11-08)
| Decision | Why | Done? |
| --- | --- | --- |
| Steps built in the brief's order, one commit each: pure logic, You page, Skip the wait, receipts and detail pages, Help and Guide, duplicate removal | Each verified before the next | Yes |
| Pure logic in Latch/YouPresentation.swift; harness lifts the engine's real overrideCapability/hasOverride/classify by source extraction (no stub copies) | eligibility must match hasOverride exactly | Yes |
| Summary uses separate lowercase list-form keys ("schedules") after the first capitalised item | spec copy "Limits, schedules · extra time"; German keeps nouns capitalised | Yes |
| "Can't reach" chip uses StateChip .blocked (loosen ink, dot) | spec asks for loosen; .loosening would add an arrow meaning "looser" | Yes |
| ContactPermissionsPresentationHarness not extended: the new decisions need SharedModels and the engine capability map, which that sed/stub harness can't compile; YouPresentationHarness covers them | Brief: extend it where it fits | Yes |
| Contacts switch row shows when any contact row exists (saved or waiting to be added) | spec "≥1 contact"; a waiting contact added while paused also queues "turn on" | Yes |
| Add plan never queues the switch when any switch change is already pending | engine refuses a second change with the same conflict key | Yes |
| Fixed French "Protection" (was "Protection des personnes") and Turkish "koruma" → "Koruma" | used as a section/checklist label | Yes |
| Tapping a contact in the skip menu opens the request with that contact checked; others can be added | spec says all checked by default for the step; when opened from a specific row the tap is the choice | Yes — owner may check |
| Extra-time contact list now excludes paused/unaccepted contacts (shown before, failed on send) | same outcome, no dead end | Yes |
| Tab bar label stays "Settings" (FoundationsComponentsHarness guards five tabs); four-tab switch renames | | Interim |
| Step 2 (`562bc69`): You page behind tab 3; SettingsView root, notifications page, help hub, contact/roadmap pages and appearance grid deleted (replaced) | brief placement | Yes |
| `settingsPath`/`SettingsRoute` → `youPath`/`YouRoute`; `openSettings(to:)` removed (no caller) | spec §8 | Yes |
| Page title is plain `Text("You")` in `pageTitle` (like Rules), no wordmark | spec §5 "no wordmark"; DemoraPageTitle draws the wordmark | Yes |
| Empty state title/description split: "Nothing can skip a wait yet." / "That's the strictest setup." | EmptyStateView has title + description | Yes |
| "People you approve for" count fetched with grantsToMe on appear/refresh; shows no value until loaded | count lives on the relay | Yes |
| "Requests you sent" link shows with any saved contact or any sent history | spec: hidden when no contacts and no history | Yes |
| Delays tab: keeps title, tagline and DelayPolicyNavigationRows; its override section is one "Ways to skip a wait · Open You" row that switches to tab 3 (no invite dot there, Y7) | brief: Delays stays working until the switch | Interim — four-tab switch removes the tab |
| Today/Limits/Schedules "Help" links now open You's Help & guide page | HelpHubView removed; links stay until the four-tab switch | Interim |
| Guide/locale harnesses split the Guide at a new "// MARK: - Language" marker (the Contact page they split on was removed) | guard intent unchanged | Yes |
| Prevent disabling: Request access and the passcode look go through the receipt (same actions); "Enter passcode" stays immediate with the existing replace warning; status re-reads each second via TimelineView | spec §5.11; owner answer 3 | Yes |
| Prevent disabling waiting copy: new sentence "Access requested. It opens after your looser wait. Track it in Changes on Today…" | spec copy fix "track it in Changes on Today" | Yes |
| Appearance: theme tiles drawn with real tokens under a forced colour scheme; Text/Week segmented; colour swatches 44 pt; preview card is a static sample ("Evening block", "On until…", a countdown) | spec §5.8 | Yes |
| Footer Privacy link: https://getdemora.app/privacy-policy.html (the website's page); Word list credits reads the bundled WORDLIST_ATTRIBUTION.md, English | spec §5.7 | Yes |
| Added "%d words" to the five tables that lacked it | was untranslated in the phrase editor | Yes |
| Step 3 (`f8994c9`): SkipWaitSheet replaces OverrideGateView, PasswordChangeGate, PhraseChangeGate, ContactGateView, ExtraTimePasswordGate, ExtraTimePhraseGate and TutorialContactGateView (all deleted); MathGateView/PasswordGateView (retired, unused) left for step 6 | Y4 | Yes |
| The contact request/poll/verify/finish code, password hash+apply and phrase entry/apply moved into the sheet line for line; only layout and copy changed | brief: gate logic unchanged | Yes |
| Where the sheet opens is decided once when it opens (plan computed by the presenter) | steps must not jump when a change lands underneath | Yes |
| A sent request always reopens on its status, also for extra time when contacts were paused since | otherwise the waiting request would be stranded | Yes |
| Unreachable contacts and email contacts without email are listed but disabled, in the menu and in the request step | spec §5.13; before, unreachable contacts could be selected | Yes — stricter |
| Waiting step shows one status line ("Sent · waiting" / "Denied"), not one row per contact | the relay returns approved/denied for the request, not per contact | Limit |
| "Enter the code %@ received" names the email contact when exactly one was asked; otherwise the existing sentence | names unknown after resume | Yes |
| Phrase entry: "Word 12 of 100" in the time style, "%d mistakes left" when mistakes are limited (unlimited keeps "Mistakes: %d"); error haptic on a reset | spec §5.13 | Yes |
| Password field keeps .textContentType(.password) as before | gate unchanged | Yes |
| Translated eight older gate/extra-time messages missing from fr/pt/pl/tr/hi | they show in the new sheet | Yes |
| Step 4 (`41e7d00`): AddSkipWaySheet (choose → details → ChangeReceiptView pushed), SkipWayDetailView, SkipPermissionsChecklist, PasswordSecretChangeView, PhraseWordsChangeView | §5.9, §5.10, Y5, Y11 | Yes |
| Receipt extension: ChangeReceiptView (embeddable, several actions) + .changeReceiptBatch sheet; ChangeReceiptSheet left untouched (its guards) | spec §7 extension a+b | Yes |
| Batch receipt queues actions in order; a refusal after the first stays on the receipt with "Part of this was saved and is waiting in Changes…" and never re-queues a done part | engine has no dry run | Yes — owner may check |
| New contact form hides the type picker unless EmailCodeService.isConfigured (owner answer 2); duplicate check also covers contacts still waiting to be added | old form only checked saved contacts | Yes |
| Password plain text is hashed on Continue, fields cleared then and on disappear; going back from the receipt means typing it again | no plaintext kept in drafts | Yes |
| Contact may be narrowed to nothing (as before); a password or phrase needs ≥1 capability ("Choose at least one thing it can skip.") | engine rejects empty for those | Yes |
| Detail page disables the checklist, Change the words and Remove while a change to that item waits; "A change is already waiting" | engine refuses a second change (conflict key) | Yes |
| GrantProfileView "Add as trusted contact" now ends on the batch receipt (was a direct queue) | Y11 | Yes |
| PasswordPolicyEditor / PhrasePolicyEditor / AddContactView keep their (now unreachable) direct-queue paths: onboarding and the migration welcome use them with onStage/onAdd, and OnboardingOverridesHarness guards their structure | | Limit — onboarding spec should make staging required |
| Step 5 (`b62f699`): How Demora works = 4 static pages (TabView, symbols); no state, guard checks it | Y10 | Yes |
| Guide: 11 bodies + 2 topic titles/1 summary rewritten for Today/Rules/Insights/You; topic ids unchanged; harness now forbids old route names in the Guide | §8 | Yes |
| Also repointed: welcome line (:280), onboarding help/contacts lines, language update line, add-contact code hint — routes that this build removed | §8 | Yes |
| Not repointed (tabs still exist until the switch): onboarding "Limits & blocks", "Schedules → Day & night", Day & night "Wake up tap on Home" | onboarding spec / four-tab switch | Interim |
| Walkthrough: replayTutorial and beginTutorial deleted (nothing called them; `tutorial` is in-memory so nothing can resume it); replay recovery (restoreFromReplay on launch) kept for a replay interrupted in an older build | owner answer 4; brief: delete only if nothing can resume | Yes |
| Remaining tutorial branches (legacyHome, LimitsView, tutorial editors, Schedules tutorial routing, TutorialCallout/Blocker/FinishView, AppModel step machine, harness guards on them) stay for the four-tab switch, which retires those screens anyway | removing them touches Today/Rules/Schedules files and their guards | Interim — four-tab switch |
| 119 replaced strings removed from the seven tables after checking no source uses them | | Yes |
| Step 6 (`e86f704`): removed ExtraOverridesView, FineTuneOverridesView, PasswordPoliciesView, PhrasePoliciesView, OverridesGridView, RulesGridView, DelaysGridView, ContactsOverrideEditor, ContactsHubView, ContactsDetailView, TrustedContactApprovalRow, ContactProfileView, EmailContactProfileView, ContactApprovalSummary, ContactPermissionsEditor (view), PreventDisablingGateView, PreventGuideGateView, PasscodeHubView, PasscodeViewGateView, MathGateView, PasswordGateView, MathOverrideEditor, PasswordOverrideEditor, queueSection, DelayEditorView, addTutorialContact; 108 strings only they used left the tables | §8, once nothing routed to them | Yes |
| **Still on the Delays tab for the four-tab switch to remove:** `DelaysOverridesTabView` (title "Delays & overrides", tagline, `DelayPolicyNavigationRows` — a duplicate of Rules → Your waits — and one "Ways to skip a wait · Open You" row); tab 4 in `LatchApp`; the "Delays" item in `DemoraTabBar`; the old dotted-separator request in `CLAUDE.md` goes with `DelayPolicyNavigationRows` | brief placement | Interim — four-tab switch |
| **Walkthrough remnants for the four-tab switch:** `HomeView.legacyHome`, `LimitsView` and `TutorialLimitEditorView`, `TutorialScheduleEditorView` and the Schedules tutorial routing, `TutorialCallout`/`TutorialBlocker`/`TutorialDemoBanner`/`TutorialFinishView`, `tutorialHighlight`/`TutorialHoleKey`/`TutorialCountdownText`, `AppModel` step machine (`tutorial`, `advanceTutorial`, `freezePending`, `skipTutorial`, `finishTutorial`), the onboarding overlay line "It's always available again in Settings → Help.", and the harness guards that keep them | nothing can reach them; they share files and guards with the legacy tabs | Interim — four-tab switch |
| Tab 3 keeps the "Settings" label and slider icon; the invite dot already sits on it (Y7) | FoundationsComponentsHarness guards the five-tab bar | Interim — four-tab switch |
| `ContactPermissionPresentation` stays in `ContactPermissionsEditor.swift` with no caller | the verify command compiles it from that file | Limit |
| Synthetic renders not made; no simulator, no device | | Limit |

## You review fixes
A fresh reviewer read the whole You diff (d7dd92e..e86f704) with no conclusions from the build. It found no new way to bypass a wait, no secret leakage and no gate that skips verification. Fixed in `17ec17f`, each with a regression check in `YouPresentationHarness`:

| Bug | Fix | Test |
| --- | --- | --- |
| After a contact request was sent, Apply now opened on the request and the password/phrase for the same change were unreachable | Only "Waiting for…" (`SkipWaitTarget.request`) reopens on the status; Apply now always shows every eligible way (the contact step still resumes the sent request) | Pure: a sent request with a password still opens the menu; source: ledger and Today use `.request(` only for Waiting for… |
| The sheet's plan was recomputed on every state refresh, so the root could swap under a pushed step or drop a typed password | The plan is computed once when the target is set and kept with it (`PresentedSkip`) | Source: `plan(for:)` called once, in the target's `onChange`; the sheet presents `presented` |
| After Save changes → Confirm, the checklist showed the queued permissions as if live | The receipt's `onQueued` resets the checklist to the current permissions | Source guard |
| "Changes to your ways to skip a wait can never be skipped." was false: the engine maps adding, removing and pausing contacts to `.contactChanges`, so a way allowed "Trusted contacts" can skip them | Copy now says "Changes to passwords, phrases and what anyone may skip can never be skipped early."; engine unchanged (brief) | Guard: the old sentence can't return |
| (Found while fixing) You's `onReceive(model.$state)` read the state it was about to replace | Reads the published value | Source guard |

Not changed: a new phrase defaults to 0 allowed mistakes — the reviewer thought this was new, but the old editor also set 0 for new phrases. **Owner decision:** should adding/removing/pausing contacts stop being skippable (engine returns no capability for them), and should new contacts stop getting "Trusted contacts" by default? Both are engine/model changes outside this build.

## Independent You verification — 2026-11-08

Scope: `4492d82..7be509d`, including the first commit's changes (compared
against `d7dd92e`), and the handoff at `5c5c502`. No new feature build is part
of this checkpoint. The lead read the approved plan, all six specs and this
log. A separate read-only reviewer audited the You/request/receipt flows,
then re-reviewed the corrections without writing them.

| Decision / finding | Why | Done? |
| --- | --- | --- |
| Leave `AppAttest.swift` untouched | Contrary to the handoff suspicion, the file has the identical Git blob at `d7dd92e`, `7be509d` and the handoff HEAD (`bf09932454f25633ed0ffa2365ab84ee9eff93d5`). No commit in the You range changes it. Its last change is the pre-existing July recovery fix `48187ef`; reverting that would change production email behavior | Verified, no patch |
| Remove five newly introduced `.password` / `.newPassword` hints from the add and secret-change forms | These forms had no such hints before You. Keep the two SecureFields/three SecureFields, hashing, validation and clearing unchanged. The skip gate's `.password` hint existed in both old change and extra-time gates, so it is retained, not silently changed | Fixed; source regression detects all five original hints |
| Remove the new standalone `Next` entries in six catalogs, keeping the original inline translations | `b62f699` added a second key in German, French, Portuguese, Polish, Turkish and Hindi. Swift warns, but a dictionary initializer can trap at runtime. The old whole-line regex missed `"Now": …, "Next": …` | Fixed; scanner detects every old duplicate, plus a warnings-as-errors native check compiles and initializes all seven real dictionaries without app preferences |
| Keep sheet navigation fixed, but revalidate contact recipients against current consent/scopes | The opening plan captured contacts even after removal, revocation or pause. Choice rows now follow current eligibility; Send reads persisted state and rechecks after async registration/email work before disclosing the relay request. Only the actual relay-recipient subset is recorded. No engine authorization or relay protocol changes | Fixed; pure current-recipient tests cover removal, revocation, pause, consent, extra-time scope, updated identity, reachability, a newly added contact and one/all recipients removed during suspension; source guards cover send/recheck/record wiring |
| Ignore remembered collapse state at twelve rows or fewer | At thirteen rows a user could collapse a kind; after a removal the expand header disappeared but its rows stayed hidden | Fixed; native large → small/empty regressions and view wiring guard |
| Show Requests you sent independently of an empty ways list | Removing the last way must not hide retained sent history | Fixed; source guard checks the link is outside both list branches |
| Clear a previous passcode reveal when the entry sheet closes, on Save or Cancel | Otherwise replacing a passcode left the old secret labelled Saved passcode. Clearing even on Cancel matches the old separate-screen lifetime conservatively; neither new nor old passcode is revealed automatically | Fixed; source guard checks the dismissal callback, no storage/gate change |
| Keep the contact-capability/default-permissions decision deferred | The owner requires asking before engine/model changes. This checkpoint changes no classification, delays, accounting, contact service, App Attest, schema, signing configuration or environment identifiers | Preserved |

Re-review found no further concrete regressions in these patches. Native
presentation tests and source guards do not simulate a real suspended CloudKit
send or interactive iOS passcode sheet. Device follow-up for this checkpoint:
switch to each beta language; add/change a password; revoke one/all selected
contacts before Send and during registration; collapse 13 ways then shrink to
12; remove the last way with history; reveal → replace/save and reveal →
entry/Cancel. Both passcode cases must require a new delayed viewing request.

Verification rerun: all **29** `Tests/*Harness.py` passed, including **3,748**
You checks (3,360 eligibility comparisons against the extracted real engine).
Both standalone Swift harnesses passed (phrase challenges; contact presentation,
9 assertions). Generated report localization matches 67 keys × seven tables;
the actual seven app translation dictionaries compile with warnings-as-errors
and initialize safely. The improved scanner detects all six duplicate keys in
the original You revision; Swift rejects the original French table under
warnings-as-errors. The new autofill guard detects the original five hints.
`git diff --check` passed. Full-run output: `/tmp/demora-takeover-full-verify.log`.
The runner now retains failure status rather than turning a failed harness into
a successful `echo`, and the handoff command follows that behavior.

Final unsigned arm64 **Debug and Release builds both passed**, sequentially,
using stable Xcode 27.0 (27A266a). Debug emitted no warnings; Release emitted
only the skipped AppIntents metadata extraction warning. The built Release
bundle identifies as `demora` / `may.latch`. Logs:
`/tmp/demora-takeover-debug.log` and `/tmp/demora-takeover-release.log`.
These builds do not establish TestFlight startup, production App Attest,
CloudKit round trips or interactive iOS behavior. No engine/model/service,
project/signing, identifier, version or build-number changes were made.

Signed Debug also passed (same metadata-extraction warning; log
`/tmp/demora-takeover-signed-debug.log`). Verified the signed host and all four
embedded extensions use the development App Group and `may.latch.dev` bundle
family; the report remains in its dedicated `Extensions` destination. Installed
successfully on **iphone de may** as **dev demora**. Launch was refused by iOS
because the phone was **Locked** — this was a device launch denial, not an
observed app crash. No interactive phone check or live contact/email round trip
was performed. The owner can unlock the phone and open the installed dev app;
the App Store app remains separate. Nothing was pushed, merged or submitted.

## Setup, intro and welcome build — 2026-11-09

First step of `docs/onboarding-shield-widgets-redesign.md`. Shield, widgets,
dead beta/language-screen cleanup and the tab switch are separate following
steps; this build does not claim them complete.

| Decision | Why | Done? |
| --- | --- | --- |
| Five setup steps; optional mornings/nights and ways-to-skip sheets on Make it yours, followed by the summary | Approved O1/O2: preserve every choice and the one-time setup benefit without treating extras as required pages. Drafts remain in the parent view and invalid groups/overrides still prevent the final commit | Yes |
| Preserve permission text verbatim, Continue, the single authorization path and denial-then-Continue behavior | Apple-sensitive copy and 5.1.1(iv); beta-language notices remain a separate tap from permission requests and final saving | Yes |
| Use the shared selected-card delay picker and existing wheel bindings | Same policy edits and validation, clearer selection; durations are inside the selected card. The picker is also used by Your waits and local migration previews | Yes |
| Fresh/upgrader intro variants derive only from the published isSetUp value; demos explicitly choose their variant | O3: fresh users never see 2.0 or an upgrade slogan. Timing, intrinsic wordmark reveal, accessibility/cancellation and intro completion marker remain unchanged | Yes |
| Welcome uses stable rules/dayNight/changes page identities, not mutable array offsets | An optional day/night offer disappears after a successful save. Advancing explicitly to Changes prevents skipping/duplicating a page when the array shrinks. Back remains useful if eligibility changes; all saves/Skip still use the existing one-shot guards | Yes |
| Math replacement appears once, on the first welcome page; final page offers the ordinary delayed policy editor | O4: no duplicated offer, no new waiver. The demo still opens only a local policy draft | Yes |
| Optional estimate is collapsed in setup and welcome | O6: the existing draft persists only after the original successful setup/welcome path, not when expanded or edited. Demos cannot save it | Yes |
| Summary uses localized category labels plus counts, hiding zero kinds and using Not yet when empty | Avoids “1 contacts” and incorrect plural forms; translated labels work without inventing plural rules for Polish and other languages | Yes |
| New setup titles omit the repeated logo; optional actions explicitly use plain text, progress is a 4-point capsule, successful setup gives a haptic only after saving succeeds | Approved presentation; one primary action remains pinned. No implicit page animation or added authorization prompt | Yes |
| Restore missing Passwords translations in all seven catalogs and Phrases in five | The broader setup-copy guard exposed pre-existing omissions; current setup/intro/welcome/math copy is checked across 121 keys × seven catalogs | Yes |
| Existing five-tab route copy stays temporarily; four-tab descriptions land with the actual switch | Spec §8 requires truthful paths at each integration point. The welcome introduction uses an interim Your setup header, not “Four tabs now” before the switch | Interim — four-tab switch |
| Staging callbacks and initial/migration commit APIs are unchanged | No engine/model/service, deadlines, accounting, markers, waiver or contact-policy changes are authorized here. Existing real drafts, consent validation, retry behavior and demo isolation remain | Preserved |

A fresh read-only reviewer checked the step and rechecked the summary/layout/
translation refinements without writing them; no concrete functional regression
was found. The lead inspected native macOS synthetic renders of the actual
setup body/components in light/English (390 pt), dark/red/German (320 pt) and
Hindi (320 pt). These are not iOS screenshots or proof of device Dynamic Type,
VoiceOver, permission prompts or sheet transitions. The fixture uses no real
rules, tokens, usage, preferences or contact services; its saved group names and
delay string are synthetic. `Tests/RenderSetupPreview.py` reproduces the renders.

Final verification: all **30 Python harnesses**, both standalone Swift harnesses,
generated report localization (67 keys × seven tables) and `git diff --check`
passed. Setup adds 26 pure page-identity/routing checks; intro keeps its 16 gate
combinations, phase timings and intrinsic glyph/layout checks. The complete
setup/intro/welcome/math key scan covers 121 keys × seven catalogs. Existing
initial-setup/migration, waiver, permission, demo-isolation and enforcement
regressions remain green; no engine/model/service files changed.

Sequential unsigned arm64 Debug and Release builds passed with stable Xcode
27.0 (27A266a), followed by signed Debug. Debug emitted no warnings; Release
and signed Debug emitted only skipped AppIntents metadata extraction. Logs and
synthetic PNGs are now under
`/Users/matiasmoran/Library/Logs/DemoraRedesign/` (`onboarding-verify.log`,
`onboarding-debug.log`, `onboarding-release.log`, `onboarding-signed-debug.log`,
`setup-light.png`, `setup-german-dark.png`, `setup-hindi.png`), rather than the
cleared temporary directory. DerivedData is outside the repository.

The owner's iPhone was **unavailable** on 2026-11-09, so this step was not
installed or interactively checked. When connected, install the signed Debug
artifact and try You (still labelled Settings) → Developer → Setup demos:
New-user (five pages, both permission responses, optional extras, Back and
estimate), then migration (math offer once, 2/3 pages, Skip, day/night save,
delayed policy editor). Demos must never change real rules or welcome markers.
Fresh-install permission sheets, iOS large text/VoiceOver, the pinned footer and
extras' pushed editor dismissal remain device checks. Nothing pushed or merged.

## Generic shield build — 2026-11-09

Phase 1 of O7–O9 only. Rule names/end times remain behind the signed-device
token-equality spike; the widget's overall active rule cannot identify what
blocked a particular app.

| Decision | Why | Done? |
| --- | --- | --- |
| Solid paper/ink, bounded 56-point original Demora mark, generic explanation and Close | Remove the obsolete immediate-unblock promise; all four application/category/domain callbacks return the same honest display | Yes |
| Read only the configuration-specific App Group accent, not the saved rules | Display must not call `SharedStore.loadState()` (recovery writes), inspect private tokens, or change enforcement | Yes |
| Paper-colored primary label rather than the proposal's literal white | White fails AA against the pale dark-mode accents. The matching light/dark paper foreground passes on both accents, as in app foundations | Yes |
| Reuse the unmodified app PNG in the extension's own synchronized catalog; thumbnail and SF Symbol fallback | The extension cannot read the host catalog; no new target/project/signing change is needed | Yes |
| Translate the generic copy and correct Turkish Close from “near” to the action Kapat | Seven catalogs plus English fallback; keep the shared action semantically correct | Yes |
| No secondary button, action extension, instant grant or guessed rule details | Approved phase-1 scope, not an enforcement or capability change | Preserved |

Fresh independent read-only review found no concrete bugs. The built Debug
`LatchShieldUI.appex/Assets.car` contains DemoraLogo; its source bytes match the
original SHA-256. `WidgetShieldPresentationHarness.py` checks five exact
foundation palette pairs, eight AA contrast pairs, all four callbacks, read-only
accent/group selection, asset identity and four strings × seven catalogs.
The full **31 Python harnesses**, both Swift harnesses, generated report
localization and diff checks passed (`shield-verify.log`). System trait
propagation, logo sizing/tint, localized wrapping and default Close behavior
remain signed-device checks, not established by source guards or compilation.

API references: [ManagedSettingsUI](https://developer.apple.com/documentation/managedsettingsui),
[shield blur](https://developer.apple.com/documentation/managedsettingsui/shieldconfiguration/backgroundblurstyle),
[primary button fill](https://developer.apple.com/documentation/managedsettingsui/shieldconfiguration/primarybuttonbackgroundcolor).

Sequential unsigned arm64 Debug and Release passed (`shield-debug.log`,
`shield-release.log`). Debug emitted only the skipped AppIntents metadata
warning; Release emitted no warnings. These are compilation checks, not the
token spike or proof of system shield behavior. No engine/model/service,
project/signing or version changes, and nothing pushed or merged.

Signed Debug also passed with only skipped AppIntents metadata extraction;
`codesign --verify --deep --strict` passed. The phone appeared paired, but the
install connection was reset and launch could not acquire device services.
This shield build was **not installed or interactively verified**. When the
phone is connected, try light/dark and blue/red, a blocked app and website,
German/Hindi wrapping and Close. Use existing rules; do not reset state for
the check. This does not complete the separate token-equality spike.

## Widget display and navigation build — 2026-11-09

O10–O12 implemented; O13's live wake observation remains **deferred pending
owner approval** of a read-safe engine boundary. The optional schema and
renderer support a wake interval, but every live publisher currently writes
nil. Do not describe the reminder as enabled.

| Decision | Why | Done? |
| --- | --- | --- |
| Paper/card/ink, the chosen blue/brick accent, serif rule names/times and system labels | Match foundations without compiling the host theme/engine into widgets. Ten palette pairs and 22 AA text/background combinations are checked | Yes |
| iOS 17 container background/system margins; padded iOS 16 fallback | Adopt WidgetKit's presentation rather than baking a navy rectangle behind it. Accessory families have no painted card background | Yes |
| Small/medium Now & next and Changing soon; inline/rectangular Lock Screen families | Same existing widget kinds/configurations, no interactive intents or new target. Only the app may act on rules | Yes |
| Optional style/direction/copy fields; old snapshots decode with nil styles/directions and no guessed chip | Add presentation semantics without changing the persisted rule schema or breaking installed widget configurations | Yes |
| Empty Now copy stays No timed rule active rather than Nothing blocked | The projection does not contain every permanent general or sleep block; absence of a timed item is not evidence all apps are available | Yes |
| Next shows a future start or change, not the current item's end again | Until already displays that end. End boundaries remain timeline entries, so they still trigger a display transition | Yes |
| Names/summaries and combined accessibility groups marked privacy-sensitive | Keep private user-written rule content inside the system redaction boundary. Actual Lock Screen redaction remains a device check | Yes |
| Loading placeholders are redacted; gallery snapshots are readable, synthetic and never load saved rules | A useful preview must not be a permanent skeleton or disclose real configuration | Yes |
| Four gallery strings generated from the seven existing dictionaries plus English | Gallery metadata follows system language; published copy follows the in-app language. Generator checks inline entries, duplicates and format placeholders | Yes |
| Separate demora-dev / demora URL schemes, only today/changes hosts, no query/path/fragment/user/port/foreign scheme | Route to a specific screen without IDs or mutation commands. Setup/recovery/tutorial gates remain in place | Yes |
| Today owns an explicit navigation path; widget taps reset transient Home and ledger UI | Opening Today/Changes must not restore an unrelated report, approval sheet or alert. No Home .id/remount, saved cancellation or rule action | Yes |
| Accent changes request widget timeline reloads | Read-only palette preferences need a refresh request; the system still controls render timing | Yes |
| Defer new wake publishing rather than calling status readers from the snapshot or publishing cached full UI state | Those readers can repair clocks, degradation or split readiness. A cached Home publication can overwrite newer monitor data; copying private runtime formats would create a second semantics implementation | Owner approval requested |

A fresh independent read-only reviewer found a retained ledger override modal
and a retained Home alert on repeated widget navigation; both now reset using
an explicit transient ledger token. These changes never cancel/apply saved
requests. The reviewer also identified permanently redacted gallery snapshots;
only loading placeholders now redact. Lead inspection of synthetic native
macOS renders caught a truncated Looser chip; fixed horizontal chip sizing and
allowed the heading to wrap. Re-review found no outstanding actionable issue.

`WidgetShieldPresentationHarness.py` compiles the **actual snapshot** with
WIDGET_EXTENSION for both Debug and Release: 40 checks each, including legacy
decoding, nil directions, future starts, overlaps/free/spent/empty, fifty
unordered changes, deduplicated transitions, current-day wake support and DST
23/25-hour midnights/first repeated ceilings. Wake test data is synthetic, not
evidence of live publication. Source guards cover family/configuration
stability, read-only preferences, privacy, no engine/network/interactive paths,
separate schemes, bounded URL parsing, transient navigation resets and gallery
preview/loading separation. The Home lifetime fixture was updated for the
new binding and still proves the actual root retains Home on seven switches;
no weakened lifecycle assertion or report remount was introduced.

`Tests/RenderWidgetPreview.py` reproduces the inspected English/light,
German/dark/red and Hindi/light layouts. It excludes the provider, substitutes
fixture-only color/family environments (accessory families are unavailable on
macOS), and never loads real preferences/rules/usage. These are **not iOS
WidgetKit screenshots** or proof of system margins, tint, traits, live timeline
delivery, Lock Screen privacy, Dynamic Type or VoiceOver behavior.

References: [widget backgrounds](https://developer.apple.com/documentation/widgetkit/displaying-the-right-widget-background),
[widget privacy](https://developer.apple.com/documentation/widgetkit/creating-a-widget-extension),
[navigation links](https://developer.apple.com/documentation/widgetkit/linking-to-specific-app-scenes-from-your-widget-or-live-activity).

Final verification: all **31 Python harnesses**, both pre-existing standalone
Swift harnesses, the actual widget model's 40 checks in each build environment,
both generated-localization checks and `git diff --check` passed. The first
full run exposed a native Home-lifetime fixture missing the new binding; its
stub now models that binding and all original retention assertions still run.
Logs are in `/Users/matiasmoran/Library/Logs/DemoraRedesign/`:
`widget-verify-final.log`, `widget-debug.log`, `widget-release.log`,
`widget-signed-debug.log` and the three `widget-preview-*.png` fixtures.

Sequential unsigned arm64 Debug and Release passed with no warnings, followed
by signed Debug (only skipped AppIntents metadata extraction).
`codesign --verify --deep --strict` passed. Built host Info.plists contain only
their own navigation scheme and retain **dev demora** / **demora** names; the
widget bundle contains all eight compiled Localizable.strings resources.
No enforcement, saved-rule model/store, AppModel, AppAttest or contact-service
file changed. Project changes are only the two host navigation-scheme values;
no signing, entitlement, target, dependency or version changes.

Installed successfully on **iphone de may** as `may.latch.dev`; launch was
denied because the phone was **Locked**, not an observed crash. This combined
artifact includes the setup and generic-shield steps, but their interactive
checks remain unperformed. No production email/contact round trip was sent.
Nothing pushed, merged, uploaded or submitted.

When unlocked: add both Home Screen sizes and Lock Screen families; try the
blue/red accent in light/dark, long German/Hindi names, empty/pending states,
system tint and sensitive-content redaction. Tap each widget from another
tab, from Today → Insights/Help, and while a Changes override sheet or alert
is open. It must land on Today/Changes with no stale modal and without acting
on a rule. Confirm the co-installed App Store app does not open. Then check
the generic shield/Close and Setup demos described above. No reset of saved
rules, markers, authorization or real device data is required for these checks.

## Read-only wake reminder follow-up — 2026-11-11

Owner approval: 2026-11-10, narrowly scoped read-only wake-status APIs and a
post-wake widget refresh, with no change to waits, blocking or wake behavior.
This is separate from the verified `da9b6d3` pushed to origin/main at the
owner's one-off request for Xcode Cloud. No later push is authorized.

| Decision | Why | Done? |
| --- | --- | --- |
| Add display readers in TimeGuard, GlobalWake, DayNightWake and LimitFeatures, beside their owning keys/types | Reuse runtime formats without calling repair-capable readers or copying schemas into the widget. Unreadable relevant runtime is unknown; valid absent first-cycle state remains untapped. Reads never anchor clocks or change warnings, readiness, usage or deadlines | Yes |
| Keep existing enforcement bodies byte-for-byte; add only the approved refresh after the shared Wake up finishes shield work | Reminder refresh is not a second wake implementation. The exact baseline-restoration guard protects all four engine files | Yes |
| Serialize widget publications on a separate display lock, decode current saved bytes inside it, recheck bytes before writing, and reload WidgetKit after releasing it | Never republish an old UI model; reject a known interleaving save. This does not prove cross-process UserDefaults visibility or OS delivery | Yes |
| Only this local day's untapped intervals, including starts later today, bounded by ceiling/midnight | No forecast of tomorrow's tap. Waiting or completed gates never request another tap; separate intervals preserve gaps | Yes |
| Omit a gate on a day when its configured start has different first/last occurrences | Fresh review found the existing minute predicate can go inactive in a repeated hour. Conservative display omission preserves enforcement rather than inventing a continuous interval | Yes |
| A reminder describes a configured untapped gate, not enforcement health | A failed unrelated monitor does not mean awake. The broad degraded-flag filter was removed after review distinguished that policy from a false needsTap; no general engine callbacks were added | Yes |
| Recovering/unreadable saved state only clears the optional wake observation | Never manufacture an empty setup or overwrite saved rules. Widget taps remain navigation-only, and free periods retain display precedence | Yes |

Fresh independent review found and rechecked the repeated-hour issue; after
the conservative fix and clarified health contract, no actionable production
finding remained. The same reviewer inspected the new publication harness's
fixture boundaries and coverage without writing or executing it.

Final checks: all **33 Python harnesses**, both existing standalone Swift
harnesses, both generated-localization checks and diff checks passed. The
actual read-only readers/status/tap bodies pass **903 assertions per build
environment**; the actual publisher/projection passes **742 per environment**.
The latter uses thin model/reader fixtures and deterministic coordination, not
actual enforcement or cross-process locking. Reader tests preserve preferences,
runtime bytes/mtime, flags and effect counts and include positive controls for
the original repair behavior. Three unfinished fixture errors were corrected:
an injected self-referential clock, an optional dictionary initialization and
calling the valid empty UUID-map encoding corrupt. Floating-point epoch
round-trip expectations use a 10-microsecond tolerance; the comparison with
the actual original clock remains exact. Existing day/night assertions remain
unchanged; its fake defaults gained the read-only object lookup needed to
compile the added API.

Stable Xcode 27.0: sequential unsigned Debug/Release and signed Debug passed.
Final unsigned builds had no warnings; signed Debug had only skipped AppIntents
metadata extraction. Deep/strict signature verification passed. Logs live in
`/Users/matiasmoran/Library/Logs/DemoraRedesign/`, prefixed `wake-`, including
`wake-verify-final-2026-11-11.log`. No version, signing, entitlement, target,
CloudKit, email, approval-policy or saved-rule-schema changes.

Device checks still required: actual WidgetKit delivery after a tap, foreground
and midnight; current/future-today groups with different ceilings; after-tap
waits surviving relaunch; overlapping free periods; protected-file reads and
cross-process preference visibility. Static widget snapshots cannot guarantee
instant update, and the reminder is not evidence that blocking is healthy.
There is no simulator runtime installed; no iOS UI verification is claimed.

Installed this combined dev build successfully on **iphone de may** as
`may.latch.dev`. iOS denied launch because the phone was **Locked**; this was
not an observed crash. Unlock and open dev demora to perform the device checks.
No production contacts/emails were sent. Nothing pushed or uploaded in this step.

## Four-tab switch (2026-11-11)
Codex started this step and left it uncommitted (36 files); Claude audited it
against foundations §7, rules §5.8/§8/R10, insights §8, you §8/Y7/Y10 and
onboarding §8/O4/O5, finished it and split it into commits that each pass
verify and an unsigned Debug build (intermediate states were built in a
detached scratch worktree; this checkout was never reset or stashed).

| Decision | Why | Done? |
| --- | --- | --- |
| Tabs Today · Rules · Insights · You (tags 0–3), spec icons, never locked, labels wrap at large text | foundations §7; the lock only served the tutorial | Yes |
| Today dot = approval requests waiting; You dot = invites (Y7) | spec; the old Today dot counted pending changes | Yes |
| Off Today, the root polls the same read-only `pendingRequestsForMe` every 30 s while active; Today polls only while visible | the dot must appear on other tabs; one poll at a time | Yes |
| Insights is a retained tab built on first visit (like Today), hidden copies take no taps/VoiceOver; About closes on any tab switch | keep the private report alive across tabs; a widget must not land under a stale sheet | Yes |
| Insights/Help links left Today; Full day opens the Calendar as a sheet from Today | tab 2 now means Insights; Help lives in You | Yes |
| Legacy tutorial deleted (step machine, frozen countdowns, highlight/blocker/callout/banner/finish, tutorial editors, contact tutorial mode, intro-gate flag) | R10/Y10/owner answer 4: nothing could start or resume it | Yes |
| `restoreFromReplay` kept byte-for-byte minus two UI assignments; still runs at launch and on retry. `LegacyReplayRecoveryHarness` compiles the real body (10 scenarios, 90 assertions) and pins every other AppModel method to `2732883` | a replay interrupted in an older build must still get its real setup back | Yes |
| **Restored** `debugFullReset` (DEBUG only; only the two tutorial assignments removed) | Codex deleted it while You → Developer still called it: Debug did not compile | Yes |
| **Restored** the language-change rebuild (`.id(model.language)` on the tabs, not on tab switches) | Codex dropped it; child views that call `tr()` in their own body would keep the old language. Paths that must survive (You) live in AppModel; reports re-query on language change anyway | Yes — owner may check |
| Calendar restyled with tokens, 44 pt day cells/arrows, horizontal scroll instead of shrinking at large text; a new harness guard covers it | rules §5.8 known limit | Yes |
| Calendar restyle committed with the tutorial retirement | same struct and file as the retired Schedules page; splitting would need a hybrid never-shipped version | Limit |
| Removed dead screens: SchedulesView page, LimitsView/LimitRow, Delays tab, Day & night list (`DayNightSchedulesView`), Group wake-up list (`WakeScheduleView`, `GroupWakeAction`), `RecurrencePicker`, `DemoraDayLine`, `DemoraTimelineMark`, beta-thanks and language-update screens (O5) | only after checking nothing routes to them; their rules stay reachable from Rules and the summary sheet | Yes |
| CloudKit container constant moved into `ContactsRelay` (same `iCloud.may.latch`); `latch.languageExpansionUpdate.shown` writes untouched | O5 | Yes |
| Welcome: "Four tabs now" with one self-labelled line per tab (title no longer repeated); "Rules → Day & night", "later in Rules", "Wake up tap on Today" in all eight languages; replaced keys removed | O4 / onboarding §8; spec copy already names the tab | Yes |
| New Guide-harness guard: no visible `tr()` string may name a retired tab | stops the old routes coming back | Yes |
| Orphaned catalog keys from deleted screens not pruned | ~380 keys aren't found literally in source, but some are used through variables; pruning needs its own careful pass | Limit — follow-up |
| No engine, enforcement, monitoring, persisted schema, contacts/email/App Attest service or signing change | brief | Preserved |

## Four-tab switch review fixes
A fresh reviewer read the whole uncommitted diff with no conclusions from the
lead. It found no engine/schema/Release-separation change, no lost route to a
pending change, and no migration regression (nothing at `2732883` ever set
`tutorial`, so every `tutorial == nil` branch was already the live one).
Fixed in `afcf685`, each with a regression check:

| Bug | Fix | Test |
| --- | --- | --- |
| "Waiting for …" rows (Changing soon, Changes) appeared only after a CloudKit fetch returned; offline, they were missing for a long time | Today reads outgoing requests locally on appear and before each fetch | `HomePresentationHarness`: local read precedes `loadInbox`, and runs on appear |
| Today → Full day → a limit → **Get extra time on Today** left the Calendar sheet covering Today | `AppModel.openToday()` (navigation only) bumps `todayRequest`; Today closes its Calendar on it | `RulesPresentationHarness` guard |
| The Today dot could disagree with Today's rows (rows lost on a language rebuild, dot kept) | one in-memory list `AppModel.approvalInbox` feeds both; a failed fetch keeps it | `HomePresentationHarness` runs the real loader against it; `HomeReportReliabilityHarness` root guard |
| An offline invite fetch cleared the You dot | keep the last count on failure (AppModel and You) | `LegacyReplayRecoveryHarness` allows exactly this one-line change |
| Tab dots were colour only for VoiceOver | `accessibilityValue` "Approval request waiting" / "Invite waiting", all eight languages | `FoundationsComponentsHarness` guard |
| (Recheck) The DEBUG reset left old approval rows/dot in memory | `debugFullReset` also clears `approvalInbox` | `LegacyReplayRecoveryHarness` allows exactly that line |

The same reviewer rechecked the fixes and found no new high or medium issue
(it also caught a trailing space that would have failed `git diff --check`).
Left as limits: while offline for over an hour, kept rows can outlive the
relay's one-hour request lifetime until the next successful fetch (pruning
needs the TTL exposed from `ContactsService`, which this step doesn't touch);
Calendar → summary → **Get extra time on Today** closes two stacked sheets in
one update, so it is a device check (Start here step 3). If the Calendar stays
up, close it from the summary's `onDismiss` instead.

Final verification on `afcf685`: all 34 Python harnesses, both Swift
harnesses, report (67 keys × 7) and widget (4 keys × 8) localization checks,
full-catalog duplicate/placeholder check and `git diff --check` passed.
Sequential unsigned arm64 Debug and Release with stable Xcode 27.0 (27A266a)
succeeded with no warnings; signed Debug succeeded (only the usual skipped
AppIntents metadata note) and passed deep/strict signature verification, with
bundle `may.latch.dev` named **dev demora**. Each earlier commit
(`748c488`, `9a7d236`, `f061030`, `5cc01b1`) also passed the full verify and an
unsigned Debug build on its own. Install on **iphone de may** failed because
devicectl reported the device **unavailable** (not connected), so nothing was
installed or launched. Nothing pushed, merged or uploaded.

## When & where step 1 (2026-11-11)
Step 1 of the approved `docs/conditional-sessions-redesign.md` (C15: model +
engine + capacity + harness). No UI, no CoreLocation, no Info.plist change.
Evidence: `Tests/WhenWhereHarness.py` compiles the real models, evaluator,
start plan, `MonitoringBudget`, `SchedulePrecedence` and the complete
production `classify`/`summary`/`conflictKey`/`queue`/`queueCoordinated`/
`apply`/`applyDueChanges` and the new entry point with stubbed storage, clock,
monitors and tokens; a second binary compiles `SharedModels.swift` at
`b188742` and decodes blobs written by the new code. Nothing device-level is
proven (callbacks, real fixes, iOS capacity).

| Decision | Why | Done? |
| --- | --- | --- |
| All pure When & where code (rule model, evaluator, per-day uses, time-zone record, start plan, summaries) lives at the end of `Shared/SharedModels.swift`; the engine glue is in `ChangeEngine.swift` | Eight existing harnesses compile `SharedModels.swift` alone and `ScheduleSelectionHarness` compiles the real queue/apply; a new file would have meant editing them ("keep passing unchanged") | Yes |
| New saved fields are optional storage (`conditionalRuleStore`, `conditionalUseStore`, `timeZoneEvidence`, `BlockSchedule.ownerRuleID`, `BlockSession.conditionalRuleID`) behind non-optional accessors | A state without the feature encodes exactly the old keys; older builds ignore the new keys | Yes — harness checks the key set and decodes with `b188742` models |
| An older build can't decode a state holding a **pending** When & where change (unknown action) and enters the existing recovery state (raw blob kept, nothing lost) | Same as every earlier added action (e.g. day/night groups). App Store can't downgrade; TestFlight can | Limit — owner's eye |
| Free-time start: one pure `ConditionalStart.plan` validates at the entry point, inside `queueCoordinated` (the only zero-delay path) and again at apply. Any failure returns nil: no delayed fallback, nothing to override | Spec §5.8, C2, Q3 | Yes |
| Place/country results reach the engine only as the check-in stamp's booleans (no coordinates); day/time/dates are re-evaluated at queue and apply and must agree with the stamp | C8: the engine never sees where the user was | Yes |
| Stamp valid ≤ 2 min (5 s skew), same day key, zone and rule revision; each check-in ID can start once (kept with the day's uses) | §5.5 step 7, §5.6 "two checks racing" | Yes |
| Every start (place-only included) is refused while wall and guarded clocks differ by > 300 s | Sessions end on the wall clock; a changed clock could stretch one | Yes |
| Time zones: recorded with the rule, at check-in and in housekeeping (one write only on a change, only while rules exist). Every zone seen in the last 12 h must agree; a change not yet recorded counts as just now. **The daily cap uses the same rule**: a use counts under each recent zone's day key | §5.6; without the cap part, switching zone across midnight would reopen a spent day | Yes — the cap extension is worth the owner's eye |
| Use records are kept 72 h, pruned on rollover; counts never decrease or refund | A day key can stay "today" in some zone for ~50 h | Yes |
| Session end: all-of → earliest end of its day/time/date conditions; any-of → latest end of the met clock branches, length only when a place/country branch is met; "every day" adds no cap; spring gap → next valid time; repeated fall hour → first occurrence unless already past | §5.6 "window that allowed it", DST stress tests | Yes |
| A start with < 60 s left is refused instead of spending a use | Otherwise "23:59:50" spends today's use on 10 seconds | Yes |
| One session per rule, activity `session-cond-<ruleID>` (reservation = real name); finished sessions of the same rule are removed when the next starts | Their cleanup would otherwise stop the new session's activity | Yes |
| Capacity: each rule reserves its latent session; "Everything" free rules (with an allowance) reserve `latch.freewin`; a block rule's owned windows count as schedules; removal is a repair; pending removals free nothing. Five rules worst case: 8 names | §5.9 | Yes |
| Block outcome v1: only "block chosen apps"; needs a place or country; under any-of only **time windows** run on their own (owned daily `BlockSchedule`) | A check-in block is a Block now session, which can't express "all except"; standalone days/dates branches would need all-day or dated windows that today's schedule types can't represent. Examples 1–3 unaffected | Limit — owner's eye (spec allowed all-except) |
| A check-in block applies after its stricter wait without a staleness check, but needs the same rule revision and, under all-of, must still be inside its window (else dropped) | "Ends at the earlier of until and the window end"; a landed edit waited its own delay | Yes |
| Owned windows change only with their rule: `removeSchedule`/`updateScheduleSelection` on them and `addSchedule` claiming an owner are rejected | One rule, one decision | Yes |
| Edits keep ID and `addedAt`, bump `revision` (today's uses and a running session carry over); a no-op edit is rejected; removing a free rule lets its session finish (C14) | §5.8 | Yes |
| Five-rule cap counts pending additions; conflict keys `conditional-<id>` / `conditionalStart-<id>` | §5.3, §5.8 | Yes |
| Receipt summaries: "Add When & where rule: %@. If … : …." with names only; weekday and country names come from the system locale, like `Recurrence.label` | `ChangeEngine.summary` must compile in harnesses that don't have `AppLanguage` | Limit |
| `RulePending` maps the new actions to nil for now | `RuleRef.conditional` arrives with the Rules card (step 2) | Follow-up |
| No change to existing rule kinds, delays, overrides, Block now, sessions or schedule behaviour; additions to `housekeeping`/`rolloverIfNewDay` are no-ops without rules/records | Brief | Preserved |
| `Tests/WakeWidgetReadOnlyHarness.py` froze `ChangeEngine.swift` byte for byte against `da9b6d3`; its guard now also accepts **pure line insertions that name When & where symbols** (any edited or deleted original line still fails; checked by mutation). Every engine change was made an insertion; the free start's zero-delay path is inlined in `queueCoordinated` so `MigrationDelayPresentationHarness`'s delay pins and `ScheduleSelectionHarness`'s compile stay unchanged | The spec requires new `ChangeAction` cases in the engine's exhaustive switches, which that freeze can't allow | Yes — the one edit to an existing harness; worth the lead's eye |

## When & where step 1 review fixes
A fresh reviewer read the uncommitted diff and spec with no conclusions from
the lead. It confirmed no start without a met check-in, no override path,
correct directions, tolerant decoding and matching capacity names. Fixed,
each with a regression check in `Tests/WhenWhereHarness.py` that fails
without the fix:

| Bug | Fix | Test |
| --- | --- | --- |
| **High:** day keys used the device calendar, so switching Settings → Calendar (Gregorian → Buddhist → Japanese …) gave a fresh key and reopened a spent day | Day keys, weekdays and times are always read in a Gregorian calendar in the zone (`ConditionalDay.gregorian`) | Five calendars give one key; a spent day stays spent under Buddhist/Japanese/Hebrew; day/time results unchanged |
| Editing an owned block window's times kept its activity names, so it was never re-registered (block starts late, or stays on past its new end) and the name-based repair couldn't notice | `ownedScheduleID` includes the window's start and end | A time edit changes the ID, re-registers windows and leaves no stale names; a rename keeps the ID |
| A writer holding an older snapshot (app vs extension) could save a lower use count, refunding a use | `SharedStore.saveCoordinated` merges uses with the saved state: highest count per rule and day, check-in IDs combined; records older than 72 h are not resurrected | Pure merge table + source guard that the real save merges before encoding |
| A check-in block "until 02:30" started in the repeated fall hour (second 02:10) ran until the next day | The end uses the same first-then-second-occurrence rule as window ends | Madrid 2026-10-25, both 02:10s end at their own 02:30 |

The same reviewer rechecked the fixes and found no new high or medium issue.
Left as limits: the stale-save race can still drop a just-started session (the
same race exists for every session; the use is no longer refunded, so the
user can lose, never gain, free time); an older build never stops
`session-cond-*` activities after a downgrade; a promotion of an owned window
(no UI yet) is lost when its times change, because its ID changes.

Verification on `da7fe64`: all 35 `Tests/*Harness.py` (When & where: 34
scenarios, 272 assertions, plus the `b188742` decode check), both Swift
harnesses, both localization checks, `git diff --check`, then sequential
unsigned arm64 Debug and Release builds with stable Xcode 27.0 (27A266a), no
warnings. `9151393` passed the same verify on its own. Not installed; nothing
here is visible on a phone yet.

**What step 2 needs (editor, Rules card, summary):** `RuleRef.conditional`
and the `RulePending.ref` mapping (now nil); hide owned windows
(`ownerRuleID != nil`) from Schedules, Calendar and Conflicts or show them
under their rule; build drafts with `addedAt = Date()`, `revision = 0` and
validate with `ConditionalRule.isValid` (it already encodes the block v1
limits); queue `.addConditionalRule` / `.updateConditionalRule` /
`.removeConditionalRule` through the receipt. Step 3 (check-in) calls
`ConditionalClockInput.current(for:)`, `ConditionEvaluator.evaluate`
(`locationCouldChangeVerdict` says whether to read location),
`ConditionalCheckInStamp.make` and `ChangeEngine.startConditionalSessionOffMain`,
and maps `ConditionalStartRefusal` / `ConditionReason` to copy (no strings yet).

## When & where step 2 (2026-11-11)
Step 2 of the approved `docs/conditional-sessions-redesign.md` (C15: editor,
Rules card, summary sheet). No check-in, no CoreLocation, no Info.plist
change; engine and model untouched (`git diff 2e3f8f3 -- Shared/ChangeEngine.swift
Shared/SharedModels.swift` is empty). Commits `79e51ba` + review fixes `af71cf8`. Evidence: `Tests/WhenWhereRulesHarness.py`
compiles the real `RulesPresentation.swift` with the real models and
`SchedulePrecedence`, checks the pending mapping, section, card line, chip,
facts, both choosers and a 21,450-draft table where the editor's "no problem"
equals `ConditionalRule.isValid`, plus source guards and translations.
Nothing was seen on a screen (no simulator runtime on this Mac).

| Decision | Why | Done? |
| --- | --- | --- |
| **Owned block windows** (`ownerRuleID != nil`): hidden from Rules → Schedules; still drawn in the Calendar and Today's day thread under the rule's name, and tapping them opens the **When & where rule** (`RuleCatalog.resolve` maps an owned `.schedule` to `.conditional(owner)`); Conflicts still lists their overlaps (they are real enforcement) but gives them no Priority row or link | One rule, one decision (spec §5.2/§5.8). The engine already rejects Edit apps / Remove block on them, so the schedule sheet would have offered actions that fail; a priority on an owned window would be lost when the rule's times change (step-1 limit) | Yes |
| A check-in start (`.startConditionalSession`) maps to **no** card line | Its conflict key differs from the rule's, so mapping it would lock Edit/Remove while the engine allows them. Free starts never wait; a waiting check-in block (step 6) shows in Changes only | Yes — step 6 may add a "Starts in" line |
| Card line: conditions joined by ", " (all of) or ", or " (any of), first letter capitalised in the app's language, then " · " and the outcome: "1 hr free", "2 × 30 min free", "30 min unblocked", "blocks 1 app". Lengths use the app's duration words, so 60 min reads "1 hr" | Spec §5.3 with the existing `RuleText.minutes` wording | Yes — wording worth your eye |
| Chip: free time shows **"1 left today" / "None left today"** (neutral) from the engine's own count (`ConditionalUses.used` over every recent zone's day key, read in events); unknown count → no chip; an all-of rule whose days/dates exclude today, or whose same-day time window has ended, → no chip; a running session → "Free until" / "On until"; a block rule → "On until" only while its own time window runs | Spec §5.3: never "conditions met", unknown is not a number | Yes |
| New rule chooser: **When & where** is the seventh row, disabled at five rules counting queued additions (the engine's count) | §5.3 | Yes — sheet keeps its medium/large detents; check on SE |
| Editor starts with no conditions. **Add condition** lists Place, Country, Days, Time, Dates with example lines; **Place and Country are greyed: "Arrives in a later update."** Defaults: weekends; 22:00–00:00 (with an "After 22:00" shortcut); the coming seven days | Brief: placeholders only until steps 4–5 | Yes |
| First problem above Review change, in page order: name → name length → no conditions → more than four → per condition (no days, same times, last day before the first) → only-these-apps free time without apps → block needs a place/country → any-of block with days/dates → block without apps → anything else `isValid` refuses ("Check this rule's settings.") → no-op edit (no message) | R12; the editor can never offer a draft the engine refuses | Yes — harness table |
| **Block outcome is in the editor with its v1 limits explained, but can't be saved yet**: `isValid` needs a place or country for a block, and those arrive in steps 4–5. The problem line says so and suggests a repeating block | Brief asked for the block outcome and its limits in-editor; the engine encodes them | Limit — worth your eye |
| "Everything" free time saves an empty selection | Stray picks don't travel with it (as Block now's Free) | Yes |
| New drafts: `addedAt` = when the page opened, `revision` 0. Edits keep ID, `addedAt` and revision (the engine bumps it). The editor reads the live rule and won't review if the rule is gone or a change to it waits | Brief; a stale sheet can't recreate a removed rule | Yes |
| Summary sheet: **If (all of)/(any of)** with one row per condition (symbol + words; a place adds "within 250 m"), **Then** in two lines (opens the apps page when apps are chosen), **Today "1 of 1 left"** only for a saved free-time rule with a known count that can still hold today (same rule as the chip); **Check in shown switched off** with "Check in arrives in a later update."; **Edit** (secondary) and **Remove rule** (quiet) through the receipt | §5.4; Check in is step 3 | Yes |
| "Check in" is translated as "verify" (Comprobar, Vérifier, Verificar, Sprawdź, Kontrol et); German "Einchecken", Hindi "चेक इन" | The action checks your conditions; "register" words read wrong | Worth your eye |
| Fixed two existing Hindi strings with stray Chinese/Korean characters ("Apps to unblock", shown in this editor, and "Unlock viewing the stored passcode"); the new harness rejects CJK in the Hindi table | Visible on the new page | Yes |
| `FromToRows` (time rows) is now shared instead of private | Reuse the repeating editor's From/To rows (§7) | Yes |
| No change to the engine, model, capacity or any existing rule's behaviour | Brief | Preserved |

## When & where step 2 review fixes
A fresh reviewer read `79e51ba` and the spec with none of the lead's
conclusions. It found **no bypass**: every add, edit and remove goes through
the receipt, the editor never queues, Check in can't start anything, and
owned windows can't be edited, removed or prioritised outside their rule.
Fixed in `af71cf8`, each with a check in `Tests/WhenWhereRulesHarness.py`
(the two behavioural ones were mutation-checked: they fail without the fix):

| Finding | Fix | Check |
| --- | --- | --- |
| **Medium (unverified on a device):** condition cards used `ForEach($conditions)` index bindings; deleting a card while a date/time picker was still committing could crash ("Index out of range") or write to the card that moved into its place | Each card's binding finds its condition by ID on every read and write; a removed card reads a harmless value and writes nothing | Source guard: no `ForEach($conditions)`, ID binding with a guarded write |
| The sheet's **Today "1 of 1 left"** showed on a day the rule can't hold, while the card showed nothing; an all-of rule whose same-day window had ended still showed "1 left today" | One helper (`ConditionalText.usedForToday`) for chip and sheet; an ended non-wrapping window rules the day out (a 22:00–06:00 window doesn't) | Chip before/inside/after a 09:00–10:00 window, a wrapping window, helper table |
| A stale editor (opened while an edit waited, edit then landed) enabled Review on the old draft: a silent revert, still delayed | The page says "This rule changed while you were editing. Close it and open it again." and won't review; Cancel now also asks after an all-of/any-of or block-end change | Source guards |
| A sheet opened from an owned window (Today, Calendar) would read "removed" after a time edit changed the window's ID | The sheet remembers the owning rule | Source guard |
| Uses chip and Today row could stay on yesterday's count past midnight | Rules and the sheet re-read live state when the day key changes | Source guard |
| A Block draft asked for apps before saying a block needs a place (impossible in this build) | Place/country and any-of problems come before apps | Table: no place + no apps → place first |
| The harness's translation scan was partly hand-listed | It now scans every `tr()` in the editor, sheet and Rules tab and every editor problem message | 167 strings × 7 tables |

Left as limits: the chip's "can it hold today" reads the wall clock and the
current zone only (the engine uses the guarded clock and every recent zone),
so after a zone change a card can say "1 left today" when a check-in would be
refused; the chip never claims conditions are met, and the check-in decides.
Nothing in step 2 was rendered or tapped on a screen.

Verification on `af71cf8`: all 36 `Tests/*Harness.py` (new
`WhenWhereRulesHarness`: 112 checks, a 21,450-draft validity table, source
guards, 167 strings × 7 tables; `WhenWhereHarness` unchanged and passing),
both Swift harnesses, both localization checks, `git diff --check`, then
sequential unsigned arm64 Debug and Release builds with stable Xcode 27.0
(27A266a), no warnings. Not installed; no simulator runtime on this Mac.

### When & where step 2: what to try on the phone
1. **Rules → New rule**: a seventh row **When & where** ("Free time or a
   block that depends on place, day or time"). On an iPhone SE check that
   all seven rows fit or the sheet scrolls.
2. Name it "Sunday in Mexico". **Add condition**: Place and Country are
   greyed with "Arrives in a later update."; Days, Time and Dates show an
   example line. Pick **Days** (weekends preselected), leave only Sunday.
3. **Then → Free time**, **Everything** (note about lifting every block),
   **Up to** 1 hr, **Times a day** 1. Clear the name: "Give it a name." shows
   above **Review change**, which is off.
4. Review change → the receipt says **Looser change** with "Add When & where
   rule: Sunday in Mexico. If on Sun: 60 min free, once a day." Hold.
5. Rules now has **When & where** after Schedules, with a dashed card and
   "Added in …". Once it lands (or **Skip delay (dev)**), the card reads
   "On Sun · 1 hr free"; on a Sunday the chip says **1 left today**, on other
   days there is no chip.
6. Open it: **If (all of)** with a calendar icon line, **Then** "Free time,
   up to 1 hr / Once a day · everything unblocked", **Today 1 of 1 left**
   (Sundays only). **Check in** is visibly off with "Check in arrives in a
   later update." **Edit** and **Remove rule** sit under it.
7. Edit → add a **Time** condition (22:00–00:00, "After 22:00" shortcut),
   switch to **Any of these**: the small labels between cards change from
   "and" to "or". Review change: always **Looser change**. The card shows
   "Loosens in …" and the sheet's Edit/Remove are off until it lands.
8. Add four conditions: **Add condition** greys out with "You can add up to
   four conditions." Delete cards from the middle, including one whose date
   picker is open: no crash, the others keep their values.
9. Switch **Then** to **Block**: the notes explain the v1 limits and the
   problem line says a block needs a place or country, so it can't be saved
   in this build (expected until steps 4–5).
10. **Remove rule** → receipt: removing free time is **stricter** (one-tap
    Confirm with your stricter wait).
11. Make five rules: the chooser row reads "You can have up to five When &
    where rules." and is off.
12. Languages: German, Polish and Hindi card lines truncate at one line on the
    card and wrap on the sheet; country/weekday names follow the app language.

### What step 3 needs (check-in with day/time + Today rows)
- **Switch Check in on** in `RuleSummarySheet` (now
  `primary(tr("Check in")) {}.disabled(true)`, pinned by
  `WhenWhereRulesHarness` — update that guard) and remove the two "arrives in
  a later update" notes (sheet and editor's free-time note).
- Build `CheckInSheet` on `ConditionalClockInput.current(for:)`,
  `ConditionEvaluator.evaluate(…, location: .notRead)`,
  `ConditionalCheckInStamp.make` and `ChangeEngine.startConditionalSessionOffMain`;
  map `ConditionalStartRefusal` and `ConditionReason` to copy (none exists yet).
  `ConditionRow` (read-only symbol + words) is ready to gain a ✓/✗/? status.
- Today rows (`ConditionalAvailability.todayRows`, spec §5.3) under extra time;
  `RuleLiveReads.conditionalUsed` already gives the engine's count per rule.
- Decide where a **running conditional session** shows: today `RuleCatalog`
  also lists every running `BlockSession` under **Planned**, so a check-in
  session would appear twice (When & where chip "Free until" and a Planned
  card with End early). Recommended: hide sessions with `conditionalRuleID`
  from Planned and put **End early** on the When & where sheet.
- A waiting check-in block (step 6) has no card line (`RulePending` maps
  `.startConditionalSession` to nil); add one with step 6 if wanted.

## When & where step 3 (2026-11-12)
Step 3 of the approved `docs/conditional-sessions-redesign.md` (C15: check-in
with day/time/dates only + Today rows). No CoreLocation, no Info.plist change,
engine and model untouched (`git diff ec7234a -- Shared/ChangeEngine.swift
Shared/SharedModels.swift` is empty). Commits `bf2d2ed` + review fixes
`4784fe8`. Evidence: new `Tests/WhenWhereCheckInHarness.py` compiles the real
`RulesPresentation.swift` with the real models and checks every sheet state,
that the stamp the sheet builds is accepted by the engine's own
`ConditionalStart.plan` (and refused when stale, after midnight or after a
clock change), reason copy for every reason, Today rows and the Planned
mapping, plus source guards and 103 strings × 7 tables. Nothing was seen on
a screen (no simulator runtime on this Mac).

| Decision | Why | Done? |
| --- | --- | --- |
| **Check in** is on in the summary sheet (primary) and stays available while an edit of the rule waits; it opens `CheckInSheet` on top of the summary sheet | §5.4: the enforced rule keeps working until its edit lands | Yes |
| The sheet checks on open: `ConditionalClockInput.current` → `ConditionEvaluator.evaluate(…, location: .notRead)` → per-condition ✓ / ✗ / ? / – rows with a reason (`ConditionRow` gained a status and reason) → if met, Hold to start sends that check's `ConditionalCheckInStamp` through `startConditionalSessionOffMain`, which validates it again | §5.5; C2: no start without a met evaluation and a fresh stamp | Yes |
| **Location is never read** (`ConditionalCheckIn.locationAvailable = false`). A rule whose verdict a place or country could still change says **"This rule needs your location."** / "Location checks arrive in a later update."; its row reads "Needs your location — arrives in a later update." and nothing can start. A met any-of rule (e.g. "in Mexico **or** on Sundays" on a Sunday) starts on its day/time branch | Brief; C8 already says location is read only when it can change the answer | Yes |
| **Block rules** show the same "needs your location" state, even inside their own time window, and get no Today row | Check-in blocks are step 6; block rules can't be saved yet anyway | Limit until step 6 |
| Verdict order: removed → running → refusal → rule changed → block → clock changed → needs location → not met → uses unknown → used up → under a minute left → met. "Not met" wins over "used up" | §5.5 step 6 lists "used up" only for a met rule; on a day it can't hold, the ✗ rows say more | Yes |
| **Freshness**: a check is re-run on its own (10 s timer) once it is 110 s old, the window it relied on has closed, the day or zone changed, or the rule changed/was removed (state publish). A hold on a check that only aged re-runs it and sends the new one if it is still met for the same rule version, day and zone; any other change is shown with "Checked again. Hold again to start." | 110 s keeps a margin under the engine's 120 s stamp lifetime; a pre-midnight or pre-edit check is never sent | Yes — the aged-only resend is worth your eye (the alternative is always needing a second hold) |
| **One start in flight**: `starting` is set on the main actor before the request leaves it, the hold is disabled while it runs, and a refused or started result removes the hold (Try again builds a new check with a new check-in ID). The engine's conflict key and one-use check-in IDs back this up | Double taps, VoiceOver confirm + hold | Yes |
| **How long**: `DurationControl` from 5 (or the cap if smaller) to the cap = min(rule's max, whole minutes left in the window); the sent length is clamped to 1…cap; "Ends at 15:20 · 1 of 1 today" (use number = today's count + 1) | §5.5; the wheels can overshoot the range | Yes |
| No receipt for a free start: **Hold to start free time** (free ink, 1.2 s); with VoiceOver or Reduce Motion one confirmation "Start free time now?" | §5.5 step 6: nothing waits, the hold is the deliberate moment | Yes |
| Every `ConditionalStartRefusal` (14) has its own plain line under **"Free time didn't start."** with Try again / Done; an unexpected queued start reads "Free time didn't start. It's waiting in Changes instead."; "Free time is on until …" comes only from saved sessions | Brief: a refusal must never read as success | Yes |
| Reasons: ✓/✗ day "It's Sunday" (weekday in the app's language), ✓ time "Until 06:00", ✗ time "It's 14:05; this starts at 22:00", dates "Today is (isn't) one of these dates" (the dates are on the line above), "Not needed"; every unknown reason (clock changed, zone changed, the location ones for step 4) has a line | §5.5 step 5 | Yes — wording worth your eye |
| Haptics: one success or warning when you open or Try again; the hold's own success on a start; none on background re-checks | §9 | Yes |
| **Today**: Check in rows sit in their own card directly under the Your limits section (so they also show with no limits), same row style as extra time: "**Sunday in Mexico** · 1 left today · Check in ›" → opens the check-in itself. Shown for free-time rules with a known count and uses left, nothing of theirs running, day/time/dates holding now and at least a minute left; three at most, then "All in Rules". Counts come from `RuleLiveReads.conditionalUsed` (now shared by Rules, the sheet and Today), the clock from an event read (guarded offset + recent zones), so nothing reads the guarded clock while drawing | §5.3 | Yes |
| **Running check-in sessions** live on their rule: hidden from Planned while the rule exists; the Now card, day thread and Calendar open the When & where sheet ("Free until" chip, **End early** through the receipt, delayed like any session, or the waiting End early); the rule's card shows a waiting End early. After the rule is removed (C14) the session shows under Planned again with its own End early | "What step 3 needs" recommendation; Q1: ending early stays a delayed looser change | Yes |
| Editor's free-time note now says "You start it with Check in on the rule or on Today."; the two step-2 "arrives in a later update" check-in strings are removed from all tables; Place/Country in Add condition still say later | Brief | Yes |
| "Ends at" is phrased "Ends at: 15:20"-style in the other languages ("Termina: %@", "Ende: %@"…), keeping the English argument order | Times past midnight carry a weekday ("Mon 00:10"); arguments are not positional | Yes |
| Recovery: Check in isn't disabled up front; the engine refuses (`.unavailable`) and the sheet says nothing changed | No engine change; rare | Limit |
| No change to the engine, model, capacity or any existing rule's behaviour | Brief | Preserved |

## When & where step 3 review fixes
A fresh reviewer read `bf2d2ed` and the spec with none of the lead's
conclusions. It found **no high-severity bug**: no start without a met check,
no override path, one request in flight, stale sheets re-checked, refusals
never shown as success, the session mapping keeps End early reachable, and no
guarded-clock reads while drawing; all new translations keep placeholder
count and order. Fixed in `4784fe8`, each with a check in
`Tests/WhenWhereCheckInHarness.py` that fails without the fix
(mutation-checked):

| Finding | Fix | Check |
| --- | --- | --- |
| Borderline medium: a hold on a check that had just aged past 110 s re-checked silently, played two success haptics and started nothing | Aged-only checks are re-run and sent; other changes show "Checked again. Hold again to start." with no extra haptic | `mayStartAfterRecheck`: aged → send; after midnight, edited, not met, running → never |
| "Free time is on until …" could outlive a session ended elsewhere | Running state comes only from saved sessions | Started but not saved → not running |
| A check whose window had just closed kept its ✓ rows and said "under a minute left" | `needsRecheck` when the window end has passed | 12:00–12:30 window: 12:29:50 fresh, 12:30:10 re-check |
| A waiting End early showed on no Rules card (its session card is hidden) | `RulePending.cardChange` gives the rule's card its running session's End early (the rule's own change first) | Card table |
| The sheet's End early read `Date()` in the body | It follows the sheet's own clock | Source guard |

The same reviewer rechecked `4784fe8` and found no high or medium issue (the
re-check path sends only a fresh, met check for the same rule version, day
and zone; one start in flight still holds). Low, left: when a hold lands on a
re-check that is no longer met, the hold button's own success haptic still
plays (the screen shows the not-met verdict).

Left as limits: an engine-side race refused inside the queue or at apply comes
back as `.unavailable`, so it reads "iOS may not be able to track another
session right now. Nothing changed." (engine unchanged); Today's rows use a
count and clock offset up to 30 s old and refresh each minute, so a row can
stay up to a minute after its window ends (the sheet decides).

Verification on `4784fe8`: all 37 `Tests/*Harness.py` (new
`WhenWhereCheckInHarness`: 192 checks, source guards, 103 strings × 7
tables; `WhenWhereHarness` and `WhenWhereRulesHarness` passing, the latter's
Check-in guard updated to "on"), both Swift harnesses, both localization
checks, `git diff --check`, then sequential unsigned arm64 Debug and Release
builds with stable Xcode 27.0 (27A266a), DerivedData outside the repo, no
warnings. `bf2d2ed` passed the same verify on its own. Not installed; no
simulator runtime on this Mac.

### When & where step 3: what to try on the phone
1. Make (or keep) a rule "Sundays": **Days** Sunday only, **Free time**,
   Everything, up to 1 hr, once a day. Let it land (or **Skip delay (dev)**).
2. On a Sunday, **Today** shows a card under Your limits: "**Sundays** · 1
   left today · Check in ›". On another day there is no row.
3. Tap it: "Sundays", **You can have free time now.**, "Free time needs all
   of these.", a ✓ row "On Sun / It's Sunday". Change **How long** to 30 min:
   "Ends at … · 1 of 1 today" moves. Hold **Hold to start free time**.
4. The sheet says **Free time is on until …** with Done. Today's Now card says
   you're in a free period; the Check in row is gone; Rules → Planned does
   **not** list the session; the When & where card chip reads "Free until …".
5. Tap the Now card: the **Sundays** sheet opens with **End early**. Tap it:
   the receipt says Looser change and waits your looser delay; after Confirm
   the sheet and the card show the waiting End early.
6. After the session ends, Check in again: **You've used today's free time.**
   / "Resets at midnight". Monday: **Not right now.** with ✗ "It's Monday".
7. Try a double hold, or hold then quickly tap again: only one session starts.
   Open the check-in, wait 2–3 minutes, then hold: it starts (re-checked).
   Open it at 23:58 on a rule that holds every day and hold after midnight:
   "Checked again. Hold again to start."
8. Add a **Time** 22:00–00:00 condition (all of): at 23:30 How long caps at
   30 min and ends at 00:00; at 23:59:30 "Less than a minute is left…".
9. Change the iPhone's time by hand (Settings → General → Date & Time): the
   rows show "?" "Your clock was changed recently" and nothing starts.
10. With VoiceOver on: the hold becomes one button asking "Start free time
    now?"; each row reads "Met, On Sun, It's Sunday".
11. Remove the rule while its session runs: the session appears under
    Planned with End early (C14).
12. Languages: German/Polish/Hindi rows and refusal lines wrap, never cut the
    mark; weekday names follow the app language.

### What step 4 needs (places + location permission)
- Flip `ConditionalCheckIn.locationAvailable` (Today rows then also list rules
  that location could make true) and turn the `.needsLocation` state into a
  real read: when `evaluation.locationCouldChangeVerdict`, run the one-shot
  `LocationCheck` (host only) and evaluate again with `.fix`/`.unavailable`.
  `CheckInResult.make` hardcodes `location: .notRead` today: give it the
  location input, and make the stamp come from that evaluation.
- The aged-only resend in `CheckInSheet.start` re-evaluates without location:
  for a rule that needed a fix it would come back not met and show "Checked
  again"; re-read location there (or require a new check).
- `unknownKey(.notChecked)` still says "Needs your location — arrives in a
  later update."; add the spinner row "Checking where you are", the
  permission card, and enable Place in `ConditionKind.disabledReason`.
- The location reason strings (location off, no fix, imprecise, needs precise,
  simulated, accessory, border, country unknown) already exist and are
  translated; the permission prompt strings and `InfoPlist.xcstrings` don't.
- Update the "no CoreLocation / NSLocation" source guards in
  `Tests/WhenWhereRulesHarness.py` and `Tests/WhenWhereCheckInHarness.py`.
- Block check-ins (Review → receipt, Today rows for block rules) stay step 6.

## When & where step 4 (2026-11-12)
Step 4 of the approved `docs/conditional-sessions-redesign.md` (C15: places +
location permission + Info.plist strings in 8 languages). Engine, saved-data
model and capacity untouched (`git diff 8c0447c -- Shared/ChangeEngine.swift
Shared/SharedModels.swift Shared/MonitoringBudget.swift` is empty). Commit
`f4aa920` + review fixes `ab2c566` and `3387a4d` (below). Evidence: new
`Tests/WhenWhereLocationHarness.py` compiles the real `RulesPresentation.swift`
with the real models and runs CoreLocation-shaped samples through the trust
rules into the engine's own evaluator and `ConditionalStart.plan`, plus source
guards on the only CoreLocation file and on the permission strings; the step 2
and 3 harnesses' "no CoreLocation / NSLocation" guards now state the new
intent (location only in `Latch/LocationCheck.swift`, used only by the
check-in and place sheets; While Using only). CoreLocation itself is not
compiled by any harness, so **no real fix, prompt or timing was seen**: no
simulator runtime on this Mac, and the phone wasn't used.

| Decision | Why | Done? |
| --- | --- | --- |
| **`LocationCheck`** (`Latch/LocationCheck.swift`, host only, `@MainActor`): `requestWhenInUseAuthorization` only when never asked, one `requestLocation()` per read with `kCLLocationAccuracyBest` and a 15 s timeout, `stopUpdatingLocation()` the moment it resolves or is cancelled; one reader per sheet (`@StateObject`), cancelled on dismiss. No updates, monitoring, regions, visits, background modes, geocoder or map; nothing printed, logged or saved | C8; spec §5.5 step 4 and §11 | Yes — harness source guards |
| The sheet always checks day/time/dates first (`location: .notRead`), then reads **only if one fix could make the rule true** (`ConditionalCheckIn.fixCouldDecide`): a place could; a country can't until its lookup (step 5); block check-ins are step 6. All of with a failed day → no read, no prompt; any of with a met day → no read | C8: read only when it changes the answer | Yes |
| A read only on the user's tap: opening the sheet (it opens only from **Check in** / a Today **Check in ›** row), **Try again**, **Allow location**, or a hold on an aged check. The 10 s freshness timer and state publishes **never read**: a location check refreshed on its own shows "This rule needs your location." / "Check in again to check where you are." | No background-ish reads while a sheet sits open | Yes |
| `CheckInResult.make` now takes the location input (no default) and keeps only `readLocation` and per-condition results; the **stamp comes from the evaluation that used the fix**, on a clock read after the fix arrives. Coordinates never leave the read's local scope | Step-3 note; C8 "never stored" | Yes |
| The **aged-only resend** in `start`: a check that read location is never re-run from the clock alone; the hold reads one new fix, re-evaluates, and sends only if `mayStartAfterRecheck` (same rule version, day, zone, still met). Walked away meanwhile → shown with "Checked again. Hold again to start." | Step-3 "What step 4 needs" | Yes — worth your eye (alternative: always a second hold) |
| Permission: **never asked** → in-sheet card ("Demora checks where you are once, when you tap Check in. It doesn't save or send your location.") with **Allow location** / **Not now**; iOS's prompt only after that tap. **Denied/restricted** → the place row reads "?" "Location is off for Demora. You can turn it on in Settings." — text only, no button, no redirect, no re-prompt | Spec §5.5 step 3; the 5.1.1(iv) history in CLAUDE.md | Yes — restricted uses the same words (Settings can't change it there); engine has one reason |
| Trust (C9), host side `LocationTrust.checkInInput`: denial → location off; timeout/no fix/cancel → "Couldn't get your location…"; `sourceInformation.isSimulatedBySoftware` / `isProducedByAccessory` carried to the engine (simulated → "?"; accessory → "?" for free time); Approximate Location → iOS is asked once for temporary precise (purpose key `CheckIn`), declined → "Needs precise location". The engine then requires age ≤ 15 s, accuracy > 0 and the **whole circle inside** (distance + accuracy ≤ radius); a fix vaguer than the place is never met | C9 | Yes — harness: centre, 200 + 40 m in, 200 + 60 m "?", 320 − 60 m out, 3 km accuracy, simulated, accessory, approximate, 20 s old, invalid, denied, timeout |
| **`sourceInformation == nil` is treated as a real fix** | Unknown whether iOS fills it for every ordinary fix; failing closed on nil could make every check-in read "looks simulated" | Limit — check on the phone (step 4 below) |
| Countries in step 4: Add condition still says "Arrives in a later update."; a rule that only a country could decide shows "This rule can't be checked yet." / "Checking which country you're in arrives in a later update." and gets no Today row; a fix gives `country: nil` → "Couldn't tell which country you're in" | Brief: countries are step 5 | Limit until step 5 |
| **Block rules stay unsaveable** (new editor problem "Blocks that start when you check in arrive in a later update. For now, use a repeating block or Block now."), now that places would make them valid; a day/time-only block still reads "Use a repeating block for rules without a place." (spec §5.10 wording) | Otherwise a saved block rule would have a check-in that can't run; block outcome is step 6 | Limit until step 6 |
| **Place editor** (`Latch/PlaceEditor.swift`, its own sheet): Name, **Centre** ("Set to where I am now": card before iOS's prompt, then one fix), **Size** as five rows "100 m · About a house and its street" … "2 km · A small town centre" (C10, no free entry), **Use a place from another rule** (saved or waiting rules, de-duplicated, never this rule's own; a value copy, C11), **Use this place**. Choosing Place in Add condition opens it; a place card has **Change place** | Spec §5.7 | Yes |
| A centre needs a fresh, precise, real fix **good to 100 m** (the smallest place); rounded to 5 decimals (~1 m). Simulated, accessory, approximate, stale or vaguer fixes are refused with the check-in's words ("Location from an accessory can't set a place" is new) | C12; a centre off by more than the place is useless | Yes |
| **Show on map: deferred** | iOS 16 SwiftUI `Map` has no circle overlay or draggable pin; it needs an `MKMapView` wrapper, and it is the first Apple Maps network use to disclose. Not cheap; the spec makes it optional | Logged as deferred |
| `NSLocationWhenInUseUsageDescription` as `INFOPLIST_KEY_…` in the host's Debug **and** Release settings (identical); `NSLocationTemporaryUsageDescriptionDictionary` → `CheckIn` in `Latch/Info.plist` (shared by both). No Always, no location background mode; extensions get nothing | Brief; spec §8 | Yes — harness compares both configurations; both built apps' Info.plist checked |
| New `Latch/InfoPlist.xcstrings` with exactly those two keys in all 8 languages (English equal to the plist values, so no raw key ever shows). Never `CFBundleDisplayName` (Debug "dev demora" vs Release "demora" would collide). The camera string stays English | Brief; display names must stay per configuration | Yes — both builds emit 8 `.lproj/InfoPlist.strings`; display names still "dev demora"/"demora". Camera translation: possible follow-up |
| The temporary-precise string is localized under its purpose key (`CheckIn`), as Apple's `requestTemporaryFullAccuracyAuthorization` docs describe | Apple's documented route | Check on the phone in another language |
| `PrivacyInfo.xcprivacy` **unchanged**: CoreLocation is not a required-reason API, and location never leaves the device, so it isn't a collected data type | Brief: confirm and log. The spec's optional comment line was not added | Yes — harness asserts no location data type |
| No network: no geocoder, no address search, no map | C5/C12 defaults | Yes |
| Hero/row wording: spinner row "Checking where you are"; unread place "Not checked yet"; step-3 placeholders "Needs your location — arrives in a later update." and "Location checks arrive in a later update." removed from code and all tables | Brief | Yes |

## When & where step 4 review fixes
A fresh reviewer read `f4aa920` and the spec with none of the lead's
conclusions. It found **no high-severity bug**: no read at launch, in the
background or on a timer; one `requestLocation()` stopped on resolve; the
creation callback ignored; nothing kept, logged or sent; spoofed, approximate,
stale and invalid fixes fail closed; the stamp comes from the fix's own
evaluation; no re-prompt after denial; Debug = Release; the catalog never
touches the display name. Fixed in `ab2c566`, each with a source guard in
`Tests/WhenWhereLocationHarness.py` that fails without the fix
(mutation-checked):

| Finding | Fix | Check |
| --- | --- | --- |
| **Medium:** **Try again** never read location, so after a timeout ("Couldn't get your location") or an aged check it only ever showed "Check in again to check where you are." — a dead end until the sheet was reopened | Try again is the user's tap: it runs the full check (one new fix when a place could decide; denied stays "off", never re-prompted) | Try again passes `userAsked: true`; three user-asked entry points |
| Low: a read waiting on iOS's temporary-precise prompt couldn't be cancelled; after the sheet closed it still started a fix (≤ 15 s, no screen) | A read token bumped by every cancel; checked after the prompt, before `requestLocation()`; an older waiter is always ended | Order guard: token → prompt → check → request |
| Low: a fix arriving after "Use a place from another rule" replaced the copied centre | The copy cancels the read in flight | Copy menu cancels before setting the centre |
| Low: a double tap on **Allow location** left the card up after permission was granted | One permission request at a time; the button is disabled while iOS's prompt is up (both sheets) | Guard + `.disabled(requestingPermission)` |
| Low: with Location Services off for the whole iPhone, iOS shows no prompt and never answers, so the wait never ended | Checked first (off the main thread); counts as "location off"; closing a sheet also ends any permission wait (`stop()`) | Guards on `requestPermission` and `stop()` |

The same reviewer rechecked `ab2c566`: all five fixes correct, nothing new
of high severity. Fixed in `3387a4d`:

| Finding | Fix | Check |
| --- | --- | --- |
| **Medium (from `f4aa920`, more frequent after Try again):** a rule whose uses were spent, or whose free time was already on, still showed the card or read a fix before saying "You've used today's free time" — a read that can't change the answer (C8) | `locationStep` returns none when uses are spent or unknown or this rule's session runs; the screen says "used up" / "couldn't count" before asking | Table: spent, running, other rule's session, unknown count |
| Low: a sheet closed during the Location Services check could still show iOS's prompt | The read token is checked after that check | Order guard |

Left as limits (low): "Location services off for the whole iPhone" is only
re-checked when the sheet is reopened, and reads with the same words as
"off for Demora" (the engine has one reason; text only, as before);
restricted (parental controls) also says "You can turn it on in Settings".

Verification on `3387a4d`: all 38 `Tests/*Harness.py` (new
`WhenWhereLocationHarness`: 106 checks, source guards, permission strings
2 × 8 languages, 37 strings × 7 tables; `WhenWhereCheckInHarness` 202 and
`WhenWhereRulesHarness` 116 checks with their location guards updated), both
Swift harnesses, both localization checks, `git diff --check`, then
sequential unsigned arm64 Debug and Release builds with stable Xcode 27.0
(27A266a), DerivedData outside the repo, no compiler warnings; both built
apps carry the location purpose string, the `CheckIn` purpose and eight
`.lproj/InfoPlist.strings`, with display names "dev demora" / "demora".
`f4aa920` and `ab2c566` passed the same verify. Every review fix was
mutation-checked against its guard. Not installed; no simulator runtime.

### When & where step 4: what to try on the phone
1. Make a rule "Home": **Add condition → Place** opens the place sheet. Name
   it Home, tap **Set to where I am now**: the card "Demora reads where you
   are once…" appears with **Allow location**; tap it → iOS asks (While Using
   / Once / Don't Allow). Allow: "Checking where you are", then "Centre set…".
   Pick **250 m**. **Use this place**. Add **Days** = today. Free time, 30 min.
   Let it land (or **Skip delay (dev)**).
2. At home, **Check in** (Today row or the rule's sheet): spinner row
   "Checking where you are", then ✓ "You're at Home" and **You can have free
   time now.** Hold to start.
3. Walk ~400 m away and check in again: ✗ "You're not at Home". Near the edge
   (~230 m): "?" "Location isn't precise enough here" (doubt fails).
4. Indoors with poor signal: either ✓, "?" imprecise, or after ≤ 15 s
   "Couldn't get your location…". **If every check reads "This location looks
   simulated", tell me** (the nil-source decision above).
5. Settings → Demora → Location → **Never**: Check in shows "?" "Location is
   off for Demora…" with Try again / Done; no prompt, no jump to Settings.
   Set **Precise Location** off: Check in asks once for precise ("Demora needs
   your precise location for this check…"); decline → "Needs precise location".
6. Open a check-in, wait 2 minutes without holding: the rows turn into "This
   rule needs your location. Check in again…" (no new read on its own). Hold
   right after a met check that is 1:50–2:00 old: it reads once more, then starts.
7. Close the sheet while "Checking where you are" spins: the location arrow
   in the status bar should go away right after.
8. Make a second rule and **Use a place from another rule** → Home: same
   centre and size; change its size there and check the first rule is still
   250 m.
9. Monday (or any day the Days condition fails): no read at all — the place
   row says "Not needed"; no prompt if you never allowed location.
10. iPhone language Spanish/German/Hindi: both iOS prompts are translated.
    Rules → New rule → Block with a place: the problem line says blocks that
    start on check-in come later.
11. Fresh install: nothing about location at launch or in onboarding.

### Privacy notes for the owner (step 4)
- New permission: **Location While Using**, asked only from Check in or Set
  to where I am now, after an in-app card. Never Always, never background.
- Read once per tap, in the foreground, checked on the device. Coordinates
  are never saved, logged or sent; only ✓/✗ results reach the start request.
- Saved places keep only name, centre (rounded to ~1 m) and size, in the App
  Group state; they are in the device backup like other app data.
- Place **names** appear in change summaries, so a trusted contact approving
  a rule change sees "at Home" (CloudKit, or the email relay, which can read
  the email). Never coordinates or sizes.
- No new network traffic: no map, geocoder or address search in this build.
- `PrivacyInfo.xcprivacy` and the App Store privacy label: no change expected
  (nothing leaves the device). Confirm before submission.
- **Website (still to write, separate repo, your deploy):** keep "We do not
  collect … location data" and add a short "Location (optional)" section —
  draft: "If you use a When & where rule with a place, Demora asks for your
  location while you use the app. It reads it once when you tap Check in or
  set a place, checks it on your iPhone, and never sends it to us. A saved
  place keeps only its name, centre and size on your device (and in your
  device backup). If a trusted contact approves a change, they see the
  place's name." Add one line about Apple Maps only if a map ships later.

### What step 5 needs (countries)
- Flip `ConditionalCheckIn.countryLookupAvailable` (Add condition opens
  Country; `fixCouldDecide` then lets a fix decide countries; Today rows
  follow) and pass the bundled lookup's `ConditionalCountryLookup` instead of
  `country: nil` in `LocationTrust.checkInInput` (one place).
- The reason override for an unread country ("Arrives in a later update." in
  `ConditionalCheckIn.reason`) and `.arrivesLater(.country)` then disappear;
  update the guards in `WhenWhereCheckInHarness` / `WhenWhereLocationHarness`
  that pin them.
- "Use the country I'm in" can reuse `LocationCheck.readOnce` (it doesn't
  need precise: pass `wantsPrecise: false`); a country check shouldn't ask for
  temporary precise unless a place also needs it.
- Step 6: remove `EditorProblem.blockLater` (and the harness's
  `draft.isFreeTime` exception in the validation table), then add block
  check-ins.

## When & where step 5 (2026-11-12)
Step 5 of the approved `docs/conditional-sessions-redesign.md` (C15:
countries, bundled offline borders per C5 and Q4). Engine, saved-data model
and capacity untouched (`git diff 008909b -- Shared/ChangeEngine.swift
Shared/SharedModels.swift Shared/MonitoringBudget.swift` is empty). Commit
`a525219` + review fixes `53cef19` and `9141b00` (below). Evidence: new
`Tests/WhenWhereCountryHarness.py` compiles the real `Latch/CountryLookup.swift`
with the real models and `RulesPresentation.swift`, loads the real bundled
file and runs known points through the lookup, the trust rules, the engine's
evaluator and `ConditionalStart.plan`; an independent Python decode of the
same file agrees at 22 points and on distances at ~160 points near land
borders; a synthetic map covers overlaps, holes, the coast band and unnamed
areas; every lookup and review-fix mutation was caught. No real fix, prompt
or phone was involved.

| Decision | Why | Done? |
| --- | --- | --- |
| **Natural Earth 1:10m** admin-0 countries **v5.1.2** (public domain), pinned by URL and SHA-256 `239eec57…f255`, instead of the spec's suggested 1:50m | Same publisher and licence; 1:10m keeps territories 1:50m drops (Gibraltar) and lets the simplification error be bounded. Downloaded once while building, from the official repository; never at runtime | Yes — attribution file, generator constants and harness agree |
| Simplified by `Tests/GenerateCountryBorders.py`: land borders (vertices two countries share) within **100 m**, simplified once in a canonical direction so both neighbours keep the same vertices (no gaps or overlaps on land borders); coastlines within **1 km**; rounded to 0.0001°; zigzag-varint binary. After the review fixes: **946,468 bytes** (~820 KB gzipped), 240 entries, 252,669 points, SHA-256 `259025bd…0229` | Budget ≤ ~1 MB; 1:10m untouched is 1.86 MB. Coasts matter less than land borders (sea next to one country is that country) | Yes — `--check` mode reproduces the file byte for byte from the pinned source; in verify |
| Measured against the untouched 1:10m map at 40,000 points sampled around every land border and coast: the bundled map names a different country only within **70 m** of a border, never beyond 2 km; 1.2 % of points the full map calls clear come back "can't tell" (mostly coasts) | Evidence that simplification costs nothing near the margin | Yes (scratch evaluation, not committed) |
| **1 km dataset allowance**: every distance the lookup reports is 1 km shorter, so with the engine's 2 km margin a country counts only beyond **≈ 3 km + the fix's accuracy** from a border | Natural Earth itself puts the Netherlands/Germany/Belgium tripoint ~1.9 km from Vaalserberg (Basel's tripoint is 70 m off, San Ysidro ~350 m), so the 2 km margin alone barely covers the data's own error. Done in the lookup, not the engine | Yes — **worth your eye**: Tijuana centre (2.6 km from the line) now reads "Too close to a border to tell" |
| Lookup answer: inside one country → that code and the distance to the nearest **other** country (coasts aren't borders); at sea within 2 km of exactly one country → that country (a beach fix that lands offshore); farther at sea → none, with the distance to land; inside two entries (a coastline overlap) or an area the dataset gives no code (Northern Cyprus, Somaliland, Siachen, Bir Tawil, the Cyprus bases …) → none, **0 m** = "Too close to a border to tell" | Q4: dataset borders for lookup, can't tell where it's disputed; doubt always favours the stricter result | Yes |
| Distances are lower bounds (east–west scaled at each edge's most poleward latitude), edges unwrapped across ±180°, capped at 1,000 km | A wrapped edge on the far side of the globe made a bogus 5 km "border" in Norway in a mutation test; now guarded | Yes |
| `LocationTrust.checkInInput(_:wallNow:country:)` takes the lookup as a closure (one place); the sheet passes `CountryBorders.bundled` only for a rule with a country; the file loads off the main thread while iOS gets the fix | Brief; a place-only rule never loads 1 MB. Load ~15 ms, lookup ~0.6 ms (optimized harness) | Yes |
| Precise location: a country check asks iOS for temporary precise **only if a place in the same rule needs it** (`ConditionalCheckIn.wantsPrecise`), or — review fix — once more on the same tap when an approximate fix left a country too close to tell | Brief; spec §5.5 step 4 | Yes |
| **Approximate Location**: a country is judged as if the fix were at least **10 km** vague (≈ 12 km + allowance from a border) | iOS moves an approximate point by up to several km and its reported accuracy is not a promise; spoof-resistant default. Simulated / accessory / stale fixes fail as for places (engine) | Yes — worth your eye (an approximate fix in Tijuana or Strasbourg can't pass) |
| **Country picker** (`Latch/CountryPicker.swift`): searchable list of the codes the borders know, **named by iOS** in the app's language (codes iOS can't name are left out), sorted and matched ignoring case and accents, or by code; **Use the country I'm in** = in-sheet card first time, one fix (`wantsPrecise: false`), the same trust rules and margin as free time; only the code is kept. **Use this country** / Cancel at the bottom | Spec §5.7, Q4 | Yes |
| Add condition → Country opens the picker; a country card has **Change country** | Like places | Yes |
| Removed: Add condition's country "Arrives in a later update.", `.arrivesLater(.country)`, the "Checking which country you're in arrives in a later update." line and both keys from all seven tables; `countryLookupAvailable = true`. Countries now get Today rows | Brief | Yes — guards in `WhenWhereCheckInHarness` / `WhenWhereLocationHarness` / `WhenWhereRulesHarness` now pin the new intent |
| Credits: You's footer **Credits** (was "Word list credits") opens one page with the word list and the country borders attribution files, shown as written (English), with a built-in fallback line each | Brief: follow the word-list pattern; a third footer link would crowd small screens | Yes — "Word list credits" key retired |
| 11 new strings in all seven tables | CLAUDE.md | Yes — harnesses check presence, placeholders, no duplicates |

### Privacy notes for the owner (step 5)
- Still **no network traffic**: borders are a file inside the app; the
  lookup is plain arithmetic on the iPhone. No geocoder, map or search.
- The fix is turned into a region code and a distance and dropped; only ✓/✗
  results reach the start request. "Use the country I'm in" keeps only the
  two-letter code in the rule (like a country picked by name).
- The App Store privacy label and `PrivacyInfo.xcprivacy` stay unchanged.
- Natural Earth is public domain; Demora credits it anyway (You → Credits).
- Website draft for the Location section: add "Countries are checked on
  your iPhone against map data built into the app; nothing is sent."

## When & where step 5 review fixes
A fresh reviewer read `a525219` and the spec with none of the lead's
conclusions, and compared the real lookup with the full-detail source at
26,000 points within 6 km of every edge: **no answer ever claimed more
distance from a border than the source supports**; where it named another
country the reported distance was 0 ("can't tell"). Decoding, holes
(Lesotho), ±180° (Chukotka, Taveuni, the Diomedes) and the pole were right;
no network, logging or storage; the data only in the host app. **No
high-severity bug.** Fixed in `53cef19`, each with a check in
`Tests/WhenWhereCountryHarness.py` that fails without it (mutation-checked):

| Finding | Fix | Check |
| --- | --- | --- |
| **Medium:** Natural Earth 5.1.2 leaves out some enclaves, so a point there reads as the surrounding country with a "clear" distance: Baarle-Hertog (Belgium) → Netherlands, 2.6 km, so a good fix there would pass "In the Netherlands" and fail "In Belgium" | The generator adds a "can't tell" zone (`~~`, a circle a little wider than the enclave) for enclaves the source has no polygon for: Baarle-Hertog/Nassau, Büsingen, Campione, Dahagram–Angarpota, Nahwa, Karki, Sankovo-Medvezhye, Sastavci (eight after the recheck). Positions hand-checked | Every zone reads "no country, 0 m"; Baarle-Hertog is never ✓ Netherlands; Tilburg and Basel unchanged |
| Low: with Approximate Location a country within ~12 km of a border always said "Too close to a border to tell", with nothing pointing to precise location (the spec asks for temporary precise) | When an approximate fix leaves a country "too close to tell" (and no place already asked), the **same tap reads once more** with `wantsPrecise: true`, so iOS asks for precise for this check; declined → the same "?" as before. Same in "Use the country I'm in". Both iOS purpose strings now say "place or country" in all eight languages (`Info.plist`, both build configurations, `InfoPlist.xcstrings`) | `wantsPreciseRetry` / `countryHereWantsPrecise` table; source order guards |
| Low: a late "Use the country I'm in" result replaced a country the user had tapped meanwhile | Tapping a row cancels the read in flight (generation bump + `locator.cancel()`) | Order guard in `row(_:)` |
| Low: the harness compared only which country contains 22 points, never distances | An independent Python distance (edges measured on a plane local to the point) at ~160 points near land borders: Swift's never exceeds it (worst +0 m, −3 m) | In the harness |

The same reviewer rechecked `53cef19`: all four fixes correct (no retry
loop: one iOS prompt per tap at most; a retry is cancelled with the sheet;
a row tap cancels a read even during iOS's prompt; catalogs valid and in
sync), nothing new of high or medium severity. Fixed in `9141b00`:

| Finding | Fix | Check |
| --- | --- | --- |
| Low: two zones (Shakhimardan, Yukhari Askipara/Barkhudarly) covered enclaves the source already has (my probe points were just off its polygons) | Removed; the comment says "no polygon in the source" | Eight zones, each "can't tell" |
| Low: the zones were wider than needed: Lugano centre fell from 3.2 km to 1.2 km from "another country" | Radii now the enclave's extent plus a few hundred metres (Campione 1.3 km, Büsingen 2.5 km, Baarle 3.5 km …) | Lugano reads Switzerland outside the zone (1.85 km: still "can't tell" for free time — the fail-closed choice, since Campione's northern edge isn't known to me better than that) |
| Low: the precise prompt also showed where precise can't help (Baarle, North Cyprus, < 2 km from a border) | `LocationTrust.preciseCouldDecide`: retry only when the point is in a country and more than the 2 km margin from any other | Table: Tijuana 4 km in → retry; Tijuana centre, North Cyprus, Baarle → none (mutation-checked) |
| Low: the distance comparison sampled only land borders | Also 80 coastal points (those inside one country are compared): worst +0 m, −86 m | In the harness |

Left as limits: small Fergana enclaves with no polygon in the source
(Chong-Kara, Jangail, Western Qalacha, Barak) and other tiny ones
(Medvedje Brdo, the Vennbahn's German enclaves) are not zoned: their real
positions weren't checked, so the surrounding country may be named there.
"Use the country I'm in" shares the check-in's precise-location purpose
text ("for this check"). Disputed areas follow Natural Earth's de-facto borders
(Q4): Simferopol reads Russia, the Golan Heights Israel, Laâyoune Morocco —
**worth your eye**.

Verification on `9141b00` (and the same on `53cef19`): all 39 `Tests/*Harness.py` (new
`WhenWhereCountryHarness`: 290 checks incl. 163 independent distances, data
checksum/size/source, 15 strings × 7 tables; `WhenWhereLocationHarness` 113,
`WhenWhereCheckInHarness` 201 and `WhenWhereRulesHarness` 116 checks with
their country guards rewritten), both Swift harnesses, both localization
checks, `GenerateCountryBorders.py --check` (byte-identical from the pinned
source), `git diff --check`, then sequential unsigned arm64 Debug and
Release builds with stable Xcode 27.0 (27A266a), DerivedData outside the
repo, no compiler warnings; both built apps carry `CountryBorders.bin`
(SHA-256 `259025bd…`), both attribution files and the new purpose strings;
display names unchanged. `a525219` passed the same verify. Not installed;
no simulator runtime; no real location.

### When & where step 5: what to try on the phone
1. **Rules → New rule → When & where → Add condition → Country**: a
   searchable list in your iPhone's language. Search "mex" (and in Spanish
   "mexico" without the accent) → México. Pick it, **Use this country**; the
   card shows "In Mexico" with **Change country**.
2. In the picker tap **Use the country I'm in**: the first time the card
   "Demora reads where you are once to find your country…" with **Allow
   location**; then a spinner and your country ticked at the bottom. No
   precise-location prompt unless you're near a border with Approximate
   Location on.
3. Make "Free here" = Country (where you are) AND Days (today), 15 min; let
   it land (**Skip delay (dev)**). **Check in**: "Checking where you are",
   then ✓ "You're in …" and **You can have free time now.** A Today row
   "Free here · 1 left today · Check in ›" appears before you check in.
4. Change the rule's country to a neighbour: ✗ "You're not in …".
5. Settings → Demora → Location → Precise off: Check in still passes deep
   inside a country without any prompt. Within ~12 km of a border iOS asks
   for precise once; decline → "Too close to a border to tell".
6. Within ~3 km of a border (or in Baarle, Büsingen, the Vatican, Lugano
   centre): "Too close to a border to tell", never ✓, and no precise prompt.
7. Airplane mode on: the check-in and "Use the country I'm in" work the
   same (no network involved).
8. You → **Credits**: the word list and "Country borders: made with Natural
   Earth…", including the bundled file's checksum.
9. iPhone language German/Hindi: the iOS location prompts mention place or
   country; the picker's names are German/Hindi.

### Privacy notes for the owner (step 5, after review)
Unchanged from above: no network traffic, nothing saved but the two-letter
code, privacy label and manifest unchanged. The iOS permission texts now
mention countries ("…to see if a rule's place or country applies…").

### What step 6 needs (block outcome)
- Remove `EditorProblem.blockLater` (and the validation-table exception in
  `WhenWhereRulesHarness`), then add block check-ins
  (`CheckInScreen.arrivesLater(.block)` is the last "later" screen).
- **Countries for blocks:** the engine's block path counts a country as met
  only when `regionCode` equals it, so every "no country" answer —
  disputed areas, enclave zones, overlaps, sea near two coasts (all
  reported as `nil` at 0 m) — reads ✗ for a block. A stricter answer for a
  block would treat "within the margin" as met; that is an engine decision
  for step 6 (doubt should favour the stricter result, spec §5.6).
- `ConditionalCheckIn.wantsPrecise` / `wantsPreciseRetry` are written for
  free time; a block check-in should decide whether an approximate fix
  near a border is enough to start a block (it is stricter, so probably yes).

## When & where step 6 (2026-11-12)
Step 6, the last step, of the approved `docs/conditional-sessions-redesign.md`
(C15: block outcome; C3, C4, §5.6). Commit `8318ebe` + review fixes `a01c8c6`
(below). Evidence: new `Tests/WhenWhereBlockHarness.py` (1) builds the
evaluator, country lookup and check-in presentation **as they were at
`830dd55`** and as they are now, runs 319,440 free-time location checks at 330
points near borders, enclaves and the sea (11 kinds of fix, every free-time
rule shape) and requires the engine's evaluation, the stamp, the sheet's
screen, its read/precise/retry decisions and Today's rows to agree point for
point; (2) checks block saving, the block check-in screens, the engine plan
for the sheet's stamp, the doubt rules on the real borders, Today rows, the
card line and source guards. No simulator, no real fix, nothing on a screen.

| Decision | Why | Done? |
| --- | --- | --- |
| `EditorProblem.blockLater` removed; a block draft now gets, in page order: needs a place/country → any of with days/dates → **no apps** → `isValid`. The Rules harness's 21,450-draft table no longer excludes blocks (64 block drafts accepted, each exactly `isValid`) | Brief; the step-1 v1 limits stay (chosen apps only; all-except can't be made in the editor) | Yes |
| A met block reads **"Block 1 app until 07:00?"** (or "for 3 hr" when it runs its whole length), with **Review** → the ordinary `ChangeReceiptSheet` for `.startConditionalSession` (Stricter change, your stricter wait, one-tap Confirm; note "Then runs until …") → Confirm hands off to the sheet's one start path (`start` → `ChangeEngine.startConditionalSessionOffMain`), which re-checks an aged check (reading location again) and queues it through the engine's normal stricter path | C4: exactly like Block now; one start path for free time and blocks; the engine validates again | Yes — the receipt gained an optional `perform` hand-off (used only here); its direction, wait and summary are the action's own |
| The end shown is the engine's own `ConditionalStart.plan`, run where the engine runs it: at queue now, and — review fix — again when the stricter wait ends, so the end is the one the block really gets (rule's until after it lands, capped at an all-of window end; < 1 min left → "Less than a minute is left"; window closing before the wait ends → never offered) | The sheet never claims an end the engine wouldn't set | Yes |
| **Any of with a time**: the check-in is for the place/country. Away while the time window blocks → **"This block is on until 06:00." / "Its time blocks on its own, without a check-in."** (nothing to start); at home → the check-in block runs to its own end (07:00), past the window | C3: day/time branches run on their own; a check-in block only for place/country branches. Starting a duplicate of the owned window would add nothing | Yes |
| A block's place/country row is never "Not needed" before a read: it reads "?" "Not checked yet" | Its check-in is for that row | Yes |
| **Doubt favours the stricter result, blocks only (§5.6)** — engine (`ConditionEvaluator.locationResult`, block branches only): a place takes an **approximate fix** too (the host already treats it as ≥ 10 km vague) and counts if the circle touches the place; only a precise fix with its point inside reads "You're at Home", otherwise **"Close enough to Home to count for a block"**. A country counts if inside, or if the country is within the fix's accuracy + 2 km (**"Close enough to Mexico to count for a block"**) | Brief: near a border / can't tell / approximate count as met for a block, never for free time. Simulated fixes, no fix, location off and missing borders data stay "?" (no reading to doubt) | Yes — worth your eye: San Ysidro (2 km into the US) counts for "In Mexico"; with Approximate Location ~12 km |
| For that, the offline lookup's answer gained an in-memory **`nearbyMeters`** (each country within 100 km, dataset allowance taken off; 0 for a country the point may be in: one containing it, or, in a spot the dataset can't name, one whose outline box comes within 5 km of that unnamed area). Without the list (not produced by the app) the engine falls back to "any border this close" | A block must count the country across the border, never a far one: near the US–Canada border "In Mexico" stays ✗. North Cyprus counts for "In Cyprus", not "In Turkey"; Baarle-Hertog for Belgium and the Netherlands | Yes — the only engine/model change; free-time lines are byte-identical (source guard) and the lookup's region/distance is unchanged (equivalence harness) |
| Blocks **never ask for temporary precise location** (`wantsPrecise` / `wantsPreciseRetry` are free-time only) | An approximate fix already decides a block | Yes |
| Location for a block: read once on the user's tap (card first, never re-prompted), not while its block runs or a start waits, not while the clock is off | C8 | Yes |
| One check-in block at a time: a waiting start shows **"The block starts at …" / "It waits your stricter delay, like Block now. It's in Changes."** (Done only); a running one **"The block is on until …"**; a second check-in is refused by the engine (`alreadyRunning`, conflict key) | Q1: a check-in never replaces, shortens or ends a block | Yes |
| Refusals and the clock line say **"The block …"** for blocks; "Checked again. Review it again to start." | Free-time words would mislead | Yes |
| **Today**: block rules with a place/country get a row ("**Instagram at home** · starts a block · Check in ›") when a fix could start them now (all of: day/time/dates hold), nothing of theirs runs or waits | Spec §5.3 | Yes |
| **Card and summary sheet**: a check-in block waiting its delay shows on the rule's card as **"Starts in …"** and on the sheet as "Stricter change waiting · lands … / See in Changes". It does not lock Edit/Remove (`RulePending.ref` stays nil; `cardChange` adds it) | Step 2 kept the start off the rule's conflict key on purpose | Yes |
| All "arrives in a later update" copy for When & where removed (`blockLater`, `arrivesLater(.block)`, "This rule can't be checked yet."), and the three keys from all seven tables; 17 new strings in all seven | Brief | Yes — harness scans `Latch/` and `Shared/` |
| Harness guards rewritten to the final intent: Rules (blocks save; table = `isValid`), Check-in (a block's place needs a fix even in its window; block rows), Location (a block reads once, approximate is enough; pending decides), Country (free-time fields compared without the nearby list), engine (doubt cases) | Brief | Yes |
| No change to free time, other rule kinds, delays, overrides, Block now, capacity or the engine's queue/apply | Brief | Preserved — equivalence harness and unchanged engine harnesses |

## When & where step 6 review fixes
A fresh reviewer read `8318ebe` and the spec with none of the lead's
conclusions. It found **no high-severity bug**: no check-in ends, shortens or
replaces a block (the engine refuses `alreadyRunning`; only finished sessions
are replaced; ending early stays the delayed `.endSessionEarly`); no doubt
reaches free time (every block-only branch is gated on the outcome); no
instant or override path (the receipt's hand-off goes only through the
sheet's one start path to the engine's stricter queue; double sends are
blocked in the sheet and by the conflict key); the auto re-check pauses while
the receipt is open; the lookup changes leave free time's inputs unchanged
(it probed Tijuana, Kyrenia, Hargeisa, Siachen, Baarle on the real borders);
translations keep placeholders and order. Fixed in `a01c8c6`, each with a
check in `Tests/WhenWhereBlockHarness.py` that fails without the fix
(mutation-checked):

| Finding | Fix | Check |
| --- | --- | --- |
| **Medium:** with a stricter wait the shown end was wrong: the engine plans a waiting block from when it lands, so "until 07:00" checked in at 06:30 with a 1 h wait runs 07:30 → 07:00 **the next day**, while the sheet and receipt said 07:00 | The sheet plans the stamp again at landing (now + your stricter wait, apply phase) and shows that end ("until Tue 07:00"); an all-of block whose window closes before the wait ends is never offered ("This window closes before your stricter wait ends.") | 06:30 + 1 h → next day 07:00, equal to the engine's apply plan; no wait → today 07:00; school window closing → not offered |
| Medium/low: a waiting edit or removal of the rule that lands before the waiting block silently drops the start (revision changed) | Not offered: "A change to this rule lands first. Check in after it lands."; a waiting start made for an older version reads **"This block won't start."** / "Its rule changed while it waited. Cancel it in Changes, then check in again." | Edit landing first → not offered; landing after → fine; removal first → not offered; stale waiting start |
| Low: the sheet chose "free time" vs "block" running from the rule, not the session (an edit can switch the outcome while a session runs) | The session's own kind decides | Free session under a block rule → "Free time is on…"; block session under a free rule → "The block is on…" |

Left as limits, **worth your eye**:
- **Engine semantics, not changed (outside step 6's authorization):** a
  check-in block "until 07:00" that waits a stricter delay runs until the
  next 07:00 *after it lands* — up to ~24 h when the wait crosses 07:00. The
  screen now says so before you confirm. The alternative (end it at the
  07:00 the check-in meant, or drop it if that has passed) is an engine
  change to `ConditionalStart.plan`; ask if you want it.
- The engine doesn't refuse `.setSchedulePriority` for a rule's own windows
  (only the Conflicts screen hides the control; add/remove/edit are refused
  in the engine). A one-line engine guard; not added (outside scope).
- The "next to an unnamed area" box test is generous: a "Djibouti" block
  counts in Hargeisa (~100 km). It only ever adds strictness to a block the
  user asked to start.
- A block that waits is applied without the wall/guarded clock check (step-1
  design: a stricter change that waited isn't stale); moving the wall clock
  meanwhile affects it like any session.

The same reviewer rechecked `a01c8c6`: all three fixes correct, free time
still identical to `830dd55`, nothing new of high or medium severity. Low,
left: the "edit lands first" test uses the check's time, so an edit landing
in the ≤ 110 s between the check and Confirm can still drop the block
silently; an edit queued *after* a block start (only possible when your
looser wait is shorter than your stricter one) can still land first, and the
sheet then says "This block won't start."; the landing check keeps today's
recent-zone list (conservative: it may refuse a block the engine would
accept after a zone change); "This block won't start." can also show for a
free-time rule that was a block when its start was queued (a state only
step 6 can create; the message is right there).

Verification on `a01c8c6` (and the same on `8318ebe`): all 40
`Tests/*Harness.py` (new `WhenWhereBlockHarness`: 319,440 free-time checks
identical to `830dd55`, 89 block checks, source guards, 21 strings × 7
tables; the step 1–5 When & where harnesses with their guards rewritten to
the final intent), both Swift harnesses, both localization checks, `git diff
--check`, then sequential unsigned arm64 Debug and Release builds with stable
Xcode 27.0 (27A266a), DerivedData outside the repo, no compiler warnings.
Every review fix was mutation-checked against its check. Not installed; no
simulator runtime; no real location.

### When & where step 6: what to try on the phone
Your example 2, "At home OR after 22:00 → Instagram is blocked", end to end
is in **When & where: start here** (top of this file). Also:
1. With **Stricter: 1 hour**, check in at home at 06:30 on a rule "until
   07:00": the question reads "Block 1 app until <tomorrow> 07:00?" and the
   receipt "Takes effect 07:30 · Then runs until <tomorrow> 07:00." (the
   engine limit above). A school rule (all of, 08:00–15:00) checked in at
   14:30 with that wait: "This window closes before your stricter wait ends."
2. While a block waits: the card says **Starts in …**, the sheet shows the
   waiting change, Check in says "The block starts at …"; Today has no row
   for it. Cancel it in Changes: the row comes back.
3. Edit the rule while a block waits and let the edit land first: Check in
   says "This block won't start."
4. Precise Location off: no precise prompt for a block; ✓ "Close enough to
   Home to count for a block" a few km away. Near a border, "Close enough to
   Mexico…" from the other side.
5. Languages: the block lines in German/Polish/Hindi wrap; the question
   keeps the apps before the time.

## F1: the protected clock counts sleep (2026-11-13)
Step F1 of the approved `docs/fixes-2.0-batch.md`. Cause, as the spec found:
`TimeGuard` measured elapsed time with `systemUptime`, which stops while the
iPhone sleeps, so after > 5 min of sleep the guard distrusted the (correct)
wall clock and every "is it due?" check and countdown ran behind by the time
asleep. The apply activity was also scheduled on the raw guarded deadline and
never rescheduled. Evidence: new `Tests/TimeGuardHarness.py` compiles the real
`TimeGuard`, the 2.0 one from `81757bb` (positive control: it reproduces the
bug on the same inputs and writes the anchors that get migrated), the pure
`ApplyActivityTiming` and the card's `ClockReading`. No phone: real sleep
behaviour is still unproven until the owner locks the phone across a deadline.

| Decision | Why | Done? |
| --- | --- | --- |
| Clock: **`CLOCK_MONOTONIC_RAW`** (`mach_continuous_time`), not the spec's `CLOCK_MONOTONIC` | Checked on this Mac: `CLOCK_MONOTONIC` equals `gettimeofday − kern.boottime` to the microsecond, so it is derived from the wall clock being guarded. `MONOTONIC_RAW` counted 21.3 h of sleep that `systemUptime` missed, restarts at boot and can't be set. Cost: not frequency-corrected (≈9 s over 36 h here); within the 5 min tolerance the wall clock wins anyway, beyond it the app re-syncs | Yes |
| New anchor is **one record** `latch.time.anchor` = `{version: 2, wall, continuous, uptime}` | One key, so another process can't read a torn pair; the version lives in the record | Yes |
| **Migration**: no v2 record → read 2.0's `anchorWall`/`anchorUptime` with 2.0's own formula and anchor exactly there; 2.0 keys are read, never written | The new clock starts where the old one reads, so no deadline moves earlier (harness: same remaining wait). A lag already inherited (the owner's 37:43) stays until a network sync, which the tick now forces. Not deleting the old keys avoids a race where a second process migrates from half-updated keys | Yes |
| Reboot: either elapsed clock below its anchor value; `uptime` kept in the record as the second signal | Keeps 2.0's detection and catches more cases (continuous catches up sooner than uptime). Still a residual: a reboot nobody saw until both clocks passed the anchor runs the clock late (never early) until a sync; harness documents it | Yes |
| Tamper rules unchanged: within ±300 s (inclusive) the wall wins, outside it the derived time wins, a jump never re-anchors | Keeps "never shorten a wait after a clock change"; also keeps the clock-set-back case from looking like a new day | Yes |
| `nowForDisplay(at:continuous:uptime:)` stays read-only: v2 record → derive; none yet → 2.0's value; never writes or migrates | The widget reader's contract | Yes |
| Apply activity: `ApplyActivityTiming.start` converts the guarded deadline to wall time (like `scheduleRelease`), rounds up to the minute, ≥ 1 min ahead | DeviceActivity runs on the wall clock | Yes |
| **Reschedule** in `housekeeping` (after `applyDueChanges`) and in the monitor's `intervalDidStart` for `latch.apply.*`: re-register a waiting change's activity only when `DeviceActivityCenter.schedule(for:)` is missing, starts before its wall-time landing (−1 s slack) or > 2 min after the wanted start | A healthy registration is left alone (no churn every tick). Each waiting change already reserves its own name in `MonitoringBudget.reservations`, and re-registering replaces that name, so no extra capacity | Yes |
| The "Your change is ready" notification uses guarded remaining time | Same wall/guarded boundary as the activity; one line | Yes — not in the spec's list, flagged |
| `tick()`: if wall and guarded differ by > 5 min, `syncWithNetwork(force: true)` **before** housekeeping; at most once a minute per process | Due changes apply right after the correction. The floor stops a lasting disagreement (clock really changed, offline) from sending a request every 30 s tick | Yes |
| Changes card: one `ClockReading` (guarded + system, read once) drives the countdown, the landing time (`CountdownProjection.landing`: system now + guarded remaining) and, in the ledger, the group headers | All three agree even when the clocks don't; equal to the stored time when they agree. Today's "Changing soon" rows read their own | Yes |
| Harnesses updated to the new intent: `WakeWidgetReadOnlyHarness` (TimeGuard no longer pinned to `da9b6d3`; the F1 engine edits are undone exactly before comparing), `LegacyReplayRecoveryHarness` (tick's exact F1 lines), `MonitoringBudgetHarness` (compiles `ApplyActivityTiming`), `FoundationsComponentsHarness` and `TodayPresentationHarness` (card clock) | Brief | Yes |
| Privacy manifest comment names `clock_gettime_nsec_np`; category (System boot time, 35F9.1) unchanged | Same purpose. Correction (review): the widget extension does **not** compile `TimeGuard` (`#if !WIDGET_EXTENSION` in `DemoraWidgetSnapshot.swift`); 35F9.1 is declared in the Latch, LatchMonitor and LatchShieldUI manifests, which are the targets that use it. No follow-up needed | Yes |

## F1 review fixes
A fresh reviewer read `92436de..bec93b0`. Confirmed fine: the
`CLOCK_MONOTONIC_RAW` choice, migration direction, tamper rejection, the
monitoring budget, the card's `ClockReading` and the manifests. Each fix has a
regression check in `Tests/TimeGuardHarness.py` (now 181 assertions plus an
unmocked boot-identity read on macOS) unless noted.

| # | Finding | Fix | Regression check |
| --- | --- | --- | --- |
| 1 (high) | A change queued while the guarded clock is behind (inherited 2.0 lag while offline, a missed reboot, a corrupt record) got a shorter real wait once a sync corrected the clock | **Loosening** changes start at `TimeGuard.looseningStart` = later of guarded and wall clocks (`createdAt` and `appliesAt` both). A clock set forward only delays the user's own loosening. **Stricter** changes keep the guarded clock, so setting the clock forward can't postpone tightening. The zero-delay free-time check-in start keeps the guarded clock so it stays immediately due. Also a **boot identity** in the anchor from `sysctlbyname("kern.bootsessionuuid")`: read size-then-value, length-checked, must parse as a UUID, else nil; nil on either side falls back to the elapsed-clock check | Missed reboot a day behind → queue 24 h → sync: real wait ≥ 24 h (the old guarded base leaves < 10 min). Clock set back/forward/agree cases. Another boot is a reboot even when both clocks caught up; unreadable or malformed identity falls back without crashing. **Needs a device check**: whether iOS lets the app read `kern.bootsessionuuid` (if not, nil and the old check; nothing breaks). Not extended to wake taps and extra-time waits, which also start on the guarded clock (they're protected byte-for-byte by the widget harness): flagged for the main session |
| 2 (med) | Clocks were sampled before the anchor was read; an `adopt()` in between looked like negative elapsed time → false reboot → forged wall clock adopted | `now()` reads the anchor (and marker) first, then samples. `derive` allows 1 s of apparent backwards time (clamped to 0); with the same boot identity it is never a reboot | Forged +2 h, anchor 0.5 s "newer" than the sample: guarded time kept, with and without identity; beyond 1 s without identity is still a reboot |
| 3 (low–med) | An undecodable v2 record fell back to months-old 2.0 keys | 2.0 keys are read only on the very first migration: no record **and** no `latch.time.anchor.migrated` marker (set with the first v2 anchor or sync). An existing but unreadable record, or a record removed later, re-anchors on the wall clock like a reboot | Five bad records → wall (not 2.0's clock); record removed after migration → wall |
| 4 (low) | An apply one-shot that started within 1 s before the landing counted as healthy and was never replaced | `needsReschedule` treats any registration whose start ≤ wall now as spent; the monitor's apply callback already re-runs the reschedule | Starts at −0.5 s and 0 s are replaced |
| 5 (low) | Clocks hovering at the 300 s tolerance re-registered on every flip | Late slack raised 2 → 10 min (2× tolerance). Early registrations are still always replaced; a late one still gets its 5-min-before warning callback | 20 flips at ±301 s → exactly 1 re-registration, never left firing before due |
| 6 (low) | Raw-clock drift after 50+ days without a sync can break "never shorter" | Documented honestly in `TimeGuard.swift`'s residual gaps: past the tolerance a fast raw clock runs ahead and a wait can end early by the drift (minutes); needs weeks offline without opening the app (it syncs hourly when opened online). No code change | — (documentation) |
| 7 (low) | Forced sync sent a HEAD every 60 s offline or with a deliberately changed clock, and housekeeping waited up to 10 s on it | `ForcedTimeSyncPolicy` (pure, in `TimeGuard.swift`): only past the tolerance; a claimed attempt blocks a second tick; failures back off 1 → 2 → 4 → 8 → 15 min; after a sync that worked but still disagrees, not again until the offset moves > 1 min. `tick()` runs housekeeping **first** (never waits on the network, as before F1), then the forced sync, then housekeeping again only if the anchor changed | Policy table (backoff, settled offset, offset moved, agree clears); source guard on tick order. The pre-F1 hourly check still compares wall time, so a clock set far forward or back still syncs each tick as before F1: unchanged, noted |
| 8 (low) | The "ready" notification wasn't moved after a sync | Re-added (same identifier, so it replaces the pending one) whenever the apply activity is re-registered. If it had already been delivered early, a second, correct one follows | Source guard |
| — | Decision-log note about the widget manifest was wrong | Corrected above | — |

Harness stubs gained the real `looseningStart` rule (`ScheduleSelectionHarness`,
`WhenWhereHarness`); `WakeWidgetReadOnlyHarness` lists the queue edit among the
exact F1 edits and fakes an unreadable boot identity; `LegacyReplayRecoveryHarness`
pins the new tick lines.

### F1: what to try on the phone
1. Install over the current dev build, open the app online once: an anchor
   that inherited the old lag is corrected by the forced sync (Changes times
   jump to the real ones).
2. Queue a looser change with a 15 min wait, lock the phone for 30 min,
   don't open the app: the change should have applied in the background (or
   at the latest on the next monitor wake), and the "ready" notification
   should arrive at the deadline.
3. Open Changes with a pending change: landing time, header and countdown
   agree, and the landing time is the countdown's end on the phone's clock.
4. Settings → set the clock 2 h ahead (automatic off), offline: nothing
   becomes due early; online, the app re-syncs within a minute.
5. Reboot with a change pending: it still lands on time.
6. (Review fixes) Airplane mode with the clock 2 h ahead: the app keeps
   working and doesn't stall; back online it re-syncs once, not every
   minute. A looser change queued while offline after a reboot still waits
   its full delay once back online.

## F2: trusted contacts pair now, approve after the wait (2026-11-14)
Step F2 of the approved `docs/fixes-2.0-batch.md`, with the owner's Q2
answer (an existing trusted contact may still skip a new contact's
activation wait). Before: the contact existed only inside the pending
`.addContact`, so no invite, email code or safety code could go out until it
landed. Now the contact is saved at once with `awaitingActivation`; only
their approvals wait. Evidence: new `Tests/ContactActivationHarness.py`
(real models + the new pure `Shared/ContactActivation.swift`, wiring guards,
strings), five F2 scenarios in `Tests/WhenWhereHarness.py` on the real
queue/apply/due/cancel/remove/repair bodies with stubbed storage, and F2
rows in `Tests/YouPresentationHarness.py`. No phone, no second phone.

| Decision | Why | Done? |
| --- | --- | --- |
| `TrustedContact.awaitingActivation` (decodes false); `isUsable = accepted && !awaitingActivation`; `isValidInitialSetup` rejects it | One property already guards every approval path (`contactPermitted`, `hasOverride`, skip eligibility, extra time, rule editors), so a waiting contact, even accepted, can never approve, including its own activation | Yes |
| The F2 state steps are one pure enum, **`ContactActivation`**, in a new `Shared/ContactActivation.swift` (Shared is a synchronized group: Latch, LatchMonitor, LatchShieldUI, same as the engine) | Harnesses compile it unchanged; the engine keeps only one call per site. Nothing in it reads a clock or touches `id`/`createdAt`/`appliesAt` | Yes |
| Queue: `prepareQueue` runs inside `queueCoordinated` after the conflict check and before classify/admission/save, so the contact and its pending add are **one save**; refused if that id is already saved | Same write as the spec asks; a failed admission or save writes neither | Yes |
| Engine also refuses `.setContactPermissions` for a waiting contact | The detail page disables the checklist; the engine agrees so a stale UI can't queue one. Narrower than the spec text, flagged | Yes |
| Apply: a saved contact with the same id has its flag cleared (keeps `accepted`, `allowed`, name, avatar); a flagged copy with no saved contact does nothing; an unflagged (legacy) copy appends as before, and never duplicates an id that is already saved | Apply now goes through the same `applyDueChanges` path, so the existing skip gate covers it (Q2) | Yes |
| Remove before activation: `ChangeEngine.removeAwaitingContact` drops contact + pending add in one coordinated write, then stops the add's activity/notification; AppModel clears the add's sent relay request. The detail page's Remove… asks once ("Remove this contact now?") instead of opening the receipt | Stricter, so immediate. An active contact is untouched by this path; its removal still goes through the receipt and wait | Yes |
| A decline (relay `inviteResponse` false) of a waiting contact uses the same drop. If they had accepted and then revoked, the existing "removed their permission" notice still shows | Spec: a decline also drops the pending add | Yes |
| `cancel` (Changes) now runs in one coordinated write and, for a new-style add, also drops its still-waiting contact | A cancelled add must not leave a paired contact behind | Yes |
| Housekeeping `repairContactActivation()` (before `applyDueChanges`, under `coordinateStateMutation`, skipped when state needs recovery): migrates each pending legacy add whose contact isn't saved (save flagged, rewrite the copy), then prunes flagged contacts whose add is gone | One-shot by construction (a rewritten copy carries the flag, so it never matches again) and idempotent: a second run writes nothing. No marker key needed. Prune is fail-closed: never activates | Yes |
| You list chip `.canApproveFrom(date, accepted:)`: "Can approve from %@" / "Waiting to accept · can approve from %@"; it outranks waiting/unreachable/paused but not a queued removal or edit. The row opens the detail page (it's saved), not the ledger | The spec's wording; a waiting contact is one row, never also an "Added …" row | Yes |
| Detail page: the activation is the pending change, so the existing `pendingStrip` shows the same wording + countdown + "See in Changes", and the checklist is disabled | Reuses the strip as asked | Yes |
| Times shown are `appliesAt` as stored, like the existing Added/Removed chips | Consistent with the neighbouring chips; F1's `ClockReading` stays in the ledger/Today card. If the guarded and wall clocks disagree by > 5 min the chip can differ from the ledger's landing time until the forced sync | Yes, flagged |
| Copy: "Adding a contact goes through a delay" → "They get a request to accept right away. They can approve for you once the wait ends."; the receipt note → "%@ gets the request now and can approve once they accept and the wait ends." Old keys replaced in all seven tables (no orphans); four new keys added. German uses *du* like the newer You strings | Spec item 7; all 8 languages | Yes |
| Harness intent updates: `WakeWidgetReadOnlyHarness` undoes the exact F2 engine edits (`F2_EDITS`) before its baseline comparison; `LegacyReplayRecoveryHarness` pins the new decline branch of `resolveInvite`; `ScheduleSelectionHarness`/`WhenWhereHarness`/`YouPresentationHarness` compile `ContactActivation.swift` | Brief | Yes |
| Not changed: backend, Worker, CloudKit schema, invite/email loops (they already send for `!accepted`), `ContactsRelay.reconcileSentInvites` (cleans up a dropped contact's invite), build number | Spec item 8 | — |

### F2: what to try on two phones
1. Phone A: You → Add a way → Someone you trust → B's Demora code. The
   receipt says they get the request now. After confirming, the You row
   reads "Waiting to accept · can approve from …" immediately.
2. Phone B gets the invite within a tick (30 s with the app open) and
   accepts; on A the row turns to "Can approve from …". Safety codes can be
   compared now.
3. While it waits: open A's detail page: strip with the time, countdown and
   See in Changes; the checklist is greyed. From A, ask to skip any change:
   B is **not** offered. An existing contact allowed Trusted contacts can
   approve the add's own wait (Q2); then B's approvals count at once.
4. At the deadline (or Apply now): the chip disappears and B can approve.
5. Repeat and Remove… before the deadline: one confirmation, contact and
   the Changes entry gone at once; B's pending invite disappears on the
   next reconcile. Repeat with B declining instead: same result on A.
6. Repeat and Cancel the add in Changes: the contact goes too.
7. Email contact (if this build has email): the code email arrives right
   after adding; entering it shows Confirmed, approvals still wait.
8. Upgrade path: with a contact add pending from the current dev build,
   install this one: the contact appears at once with the same "can approve
   from" time as the old pending add.

## F2 review fixes (2026-11-14)
A fresh reviewer read `012aac2..80715cd` and confirmed that no path lets a
waiting contact approve early. Each fix has a regression check; the ones in
`Tests/WhenWhereHarness.py` run the real engine bodies and were seen to fail
with the fix removed.

| # | Finding | Fix | Regression check |
| --- | --- | --- | --- |
| 1 (med) | "Remove this contact now?" closed the page even when nothing was removed (the add landed while the page was open: deadline, Apply now via another contact, recovery), so the contact silently stayed and could now approve | `AppModel.removeAwaitingContact` returns the engine's Bool. The page decides with the pure `ImmediateRemoval.outcome`: removed or already gone → close; the add landed → stay, say "Their wait has ended, so removing them now waits like any other removal." and open the normal (stricter, delayed) removal receipt; still waiting but the write failed → stay, "Couldn't remove this contact. Try again." | `YouPresentationHarness`: all four outcomes. `ContactActivationHarness`: the page closes only on removed/gone, the receipt path exists, AppModel returns the result |
| 2 (low–med) | A delayed `.removeContact` could be queued for a waiting contact (different conflict key); landing first, it left the flagged add as a ghost | `prepareQueue` refuses `.removeContact` for a waiting contact (the immediate path covers it). `repair` also drops flagged adds whose contact isn't saved (stricter) and returns them; `repairContactActivation` stops their activities/notifications after the write. `SkipWayList.make` skips flagged copies as additions | WhenWhere: delayed removal refused with state unchanged; ghost dropped, its activity stopped after the write, second run writes nothing; a legacy unflagged add is migrated, never dropped. Pure checks in `ContactActivationHarness`; ghost not drawn as an addition in `YouPresentationHarness` |
| 3 (low, older) | `applyDueChanges` reads its snapshot outside coordination and saved it later, so an immediate removal/cancel/decline in between was undone (a removed waiting contact came back and activated) | **Compare-and-save**, not a coordinated load-to-save: the body runs Screen Time XPC and other stores between load and save (`prepareNewWakeGates`, credit rotation, `resetEditedLimits`), and the engine rule is no XPC under the state lock. It reads the raw saved bytes (`SharedStore.stateBlob()`, new read-only accessor) before loading; the save runs under `coordinateStateMutation` only if those bytes are unchanged. Otherwise the pass is treated like an interrupted one (those earlier steps are already written to be safe to repeat, same as a failed save before) and re-runs from a fresh read, at most twice more, and only when another writer really changed the bytes (a plain save failure doesn't loop). Nothing is merged field by field | WhenWhere: a removal injected between read and save stays removed (fails without the fix); an unrelated write injected there is kept and the due add still lands on the re-read. Harness stubs gained `stateBlob()`; `ScheduleSelectionHarness`' 168 latency/coordination cases unchanged. `WakeWidgetReadOnlyHarness` lists the two exact edits |
| 4 (low) | With contact approvals off, the chip and strip still promised "Can approve from …" | Chip `.canApproveFrom(date, accepted:, paused:)`; paused reads "Paused · can approve from %@" (neutral chip) on the You row and the detail strip | `YouPresentationHarness` (paused, accepted and not); string in all seven tables |
| 5 (low) | Rolling back to a pre-F2 build ignores `awaitingActivation`: a saved, waiting contact who has accepted becomes usable before their add lands, and the old build would later append a duplicate on apply | **Accepted, not fixed** (no code change). Known rollback risk: don't install a pre-F2 build over this one while a contact add is waiting; if it happens, remove and re-add that contact | — |

New strings (all eight languages): "Paused · can approve from %@", "Their
wait has ended, so removing them now waits like any other removal.",
"Couldn't remove this contact. Try again."

Phone checks added to "F2: what to try on two phones": (a) open a waiting
contact's page, Apply now from another contact, then Remove…: the notice
appears and the normal removal receipt opens; (b) turn contact approvals
off: the row reads "Paused · can approve from …".

## F3: Today thread in three bands (2026-11-15)
Step F3 of the approved `docs/fixes-2.0-batch.md`; amends
`docs/today-redesign.md` §5.6. Cause: `DayThread.make` sorted every row by
its raw start and the view labelled it with that start, so yesterday's
overnight tail ("Sun 10:00 PM") led Friday's card and on-now rows sat above
the now line. Evidence: `Tests/TodayPresentationHarness.py` compiles the
real `TodayPresentation.swift`; the old order assertions were replaced
deliberately with the band cases. No phone yet.

| Decision | Why | Done? |
| --- | --- | --- |
| `DayThread.make` returns ended (by end) + on now (soonest end) + later (by start); `nowIndex` is the ended count; `Entry.label` is the end / nothing / the start | One pure place decides order and labels; the view only draws | Yes |
| Cap filled on now → later → ended (≤ 2, most recent end), shown in end order; `hiddenCount` counts every row left out, including ended rows past 2 | "Full day" then shows exactly when something is hidden | Yes |
| Item sources (`HomeDaySources`, `HomeDayProjection.recurring`) unchanged | The intervals were right; only order and labels were wrong | Yes |
| A wake gate waiting for its tap is on now and sorts first (its `end` is now); chip stays "Wake-up tap needed" | "until now" would mean nothing; the tap is the most urgent row | Yes |
| A running wake wait, an unblock session and blocks on now all say "Until …"; free periods say "Free until …" (on now and later) | The spec's chips are written for blocks; colour alone mustn't carry "free", and both strings already existed in all languages | Yes, flagged |
| `beganBeforeToday` set only on ended rows | The soft "since …" belongs to the ended band only | Yes |
| Left column: `@ScaledMetric` 64 pt, one line, shrinks to 80 % before truncating; `TodayTimeText.clock` (time only). The now line's time uses the same width | Fixed width keeps every dot on one line; the band rules guarantee the label is today's | Yes |
| Dots: ended 6 pt filled `inkSoft` at 45 %; on now 9 pt filled; later 9 pt hollow 1.5 pt stroke; free/unblock in `Ink.free`, others in the accent. The line runs above the dot (not on the first row) and below it (not on the last) | "Stops at the last dot", and the line no longer has a 5 pt gap at each row's top | Yes |
| VoiceOver: one `accessibilityLabel` per row from 7 sentence formats (ended / ended since / tap / on now / free now / later / free later); the rule-sheet hint and button trait kept | One sentence per row, without the chip and label read separately | Yes |
| New strings in all eight languages: "Ended", "Since %@" and the 7 sentences; harness string scan now also covers `LimitsUsageReportView.swift` (87 keys × 7 tables) | The scan couldn't read `tr(isFree(item) ? …)`; the code now uses a local `free` so every key is checked | Yes |

## F4: "Block now" becomes "New session" (2026-11-15)

| Decision | Why | Done? |
| --- | --- | --- |
| Rules add-menu item, session editor title and Today's pinned action read **New session**; subtitle "Block apps for a set time, starting soon" kept; `.blockNow` and other internal names unchanged | Spec | Yes |
| Reused the existing "New session" key (it was already in all seven tables) instead of adding a second; the old "Block now" key removed | A duplicate key crashes the dictionary literal (the harness caught it). Hindi's old value "नई सत्र" corrected to "नया सत्र" (सत्र is masculine) | Yes |
| Also renamed where the action is named in visible copy: the Help guide's Sessions text and the check-in receipt line "It waits your stricter delay, like New session. It's in Changes.", in all eight languages (Hindi: "नए सत्र की तरह"; French: "dès qu'elle s'applique") | Consistent naming; no "Block now" in onboarding, widgets or shield. Code comments and older docs keep "Block now" as the history of the same action; `today-redesign.md` notes the rename | Yes |
| Harness expectations updated: `TodayPresentationHarness`, `GuideContentHarness`, `WhenWhereBlockHarness` | They pin the visible names | Yes |

## F5: blank "Your limits" card (2026-11-15)

| Decision | Why | Done? |
| --- | --- | --- |
| A quiet `meta`/`inkSoft` line "Your limits will show here. Pull down to refresh if it stays empty." sits in a `ZStack` behind `LimitsUsageReportView`, inside the same clipped viewport | Spec item 1. The host never learns whether the report rendered | Yes |
| The extension's root (`LatchReport/LimitsUsageView.swift`) was **not** opaque (bare `ScrollView`); it now draws `ReportPalette.card` behind the scroll view, resolved with its existing app-appearance `scheme` | The same values as `InkPalette.card` (harness pins the palette copy), so light/dark and forced appearance match the host card | Yes |
| The placeholder stays readable to VoiceOver, sorted after the report (`accessibilitySortPriority(-1)`) | When the report is blank it's the only explanation; when it isn't, it's read last and is still true | Yes, flagged |
| Automatic retry: **already present** since `862cc9c` — each refresh request (including on appear) queries once after `HomeReportRefreshPolicy`'s delay, then once more after `retryDelay` (3 s), only by changing the filter. Kept as is, comment updated, harness now pins one query + one retry and no `.id(` recreation | Spec item 2 is met by the existing mechanism; adding another timer would double the retries | Yes |
| Old dismissible note and its `limits.usageNoteDismissed` flag removed; its string removed from the seven tables (no other user) | Spec item 3. The note's "empty doesn't mean zero" sentence goes with it, as the spec decided | Yes |
| No report localization touched (no new report string); `GenerateUsageLocalization.py --check` unchanged | Usage never leaves the extension; only a background colour changed there | Yes |

### F3–F5: what to try on the phone
1. **Thread at night** (e.g. 23:30 with a sleep block from 22:00): the block
   sits just under the now line with no left time and "Until <tomorrow> 7:00 AM".
2. **Thread after midnight** (≈ 3 am): yesterday's block is on now, no
   "thu 10:00 pm" label, chip "Until 7:00 AM".
3. **Thread at noon**: that block is above the now line, labelled with its
   end, chip "Ended" with a soft "Since Thu 10:00 PM"; at most two ended rows;
   "Full day" only when rows are hidden. Check the dots line up and the line
   stops at the last dot; try the largest text size and VoiceOver (one
   sentence per row).
4. **New session**: Today's bottom button, Rules → New rule menu and the
   editor title read "New session" in English and one other language.
5. **Limits card**: open Today several times (cold launch, tab switch,
   background/foreground). A rendered report fully hides the "Your limits
   will show here…" line in light and dark, and with forced light/dark in
   You → Appearance. If it's blank, the line shows and the card retries once
   by itself about 3 s later; pull to refresh still works.

## F3–F5 review fixes (2026-11-15)
A fresh review of `281280a..6fbfa6b` found no high-severity bugs. One
medium (a brief violation: VoiceOver could read the placeholder over a
rendered report), six low items and a flaky F2 harness. Each fix has a
regression check in `Tests/TodayPresentationHarness.py` unless noted.

| # | Finding | Fix | Regression check |
| --- | --- | --- | --- |
| 1 (med, F5) | `accessibilitySortPriority(-1)` didn't hide the placeholder; touch exploration could land on it under the rows | The line is `.accessibilityHidden(true)`; the "Limits · N" row carries an always-true hint "If your limits don't appear, pull down to refresh." (all eight languages) | Guard: hidden placeholder, no sort priority, the hint present; key in all seven tables |
| 2 (low, F5) | On a cold start the policy began at the view's creation, so queries came at ~2 s and ~5 s, not "once, ~3 s after appearing" | Today's `CompactHomeUsageReport` starts `HomeReportRefreshPolicy` at `uptime − minimumSpacing`: query at ~0.35 s, one retry ~3 s later. Insights keeps its cold 2 s settle. The F5 decision row's "already present" wording is corrected by this row | `HomeReportReliabilityHarness`: pure 0.35 s / 3.35 s checks; source guard on the start value |
| 3 (low, F5) | The opaque report read `latch.appearance` once, so after an appearance change it could show a wrong-colour block until the next query (~2 s) | `LatchReport/LimitsUsageView.swift` observes it with `@AppStorage(…, store: UserDefaults(suiteName: AppGroup.id))`, read only; nothing leaves the extension | Guard: `@AppStorage` present, no one-off `string(forKey:)` read; existing report no-write guards still pass |
| 4 (low, F3) | Unblock sessions: free chip and dot on now, but the upcoming chip with a free dot later | One `isFree` (free period or unblock) drives dot, chip and words in every band; an unblock reads "Free until …" | Guard: one rule, used by dot and the later chip |
| 5 (low, F3) | The dot's fixed 5 pt top drifted from the label at xLarge–xxxLarge | `dotInset` is `@ScaledMetric(relativeTo: .subheadline)` | Guard |
| 6 (low) | Translations: pt mixed tu/você; es "a las" / pt "às" wrong at 1 o'clock; Hindi "session" was "सीज़न" (season); orphan "New session…"; Polish "End session early" said "Początek sesji" | pt "Seus limites aparecem aqui…"; es "%@, terminó: %@" / "%@, empezó el %@, terminó: %@", pt "%@, terminou: %@" / "%@, começou %@, terminou: %@"; Hindi "सत्र"; "New session…" removed from all seven tables (no code uses it); Polish "Zakończ sesję wcześniej: %@" | Guards on each value and the orphan's absence |
| 7 (low, F3) | Harness gaps | Pinned with the real `DayThread`: start == now → on now; end == now → ended; yesterday's block ending at 00:00 excluded and not hidden; tonight's block to 00:00 → later; a 25-hour day (noon and 1:30 am); 5 on-now rows + a wake tap → tap first, 1 hidden | 9 new checks (103 total), all pass on the unchanged `DayThread` |
| 8 (flaky test, F2) | `Tests/WhenWhereHarness.py` failed ~1 in 6 runs: its `stateBlob()` stub re-encoded state, and equal sets/dictionaries can encode in a different order, so compare-and-save saw a false change and gave up after 3 tries | The stub stores the encoded bytes on every write (save or direct assignment) and `stateBlob()` returns them, like the real store. Same stub fixed in `Tests/ScheduleSelectionHarness.py`. No engine change | WhenWhere run 10× and ScheduleSelection 5× in a row (see the verify notes below) |

Verify notes: full `CLAUDE.md` verify passes (`verify_failed=0`); separately
`Tests/WhenWhereHarness.py` 10/10 in a row (11/11 with the verify run) and
`Tests/ScheduleSelectionHarness.py` 5/5; unsigned Debug iOS build succeeds.
Extra phone checks (after the F3–F5 list above): with VoiceOver,
swipe through the limits card (the hidden line is never read; the "Limits"
row's hint is); switch You → Appearance while Today shows the card (it
recolours at once); an unblock session reads "Free until …" now and later.

## F6: iPhone Duo and resizable windows (2026-11-15)
Step F6 of `docs/fixes-2.0-batch.md`, commit `8b6a184`. Built with Xcode
27.2 (27B52) and the iOS 27.2 SDK (above the 27.1 needed to fill the inner
display); deployment target stays iOS 16. The app already used one layout
for every device with a centred 640 pt column, and no size-class or idiom
branches for layout, so F6 is mostly an audit plus four small fixes.
Evidence: `Tests/ResizableLayoutHarness.py` (source guards only), unsigned
Debug and Release builds. **Not seen in a simulator or on a Duo**: no iOS
simulator runtime is installed.

| Decision | Why | Done? |
| --- | --- | --- |
| `UsageInsightsView` keeps `userInterfaceIdiom` for the `DeviceActivityFilter` devices (`.iPad` / `.iPhone`), with a comment; no size class there | It picks *which device's* Screen Time data to read, not a layout. A size class would be wrong both ways: an unfolded Duo (regular width, iPhone model, product family 1) would ask for iPad data and show an empty report; an iPad in narrow Split View would ask for iPhone data | Yes, flagged: deviates from the brief's literal "replace both" |
| DEBUG screenshot toggle: `.overlay(alignment: .top)` at every width, no branch | The iPad branch dated from the system TabView (tabs at the top on iPad). `DemoraTabBar` is at the bottom everywhere, and the old bottom-leading 160 pt spot covered the Today tab whenever the window was under ~1,020 pt (iPad mini portrait, the Duo's inner display, Split View). Top-centre is what iPhone already used. DEBUG only | Yes |
| Readable width: reused `DemoraSpace.maxContentWidth` (640) on the four uncapped scroll screens found: the rule summary's "What" app list, onboarding's day/night and ways-to-skip sheets, and Insights' starting-point estimate editor | Every other vertical scroll screen (Today, Rules, Insights, You and their pages, editors via `RuleEditorPage`, receipts, Changes, check-in, contacts, welcome/onboarding) already caps at 640, or 700 for the tab bar; the Insights report caps itself at 640 inside the extension. The intro centres one heading sized from its own width | Yes; corrected in F6 review fixes #2 and #4 |
| `SquareCropViewController` refits when its bounds change (`configuredSize` instead of a one-shot `configured` flag) | `croppedImage()` maps through the current insets; after a resize the mask followed but the insets didn't, so the saved photo wouldn't match the square on screen. Already possible on iPad rotation. A refit resets the zoom to fit | Yes |
| `DemoraTabBar` unchanged | Centred, capped at 700 pt with paper full width and the bottom safe area; four equal items, about 167 pt each on a wide display. Same as iPad | Yes |
| No `UIScreen`, device orientation, `UIApplication.shared.windows` or manual safe-area insets anywhere (app, report, widgets, shield, monitor); widgets use `widgetFamily`; every `GeometryReader` measures its own container | Apple's foldable guidance; pinned by the harness | Yes |
| Plist unchanged: iPhone portrait-only, iPad all four orientations, no `UIRequiresFullScreen` | The inner display may ignore portrait-only; nothing reads the orientation, so landscape just gives a wider window with the same centred column | Yes |
| Debug and Release with the 27.2 SDK: no compiler warnings or errors in our code (only the AppIntents metadata note), nothing deprecated to adapt | | Yes |

### F6: simulator checks (2026-11-16)
iOS 27.2 runtime (24B8117), Xcode 27.2, Debug simulator builds. **The
iPhone Duo couldn't be tested**: this runtime doesn't list the Duo among its
63 supported device types, so `simctl create` refuses it (403 "Incompatible
device"); a Duo-capable runtime is still needed. `simctl` has no fold
controls, and simulator taps weren't available (the access request went
unanswered), so screens were reached with a throwaway probe build made from
committed HEAD in a scratch folder (Debug launch arguments pick the tab or
open a sheet and skip the system Screen Time prompt; a seeded "set up"
state skips onboarding). Nothing from the probe is in the repo. Devices:
iPhone 18 Pro and iPad Pro 11-inch (M5), iOS 27.2. Screen Time can't be
authorized in the simulator, so every screen shows its no-access state.

| # | Check | Result |
| --- | --- | --- |
| 0 | Launch with the hand-written scene manifest | **Done.** Debug launches cleanly on iPhone and iPad: one scene (`may.latch.dev-default`), no UIScene-lifecycle, manifest or multiple-scene warnings. Only expected errors: Family Controls "not authorized" |
| 1 | Folded: Today, Rules, Insights, You look like iPhone | **Duo not done.** Stand-in: iPhone 18 Pro, all four tabs, Setup step 1, the New rule chooser, the Repeating block editor and New session sheets render correctly |
| 2 | Unfolded: one centred column, tab bar paper and hairline edge to edge, New session inside the column, Insights shows iPhone data | **Duo not done.** Stand-in: iPad (regular width). Every tab keeps the centred column; Insights' header now sits in it; the tab bar's top line runs edge to edge; New session and New rule stay in the column. Report data not checkable (no Screen Time) |
| 3 | Fold/unfold with a sheet open and on a pushed editor | **Not done** (no Duo, no rotation or resize without taps). iPad sheets shown as centred form sheets (~430 pt) that read cleanly |
| 4 | Split View on each side, Slide Over; iPad window resizing as a stand-in for the inner display | **Not done.** Needs simulator interaction: the simulator access request went unanswered twice, so nothing could resize the iPad window or open Split View. To run it: grant access from the simulator panel (or do it by hand) and drag the iPad window through narrow, half and wide widths, and Split View on each side |
| 5 | Cropper: fold/unfold mid-crop, saved square matches | **Not done** (camera needs a device; not reachable in the simulator) |
| 6 | Onboarding unfolded stays in the column | **Partly.** iPad Setup step 1 in the column; the day/night and ways-to-skip setup sheets weren't opened |
| 7 | Cropper on a notched phone / near-square window | **Not done** (camera only) |
| 8 | iPad offers no second Demora window | **Done at runtime, not in the UI.** The probe logged `UIApplication.shared.supportsMultipleScenes = NO` with one connected scene on the iPad; built Info.plists (Debug, Release, simulator) say `false`. The window menu itself wasn't opened |
| — | Xcode App Resizability check | **Not done** (Xcode UI) |

No layout bug was found in what rendered, so no code changed in this pass.
iPhone and iPad checks are finished for now; the Duo items wait for a
Duo runtime (iOS 27.1 or the Duo-specific 27.2 runtime; the generic 27.2
refuses it). All F6 simulators were shut down afterwards.
Screenshots (not in the repo): the F6 session's scratchpad `shots/`.

### F6: iPhone Duo simulator pass (2026-11-16)
Runtime iOS 27.2 (24B91016s, `SimRuntime.iOS-27-2-iPhone19-4`), device
"iPhone Duo", Debug simulator build of `d794a9b`, screens reached with the
Debug screenshot demo mode (`-DemoraDemoMode 1 -DemoraDemoScreen …`).
Fix: `44c2727`.

**Pose.** The Duo boots **folded**: the app runs on the outer display
(screen 1, 1398 × 2034 px, 466 × 678 pt at 3×) with the status bar, and
toolbar items such as back / "Select" / "Aa", in a column along the right
(sensor) edge, an asymmetric side safe area. The inner display (screen 3,
2007 × 2853 px, 669 × 951 pt) stays black. `simctl` has no fold, hinge or
posture control (SpringBoard has a continuous-fold controller, but nothing
reaches it from the command line), and `simctl io screenConfig power off`
on the outer screen doesn't move the app to the inner one (it left both
dark until a reboot). **The unfolded pose was not reachable**: it needs
Device Hub's fold control or someone at the Simulator.

| # | Check | Result |
| --- | --- | --- |
| 0 | Launch, scene/lifecycle console | **Done (folded).** One scene, no UIScene-lifecycle/manifest warnings; the scene gets the hinge-state settings extensions; only expected Family Controls errors |
| 1 | Folded: Today, Rules, Insights, You and sheets | **Done.** Setup step 1, Today, Changes, Rules, receipt, When & where check-in, Insights, You (ways to skip), New session editor: content stays inside the side safe area, sheets span the width, nothing clipped |
| 2 | Unfolded: centred column, tab bar edge to edge, New session in the column | **Not done** (inner display unreachable) |
| 3 | Fold/unfold with a sheet open, pushed editor | **Not done** (no fold control) |
| 4 | Split View / resizing | **Not done** (no fold or window control without the Simulator UI) |
| 5, 7 | Cropper | **Not done** (camera only) |
| 6 | Onboarding | **Partly**: Setup step 1 folded, correct |
| 8 | Single window | **Done**: Info.plist `false`, one scene |
| L | Largest text size (AX5), folded | **Done; bug fixed.** Tab labels broke mid-word ("Rule s", "To-day", "In-sig…") and the bar took about a third of the 678 pt screen. Now the bar's text is capped at xLarge and each item has the large content viewer (long press), like the system tab bar; re-checked on the Duo. The two-line "New session" button and the Insights report's Day/Week/Trends segments truncating to "We…"/"Tre…" at AX5 are left as they are (report extension; system segmented control) |
| H | Hairlines under the side safe area | **Fixed.** The tab bar and Insights header lines stopped at the safe area, short of the paper under the status column; both now ignore the horizontal safe area. Re-checked |
| — | Xcode App Resizability check | **Not done** (Xcode UI) |

Regression checks: `Tests/ResizableLayoutHarness.py` (cap, large content
viewer, both hairlines). Full verify `verify_failed=0` (46 harnesses); the
Debug simulator build after the fix has no warnings. No Release build was
run for this small SwiftUI change. Screenshots: the F6 session's scratchpad
`duo/` (not in the repo); the simulator was shut down and its build folder
deleted afterwards.

## F6 review fixes (2026-11-15)
A fresh review of `8b6a184` found no regression from the F6 diff (its own
Debug build with Xcode 27.2 succeeded), one medium item that predates F6
and six low ones. Fixed in `e46e638`. Regression checks are in
`Tests/ResizableLayoutHarness.py`, which is still a source guard only.

| # | Finding | Fix | Regression check |
| --- | --- | --- | --- |
| 1 (med, predates F6) | The generated Info.plist had `UIApplicationSupportsMultipleScenes = true`: on iPad (and possibly the Duo's inner display) two Demora windows would share one `AppModel` (`selectedTab`, `youPath`) and each run its own polling | Host target only, Debug and Release: `INFOPLIST_KEY_UIApplicationSceneManifest_Generation = NO`, and `Latch/Info.plist` carries the whole manifest (`UIApplicationSupportsMultipleScenes` false, empty `UISceneConfigurations`, the same shape Xcode generated). The suggested `INFOPLIST_KEY_UIApplicationSupportsMultipleScenes = NO` was tried first: Xcode 27.2 shows it in the build settings but the generated manifest still said `true`, and so did a manifest in `Info.plist` while generation stayed on. Split View and Slide Over beside other apps are unaffected | Built Info.plist, Debug and Release: `UIApplicationSupportsMultipleScenes => false`. Harness: generation off in both host configs, no ignored setting, exact manifest dict in `Latch/Info.plist` |
| 2 (low–med) | The Insights header (title, Refresh, About) ran full width over the 640 pt report column | `.frame(maxWidth: DemoraSpace.maxContentWidth, alignment: .leading).frame(maxWidth: .infinity)` after its padding; the hairline below stays full width | Guard on the header's frames |
| 3 (low–med) | The photo cropper's square came from the full bounds, so it could sit under the notch/home indicator or behind Cancel / Use photo in a near-square window, and UIKit's automatic safe-area insets were added on top of the crop insets | `contentInsetAdjustmentBehavior = .never`; the square is the largest one in `safeAreaLayoutGuide.layoutFrame` minus a 72 pt button band (16 margin + 44 row + 12 gap), centred there; insets are asymmetric to match. A refit (fold, rotation, Split View, safe-area change) keeps the image point under the square's centre and the zoom relative to "fill", clamped inside the image. `croppedImage()` maps through the stored square | Guards on each piece; the old bounds-based side and `configured` flag are gone |
| 4 (low) | `EditorHelpSheet` (`RuleEditors.swift`) had no width cap. The F6 log also overstated the sheet caps: on regular width a form sheet is already narrower than 640 pt, so those caps only matter when a sheet is full width (larger presentation sizes, compact width) | Same cap as the other sheets. The F6 readable-width row is marked as corrected here | Guard on the help sheet's frame |
| 5 (low) | The tab bar's top hairline stopped at the 700 pt item cap while the paper ran edge to edge | The overlay moved after the full-width frame | Guard: cap → hairline → paper order, one top overlay |
| 6 (low, DEBUG) | The appearance-toggle comment said it sat over Today's wordmark (there's none) and pointed to Settings → Appearance | Comment describes a 160 × 44 pt strip at the top centre below the status bar, You → Appearance. Behaviour unchanged | none (comment only) |
| 7 (low) | Harness brittleness: an exact-comment assertion; `code_lines` cut lines at a `//` inside strings (`https://`) and ignored `/* */`; the ban list missed other screen/window reads | Exact-comment assertion dropped. `code_lines` removes block comments and multi-line strings, then string literals, then `//` comments, with five self-tests. Banned: `UIScreen`, `window?.screen`, `windowScene.screen`, `.screen.bounds/scale`, `UIApplication.shared.windows`, `connectedScenes`, `keyWindow`, `UITraitCollection.current`, orientation reads and any `horizontalSizeClass` / `verticalSizeClass` (one layout fits every width today; a size-class branch must update the guard on purpose), each with a positive self-test | Harness passes; the self-tests fail if the stripper or pattern regresses |

Verify notes: full `CLAUDE.md` verify on the final tree passes
(`verify_failed=0`, 43 harnesses). Unsigned Debug and Release with
Xcode 27.2 / iPhoneOS27.2.sdk: `BUILD SUCCEEDED`, no compiler warnings.
Two checks were added to the simulator list above: (7) the cropper on a
notched phone and in a near-square window, with the square clear of both
buttons; (8) on iPad, Demora offers no second window. Their results are
in "F6: simulator checks".

## App languages: infrastructure (2026-11-16)

Stage 1 of `docs/app-languages-2.0.md` (L1, L2, L3, L6 step 1, L8). The
translation kit is the spec's "Translation kit" section. Translations
themselves are stage 2.

| Decision | Why | Done? |
| --- | --- | --- |
| **One file per language.** `Shared/Localization+<Name>.swift` holds every string. | The widget gallery and the report already derived from the dictionaries. Info.plist was the only hand-kept catalog. With one file each, parallel translators never share a file. | Yes, `640fe00` |
| **Info.plist strings are dictionary keys.** The keys are the English purpose strings (location, precise-location check-in, camera). `Tests/GenerateInfoPlistLocalization.py` renders `Latch/InfoPlist.xcstrings`. | One source per language. The existing catalog values were copied into the seven original files unchanged, not retranslated, and the output reproduces the old catalog byte for byte. | Yes |
| **The camera prompt joins the catalog.** | It was never localized, and App Review reads it. For now it's English only; the seven originals need it in stage 2 or 3. | Yes, gap noted |
| **Published languages are behind one switch.** `PUBLISH_NEW_LANGUAGES` in `Tests/app_languages.py` stays False in stage 2. | Translators finish at different times. Without the switch, every finished language would make the three generated `--check`s stale. `--strict` requires the switch to be True. | Yes |
| **Matching walks the whole preferred list** (`Shared/AppLanguageMatching.swift`, pure). | This is how iOS picks the app's own localization, so the permission prompts and the UI agree. It is a behaviour change only for devices whose first language Demora lacks but a later one it has; before, they got English. | Yes |
| Script rules: zh-Hant for `Hant` or TW/HK/MO, else zh-Hans. `yue` → Hant. no/nb/nn → nb. iw → he, in → id. pa-Arab and ms-Arab are skipped. | Chinese needs the script, not just `languageCode`. Shahmukhi and Jawi readers can't read Gurmukhi or Latin tables. | Yes, 56 cases in `Tests/AppLanguageMatchingHarness.py` |
| **The report extension gets a verbatim copy of the matcher**, emitted by its generator, plus `reportLanguageCode()` and `reportIsRightToLeft()`. | The extension can't import Shared. The harness asserts the copy is identical. | Yes |
| **Picker:** applied language first, then the rest by their name in the app's language, each with its native name. System search prompt. Onboarding uses a submenu. | 44 rows stay findable with **no new copy**. New keys would have invalidated files the translators had already finished. Foundation supplies the localized names. | Yes |
| **RTL:** root `.environment(\.layoutDirection)` from `AppLanguage`, plus `UIView.appearance().semanticContentAttribute` at launch and on change. Widgets get it through the snapshot (`Copy.rightToLeft`, optional). The report gets it from its preferences. | SwiftUI and UIKit chrome need separate signals. Sheets inherit the root environment. | Yes, source guards |
| **Charts stay left to right** (report day bars, Trends day by day, and the week arrows beside them). Clocks are Shapes, so they never mirror. Calendar, day chips and the tab bar mirror naturally. | Spec L3. | Yes |
| **All 22 `chevron.right`/`chevron.left` became `chevron.forward`/`chevron.backward`.** | Only the semantic symbols mirror. | Yes |
| **Fonts: no change.** | CoreText on this Mac, with the language passed as SwiftUI does: Latin, Greek and Cyrillic get New York. Indic scripts, Thai and Arabic get SF. ja/zh-Hans/zh-Hant/ko/he get the system's serif counterparts (Hiragino Mincho, Songti SC/TC, AppleMyungjo, Times New Roman), all language-correct. | Verified on macOS only |
| **The shield can't follow the app language's direction.** | iOS draws `ShieldConfiguration`. Its text is translated; its layout follows the device. | Not fixable |

Gaps found (for stage 2/3):

- fr, pt, pl, tr and hi lacked 11 phrase-challenge keys that es and de have.
  Those screens show English today.
- All seven original languages lacked the camera prompt.
- `5f7b2b9` (another session) filled both for pl, tr and hi. That commit also
  swept in this session's then-uncommitted Info.plist lines in those three
  files; the content is identical, only the attribution is mixed.
- Still open:
  - the 11 phrase keys in fr and pt;
  - the camera prompt in es, de, fr and pt.
- `--strict` reports what remains.

Needs a visual check (stage 3, simulator):

1. Arabic or Hebrew from the picker:
   - Today thread dots and line on the right;
   - tab order reversed;
   - the badge dot on the tab icon (`.topTrailing` with `.offset(x: -2)`);
   - HoldButton fill grows from the right.
2. Navigation bar and back chevron right after switching. UIKit appearance
   only affects views created later; if the open bar stays LTR, recreate the
   root when the direction flips.
3. Sheets, alerts and the search field in RTL.
4. StateChip `arrow.down.right` (loosening) and GridCard `arrow.up.right`:
   decide whether they should mirror.
5. The countdown ring stays clockwise. The report's day bars and Trends stay
   left to right, with their week arrows.
6. The photo cropper in RTL: its geometry is centred, so it should be neutral.
7. Widgets in Arabic, and the iOS font cascade for ja/ko/zh/he.
8. The picker with 44 rows:
   - search by native name, English name and code;
   - large text;
   - the onboarding submenu.

Verify, on the tree committed as `c4c9099`:

- Full `CLAUDE.md` verify plus the new `GenerateInfoPlistLocalization.py
  --check`: one failure, `WhenWhereLocationHarness`. Commit `5f7b2b9` had
  added camera translations, so the catalog was stale. After regenerating,
  that harness, all three generator checks and `AppLanguageMatchingHarness`
  pass. A final full rerun on `90a78b0` passed (`verify_failed=0`, 45
  harnesses), with 26 languages complete and 10 pending.
- The run before it caught `WakeWidgetPublicationHarness` (its stub lacked
  `AppLanguage`), now fixed.
- Unsigned Debug and Release, Xcode 27.2 / iPhoneOS27.2.sdk: `BUILD
  SUCCEEDED`, no warnings in project files. The built app has `.lproj`
  folders for the original eight only, as intended until stage 3.
- `--strict` fails, as expected in stage 2: pending languages and
  `PUBLISH_NEW_LANGUAGES`.
- Nothing installed; no simulator booted.

## App languages: stage 3 (2026-11-16)

All 36 translations and the original-language gap fills are committed by the
stage-2 sessions. This stage publishes them, checks them, and runs the first
right-to-left and long-language pass on a simulator.

| Decision | Why | Done? |
| --- | --- | --- |
| **`PUBLISH_NEW_LANGUAGES = True`.** The three catalogs are regenerated. | The widget gallery, the usage report and Info.plist now carry 44 languages; the report has 43 tables, plus English. The built app has 44 `.lproj` folders, in the host and in the widget extension. | Yes |
| **The camera prompt added for es and de** (two sentences, using each file's existing words for "trusted contact" and "photo"). | These were the last two keys `--strict` reported missing. No session had them. | Yes |
| **Fixed a camera ↔ check-in swap in 24 languages:** el fi hu it nl nb ro ru sv uk id ms th vi bn gu kn ml mr or ta te ar he. | The built Arabic `InfoPlist.strings` showed the precise-location text under `NSCameraUsageDescription`. App Review reads these prompts. The values were swapped back by exact replacement, not retranslated. | Yes. Regression check below |
| **New check: the three Info.plist prompts must keep their length order** (camera < check-in < While Using). | It holds by a wide margin in English and all 43 tables. The old Arabic file fails it. | Yes, `Tests/app_languages.py` |
| **Length-outlier scan over every key** (a value under 1/3.2 or over 3.2× its language's median ratio). | It looks for other swapped or cut values. It found 5: hi "Approval emails are at capacity…" was "Demora — ई. ई." (fixed); hr "When asked for Screen Time Passcode Recovery…" kept only its last sentence (completed); tr "Demora can be a lot at first…" is cut short but the key is unused (left); pl ×2 are terse but correct. | Yes |
| **"Open" arrows (`arrow.up.right`) mirror in RTL** (GridCard, the Theme time card, the contacts row). | In Arabic they still pointed up-right, away from the reading direction. Seen on the simulator before and after the fix. | Yes, guard in `AppLanguageMatchingHarness` |
| **Existing UIKit views follow a direction switch** (`UIKitDirectionSync` in `LatchApp.swift`). | On the simulator, switching Arabic → English in the app left the navigation bar's back button on the right. The sync reaches the window through its own view; F6's harness bans `connectedScenes`. After the fix, English → Arabic flipped the back button at once, without a relaunch. | Yes, seen on the simulator |

Simulator pass (stock iPhone 18 Pro, iOS 27.2, Debug):

- **Seen:** Arabic onboarding steps 1–3, Today, You, Appearance and the
  language picker (including search). Hebrew Today and Rules. Tamil Today and
  You. A live switch between English and Arabic, both ways, and from Arabic
  to German.
- **Arabic and Hebrew, right to left:**
  - text, cards, tabs, progress bar, segmented controls, scroll indicator and
    theme previews mirror;
  - back and forward chevrons point the right way;
  - embedded Latin words (iOS, Demora) are ordered correctly;
  - the hours picker reads hours first.
- **Tamil:** wraps cleanly, with no truncation on these screens. Finnish
  wasn't opened.
- **How the screens were reached:** setup was marked done in the
  simulator's App Group, because the Screen Time request doesn't complete
  on a simulator. iOS's Screen Time prompt was answered Don't Allow.
- The app was uninstalled and the simulator shut down afterwards.

Not reached without authorization (the screenshots session's demo mode will show them):

- rules with content;
- the Today thread with entries;
- countdown rings and HoldButton;
- the change receipt and the cropper;
- Insights reports and widgets.

Found, not fixed (follow-ups):

1. **Existing:** applying a language closes the picker, so the "Translation
   in beta" notice never appears. Seen for German too, before any RTL change.
2. **Existing:** some times format by the device region, not the app
   language. An English UI on an ar_SA device shows "٤:٢٢ ص"; an Arabic UI
   on an English device shows "AM 4:24".
3. Countdowns use Western digits while system-formatted times use Arabic-Indic
   ones. It's mixed within one card in Arabic.
4. A search with no match shows an empty list, with no message.
5. Hebrew gets the system's serif fallback (Times-like). Readable; the owner
   may prefer SF Hebrew.
6. German wording: "Leicht" (Light theme) should be "Hell"; "Regelmäßig"
   (text case "Regular") should be "Normal".

## App languages: stage 3 follow-ups (2026-11-16)

| Decision | Why | Done? |
| --- | --- | --- |
| **Language became a path route** (`YouRoute.language`), not a view `NavigationLink`. The "Translation in beta" notice is driven by `AppModel.betaNoticeLanguage`. | Applying a language rebuilt the You stack, which dropped the untracked picker page and its alert, so the L5 feedback invite never showed. A first attempt put the alert on YouView's root content; SwiftUI can't present from a root that's covered by a pushed page, so it moved back onto the picker, bound to the model flag. | Yes. Seen on the simulator: Arabic → German shows the German notice, the picker stays open, the back button flips |
| **Dates, times and counts use the app language** (`Date.appFormatted`, `Int.appFormatted`, the Opens line, the Schedules month title). Widgets get the app locale through the snapshot (`Copy.localeIdentifier`). | Foundation formatting followed the device region: an English UI on an ar_SA device showed "٤:٢٢ ص", and an Arabic UI on an English device showed "AM 4:24". SwiftUI `Text` already used the root `\.locale`. Seen fixed on the simulator ("On until 4:56 AM" in English on ar_SA). | Yes |
| **No digit change for Arabic was needed.** | Foundation formats `ar` (no region) with Western digits, the same as the countdowns. `Text(timerInterval:)` rendered Western digits under every locale tried (ar, ar@numbers=latn, bn, mr, en), so it can't be shown to follow the locale. It's left as is. A device region such as ar_SA still drives the calendar (Hijri dates), which is the user's own setting. | Checked with `ImageRenderer` on macOS |
| **German: "Light" → "Hell", "Regular" → "Normal".** | Each key is used once, in Appearance (theme and text case). | Yes |
| **Empty search line skipped.** | No existing key fits ("No country matches." is country-specific; "Nothing" is used in other contexts). A new key would need all 44 languages. | Not done (as agreed) |
| Hebrew serif fallback | Left as an owner decision. | Logged |
| `ChangeEngine` "Plan %@" summary date | Still formatted with the device locale. The text is stored with the pending change, so changing it touches engine output (L8). Left. | Not done |

Verify: full `CLAUDE.md` verify plus all three generator checks and
`AppLanguagesHarness --strict`: `verify_failed=0`. Unsigned Debug and Release
were built afterwards (results in the commit message and report).
Simulator: dev demora was uninstalled and the simulator shut down.

## App languages: review fixes (2026-11-16)

A fresh reviewer checked 15 languages and the infrastructure. Nothing
crashed and every gate passed. Fixes are in `0c7589d` (Hindi and the garble
check) and `7ed96b1` (wording and the permission meaning check).

| # | Finding | Fix | Regression check |
| --- | --- | --- | --- |
| 1 (high) | **Hindi had garbled values that predate 2.0.** Twenty-seven started with "Demora — ", several with syllable noise ("simemaafafafaffe", "UDememorororora"). They included onboarding, the Screen Time denial, "Start using Demora", contacts, the passcode guide and two Guide paragraphs. Also: one value still English, one with a French word, "Testers" in English, and "Decline" = "निकासी" (withdrawal). | 30 values retranslated from the English and Spanish, using the file's own terms (विश्वसनीय संपर्क, स्क्रीन टाइम, देरी, कम/अधिक सख्त). The reviewer's suggested wording is used where given. | The garble check below |
| 2 (high) | No check for machine-translation noise. | `garble_problems` runs on every table in every mode. It flags repeated-syllable noise, a "Demora — " prefix the English lacks, and mostly-Latin values in the 21 non-Latin-script languages. Names are allowed (brands, domains, Trello, email), and so are iOS setting names quoted in English. A full scan of all 44 tables found only Hindi; "Όριο email" (el) is a normal loanword. | Self-tests on the reviewer's samples; `--strict` runs it on all 44 |
| 3 (high) | Dutch onboarding said "nu even niet" (not right now) for "just this once", reversing the message. | Reviewer's wording. | — |
| 4 (med) | ko "can approve from %@" used a place particle (에서) for a time. | `%@부터` in all three keys. | — |
| 5 (med) | "You can cancel it from Today" read as "from today on". | All 43 values were scanned. The Today tab is now named in ar, bn, th and ko (reviewer's wording), and in gu, mr, or, te, ur, vi, it, da, nb, sv, es and fr. Scripts without capitals had no cue at all; "desde Hoy", "da Oggi" and "fra I dag" read as "from today". | — |
| 6 (med) | Hebrew :357 grammar; :379 "התפרצות" (outburst). | Reviewer's wording. | — |
| 7 (med) | Extension binary sizes. | Release with all 44 languages: Latch 27.3 MB, LatchMonitor 10.0 MB, LatchShieldUI 7.6 MB (26 KB of code), LatchWidgets 0.6 MB, LatchReport 2.2 MB, bundle 61 MB uncompressed. About 5.5 MB per binary is string data in read-only file pages. **Decision: no restructuring.** The monitor uses `tr()` for notifications, change summaries and widget labels. Swift builds a table lazily, and only for the active language: measured +144–208 KB footprint per table (macOS, `-O`, ja and ta). Optional follow-up: a generated four-key shield table would cut about 5.5 MB of download size. On-device memory stays on the owner's checklist. | Measured, logged |
| 8 (med) | The permission-swap check only compared lengths. | The camera prompt must also contain the table's own word for "Photo" (its longest prefix of 3+ letters, 2 for two-letter words), and neither location prompt may. Length order keeps the two location prompts apart. | The old swapped Arabic file fails both checks; all 43 current tables pass |
| low | ja 反映日時; th "ก็ยังคงอยู่"; it "a mente calma"; "Hold to confirm" 28–31 chars in ru/nl/it; nl "toestemming apart"; nl mixed haar/hem for "wijziging"; pl camera prompt and "Take photo". | All applied. "Hold to confirm" is now Удерживайте / Ingedrukt houden / Tieni premuto. nl uses hem/hij for "wijziging" everywhere; "haar" stays only for "blokkering" and "schatting". | — |

Verify:

- Full `CLAUDE.md` verify plus the three generator checks and
  `--strict`: `verify_failed=0`.
- Unsigned Release (the size build above) and Debug: `BUILD SUCCEEDED`.
- No simulator booted for these fixes.

Not ours (noted): the Italian/Dutch store-copy tab names are fixed at
store-edit time. Owner checklist (device only): iOS's per-app language
setting and whether the extensions follow it; RTL sheets and alerts.

## Screenshot demo mode (2026-11-16)
Debug-only demo for the 2.0 App Store and website screenshots. Launch the
Debug app with `-DemoraDemoMode 1` and `-DemoraDemoScreen
today|receipt|changes|rules|whenwhere|insights|skip|session`. New
`Latch/DemoMode.swift` (whole file `#if DEBUG`) plus small `#if DEBUG` hooks;
`Tests/DemoModeReleaseHarness.py` guards it. Capture tools live outside this
repo in `../AppStore/screenshots/tools/`.

| Decision | Why | Done? |
| --- | --- | --- |
| `SharedStore.defaults` returns a local suite `demora.screenshot-demo` when the host is launched with the argument; `DemoMode.prepare()` (from `LatchApp.init`) wipes it and seeds a mock setup relative to launch | Never read or write the App Group state; extensions never get the launch argument | Yes |
| The demo store also sets `latch.simulating` | The engine then applies no shields or monitors even on a manual pull to refresh | Yes |
| `AppModel.init` returns early in the demo (authorized, tab from the screen argument): no migration, replay, Screen Time request, timer/housekeeping, CloudKit or time check. `Tests/LegacyReplayRecoveryHarness.py` sets aside exactly that block before its byte-for-byte compare (any other edit still fails) | AppModel is frozen against `2732883`; the alternative was a Screen Time prompt and network calls on every demo launch | Yes — the one edit to an existing harness; worth a reviewer's eye |
| The store switch's `#if DEBUG` sits at column 0 | `RedesignMigrationHarness` slices `SharedStore.swift` at its first indented `#if DEBUG` | Yes |
| Stand-ins drawn in the host: Today limits card (like the report's rows), Insights Day view (week bars + most used apps), app names in editors/summaries | Apple's report and token labels don't render in the simulator | Yes |
| App tokens are fake (`ApplicationToken` decoded from `demora-demo:<key>`; checked on the iOS 27.2 simulator), so counts read "2 apps"; names are invented (Loopa, Chatterly, Picnook, Wavely, Inkpost, Tiles, Pebble Run) with SF Symbol tiles | No real app names, logos or trademarks | Yes |
| Mock text reuses existing keys (Social apps, Deep work, Free period, Free time, Evening block, Weekends, Password, Phrase); the place is "🏠", the contact "Alex". The harness fails on any demo `tr()` key that isn't in the catalog | No new keys to translate into 44 languages. The catalog's "Home" means the Home tab ("Inicio"), not a place | Yes |
| The check-in uses a fixed precise fix at the demo place; the When & where rule is "any of: 🏠, days that aren't today" | One ✓ and one ✗, still met; no CoreLocation in the simulator | Yes |
| Today's dev "Skip delay (dev)" button and You's Developer section are hidden in the demo | They'd show in Debug screenshots | Yes |
| Capture: each launch gets a `GMT±hhmm` time zone that puts the app's clock at 9:41, matching the 9:41 status bar | Otherwise in-app times follow the Mac's clock (e.g. 3:49 AM next to 9:41) | Yes |

Verify: full CLAUDE.md verify `verify_failed=0` (46 harnesses), Debug
simulator build (iOS 27.2, iPhone 18 Pro Max) run and all eight screens
checked by eye in English. Unsigned arm64 Release device build succeeded;
`DEMORA_RELEASE_APP=… python3 Tests/DemoModeReleaseHarness.py` found none of
the demo's strings (launch arguments, suite, token prefix, mock app names,
contact code) in the Release binary. Nothing installed on a device.

## Screenshot demo mode: review fixes (2026-11-16)
A fresh review of `92a1295`/`d794a9b` found two real bugs. Both fixed with
regression checks in `Tests/DemoModeReleaseHarness.py` (each checked by
mutation: removing the guard fails the harness).

| Decision | Why | Done? |
| --- | --- | --- |
| `DemoModeLaunch.isOn` reads `-DemoraDemoMode` only under `#if targetEnvironment(simulator)`; on a device it is `false` | High: shield stores and DeviceActivity are per app, not per defaults suite. With `latch.simulating` set, a pull to refresh (or the skip sheet, wake, recheck) ran housekeeping → `ShieldController.refresh` → `clearAll()`, wiping the real shields; a due seeded change made `reconfigureWindowMonitoring`/`reconfigureDailyMonitoring` stop real activities; apply activities and notifications were registered without the flag. A Debug build on the owner's iPhone now ignores the argument | Yes — harness pins the exact block and that no other file reads the argument |
| `AppModel.tick()` starts with a DEBUG demo guard that only reloads the seeded state | Medium: tick still ran `TimeGuard.syncWithNetwork` and `checkContactInvites` → `reconcileSentInvites`, which queried the shared dev CloudKit database for invites from the demo code and could delete records; also `codeExists`/`inviteResponse`/`incomingInvites` | Yes — `LegacyReplayRecoveryHarness` sets aside exactly this block and the init block; any other `DemoMode` use in AppModel still fails |
| `SkipWaitSheet.send()` returns at once in the demo | Asking Alex in the demo sent a real request record | Yes — pinned |
| No screenshots retaken | The guards change nothing drawn in the simulator demo: tick already had no visible effect there, and the screenshots never send a request | — |

Verify: full CLAUDE.md verify `verify_failed=0` (46 harnesses). Unsigned
arm64 Debug device build: `Latch.debug.dylib` no longer contains the
`DemoraDemoMode` argument (the demo can't be turned on there). Debug simulator
build: it does, and the demo still opens the same on the iPhone Duo simulator.
Unsigned arm64 Release device build: the release guard's binary scan finds no
demo strings. Nothing installed on a device.

## 2.0.1 blocking fixes — 2026-11-17

Owner request: blocking much less reliable in 2.0; "implement the full sweep
of fixes" after the seven-area review. No JetsamEvent reports this month, so
extension memory was not treated as a cause. Real 1.x baseline: `7fa886d`.

| Decision | Why | Done? |
| --- | --- | --- |
| Monitor callbacks defer widget/notification publishing (`DisplayPublishing`) and refresh shields right after the rollover as well as at the end | iOS can stop the extension at any point; shields must land first. Publishing still happens once per callback | Yes |
| `loadBlockedLimitIDs` reads the atomically written file, defaults only as fallback | The open app's defaults cache can lag the extension's write; its 30 s refresh could drop a fresh block | Yes |
| Shield refresh keeps app shields when saved state is missing or undecodable, but lifts the deletion lock | A blank setup lifted every block. With unreadable rules the app can't save or recover, so reinstalling must stay possible (review) | Yes |
| Housekeeping re-registers the daily monitor only when missing; stop-before-start kept | A stop+failed start removed every threshold for the day and only foreground repaired it. Replacing in place was tried and reverted after review: iOS may not re-fire already-fired events on replacement (recheck, free-window re-arm), and a failed start would leave yesterday's events running | Yes |
| `applyDueChanges` refreshes shields right after the commit | New blocks/sessions are shielded before the slower Screen Time registrations | Yes |
| Prune and `applyNow` read-modify-write inside the state lock | Snapshots saved outside it could undo a just-queued Block now | Yes |
| Host holds a background-task assertion while it holds the state lock | A suspended app holding the lock could stall the extension until killed | Yes |
| Free-window credit capped at minutes the free sources really covered (guarded elapsed, and wall end vs wall start); checkpoints capped by elapsed time | Late-processed ends and bogus early callbacks inflated limit thresholds ("Used up" but not blocked). Review: never compare a guarded start with a wall end | Yes |
| Session end monitor spans [end, end+15 min]; `session-` interval start prunes; housekeeping re-registers a missing one; failures logged | Short sessions ended ~11–17 min late, long ones had one end callback, a failed registration was never repaired | Yes |
| Wake waits (global, day/night, per limit) start at `looseningStart` | A lagging guarded clock made a wait end early after the next sync | Yes |
| Rollover keeps runtime entries (wake taps, split, extra grants) keyed to today; daily blocks are not kept | A late rollover erased taps/grants earned after midnight. Keeping daily blocks was reverted after review: the includesPastActivity re-registration re-fires today's spent limits, and keeping risked yesterday's thresholds | Yes |
| An unpreparable wake-gate change waits; the rest of the due batch applies | One failure used to stall every due change | Yes |
| Failures recorded per monitor/runtime with error and time (cross-process lock), cleared when that thing works, is no longer needed or is a day old (except the daily monitor); extra time only depends on the daily monitor; banner blames the rule count only for a real capacity error; Details opens a diagnostics page owned by the screen | The old Bool was a sticky catch-all set in 22 places, disabled extra time and blamed the number of rules. Review: lost updates, stuck one-shot failures, sheet closing under the user | Yes |
| Split rebuilds serialized across processes (`splitRebuild.lock`) | Interleaved epochs could leave a portion that never blocks | Yes |
| Limit edits reset only what they invalidate | Split/wake/extra edits erased credits, the wake tap and grants | Yes |
| Window repair by difference (stop extra, start missing) | One rejected window restarted every window on every foreground | Yes |
| Report counts category time once, includes sites, subtracts free credit | "Used up" could show before Screen Time's threshold | Yes |
| Deferred, recorded in the spec: per-store token cap, All-except categories validation, extra-step re-basing, conflict naming, owned-window priority, late (>23:44) daily starts, legacy wake on pre-release installs, extension slimming | Lower value or unverified Apple behaviour; not needed for the reported failures | No |

Device checks still required (app closed): a limit reaching its threshold
blocks within seconds with the app open and closed; Block now and short free
check-ins end on time; midnight reset; the banner and Details page.

Fresh independent review (2026-11-17) found: replacing the daily monitor in
place could leave spent limits unblocked or grant extra time on yesterday's
events (reverted to stop-first + repair); keeping post-midnight blocks could
carry yesterday's thresholds (reverted); the free-time cap mixed clocks;
failure-record races, stuck one-shot failures and a sheet that closed under
the user; unreadable state keeping the deletion lock; a session name reused by
a new check-in being stopped. All fixed as above. Not addressed: late (>23:44)
daily starts and short monthly windows (`MonitoringBudget` unchanged, deferred).

### 2.0.1 second batch — 2026-11-17

| Decision | Why | Done? |
| --- | --- | --- |
| Spread blocked apps/sites over `latch.main` + 4 overflow stores above 50; cap exception lists at 50; record trims | Apple's 50-token per-setting cap: above it a store can shield nothing. Stable FNV+fmix hash with next-store probing keeps tokens in place as sets change | Yes |
| Category cohorts 46 → 42, sweep 2.0.0's 42–45 once | Keep under the 50-store ceiling with the overflow stores | Yes |
| Fit late (>23:44) and short windows with an exact warning; fit monthly windows | Late starts had no callback until the next segment; short monthly windows were refused | Yes |
| "All except" rejects categories (editor + queue) | iOS's all(except:) only exempts apps/sites; categories were silently blocked | Yes |
| Carry When & where owned-window priority across time edits | Owned IDs encode times; priority was silently dropped | Yes |
| Not changed: conflict naming, extra-step re-basing, legacy wake (visible in Rules), DayNightPolicy harness, extension size | See `docs/blocking-fixes-2.0.1.md` → Second batch | No |

Fresh review of the second batch found and fixed: day/night boundaries at
23:45+ produced an `hour: 24` end (now clamped into the late path); late short
windows ended up to 14 min late (now anchored at the real end); shrinking back
under 50 tokens briefly unshielded overflow tokens (main is written first on
shrink, overflow first on growth) and an unsynchronized in-use flag could
strand stale overflow shields (replaced by reading the stores); a 2.0.0-queued
"all except" edit with categories was silently dropped (now applied without
the categories iOS never exempted); a 15-minute warning on a 15-minute window
(dropped). Accepted: a few more monitor names for late windows; existing short
windows keep their old registration until the next full rebuild; whether
Apple's 50-token cap is per store or combined needs a device test with 51+
apps.

### 2.0.1 device finding — category shields never published (2026-11-17)

The owner's Details page showed one recorded failure, `shields.categories:
category shields not published`, and "socials" still not blocked. Cause:
`applyCategoryShields` required `UserDefaults.synchronize()` to return true;
on the device it kept returning false, the `unverified` flag stayed set and
every refresh failed this step (code unchanged since 2.0.0, so this likely
caused the original banner).

| Decision | Why | Done? |
| --- | --- | --- |
| The manifest read-back decides; `synchronize()` is only a flush hint | Apple documents it as unnecessary; defaults writes reach cfprefsd when made. Write-before-install ordering, which prevents stranding, is unchanged | Yes |
| Fallback blocks the union of baseline and cohort categories | Defensive; review notes the sets are equal today | Yes |
| Details lists each limit: blocked now (same baseline test as shields), limit-reached time, extra time, free-time credit, free period running | Review: the fallback would have blocked a spent category, so the next question is upstream (spent marker, extra/free/unblock) | Yes |

Harness: new regression checks — `synchronize()` false alone publishes, and an
older build's stuck flag clears. Not yet seen on the phone.

Follow-up the same day: after the fix the warning cleared, but "socials" still
showed Used up without a block. Details only opened from the warning, so it
is now also under You → App → Background blocking, and adds: limit reached
during free time, running unblock sessions, and a raw `state` block (clock
offset, wall/guarded/reset days, spent, credit, free-window markers, active
exemptions/sessions, due changes). Housekeeping also re-registers a daily
monitor still set up for an earlier day (its extra-time event names carry the
old date, so a granted extra time could never end). Insights keeps its
refresh button: its list scrolls inside Apple's report process, which a host
pull-to-refresh can't reach.

## LEVEL perk — 2026-12-12

Owner request: Demora users get LEVEL's Time Wizard outfit and badge free.
Mock-ups approved (https://claude.ai/artifact/D44ha7CMxAzqBjndsNrjdk) with one
change: LEVEL is in TestFlight, not the App Store. LEVEL's side: level-app
`docs/demora-perk.md`; the Worker route: `Backend/perk.js` (not deployed).

| Decision | Why | Done? |
| --- | --- | --- |
| One constant, `LevelPerk.getLevelURL` = LEVEL's public TestFlight link; the copy says "Free beta on TestFlight" while it is TestFlight | Switch to LEVEL's App Store URL at its launch (2 Mar 2027) in one place | Yes |
| Claim = `postAttested("perk/claim", ["perk": "time_wizard"])` → one-time Ed25519 code → open `levelfitness.app/perk/demora?t=` | Reuses App Attest (genuine Demora), no install detection, no account; nothing about usage or rules is sent | Yes |
| The card shows on the tabs after setup (new and existing users), counted before it shows; closed without a claim it shows once more 7 days later, then never; never after a claim; never in setup, the welcome or demo mode. You → LEVEL perk always stays (`LevelPerkCardGate`) | Owner's answer to open question 3, 2026-12-12 | Yes |
| "A gift for Demora users" with a "From the makers of Demora" byline; the name is final: Time Wizard (Spanish: Mago del Tiempo, as in LEVEL) | Owner's answers to open questions 1–2, 2026-12-12 | Yes |
| A web-page claim (no LEVEL installed) doesn't count as claimed | Demora can't know it reached LEVEL; the second card can still remind | Yes |
| You row says "Claimed in LEVEL" only after the link opened with LEVEL installed | Demora can't see LEVEL's answer; without LEVEL the web page opened instead | Yes |
| `level` in LSApplicationQueriesSchemes; only `canOpenURL` to skip straight to the claim | Board flow: "Claim in LEVEL" first when LEVEL is there | Yes |
| 23 new keys in all 44 tables | CLAUDE.md: update all catalogs | Yes |
| Website privacy paragraph (EN + ES) on `demora-website` branch `feat/level-perk-privacy` | New network use must be disclosed; ships with the release | Yes, not deployed |

Harness: `Tests/LevelPerkHarness.py` (one TestFlight constant, the claim
sends only the perk name, code shape = LEVEL's, query scheme, card gating,
keys in every table). Not seen on a phone; App Attest needs a signed build and
the Worker route deployed with `PERK_SIGNING_KEY`.
