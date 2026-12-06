# Grammy's Recipe Book — Mockup Spec (v0.1)

## Goal
A mobile-first website recipe book for Grammy (an older reader). Warm, homey, very legible. This is a clickable mockup: one self-contained `index.html` with no build step and no network dependencies. Later it becomes a GitHub repo backed by Supabase.

## Look and feel
- Palette: muted brick red (about #9B3D3A, hover/dark #7E2F2D), soft red tint (#F3E3E0), warm cream/white page (#FBF7F2), white cards, warm brown-gray text (#3A2E2A). Contrast must meet WCAG AA (body text 7:1 preferred).
- Homey: serif headings (Georgia / "Iowan Old Style" / system serif), soft rounded corners (16–20px), gentle shadows, a subtle gingham/check pattern or stitched border in the header, small hand-drawn feel touches (a heart or wheat sprig glyph). No stock-photo network loads.
- Legibility: base font 20px, body line-height 1.6, headings 28–36px, tap targets at least 56px tall. Text size toggle (A / A+ / A++) in the header, remembered per device.
- Mobile-first (390px width), still looks good up to tablet/desktop (max content width ~900px).

## Screens
1. **Home** — title "Grammy's Recipe Book" with a warm subtitle. 8 large category buttons, 2 per row on phones: Breakfast, Lunch, Dinner, Appetizers, Dessert, Drinks, Salads, Soups. Each has a big emoji/icon, the name, and a recipe count.
2. **Category** — back button ("← Home"), category title, grid of recipe tiles (2 per row on phones under 600px, 3 per row on wider screens). Each tile: square image (uploaded photo, or a warm placeholder with the category emoji) and the recipe name in large text. A large "+ Add a Recipe" tile at the end.
3. **Recipe** — back button to the category. Large dish photo at top. Recipe name, short note ("From Grammy's kitchen", servings, time). Then:
   - **Grammy's Recipe Card**: a thumbnail of the uploaded card image; tap to open full-screen with pinch-zoom (native image in a full-screen overlay). If none, a dashed "Add a photo of the recipe card" button.
   - **Ingredients** with large checkboxes for shopping; checked items get a strikethrough. A "Clear checks" button. Checks persist per recipe.
   - **Instructions** as large numbered steps.
   - **Edit** button (big, clear) toggling edit mode: name, servings, time, note, ingredients (add/remove rows), steps (add/remove/reorder up/down), change dish photo, change recipe card photo, move to another category, delete recipe (with a confirm step inside the page, not a browser `confirm()` dialog). Big "Save" and "Cancel" buttons.
4. **Add Recipe** — same as edit mode on a new blank recipe in the current category.

## Images
- Two uploads per recipe: dish photo (shown on the tile and at the top of the recipe) and recipe card photo.
- Use `<input type="file" accept="image/*">` (phone camera or library). Downscale in a canvas to max 1200px longest side, JPEG ~0.8, store as a data URL.

## Data
- Store everything in `localStorage` under one key, wrapped in try/catch; if storage fails, keep it in memory and show a gentle one-line note.
- Data shape (mirrors the future Supabase tables): `recipes: [{id, category, name, servings, time, note, dishImage, cardImage, ingredients:[{id,text,checked}], steps:[{id,text}], updatedAt}]`.
- Seed with template recipes (2–3 per category, real-sounding family recipes, e.g. Buttermilk Pancakes, Sunday Pot Roast, Chicken Noodle Soup, Apple Pie, Sweet Tea, Deviled Eggs, Ambrosia Salad). A "Reset to sample recipes" link at the bottom of Home.

## Navigation
- Hash routing (`#/`, `#/c/dessert`, `#/r/<id>`) so phone back button works.
- Scroll to top on screen change.

## Quality bar
- No console errors. Works in mobile Safari and Chrome. Escape all user text (no innerHTML of raw user input). Focus styles visible. Images have alt text. Buttons are real `<button>` elements.

## T3 — Paste a recipe (added 2026-12-06)
Goal: Grammy photographs a card, asks ChatGPT (or any AI) to write it out as text, copies that text, and pastes it into the book. No API costs.

- On the Add Recipe screen (and Edit), a big button at the top: "📋 Paste a recipe". It opens a panel with a large textarea (at least 8 rows, 20px+ text), the hint "Paste the recipe text here", and a big "Fill in the recipe" button plus "Cancel".
- Parser (pure function `parseRecipeText(text)`, no network):
  - Normalise: strip markdown (#, **, __, backticks), trim lines, drop empty lines when splitting sections.
  - Headings, case-insensitive, optional trailing colon, may appear as "## Ingredients" or "**Ingredients:**": Ingredients / What you need → ingredients; Instructions / Directions / Steps / Method / Preparation → steps; Notes / Tips → note.
  - Name: a "Name:"/"Title:"/"Recipe:" line if present, otherwise the first line before any heading.
  - "Serves/Servings/Yield/Makes: X" → servings; "Time/Total time/Prep time/Cook time: X" → time (combine prep + cook as "Prep 15 min, Cook 30 min" if both).
  - Ingredient lines: strip leading bullets (- * • ▢ ☐ ·) and checkbox marks. Keep quantities.
  - Step lines: strip leading "1.", "1)", "Step 1:", bullets. A line that doesn't start a new number and follows a step continues that step.
  - Fallback: if no Ingredients/Instructions headings, treat lines that start with a quantity (digit, fraction ½ ¼ ¾ ⅓ ⅔ ⅛, "a ", "one ") or bullets as ingredients and the rest (after the name) as steps.
  - Never throws; returns {name, servings, time, note, ingredients[], steps[]}.
- "Fill in the recipe" puts the parsed values into the edit form (replacing empty fields; if the form already has ingredients/steps, ask in-page: "Replace what's there?" Yes / No, keep both → append). The panel closes, a toast says "Filled in! Check it over, then tap Save." Nothing is saved until Save. If the parser finds nothing useful, show a gentle message in the panel.
- Help (changed 2026-12-06 per TJ): no visible prompt text. One large "✨ Copy message for ChatGPT" button with a one-line caption; tap copies the prompt below and the button shows "✓ Copied!" for ~3s. Clipboard fallback: hidden textarea + execCommand; only if both fail, offer "Show the message". Prompt:

  Please read the recipe card in this photo and write it out as plain text in exactly this format, with nothing else:
  Recipe name
  Serves: (number)
  Time: (how long)
  Ingredients:
  - one ingredient per line
  Instructions:
  1. one step per line
  Notes: (anything else written on the card)
- Test the parser on: the exact prompt format; a markdown-heavy ChatGPT answer (## headings, **bold**, bullets); "Directions" instead of "Instructions"; no headings at all; a recipe with Prep and Cook time; Windows line endings; empty/garbage input.

## T4 — Search on Home (added 2026-12-06)
- A large search box at the top of the Home page, above the category buttons: magnifying-glass icon, placeholder "Search recipes…", 60px+ tall, 20px+ text, a big clear (×) button when it has text.
- As she types (debounced ~150ms), the category grid is replaced by matching recipe tiles (same tile design, 2 per row on phones), with a line like "3 recipes found". Each tile shows its category name small under the recipe name.
- Matches recipe name first, then ingredients, case- and accent-insensitive, ignoring extra spaces; name matches listed before ingredient-only matches.
- No matches: a gentle message "No recipes found for “x”" with a "Clear search" button.
- Clearing the box restores the categories. The search text survives going into a recipe and pressing back (keep it in history.state or a module variable), but is cleared on fresh load.
- Keep it calm and uncluttered; no favorites, no filters.

## T5 — Add to Home Screen helper (added 2026-12-06)
Goal: Grammy gets a "Grammy's Recipe Book" icon on her phone without knowing how.
- Home page, below the categories (above "Reset to sample recipes"): a small, warm, tasteful button "📲 Put this book on your phone's home screen". Not loud; it shouldn't compete with the categories.
- Hidden when already running as an installed app (`matchMedia('(display-mode: standalone)')` or `navigator.standalone`), and a small "×  Don't show again" remembers dismissal.
- Android/Chrome: if a `beforeinstallprompt` event was captured, tapping the button calls `prompt()`. (Only works once hosted with a manifest — Phase 2.)
- Otherwise (iPhone/iPad, or no prompt available): open a calm in-page bottom sheet with 3 big illustrated steps for the detected platform:
  - iPhone/iPad Safari: 1) Tap the Share button (draw the square-with-up-arrow icon inline in SVG) at the bottom of the screen. 2) Scroll down and tap "Add to Home Screen". 3) Tap "Add" in the top corner.
  - Android Chrome: 1) Tap the ⋮ menu at the top right. 2) Tap "Add to Home screen" (or "Install app"). 3) Tap "Add".
  - Unknown: show both, iPhone first.
  - iPhone in a non-Safari browser: a gentle note to open the page in Safari first.
  A big "Got it" button closes the sheet; Esc and back also close it.
- Head: add `<meta name="apple-mobile-web-app-title" content="Grammy's Recipes">`, `apple-mobile-web-app-capable`, theme-color #9B3D3A, and an inline SVG data-URI apple-touch-icon/favicon (red heart on cream). The real manifest + PNG icons come in Phase 2 hosting.

## T6 — Scale the recipe (added 2026-12-06)
- On the recipe page, beside the "Ingredients" heading (wrapping below it on narrow screens), a picker with 4 choices: ½ · 1 · 2 · 3 (labelled "Half", "Regular", "Double", "Triple" for screen readers). Use a big segmented control (one tap, all choices visible, 56px tall) rather than a native select — easier for Grammy. Selected choice filled brick red.
- Display-only: stored recipe data never changes. Resets to Regular each time a recipe is opened. Check marks stay keyed to ingredient ids and keep working.
- When not Regular, a small line under the heading: "Amounts doubled" / "tripled" / "halved", and the Serves chip updates if it starts with a number ("Serves 8" → "Serves 16"; "4 (about 12 pancakes)" → "8 (about 24 pancakes)" is fine to scale only the first number).
- Pure function `scaleIngredient(text, factor)`, tested in node first:
  - Scales the leading quantity only: integers, decimals, "1/2", unicode fractions (½ ⅓ ⅔ ¼ ¾ ⅛ ⅜ ⅝ ⅞), mixed numbers ("1 1/2", "1½"), and ranges ("6 to 7", "2-3", "2–3" → scale both ends).
  - Output as friendly kitchen fractions using unicode glyphs, rounded to the nearest ⅛ or ⅓/⅔ (whichever is closer); whole numbers stay whole ("3/4 × 2" → "1½", "1/3 × 3" → "1", "1 × ½" → "½").
  - Lines with no leading quantity ("Salt to taste", "Pastry for a double-crust pie", sub-headings ending ":") stay unchanged.
  - Never throws.
- 360px / A++ layout must not overflow.

## T7 — TJ's edits round (2026-12-06 afternoon)
1. Text size: fixed at the old A+ size (23px base). Remove the A / A+ / A++ toggle and its saved setting.
2. Rename everywhere to "Grammy's Recipes" (header, home title, <title>, apple-mobile-web-app-title, alt texts).
3. Remove "Reset to sample recipes" (and its confirm UI).
4. Home category buttons: remove the shadow and the tinted top band; flat white cards with a thin warm border (#E8D9D3) are fine.
5. Bottom navigation bar, always visible on every screen (fixed, safe-area padding with env(safe-area-inset-bottom), viewport-fit=cover): three big items with icon + label: Search (magnifier) · Home (house) · New Recipe (+). Active item in brick red. 64px+ tall, icons drawn in inline SVG. Page content gets bottom padding so nothing hides under the bar. Hide the bar while the edit form's sticky Save/Cancel bar is showing (or stack them cleanly — no overlap).
   - Search opens a dedicated Search screen (#/search) with the big search box autofocused and results as before. Remove the search box from Home.
   - Home goes to the home page.
   - New Recipe opens Add Recipe. Category is the first field, a big required dropdown ("Choose a category"); if opened while viewing a category or recipe, preselect that category.
6. App icon: home-screen title "Recipes". Make real PNG icons (180x180 apple-touch-icon, 192 and 512 for a manifest.webmanifest, plus favicon): a warm cookbook/recipe-card glyph with a small heart, white on brick red #9B3D3A, rounded feel. Generate them with Python (PIL) into the repo folder. Add manifest.webmanifest (name "Grammy's Recipes", short_name "Recipes", display standalone, theme/background colors, start_url "./").
7. Remove the "+ Add a Recipe" tile from category screens.
8. Remove the subtitle text (and the heart divider under it) on Home; keep just the title and categories.
9. Remove the "Grammy's Recipe Card" section from the recipe page and the card photo fields from the edit form, plus the card viewer route. Leave stored cardImage data untouched (ignored).
10. Remove the Add to Home Screen button, sheet and its route.
11. Drinks category icon: 🍸.
Keep everything else (paste a recipe, scaling, checkboxes, edit, photos for the dish) working. Delete now-dead code and tests for removed features.

## T8 — Connect to Supabase + family PIN + undo (after T7)
- Supabase: URL https://tdqscaladbalfpuesrku.supabase.co, publishable key sb_publishable_eau4j-xCDbrDK6dHE1ZsLw_2DJCQpJo. supabase-js v2 UMD pinned from cdn.jsdelivr.net. Table `recipes` (see supabase/schema.sql), bucket `photos` (public). Dish photos upload to storage (downscaled JPEG), store the public URL in dish_image.
- Reading is open; adding, editing, deleting need the family PIN. Tapping New Recipe / Edit / Delete when locked shows a calm "Enter the family PIN" sheet with a big 6-digit keypad (no keyboard). Under the hood: signInWithPassword(family email, PIN). Stay unlocked on that device (persisted session). Wrong PIN: gentle shake + "That PIN didn't work". Small "Lock" option at the bottom of Home when unlocked.
- Undo safety: delete is a soft delete (deleted_at). A "Recently deleted" link at the bottom of Home (only when unlocked) lists deleted recipes with big Restore buttons; items older than 30 days can be removed by Claude on request. Also a `recipe_history` table (trigger) keeps every previous version, so Claude can restore any past edit.
- Loading: show cached recipes from localStorage instantly, then refresh from Supabase. Offline/failed save: keep the draft and say "Couldn't save — check your internet and try again" (never lose her typing).
- Shopping checkmarks stay per-device in localStorage.
- `<meta name="robots" content="noindex">` so the book doesn't show up in Google.
- Seed: import the current sample recipes into Supabase once (Claude will do this; TJ can ask to clear them).

## T9 — AI card reader (after T8)
- In New Recipe (top, next to Paste a recipe): big "📷 Read a recipe card" button → take or choose a photo → "Reading Grammy's card…" with a gentle progress state → fills the form (same review-then-Save flow as paste).
- Supabase Edge Function `read-card` (Deno): requires a signed-in user (family PIN), accepts a downscaled JPEG (max ~1600px), calls the Anthropic Messages API with a vision model and the ANTHROPIC_API_KEY secret (never in the website), asks for strict JSON {name, servings, time, note, ingredients[], steps[]}, validates it, returns it. Reasonable limits: 5 MB max, 30 per hour per user.
- Errors: friendly message + "Try again" + fall back to Paste.
