# Restraint makes finance apps look expensive

The clean finance apps of 2025-2026 share one approach: **a near-neutral canvas, one accent used sparingly, flat or tonal depth instead of shadows, and color used only where it means something.** Wise, Revolut, Monzo and Copilot Money all follow it. For a Flutter Material 3 tracker of Ethiopian bank and wallet SMS, that translates into a short list of decisions. Build one `ColorScheme.fromSeed` from a single restrained ink-blue or teal seed. Set Inter with tabular figures for every amount. Make cards flat (elevation 0) on `surfaceContainerLow` with 16 dp radius. Use 72 dp transaction rows with 40 dp rounded-square bank logos. Show income in green with a "+" and spending in neutral `onSurface`. Make the Home balance the only display-size number, and put one persistent eye toggle in the app bar that blurs or masks every amount. In Reports, use a donut of at most 5 slices plus "Other", paired with a ranked list, and seven expense-only daily bars with today highlighted. Two caveats apply throughout. Official specs are scarce: most per-brand hex and type values come from community reconstructions or third-party teardowns, and Mobbin and m3.material.io could not be fetched. Many of the numbers below are therefore well-grounded recommendations rather than copied specs, and they are marked "(rec.)" where no source states them. The Ethiopian context adds three requirements the reference apps don't have: brightly branded logos (CBE, telebirr, Dashen, Awash), an "ETB" prefix that bank SMS already uses, and data that arrives through SMS parsing, not a live API.

## One accent, neutral surfaces, and color that carries meaning

The premium apps treat their brand color as scarce. Revolut's cobalt `#494fdf` appears on only a few elements, and its real structural color is near-black `#191c1f` ([shadcn Revolut](https://www.shadcn.io/design/revolut)). Monzo keeps its coral for the card and a few tiles ([shadcn Monzo](https://www.shadcn.io/design/monzo)). Wise's reconstructed rules forbid using Wise Green `#9fe870` as a large background or for destructive actions, and require dark-green `#163300` text on green buttons ([Wise-inspired design.md](https://cdn.jsdelivr.net/npm/oh-my-opencode@4.18.2/dist/skills/frontend/references/design/wise.md)). Copilot Money, an Apple Design Award finalist, never uses pure black: its dark canvas is navy-black `#000814`, and it builds depth from tinted steps (`#001533` card, `#00204D` elevated). It uses income `#00CC4B`, spending `#FF4433`, a single accent `#1C6CFF` and 90%-white primary text ([Blake Crosley teardown](https://blakecrosley.com/guides/design/copilot-money)).

This app needs more restraint than those brands, not less. The bank logos already bring purple, gold, blue, green and orange to the screen, so the UI accent should be **one quiet hue that differs from the income green**. Ink-blue is the safer choice, because a green accent would blur into "income". Feed it to Flutter's `ColorScheme.fromSeed`, which defaults to `DynamicSchemeVariant.tonalSpot` and produces matched light and dark surface roles (`surfaceContainerLowest…Highest`, with `surfaceDim` and `surfaceBright` at the extremes) ([Flutter ColorScheme API](https://api.flutter.dev/flutter/material/ColorScheme-class.html)). Copilot colors both income and spending. For an expense tracker where almost every row is a debit, that turns normal life into an alarm. Keep debits neutral and save red for errors and over-budget states.

| Token | Light | Dark | Basis |
|---|---|---|---|
| Seed / accent | `#2B4C7E` ink-blue (rec.) | M3 tone ≥80 of same hue (auto) | Accent scarcity: Revolut, Monzo, Wise |
| Canvas (`surface`) | `#F9FAFC` | `#0F1115`–`#121418` (rec.) | Copilot light bg; never pure `#000` |
| Card (`surfaceContainerLow`) | `#F6F7F9` | `#171A1F` (rec.) | Copilot surface; tonal steps |
| Elevated (`surfaceContainerHigh`) | M3 auto | `#23272D` (rec.) | Apple "base vs elevated" sets ([HIG Dark Mode](https://developer.apple.com/design/human-interface-guidelines/dark-mode)) |
| Primary text | `onSurface` | `rgba(255,255,255,0.9)` | Copilot |
| Secondary / muted text | `onSurfaceVariant` (~60%) / ~40% | `#7F8BA4`-like | Copilot, Wise neutral ramp |
| Income | `#1B7F4B` (rec.) | `#5DD39E` (rec.) | Lightened and desaturated for dark |
| Error / over-budget | `#C62828` (rec.) | `#FF8A80` (rec.) | Red for errors only |
| Warning / pending | `#FECE4C`-family | same, check contrast | Copilot |
| Needs review | `tertiary` or `primary` | same | Copilot's light-blue review dot ([changelog](https://copilot.money/changelog)) |

Design dark mode as its own palette rather than an inversion, since inverted palettes hurt data visualization first ([Chameleon, arXiv 2025](https://arxiv.org/html/2512.00516v2)). Place bank logos on a white or light plate in dark mode. Most logos include white padding and are designed for light backgrounds ([Mastercard display guidance](https://developer.mastercard.com/consumer-clarity/documentation/clarity-in-clearing/cic-display-clarity/)).

## Tabular Inter and a single hero number set the tone

The leaders pair a custom display face (Wise Sans, Aeonik Pro, Monzo Sans, Cash Sans) with Inter or the system font for UI text. Wise uses Inter at 600 for UI emphasis ([Wise-inspired design.md](https://cdn.jsdelivr.net/npm/oh-my-opencode@4.18.2/dist/skills/frontend/references/design/wise.md)). Copilot's hero numerals are semibold with −2% tracking and 0.9 line height ([Blake Crosley](https://blakecrosley.com/guides/design/copilot-money)). Smashing Magazine's fintech guide sets the numeral rules: **tabular figures in lists and live values**, right-aligned with decimals aligned, slight negative tracking on very large numerals, +1–2% tracking at 10 px and below, and line spacing of 120–145%. It names Inter as a strong choice for its tabular figures ([Smashing pt 2](https://www.smashingmagazine.com/2023/10/choose-typefaces-fintech-products-best-practices-guide-part2/); [Smashing pt 1](https://www.smashingmagazine.com/2023/10/choose-typefaces-fintech-products-guide-part1/)). Tabular figures equalize only the digits, so "ETB" and symbols keep their normal widths ([Shopify](https://shopify.dev/docs/api/app-home/v2.0-rc/web-components/typography-and-content/number)).

Smashing recommends putting currency codes after the value. Ethiopian bank SMS write "ETB 1,234.56", though, so a small prefix matches what users already read and is acceptable. Scaling down the currency code and decimals is a widespread banking pattern, but no fetched source documents it, so treat those sizes as recommendations.

| Role | Flutter style | Spec |
|---|---|---|
| Hero balance (Home only) | `displaySmall` override | 36–40 sp, w600–700, letter-spacing −0.5 to −1.0, height 1.1, `FontFeature.tabularFigures()` (rec.) |
| Currency code / decimals on hero | `titleMedium` | "ETB" at ~40–50% of hero size, decimals ~60% or `onSurfaceVariant` (rec.) |
| Section totals, donut center | `headlineSmall` / `titleLarge` | 24 / 22 sp, tabular |
| List amounts | `titleMedium` / `bodyLarge` | 16 sp w600, tabular, right-aligned |
| Row title | `bodyLarge` | 16 sp, 1 line, ellipsis |
| Row meta, freshness line | `bodySmall` / `bodyMedium` | 12–14 sp, `onSurfaceVariant` |
| Overlines | `labelSmall` | +0.5 letter-spacing, sentence case (no ALL CAPS) |

Apply tabular figures only to the numeric styles. Format full amounts as `ETB 2,150.00` in lists and tooltips and in compact form (`2K`, via `NumberFormat.compact()`) on chart axes.

## Flat cards, 8-point rhythm, and generous radii replace shadows

Flatness shows up in every source. Wise draws card edges with a 1 px ring (`rgba(14,15,12,0.12)`) and says "don't use traditional drop shadows". Revolut is flat with pill-shaped buttons. Copilot builds hierarchy purely from background tints ([Wise design.md](https://cdn.jsdelivr.net/npm/oh-my-opencode@4.18.2/dist/skills/frontend/references/design/wise.md); [shadcn Revolut](https://www.shadcn.io/design/revolut); [Blake Crosley](https://blakecrosley.com/guides/design/copilot-money)). Wise's radius ladder is 10 (inputs), 16 (small cards and buttons), 20 (medium cards), 30 (feature cards) and 9999 for every button, on an 8 px base. In Flutter, `outlineVariant` is the role for decorative boundaries such as dividers, where 3:1 contrast isn't required ([Flutter ColorScheme API](https://api.flutter.dev/flutter/material/ColorScheme-class.html)). The default M3 `surfaceTint` puts a colored cast on raised surfaces, so turn it off.

| Token | Value |
|---|---|
| Grid | 8 dp base, 4 dp half-steps |
| Screen margin | 16 dp (20 dp around the hero); 24–32 dp top padding above hero balance (rec.) |
| Gap between cards | 12 dp (rec.) |
| Radii | Chips 8 or stadium · cards 16 (up to 20) · inputs 10–12 · sheets/dialogs 28 · buttons stadium |
| Primary button | `FilledButton`, stadium, 48–52 dp tall (rec.) |
| Card theme | `CardTheme(elevation: 0, color: surfaceContainerLow)`, optional `BorderSide(outlineVariant @ 50%, 1)` |
| App bar | `scrolledUnderElevation: 0`, `surfaceTintColor: Colors.transparent` |
| Navigation bar | `elevation: 0` (overrides Flutter's default 3) |
| Dividers | None within groups; if needed, 0.5–1 px `outlineVariant` inset 72 dp |

## Home, account and transaction anatomy for SMS-fed data

Monzo puts accounts at the top of Home with activity directly below. Its 2023 redesign added "Edit layout" because customers wanted to control what they see, and its stated goal was keeping balances, card details and search one step away ([Monzo help](https://monzo.com/ie/help/using-monzo/help-home-screen); [Monzo blog](https://www.monzo.com/blog/how-we-built-the-new-home-screen)). Copilot's dashboard adds a "To Review" card for transactions that need attention ([Copilot changelog](https://copilot.money/changelog)). Combining these, this app's Home runs top to bottom:

1. A 64 dp app bar with a month label and an eye toggle.
2. The hero total. Below it, a "Last SMS synced 2 min ago" line. Freshness matters because the data is parsed, not live.
3. Two In/Out tiles, 72–80 dp tall, 12–16 dp radius, on `surfaceContainer`. In is green with "+"; Out is neutral.
4. A "Needs review (3)" card for SMS that failed to parse.
5. The account list.
6. Five recent rows and a "See all" link.

Keep these sections toggleable, as Monzo does. With only 2–4 accounts, **use a vertical list of account rows, not a carousel**, so every balance is visible without swiping. Each row has a 40 dp logo, the bank name, a masked number (`•••• 1234`, or `09•• ••• 123` for telebirr), a right-aligned balance and a small monthly in/out line. Use bank brand color only as an accent (a 4 dp stripe or a 10–12% tint), never as a full card fill. Four saturated brand gradients side by side would clash. If you want a card-shaped visual, the ISO card ratio of 1.586:1 gives about 328 × 207 dp on a 360 dp phone. All the account specs here are recommendations; no fetched source gave dimensions.

For transaction rows, the sources agree: show a recognizable name and a logo, and defer everything else to the detail screen ([Mastercard](https://developer.mastercard.com/consumer-clarity/documentation/clarity-in-clearing/cic-display-clarity/); [Logo.dev](https://www.logo.dev/docs/use-cases/transaction-logos); [Lollypop 2026](https://lollypop.design/blog/2026/june/banking-app-ui-design/?p=25134)). Mastercard prefers rounded-square logo frames over circles, which make logos look smaller. Logo.dev stresses designing for the missing-logo case. M3 two-line list rows are 72 dp with a 40 dp leading avatar ([egui-material3 list.rs](https://docs.rs/egui-material3/0.0.6/src/egui_material3/list.rs.html); [Compose ListItem](https://developer.android.com/reference/kotlin/androidx/compose/material/ListItem.composable)).

| Slot | Spec |
|---|---|
| Height / padding | 72 dp; 16 dp horizontal; 16 dp gap after the leading element |
| Leading | 40 dp rounded square (radius 10) on a white plate. Fallback: a monogram on a color derived from a hash of the name |
| Title | Parsed counterparty ("Transfer to Abebe K."), never the raw SMS reference |
| Subtitle | `CBE · Food · 14:32`, one line, `onSurfaceVariant` |
| Trailing | Amount, tabular. Income `+ETB 1,200.00` in green; expense `−ETB 450.00` in `onSurface`. Optional `bodySmall` balance-after line (bank SMS include the resulting balance) |
| Grouping | Sticky day headers ("Today", "Mon, 2 Dec"), 40–48 dp, `titleSmall`, optional daily net on the right |
| Review state | 8 dp dot or a tonal "Review" chip in `tertiary`, never red |
| Filtered views | Running total, e.g. "32 transactions · −ETB 14,200" (Copilot shows totals for any search or filter) |
| Loading | 72 dp skeleton rows, so the layout doesn't shift when data arrives |

For filtering, use a horizontal row of 32 dp M3 `FilterChip`s ("All · CBE · telebirr · Dashen · Awash") with 18 dp logo avatars and 8 dp gaps. Share the filter state across Transactions, Calendar and Reports. Use `SegmentedButton` only for 2–3 options, such as In/Out/All or Week/Month.

## Balance hiding should be one persistent, blur-based toggle with peek

The apps offer three kinds of control: gestures, an explicit toggle and press-to-peek. All of them blur rather than show asterisks. Revolut blurs balances when you shake or flip the phone ([Revolut help](https://help.revolut.com/en-NZ/help/profile-and-plan/security-and-personal-data/why-is-my-balance-blurry/)). N26's Discreet Mode blurs totals, transaction amounts and Spaces when you press the balance ([N26](https://n26.com/en-de/blog/discreet-mode)). bunq hides balances persistently and **reveals one while your finger swipes over it, re-hiding on release** ([bunq help](https://help.bunq.com/articles/how-can-i-hide-my-balance)). Monzo has no global hide, and its users keep asking for one, along with hiding contents in the app switcher ([Monzo community](https://community.monzo.com/t/account-balance-privacy-toggle/167382); [app switcher request](https://community.monzo.com/t/feature-request-app-switcher-should-hide-contents-of-monzo-account/31413)).

For this app: put an eye/eye-off `IconButton` (48 dp target) in the Home app bar and persist the choice in `shared_preferences`. Apply it to the hero, account balances, In/Out tiles, row amounts and Reports totals. Leave names and categories visible. Render hidden amounts either with `ImageFilter.blur(sigmaX: 8, sigmaY: 8)` or a fixed-length `ETB ••••••`. The fixed mask is safer, because a blur still hints at the number of digits. Add long-press to peek and set `FLAG_SECURE` for the recents screen. Shake-to-hide is optional and should be opt-in, since it is hard to discover and fires by accident.

## Reports: a donut that summarizes, a list that ranks, bars that whisper

Leading apps default to a month view, compare with **the same span of the previous period** (month-to-date against the same days of last month), and draw that comparison as a dotted line ([Copilot Cash Flow](https://help.copilot.money/en/articles/9682232-cash-flow-tab-overview); [Copilot Dashboard](https://help.copilot.money/en/articles/6045480-dashboard-tab)). Every analytics screen ends in a ranked, tappable list: YNAB's mobile Spending Breakdown is a "stack-ranked view of top categories" with percentages ([YNAB](https://www.ynab.com/whats-new/spending-breakdown-on-mobile)), and Revolut's breakdown switches between category and merchant ([Revolut help](https://help.revolut.com/en-AU/help/app-features/budgeting-and-analytics/how-can-i-see-a-spending-breakdown-by-category-or-merchant-or-country/)). The list matters because a 2024 study found **bar charts beat donuts for ranking, while donuts are as accurate for part-to-whole** ([Information Visualization 2024](https://journals.sagepub.com/doi/10.1177/14738716241259432)). Datawrapper defaults to **5 slices, largest first, with the rest grouped as "Other"** and the total in the center ([Datawrapper](https://www.datawrapper.de/docs/how-to-create-a-donut-chart)). Shipped apps keep income and spending in separate cards and show net as a number. Copilot's Cash Flow, for example, has separate Spending, Income and Net views ([Copilot Cash Flow](https://help.copilot.money/en/articles/9682232-cash-flow-tab-overview)). Exclude transfers between your own accounts from spending, as Revolut does ([Revolut analytics](https://help.revolut.com/help/accounts/budget-and-analytics/how-can-i-see-my-spending-and-income-analytics/)). For SMS data that means CBE-to-telebirr top-ups.

The fl_chart values below build on its defaults: pie `sectionsSpace` 2, `radius` 40, no center widget (so use a `Stack`); bar rod width 8 and fully rounded; tooltips that clip at the edges unless `fitInsideHorizontally` is set ([fl_chart pie](https://github.com/imaNNeo/fl_chart/blob/main/repo_files/documentations/pie_chart.md); [fl_chart bar](https://github.com/imaNNeo/fl_chart/blob/main/repo_files/documentations/bar_chart.md)).

| Element | Spec (fl_chart) |
|---|---|
| Header | `SegmentedButton` Week/Month, then `‹ Nov 2026 ›` with swipe; disable `›` on the current period |
| Summary | 3 tiles: Out / In / Net, plus "Avg/day ETB X · ↑12% vs last week" (arrow and sign, so meaning doesn't depend on color; hide the chip when the previous period is empty) |
| Donut | 180–200 dp box; `centerSpaceRadius` 60–64; section `radius` 22–28; `sectionsSpace: 2`; `startDegreeOffset: -90`; `showTitle: false`; selected slice +4–6 dp |
| Slices | Top 5 + "Other" in neutral `outline` grey; fold anything under 3–5% into Other; switch to a horizontal-bar list when there are more than 6 categories |
| Donut center | "Spent" in `labelMedium` above "ETB 12,430" in `headlineSmall`; changes to the category and % when a slice is selected |
| Ranked list | 10–12 dp color dot plus icon, name, tabular amount, %, optional 4 dp share bar; tap opens the category's transactions |
| Category colors | Fixed per category ID, stored on the model, never assigned by rank; light at tone ~40–50, dark at tone ~70–80; at least 3:1 against `surface` |
| Week bars | 7 expense-only bars, 20–28 dp wide, `BorderRadius.vertical(top: Radius.circular(6))`, `spaceAround`; today or the selected bar in `primary`, the rest `primary` at 35–45%; no bars for future days |
| Month bars | Widths 6–8 dp; x labels every 7th day (`interval: 7`) |
| Axes / grid | `FlBorderData(show: false)`, `drawVerticalLine: false`, 1 px `outlineVariant` at 50% dashed `[4,4]`; 0–3 compact y ticks; round `maxY` up to a nice number |
| Reference line | `HorizontalLine(y: avg, dashArray: [6,4], strokeWidth: 1, color: onSurfaceVariant)` labeled "avg" |
| Tooltip | `inverseSurface` background; "Tue 12 Nov · ETB 1,250"; `fitInsideHorizontally: true` |
| Motion | 250–300 ms, `Curves.easeOutCubic` |
| Accessibility | Wrap each chart in `Semantics(label: …)` (fl_chart canvases aren't read by TalkBack); 3:1 contrast for marks, 4.5:1 for text ([UK GSS](https://gss.civilservice.gov.uk/policy-store/data-visualisation-colours-in-charts/)) |

Keep salary credits out of the daily bars. One payday bar would dwarf a week of spending. Show income in the summary tiles, and use paired income/expense bars only at weekly-group granularity in a monthly "Cash flow" card.

## Navigation, empty states and the do/don't checklist

Flutter's M3 `NavigationBar` defaults to 80 dp height, a 64 × 32 stadium indicator in `secondaryContainer`, 24 dp icons, `labelMedium` labels that are always shown, and label scaling capped at 1.3× ([Flutter API](https://api.flutter.dev/flutter/material/NavigationBar/height.html); [navigation_bar.dart](https://codebrowser.dev/flutter/flutter/packages/flutter/lib/src/material/navigation_bar.dart.html)). Five tabs is the maximum. On a 360 dp phone each destination gets about 72 dp, so "Transactions" risks clipping at 1.3×. Use one-word labels: **Home · Activity · Calendar · Reports · SMS**. Use outlined icons when unselected and filled when selected (`home`, `receipt_long`, `calendar_month`, `bar_chart`, `sms`), and put a `Badge` on SMS for unparsed messages. Monzo puts its create action at the top right of Home rather than in a FAB ([Monzo help](https://monzo.com/ie/help/using-monzo/help-home-screen)). A mostly automatic tracker should do the same, with a manual-add FAB only on Activity, if anywhere.

Empty states should sit vertically centered: a 96–120 dp illustration, a `titleMedium` headline, at most two lines of `bodyMedium`, and one tonal button. Make the copy specific, such as "No transactions in December yet. New bank SMS will appear here automatically." For a filtered result with nothing in it, offer "Clear filters". Before the Android `READ_SMS` dialog, show a priming screen that names the banks, says messages stay on the device, and offers "Allow SMS access" and "Not now". Monzo's snoozable redesign rollout is the precedent for prompts that can be deferred ([Monzo blog](https://www.monzo.com/blog/how-we-built-the-new-home-screen)). If permission is denied, show an inline banner with "Open settings". Use floating snackbars for non-blocking confirmations ("12 new transactions imported", with Undo on deletes), and inline banners for errors that need action.

| Do | Don't |
|---|---|
| One seed, one accent: primary button, selected nav item, highlighted chart series only | Several saturated accents, or brand gradients on every account card |
| Income green with "+"; debits neutral with "−"; red only for errors and over-budget | Red on every expense row, or red and green with no sign or label |
| Tinted near-black dark canvas, ~90% white text, a separately tuned dark palette | Pure `#000` surfaces or `#FFF` text in dark mode; an inverted light palette |
| Flat cards: elevation 0, tonal fill or 1 px `outlineVariant` ring | Drop shadows, glassmorphism, the default M3 `surfaceTint` cast |
| Inter with tabular figures; the hero is the only display-size number; ETB and decimals smaller | Proportional digits in lists; several competing big numbers |
| 40 dp rounded-square logos on white plates, with a monogram fallback | Raw SMS sender IDs or "Ref FT24…" as row titles |
| Vertical account list for 2–4 accounts | A carousel that hides balances behind swipes |
| Day-grouped rows without dividers; running totals on filtered views | A divider under every row; zebra stripes; ALL-CAPS headings |
| Persistent eye toggle, fixed-length mask or blur, long-press peek, `FLAG_SECURE` | Asterisks that reveal the digit count; shake-only hiding |
| Donut ≤5 slices + Other, paired with a ranked list; fixed category colors | Slice labels on the ring, 3D pies, colors assigned by rank |
| Expense-only daily bars, today highlighted, no vertical grid or border | Salary on the daily axis; fl_chart's default border and grid left on |
| One-word nav labels; badge on SMS; freshness line on Home | `onlyShowSelected` labels on 5 tabs; a FAB on every tab |

## Conclusion

What separates "elegant" from "generic Material" here is mostly subtraction. Remove the tint, the shadows, the second accent, the red debits, the dividers and the slice labels, and the defaults that remain (M3 tonal surfaces, Inter, fl_chart) already look like Copilot or Wise. The parts of this brief that are specific to Ethiopia are where real design work remains. Logos need neutral plates because the brands are loud. The "ETB" prefix should stay because SMS has trained users to read it. Freshness, review queues and own-account transfer exclusion are first-class features, because SMS parsing is lossy in a way bank APIs are not.

The weakest evidence in this brief is per-brand pixel values. No official hex, spacing or card dimensions were obtained for Monzo, Revolut, YNAB, Cash App or Apple Card, and no Dribbble or Behance concepts with stated specs were reviewed. Treat the token tables as a coherent starting system to validate on device: check contrast for every category color in both themes, and test whether "Activity" or "Transactions" reads better to Ethiopian users. These choices are not industry constants.
