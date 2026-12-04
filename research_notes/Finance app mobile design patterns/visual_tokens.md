# Visual design tokens of clean, elegant finance apps (2024-2026), mapped to Flutter Material 3

Source-quality note: Wise (wise.design), Material 3 (m3.material.io) and the Apple HIG pages render with JavaScript, so direct fetches came back empty. Most per-brand hex and type values below come from community-reconstructed "DESIGN.md" token files (shadcn.io, webdesignhot.com, refero, a published Wise-inspired design.md) or from third-party teardowns. Each is labeled. **Treat any hex marked "community-extracted" as approximate.** Official confirmations are rare and called out.

## 1. Palettes: neutrals, accent strategy, income/spend coloring, what they avoid

### Takeaway
Leading finance apps use a **near-neutral canvas** (warm/tinted off-white or tinted near-black, never pure #000 or #FFF on large surfaces in the premium tier), **one brand accent used sparingly** (CTAs, a single hero element), and a **separate semantic set** for income (green), spend/error (red) and warning (yellow/amber). Spend is often shown in neutral text rather than red, with only income colored green (inferred from common practice, see Inferences). Revolut and Wise both treat the accent as scarce, and Revolut's "brand colour" is effectively near-black.

### Cited Findings
**Wise (community-extracted from wise.com; Wise's own design system is at wise.design but could not be fetched)**
- Near Black `#0e0f0c` (primary text), Wise Green `#9fe870` (primary CTA, brand accent), Dark Green `#163300` (text on green buttons), Light Mint `#e2f6d5` (soft surface/badge), Pastel Green `#cdffad` (hover) — [Wise-inspired design.md](https://cdn.jsdelivr.net/npm/oh-my-opencode@4.18.2/dist/skills/frontend/references/design/wise.md)
- Semantic: Positive `#054d28`, Danger `#d03238`, Warning `#ffd11a`, Info tint `rgba(56,200,255,0.10)`. Neutrals: `#454745` (secondary text/borders), `#868685` (muted text), `#e8ebe6` (light sage surface) — [same](https://cdn.jsdelivr.net/npm/oh-my-opencode@4.18.2/dist/skills/frontend/references/design/wise.md)
- Rules: don't use Wise Green as a large background surface, use Dark Green (not white) text on bright green, and don't use brand green for destructive actions — [same](https://cdn.jsdelivr.net/npm/oh-my-opencode@4.18.2/dist/skills/frontend/references/design/wise.md); [search summary of oppadu/shadcn Wise pages](https://www.shadcn.io/design/wise)
- Sources disagree on the canvas: `#fffbf5` vs `#e8ebe6` — [refero Wise](https://styles.refero.design/style/367c0c6e-73a7-441c-a8ff-91d139ac60dc); [shadcn Wise](https://www.shadcn.io/design/wise)
- Official: Wise publishes `@transferwise/neptune-tokens` (colours, radii, sizes) and has a separate "personal" theme. Text token example: `--color-text-primary` — [npm neptune-tokens](https://npmjs.com/package/@transferwise/neptune-tokens); [socket.dev](https://socket.dev/npm/package/@transferwise/neptune-tokens)

**Monzo**
- Official (Oct 17, 2022 brand refresh): primaries are **hot coral** (signature), **deep navy** and a **blue-toned off-white**. Secondaries are orange, pink, yellow-green, teal, blue and khaki. No hex values are published. Applying the brand to the app was listed as future work — [Monzo blog](https://monzo.com/blog/weve-had-a-little-makeover)
- Community-extracted hex: coral `#ff4f40` (Mobbin gives `#FF4B44`), navy `#091723`, teal `#016B83`, mint surface `#f2f8f3`. Shadows are navy-tinted, not black. On the site, coral is held back for the card and a few tiles — [Mobbin Monzo](https://mobbin.com/colors/brand/monzo-bank-limited); [shadcn Monzo](https://www.shadcn.io/design/monzo); [webdesignhot Monzo](https://www.webdesignhot.com/design.md/monzo/)
- Monzo's Android design system moved away from Material Design toward custom Compose components — [Android Developers story](https://developer.android.com/stories/apps/monzo-compose)

**Revolut (community-extracted, explicitly unofficial)**
- Accent cobalt `#494fdf`, used sparingly. Near-black `#191c1f` acts as the structural "brand colour". Primary CTA is a white pill on black. The style is flat: "Don't use shadows" — [shadcn Revolut](https://www.shadcn.io/design/revolut); [webdesignhot Revolut](https://www.webdesignhot.com/design.md/revolut/); [galyarder design-md-revolut](https://galyarderlabs.github.io/galyarder-framework/design/design-md-revolut/)

**Copilot Money (Apple Design Award finalist 2024; values from a third-party teardown)**
- Dark canvas `#000814` (navy-black, never `#000000`), card `#001533`, elevated `#00204D`, recessed `#010D1E`. Light mode: bg `#F9FAFC`, surface `#F6F7F9` — [Blake Crosley teardown](https://blakecrosley.com/guides/design/copilot-money)
- Text: primary `rgba(255,255,255,0.9)`, secondary `#7F8BA4`, muted `#597CAA` — [same](https://blakecrosley.com/guides/design/copilot-money)
- Accent `#1C6CFF`. **Income `#00CC4B`, spending `#FF4433`**, warning/pending `#FECE4C` — [same](https://blakecrosley.com/guides/design/copilot-money)
- Copilot describes its UI as "polished and deliberately calm". It is native UIKit with Swift Charts for cash flow — [Copilot FAQ](https://www.copilot.money/faq); [Apple Developer article](https://developer.apple.com/articles/copilot-money)

**Cash App (community sources, conflicting)**
- Green is given as `#00d54b`, `#00e013` or `#00D632` depending on the source. There is no official hex. Cash App uses proprietary CashMarket and Cash Sans (introduced early 2025) — [webdesignhot Cash App](https://www.webdesignhot.com/design.md/cash-app/); [shadcn Cash App](https://www.shadcn.io/design/cashapp); [brandpalettes](https://brandpalettes.com/cash-app-colors/); [Cash App brand assets](https://developers.cash.app/docs/merchant/marketing/brand-assets)

**Apple (HIG)**
- Use semantic system colors, which adapt to light and dark automatically. Custom colors need both variants. Backgrounds come as systemBackground, secondarySystemBackground and tertiarySystemBackground (plus grouped variants). Dark mode has **base and elevated** background sets to convey depth — [HIG Color](https://developer.apple.com/design/human-interface-guidelines/color); [HIG Dark Mode](https://developer.apple.com/design/human-interface-guidelines/dark-mode)
- Dark systemBackground is reported as `#000000` (forum and WWDC). `#1C1C1E` for secondarySystemBackground is widely cited but not confirmed in Apple docs — [Apple forums](https://developer.apple.com/forums/thread/649770); [WWDC19 808](https://developer.apple.com/videos/play/wwdc2019/808/)

### Inferences
- Common pattern: **one accent, used rarely**, plus a neutral ramp of 3 to 4 text tones (primary ~90-100%, secondary ~60%, muted ~40%) and 3 to 4 surface tones.
- Income/spend coloring: Copilot colors both (green/red). Many bank apps (Monzo, Wise) show debits in default text color and only credits in green with a "+" prefix (inferred from app screenshots and common practice; not sourced here). For an expense tracker where most rows are spend, painting every debit red reads alarming. Recommended: **debits in onSurface with no sign or a "−", credits in a muted green with "+"**, and red only for over-budget or error states.
- Avoid: pure-black large surfaces in light-themed brands, saturated accent fills on large areas, multiple competing accents, rainbow category colors at full saturation (use tinted chips instead).
- For the target app, the bank logos (CBE purple/gold, telebirr blue/green, Dashen blue, Awash orange/blue) are already colorful, so the UI accent should be a single restrained hue (e.g. a deep teal/green or ink-blue seed) and logos should sit inside neutral 40dp circular or rounded tiles.

### Gaps
- Official hex for Monzo, Revolut, Cash App, YNAB and Apple Card could not be obtained. No YNAB or Apple Card token data was found in this pass.
- Wise's official wise.design colour/typography pages could not be fetched because they are JS-rendered.

## 2. Typography: typefaces, type scale, hero balances, numerals

### Takeaway
Finance apps pair a **custom or geometric display face** (Wise Sans, Aeonik Pro, Monzo Sans/Oldschool Grotesk, Cash Sans) with **Inter or the system font** for UI and body text. Amounts use **tabular figures**, tight negative tracking at large sizes, and semibold/bold weights. For Flutter, Inter (or Roboto Flex) with `FontFeature.tabularFigures()` is the practical equivalent.

### Cited Findings
- Wise: display is Wise Sans 900 with line-height 0.85. UI/body is Inter (default 600 for UI emphasis). Body 18/1.44 with +0.18px tracking. Card title Inter 26/600, lh 1.23, −0.39px. Caption 14. Small 12. `calt` is on everywhere — [Wise-inspired design.md](https://cdn.jsdelivr.net/npm/oh-my-opencode@4.18.2/dist/skills/frontend/references/design/wise.md)
- Revolut: Aeonik Pro 500 for display with negative tracking and line-height ~1.0 at hero sizes. Inter for body (community-extracted) — [shadcn Revolut](https://www.shadcn.io/design/revolut); [webdesignhot Revolut](https://www.webdesignhot.com/design.md/revolut/)
- Monzo: Oldschool Grotesk (hero) and Monzo Sans (functional, a custom cut of Universal Sans), per the official 2022 refresh — [Monzo blog](https://monzo.com/blog/weve-had-a-little-makeover)
- Copilot: display 112px semibold, letter-spacing −2.24px (−2%), line-height 0.9 — [Blake Crosley](https://blakecrosley.com/guides/design/copilot-money)
- Fintech numerals guidance: use **tabular (monospaced) figures** in lists and live values. Right-align integers and align decimals. Put currency codes **after** the value. Body text 12–16px. Add +1–2% tracking at ≤10px and slight negative tracking on very large numerals. Line spacing ~120–145% — [Smashing Magazine, fintech typefaces pt 2 (2023)](https://www.smashingmagazine.com/2023/10/choose-typefaces-fintech-products-best-practices-guide-part2/)
- Tabular numerals make digits equal width, but currency symbols and letters keep normal widths — [Shopify number component](https://shopify.dev/docs/api/app-home/v2.0-rc/web-components/typography-and-content/number)
- Inter and IBM Plex Sans are named as strong fintech choices for their tabular figures — [Smashing pt 1](https://www.smashingmagazine.com/2023/10/choose-typefaces-fintech-products-guide-part1/); [fontalternatives](https://fontalternatives.com/best-fonts-for/fintech/)
- M3 default scale (Roboto): displayLarge 57/64, headlineMedium 28/36 (headlines suit "short, important text or numerals"), titleMedium 16/24 Medium — [Compose M3 Typography](https://developer.android.com/reference/kotlin/androidx/compose/material3/Typography)

### Inferences
- Suggested hero-balance style for a phone: 36–44sp, w600–700, letter-spacing −0.5 to −1.0, height 1.1, tabular figures. Render the currency code ("ETB" or "Br") at ~40–50% size in onSurfaceVariant, and decimals at ~60% size or in a lighter color. This is a widespread banking-app pattern but **not sourced** here. Smashing says codes go after the value, but Ethiopian bank SMS uses the "ETB 1,234.56" prefix, so a prefix in small caps is acceptable.
- List amounts: bodyLarge/titleMedium 16sp w600 tabular, right-aligned. Secondary meta (time, account) bodySmall 12sp onSurfaceVariant.
- Flutter mapping: `TextTheme` built from `GoogleFonts.interTextTheme()` (or bundled Inter) with overrides: displaySmall for hero balance (36), headlineSmall for section totals (24), titleMedium for list amounts, labelSmall at +0.5 tracking for overlines. Add `fontFeatures: [FontFeature.tabularFigures()]` to numeric styles only.

### Gaps
- No official source for de-emphasized decimals or currency-symbol scaling in Monzo, Revolut or Wise. YNAB and Apple Card type specs were not found.
- Exact M3 letter-spacing tokens were not retrieved in this pass.

## 3. Spacing grid, margins, radii, elevation (shadow vs tonal vs hairline)

### Takeaway
Premium finance UIs are **flat**: no heavy drop shadows. Hierarchy comes from **tonal surface steps** or **1px low-alpha hairline rings**. Spacing follows an **8pt base** (with 4pt half-steps). Radii are generous: pills for buttons, 16–24 for cards, 28 for sheets.

### Cited Findings
- Wise: 8px base. Radii are 10 (inputs), 16 (small cards/buttons), 20 (medium cards), 30 (feature cards), 9999 (all buttons). Elevation is flat, with card borders as a ring `rgba(14,15,12,0.12) 0 0 0 1px`. "Don't use traditional drop shadows" — [Wise-inspired design.md](https://cdn.jsdelivr.net/npm/oh-my-opencode@4.18.2/dist/skills/frontend/references/design/wise.md)
- Revolut: all buttons are pills (9999px) and the design is flat with no shadows — [shadcn Revolut](https://www.shadcn.io/design/revolut)
- Copilot: surface hierarchy comes only from background tints (#000814 → #001533 → #00204D) — [Blake Crosley](https://blakecrosley.com/guides/design/copilot-money)
- Monzo: navy-tinted shadows rather than black (community-extracted) — [shadcn Monzo](https://www.shadcn.io/design/monzo)
- Thin solid lines and borders. Make horizontal spacing tighter than vertical spacing between rows so rows read as units — [Smashing pt 2](https://www.smashingmagazine.com/2023/10/choose-typefaces-fintech-products-best-practices-guide-part2/)
- Flutter/M3: `outlineVariant` is the role for decorative boundaries such as dividers, where 3:1 contrast is not required. Use the surfaceContainerLowest…Highest roles for areas of increasing emphasis — [Flutter ColorScheme API](https://api.flutter.dev/flutter/material/ColorScheme-class.html)

### Inferences
- M3 shape scale (from the M3 spec, standard values; the page was not fetchable): extra-small 4, small 8, medium 12, large 16, extra-large 28, full = stadium. Flutter M3 defaults: Card 12, Chip 8, Dialog 28, BottomSheet top 28, FilledButton stadium with 40dp height, NavigationBar 80dp. These are reliable framework defaults but not re-verified in this pass.
- Recommended for the target app: screen margin 16dp (20 on hero), gaps between cards 12, list row height 64–72 with a 40dp leading logo, card radius 16–20, chips 8 or stadium, buttons stadium at 48–52dp for primary actions, sheets 28. Use `CardTheme(elevation: 0, color: surfaceContainerLow)` in light mode with an optional `BorderSide(color: outlineVariant.withOpacity(.5), width: 1)`. Set `AppBarTheme(scrolledUnderElevation: 0, surfaceTintColor: Colors.transparent)` and `NavigationBarTheme(elevation: 0)`. Replace dividers with whitespace or a 0.5–1px outlineVariant line inset 72dp past the logo.

### Gaps
- No primary-source spacing or radius values were found for Monzo, Revolut, YNAB, Cash App or Apple Wallet.

## 4. Dark mode: surfaces, accent and status shifts

### Takeaway
Premium dark modes avoid flat pure black for content surfaces. They use a **tinted near-black canvas** (navy or neutral) with **lighter elevated surfaces** to show depth, ~90% white primary text, and **desaturated or lightened accent and status colors**. Apple's HIG explicitly uses base and elevated background sets.

### Cited Findings
- Copilot dark: canvas `#000814`, card `#001533`, elevated `#00204D`, text 90% white, income `#00CC4B`, spend `#FF4433` — [Blake Crosley](https://blakecrosley.com/guides/design/copilot-money)
- Apple: base and elevated background sets enhance depth when dark interfaces layer. Use semantic colors — [HIG Dark Mode](https://developer.apple.com/design/human-interface-guidelines/dark-mode)
- Revolut alternates black and white canvases, with a near-black `#191c1f` structural color — [shadcn Revolut](https://www.shadcn.io/design/revolut)
- Flutter `ColorScheme.fromSeed` defaults to `DynamicSchemeVariant.tonalSpot` with contrastLevel 0. `surfaceDim` and `surfaceBright` are always the darkest and lightest colors in either theme. `background`, `onBackground` and `surfaceVariant` are deprecated in favor of surface and surfaceContainerHighest — [Flutter ColorScheme API](https://api.flutter.dev/flutter/material/ColorScheme-class.html)

### Inferences
- Build both themes from one seed: `ColorScheme.fromSeed(seedColor: X, brightness: dark, dynamicSchemeVariant: DynamicSchemeVariant.fidelity or .tonalSpot)`. For a calmer, more neutral look, `.neutral` or `.tonalSpot` keeps surfaces near-grey.
- Hand-tune dark surfaces: surface ≈ `#0F1115`–`#121418`, surfaceContainerLow ≈ `#171A1F`, surfaceContainer ≈ `#1C1F24`, surfaceContainerHigh ≈ `#23272D` (inferred, modeled on Copilot and Apple's elevated approach).
- Income green in dark mode should be lighter and less saturated (e.g. light `#1B7F4B` → dark `#5DD39E`). Spend/error red: light `#C62828` → dark `#FF8A80`. Keep the accent's tone ≥ 80 on dark (M3 tonal palettes do this automatically). These are inferred values.
- Bank logos on dark: place them on a light circular plate or a surfaceContainerHigh tile so the CBE and Awash marks keep contrast.

### Gaps
- No official dark-mode token data for Monzo, Wise, Revolut, YNAB or Cash App.

## 5. Do/Don't list for a clean, elegant finance look

### Takeaway
Restraint is the common thread. Use one accent, neutral surfaces, flat or tonal depth, big but quiet numerals, and color reserved for meaning.

### Cited Findings
- Accent scarcity: Revolut reserves cobalt for few elements, Monzo holds coral back to the card and a few tiles, and Wise forbids Wise Green as a large background — [shadcn Revolut](https://www.shadcn.io/design/revolut); [shadcn Monzo](https://www.shadcn.io/design/monzo); [Wise design.md](https://cdn.jsdelivr.net/npm/oh-my-opencode@4.18.2/dist/skills/frontend/references/design/wise.md)
- No traditional drop shadows; use rings or tints — [Wise design.md](https://cdn.jsdelivr.net/npm/oh-my-opencode@4.18.2/dist/skills/frontend/references/design/wise.md); [Revolut](https://www.shadcn.io/design/revolut); [Copilot teardown](https://blakecrosley.com/guides/design/copilot-money)
- Never pure black (Copilot) — [Blake Crosley](https://blakecrosley.com/guides/design/copilot-money)
- Tabular figures, aligned decimals, thin solid borders, no zebra stripes unless needed — [Smashing pt 2](https://www.smashingmagazine.com/2023/10/choose-typefaces-fintech-products-best-practices-guide-part2/)
- "Deliberately calm", data front and center — [Copilot FAQ](https://www.copilot.money/faq)

### Inferences (practical checklist for the Flutter app)
**Do**
- Use one seed and accent. Use the accent only for the primary button, the selected nav item, and one chart series.
- Use green only for credits/income and red only for errors or over-budget. Debits go in onSurface with a "−" sign.
- Use 8dp rhythm with 16dp margins, and generous top padding (24–32) around the hero balance.
- Use tabular Inter for all amounts. Shrink the currency code and decimals. Use negative tracking above 28sp.
- Make cards flat (elevation 0) on tonal surfaceContainerLow, or with a 1px outlineVariant ring.
- Use stadium buttons, radius 16–20 for cards, and 28 for sheets.
- Make charts thin (2dp lines), with no gridlines or only a hairline baseline, and muted series except the highlighted one.

**Don't**
- Heavy gradients, glassmorphism, or multiple shadows.
- More than one saturated accent, or a full-saturation rainbow of category colors (use tones at ~15% alpha behind icons).
- Red on every expense row.
- Pure #000 or #FFF text-on-surface extremes in dark mode (use ~90% white).
- Default M3 surfaceTint on app bars and cards (it causes a purple cast). Set `surfaceTintColor: Colors.transparent`.
- Dividers on every row, or ALL-CAPS headings.

### Gaps
- No Dribbble/Behance shots with stated specs were reviewed in this pass. YNAB and Apple Card/Wallet tokens remain unresearched.
