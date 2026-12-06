# Project Notebook — Grammy's Recipe Book

## Plan
Mobile-first website recipe book for Grammy: 8 category buttons → recipe tiles → recipe page with dish photo, recipe card photo, shopping checkboxes, instructions, full editing. Phase 1: clickable mockup (single index.html, localStorage). Phase 2: GitHub repo + Supabase (TJ, when home). Spec: SPEC.md.

## Decisions
- 2026-12-06 15:16 - TJ approved AI card reader (~1¢/card). Wants undo for accidental deletes and a PIN to add/edit/delete.
- 2026-12-06 - Anyone with the link can read recipes; adding/editing needs the family sign-in. Shopping checkmarks stay per-device.
- 2026-12-06 - Moved repo to new free GitHub org 'grammysrecipes' as grammysrecipes.github.io: TJ didn't want his name in the link.
- 2026-12-06 - Repo under TJ's personal GitHub, separate from The Nest org: TJ wanted a separate repo.
- 2026-12-06 - Muted brick red + warm cream palette, serif headings: TJ asked for muted red/white, homey and warm.
- 2026-12-06 - Base font 20px plus a text-size toggle: built for Grammy's eyes.
- 2026-12-06 - Recipe tiles 2 per row on phones, 3 on wider screens: 3 per row on a phone makes names too small for Grammy.
- 2026-12-06 - Mockup is one self-contained HTML page (localStorage), same website approach as The Nest; data shape mirrors future Supabase tables.

## Status
- Done: spec; T1 mockup built (Coder); T2 tested — PASS after 2 fix rounds (Tester); published as artifact "Grammy's Recipe Book" (https://claude.ai/artifact/5teD3pi5Jz6UArXoB6TZkx), v0.1.
- Phase 2 note: host with a web manifest + PNG icons so Android one-tap install works.
- 2026-12-06 - v0.2 published (T3 paste, T4 search, T5 home screen helper); all tests PASS.
- 2026-12-06 - GitHub repo thaddeousduffy/grammys-recipe-book (personal account, separate from The Nest); Claude app has push access. GitHub Pages live: https://thaddeousduffy.github.io/grammys-recipe-book/ (still localStorage). Local clone: /home/claude/grb-repo.
- 2026-12-06 - LIVE: https://grammysrecipes.github.io/ (repo grammysrecipes/grammysrecipes.github.io, clone /home/claude/grammysrecipes.github.io, Claude app installed on org).
- 2026-12-06 - Supabase: org 'Grammy's Recipes' (free), project grammys-recipes, URL https://tdqscaladbalfpuesrku.supabase.co, publishable key sb_publishable_eau4j-xCDbrDK6dHE1ZsLw_2DJCQpJo (public, RLS on). schema.sql run: recipes table (public read, signed-in write), 'photos' storage bucket (public read, signed-in write).
- 2026-12-06 - Claude Console (Individual) set up by TJ, $5 credit; API key 'grammys-recipes' (no expiry) stored ONLY as Supabase Edge Function secret ANTHROPIC_API_KEY.
- 2026-12-06 - Family user family@grammysrecipes.app created (TJ set 6-digit PIN). Sign-ups off. t8.sql+seed.sql+t9.sql+t8b_hardening.sql applied; verified anon can read only, no writes. read-card Edge Function deployed (Verify JWT ON; Claude was blocked from changing it — if real calls fail with 401, TJ must turn it off). Claude Console spend cap $10/mo.
- 2026-12-06 16:00 - LIVE v1.0 (commit f584a4d): Supabase-backed, family PIN, Recently deleted, photo storage, AI card reader. Verified live: recipes load from Supabase, read-card reachable with CORS (401 without PIN). Waiting on TJ's real-device test (PIN + real card). Known minor: rate-limit race (family-only, accepted).
- Next: family login (TJ sets password), turn off public sign-ups, connect site (T8), AI card reader (T9, pending cost OK).
- (old) Next: Supabase (new separate org + project, free plan), then connect site.
- Next: TJ reviews the mockup on his phone; then Phase 2 — GitHub repo + Supabase (recipes table, photo storage, logins).
- Known limit: localStorage holds ~17 photos; Supabase Storage fixes this in Phase 2.
- Waiting on TJ: review + GitHub/Supabase setup when home.
- 2026-12-06 - T3 paste-a-recipe, T4 Home search, T5 Add-to-Home-Screen helper done (Coder): parser 12/12 node tests; Playwright T1 regression + T3 + T4/T5 suites pass, 0 console errors.
- 2026-12-06 - T3/T4/T5 test (Tester): FAIL, 0 Blocker / 2 Major / 6 Minor. Paste parser loses ingredients under 'Ingredients (serves 10):' and scrambles emoji headings (🛒 Ingredients, 1️⃣). Search, home-screen helper and copy button pass; regression clean, 0 console errors.
- 2026-12-06 - T3/T4 Tester fixes done (Coder): parser handles headings with extra words, emoji/keycaps, sign-offs, | splits, numbered ingredients; whole-word search; Serves/Time auto-grow; ingredient sub-headings; sticky Got it. Parser 17/17, all Playwright suites pass, 0 errors.
- 2026-12-06 - T6 scale recipe (½/1/2/3) done (Coder): scaleIngredient 11/11 node tests; T6 Playwright + full regression (T1, T3, T4/T5) pass, 0 errors.
- 2026-12-06 - T6 Tester fixes done (Coder): ⁄ normalized, unit/noun agreement, sizes/commas/number words, About in Serves, "Make:" label + ½×…3×; scale 17/17 + parser 18/18 node tests, all Playwright suites pass, 0 errors.
- 2026-12-06 - T6 minor done (Coder): more units (box, leaf, sprig, bunch, peach, chicken, pie, serving, lb), skips "(8 oz)" to find the noun, unclear compounds left as-is; scale 21/21, all suites pass.
- 2026-12-06 - T7 TJ edits done (Coder): renamed Grammy's Recipes, fixed 23px text, bottom nav (Search/Home/New Recipe; hidden on edit screens), Search screen, category-first New Recipe, PNG icons + manifest (tools/make_icons.py), removed reset/card section/viewer/home-screen helper/add tile/subtitle; node 18+21, Playwright T1/T3/T6/T7 pass, 0 errors.
- 2026-12-06 - T7 minors + T8 done (Coder): Supabase data layer (plain fetch, no CDN), family PIN keypad, soft delete + Recently deleted/Restore, cache-first loading, failed saves keep the draft, noindex. supabase/t8.sql + seed.sql verified on local Postgres 16; T8 Playwright vs a fake Supabase + full regression pass, 0 errors. Manager to run t8.sql + seed.sql and create the family user.
- 2026-12-06 - T9 server side done (Coder): supabase/functions/read-card/index.ts (Deno Edge Function: CORS, session check, 5 MB cap, 30/hour via read_card_log, Claude vision -> cleaned JSON) + supabase/t9.sql; 23 node tests pass, tsc strict OK, SQL verified. Needs ANTHROPIC_API_KEY secret + deploy. Website button not built yet (T9 client side).
- 2026-12-06 - T9 website side done (Coder): "Read a recipe card" on New Recipe (1600px JPEG -> read-card, progress + Stop, Replace/Keep both, friendly errors + Try again + paste fallback); read-card now family-uid only; save retry reuses uploaded photo; uploads no longer use upsert. Node 18+21+25, Playwright T1/T3/T6/T7/T8/T9 pass, 0 errors.
- 2026-12-06 - T3/T4/T5 retest (Tester): PASS, 0 Blocker / 0 Major / 0 Minor / 2 nits. All fixes verified; parser handles 19 messy ChatGPT-style inputs; search returns only relevant recipes (e.g. 'tea' finds just Sweet Tea); regression clean, 0 console errors.
- 2026-12-06 - T6 scale test (Tester): FAIL, 0 Blocker / 2 Major / 5 Minor. Majors: the '⁄' fraction character (as in '1 1⁄2 cups') doubles to a wrong amount ('2 1⁄2'); units don't follow the new amount ('1 cups', '1 eggs', '2 teaspoon'). Picker, check marks, reset and Serves chip work; regression clean, 0 console errors.
- 2026-12-06 - T6 retest (Tester): PASS, 0 Blocker / 0 Major / 1 Minor / 1 nit. All fixes verified. Minor: a few seed words still don't change form ('2 box', '2 bay leaf', '1 sprigs', '2 whole chicken'). Regression clean, 0 console errors.
- 2026-12-06 - T7 test (Tester): PASS, 0 Blocker / 0 Major / 2 Minor / 2 nits. All 11 items verified at 390/360/900 and with iPhone bottom-safe-area emulation (34px); paste/scale/checks/edit/photo/delete regression clean, 0 console errors. Minor: Home shows 'Grammy's Recipes' twice (header + title); bottom-bar labels are small (15px grey).
- 2026-12-06 - T8 test (Tester): FAIL, 0 Blocker / 1 Major / 3 Minor / 1 nit. The website side passes (PIN keypad, lockout, never stored; saves never lose her typing; photo upload; soft delete + restore; logged-out visitors never see deleted recipes; noindex; 0 console errors). Major: the database rules let ANY signed-in account write, and Supabase lets anyone create an account by default. Fix: limit the rules to the family account and turn off sign-ups.
- 2026-12-06 - T9 + T8 follow-ups test (Tester): PASS, 0 Blocker / 0 Major / 3 Minor / 1 nit. Card reader flow and error states work; read-card function security checks pass (23/23: family-only, origin, size/type limits, rate limit fails closed, no key leaks). Hardening SQL is sound. Minors: re-running schema.sql would undo the hardening; a 403 from the function logs her out and asks for the PIN again; parallel requests can exceed the 30/hour limit. Still to confirm live: model id claude-sonnet-5-5.

## Feature backlog
- 2026-12-06 15:10 - T7 TJ edits: fixed A+ text, rename 'Grammy's Recipes', remove reset/home-screen helper/recipe-card upload/Add tile/home subtitle, flat category buttons, bottom nav (Search/Home/New), 'Recipes' app icon, 🍸 drinks.
- 2026-12-06 15:10 - TJ asked again for in-app AI reading of a recipe-card photo (earlier dropped for cost). Pending: cost decision.
- 2026-12-06 - T6 Scale recipe (½/1/2/3) next to Ingredients: TJ asked. Chose big segmented buttons over a dropdown (one tap, easier for Grammy).
- 2026-12-06 - Grammy has an iPhone: no one-tap install possible (Apple blocks it); use guided steps, iPhone-first. TJ can also add it for her in person.
- 2026-12-06 - T5 Add-to-home-screen helper on Home: TJ chose it so Grammy can open it like an app. Rejected: print button, serving scaler (not chosen).
- 2026-12-06 - T4 Search box at top of Home: TJ chose it. Rejected: favorites, cooking mode, Grammy's stories (too busy/noisy; she can follow recipes fine).
- 2026-12-06 - T3 Paste a recipe: Grammy pastes ChatGPT's text of a card; app fills the form. One-tap 'Copy message for ChatGPT' button, prompt hidden.
- 2026-12-06 - DROPPED in-app "Read this card" AI button: TJ wants no extra API costs.
- 2026-12-06 - DECIDED: card import via chat. TJ sends card photos to Claude; Claude transcribes and loads them into Supabase directly (no typing). Build an import path for this in Phase 2.

## TJ's preferences
- 2026-12-06 - Liked mockup v0.1 (homey red/cream, big text).
- 2026-12-06 - Keep it simple: rejects features that add noise or clutter.
- 2026-12-06 - Wants a polished, app-like UI: hide technical text behind simple buttons (e.g. one-tap copy instead of showing the ChatGPT prompt).
- One thing at a time; concise.
- Take as much action as possible without involving him.
- Mobile-optimized websites (as with The Nest).

## Open questions
- Who edits: only TJ/family, or Grammy too? (affects Supabase logins)
