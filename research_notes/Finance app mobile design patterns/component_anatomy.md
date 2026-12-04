# Component and Screen Anatomy of Clean Personal-Finance / Banking Mobile Apps (2024-2026)

Context: the target is a private Flutter (Material 3) Android expense tracker that parses Ethiopian bank and wallet SMS (ETB). Its tabs are Home, Transactions, Calendar, Reports and Bank SMS, and it shows logos for CBE, telebirr, Dashen and Awash.

Method note: m3.material.io and Mobbin pages are rendered client-side, so fetching them returned no body text. Revolut's blog returned 403. Built for Mars chapters are mostly paywalled. Measurements below are cited only when a fetched source stated them. Everything else is labelled **[inferred]** and sits in the Inferences sections. Read the Gaps sections before treating any number as authoritative.

## 1. Home / overview screen (hero balance, account cards vs list, monthly in/out)

### Takeaway
Leading apps put accounts at the top, with recent activity directly below. Monzo's 2023 redesign (still current in 2025-26) added user-controlled layout customisation ("Edit layout"), so a fixed dashboard is not the default any more. Copilot Money's dashboard combines spending, assets/debt, recent transactions, top categories and a "To Review" card on one scrolling view.

### Cited Findings
- **Monzo, Home order:** accounts (including joint) at the top. Each account has a "Card" button (card details or freeze) and a three-dots menu (add money, statements, settings). **Activity** (latest and upcoming payments) sits directly below the accounts. **Pots** form a separate section that can be shown as a list or with images. The profile photo (top-left) opens Settings, including "customize your home screen layout". The "+" button (top-right) opens a new account, creates a Pot or applies for a loan. — [Monzo help: home screen](https://monzo.com/ie/help/using-monzo/help-home-screen)
- **Monzo, layout editing:** profile, then "Edit layout", toggles the visibility of Accounts, Pots and Savings Pots. Pots can be hidden with an eye icon. Hidden Pots no longer appear "when swiping through your accounts on the home screen", which implies a horizontal account swiper. — [Monzo help: hiding Pots](https://g-iiromfdtnykv85xzsuguheebk.public-web-projects-preview.monzo.com/help/budgeting-overdrafts-savings/hide-pots) (preview mirror of the Monzo help page; treat with mild caution)
- **Monzo redesign rationale (6 Nov 2023):** the goals were the "full financial picture" and keeping core tasks one step away ("viewing balances, copying card details and searching for transactions"). Customers asked to "control what they see on their Home screen". The home screen uses a server-driven "spotlights" framework. The rollout let users "snooze" the upgrade. — [Monzo blog: How we built the new home screen](https://www.monzo.com/blog/how-we-built-the-new-home-screen)
- **Copilot Money:** the dashboard is described as one view of spending, assets and debt, transactions and top categories, plus a "To Review" card (capped at 25 transactions at a time on Mac). An AI "Money Assistant" surfaces insights on the dashboard (reported Oct 2026). — [Copilot changelog](https://copilot.money/changelog); [9to5Mac, Oct 2026](https://9to5mac.com/2026/10/27/copilot-money-gets-even-better-with-new-ai-powered-money-assistant/); [Copilot dispatch: To Review card for Mac](https://www.copilot.money/dispatch/to-review-card-for-mac)
- **General guidance:** put only essential content on Home: cards, recent operations, balance, and transfer/payment entry points. Many banks show little more than a balance and a transaction list, even though Home is the most-visited screen. — [UXmatters: Designing mobile banking apps (2022, older)](https://www.uxmatters.com/mt/archives/2022/07/designing-mobile-banking-apps.php); [Marks Webb: banking app UX problems](https://markswebb.com/insights/banking-app-ux-problems/)

### Inferences
- **[inferred] Recommended Home structure for this app (top to bottom):**
  1. **Top app bar (64dp):** greeting or month selector on the left, and a privacy eye `IconButton` (48dp touch target, 24dp icon) on the right.
  2. **Hero total:** label "Total balance" (`labelLarge`, `onSurfaceVariant`). Below it the amount, styled `displaySmall` (36sp) or `headlineLarge` (32sp), with tabular figures and "ETB" as a smaller prefix or suffix (`titleMedium`). Below the amount sits a "Last SMS synced 2 min ago" freshness line (`bodySmall`).
  3. **Month in/out summary row:** two equal tiles, "In +ETB 12,400" (green) and "Out ETB 9,850" (neutral, `onSurface`). Optional "Net" in a third tile or as a subtitle. Tile height about 72-80dp, 12-16dp corner radius, `surfaceContainer` fill.
  4. **Accounts section:** with 2-4 accounts (CBE, telebirr, Dashen, Awash), a **vertical list of compact account rows or cards** is usually better than a carousel, because all balances stay visible without swiping. Use a horizontal carousel only if there are more than 4 accounts or each card carries rich content. Each account row shows the logo (40dp), the bank name, a masked number (`•••• 1234`), the balance (right-aligned), and a small in/out line for the month underneath.
  5. **Recent activity:** 5 rows plus a "See all" link that jumps to the Transactions tab.
- **[inferred]** Following Monzo, keep Home sections toggleable (hide accounts or sections) instead of building a fixed dashboard.
- **[inferred]** Copilot's "To Review" pattern fits here: SMS that failed to parse or have no category can appear as a "Needs review (3)" card on Home.

### Gaps
- I found no first-party measurements for Revolut, Wise, Cash App, Apple Card, Emma, Spendee or YNAB Home screens (Mobbin is login and JS-gated). I also could not confirm whether Monzo's account area is a horizontal swiper or a stacked list; only the "swiping through your accounts" phrasing suggests a swiper.

## 2. Account cards (size, aspect ratio, logo, brand colour, masking, gradient vs flat)

### Takeaway
No fetched source gave concrete card dimensions for any leading app. The only physical reference is the ISO/ID-1 payment-card ratio (85.60 × 53.98 mm ≈ 1.586:1), which apps use when they render an actual card. Account (not card) summaries in modern apps tend to be flat rows or tiles, not skeuomorphic cards.

### Cited Findings
- Monzo gives each account at the top of Home its own "Card" button and an overflow menu. The account block is an actionable summary, not a card picture. — [Monzo help: home screen](https://monzo.com/ie/help/using-monzo/help-home-screen)
- Logo presentation guidance (Mastercard, for merchant logos, which applies equally to bank logos): use a **square frame with softened (rounded) corners**. A circle frame is possible but may need extra configuration and makes the logo look smaller. Most logos include white padding and look best on white or light backgrounds. — [Mastercard Consumer Clarity: display guidance](https://developer.mastercard.com/consumer-clarity/documentation/clarity-in-clearing/cic-display-clarity/)

### Inferences
- **[inferred] Account card spec for this app:**
  - Full-width summary card: height about 96-120dp, 16dp horizontal margin, 16dp internal padding, 12-16dp corner radius (M3 "medium/large" shape). Use a filled `Card` (surfaceContainerHighest) or an outlined card. Avoid heavy gradients.
  - Card-like "wallet" visual, if wanted: 1.586:1 aspect ratio. On a 360dp-wide phone with 16dp gutters that is about 328 × 207dp.
  - Brand colour: use it as an **accent** only, such as a 4dp left stripe, a tinted logo container, or a 10-12% tint background. Do not flood the card with it. CBE purple, telebirr blue/green, Dashen blue and Awash orange/blue would clash at full saturation next to each other. (Brand colour descriptions are from general knowledge; verify against the official logos.)
  - Logo: 40dp rounded square (radius 8-10dp) on a white or `surface` container so logos with white padding stay legible in dark mode.
  - Mask the account or phone number as `•••• 1234` (last 4 digits). For telebirr, mask the phone number as `09•• ••• 123`.
- **[inferred]** Flat cards with a subtle tint read as calmer and more "Material 3" than glossy gradients. Keep gradients, if any, for a single hero element at most.

### Gaps
- No sourced dp sizes, radii or gradient usage for Revolut, Apple Card, Wise or other app cards. A Mobbin or Screenlane screenshot review would be needed.

## 3. Transaction list row anatomy

### Takeaway
The converging pattern is: recognisable merchant or counterparty name plus logo (rounded square) on the left, amount right-aligned, with secondary detail kept to one line and the rest deferred to a detail screen. Copilot marks unreviewed items with a light-blue indicator and shows running totals for filtered results. M3 list heights of 56/72/88dp (one/two/three lines) with a 40dp leading avatar are the usual baseline.

### Cited Findings
- **Row content:** show a recognisable merchant name (not the raw descriptor) and a logo when available. Defer location, receipt and other detail to the detail view. — [Mastercard Consumer Clarity: display guidance](https://developer.mastercard.com/consumer-clarity/documentation/clarity-in-clearing/cic-display-clarity/); [Logo.dev: transaction logos](https://www.logo.dev/docs/use-cases/transaction-logos)
- Logo.dev: raw statement descriptors mean nothing to users; logo plus clean name makes rows recognisable. Store the lookup result with the transaction and handle every state, **including a missing logo**. — [Logo.dev: transaction logos](https://www.logo.dev/docs/use-cases/transaction-logos)
- Minimal list rows; contacts, tags and descriptions go on the detail screen. — [Bitcoin Design Guide: Activity](https://bitcoin.design/guide/payments/activity)
- The feed shows merchant name, amount and date first. Category, location and reference appear after selection. — [Lollypop: banking app UI design (Jun 2026)](https://lollypop.design/blog/2026/june/banking-app-ui-design/?p=25134)
- **Copilot Money, "needs attention" state:** unreviewed transactions get a **light-blue indicator** wherever they appear and can be marked reviewed in bulk. Split transactions show a split icon. Any search or filter in Transactions shows a **running total** of the results. iOS supports multi-select with a combined total. — [Copilot changelog](https://copilot.money/changelog)
- **List heights:** single-line 56dp, two-line 72dp, three-line 88dp, according to an M3 port's source. Material 2 lists 72dp for two-line rows with an avatar and 72dp text inset. — [egui-material3 list.rs](https://docs.rs/egui-material3/0.0.6/src/egui_material3/list.rs.html); [Material 2 lists (older)](https://m2.material.io/go/design-lists). A 40dp avatar is used in the Material Compose ListItem samples. — [Android Compose ListItem reference](https://developer.android.com/reference/kotlin/androidx/compose/material/ListItem.composable)
- Compose M3 `ListItem` slots are `leadingContent`, `headlineContent`, `supportingContent`, `overlineContent` and `trailingContent`. The official sample separates items with `HorizontalDivider()`. — [composables.com: M3 ListItem](https://composables.com/material-components/material3-listitem.md)

### Inferences
- **[inferred] Row spec for Flutter (`ListTile` in M3):**
  - Height 72dp (two-line). Horizontal padding 16dp. Gap of 16dp between the leading element and the text.
  - **Leading:** 40dp rounded-square logo (radius 10dp) for the bank or wallet, or a category icon in a tonal container (`secondaryContainer`). Fallback is a monogram (first letter) on a colour derived from the name hash.
  - **Title:** counterparty or merchant, or "Transfer to Abebe K." (`bodyLarge`, 16sp, 1 line, ellipsis).
  - **Subtitle:** `Category · 14:32` or `CBE · Food` (`bodyMedium`, 14sp, `onSurfaceVariant`, 1 line).
  - **Trailing:** amount (`bodyLarge` or `titleMedium`, `FontFeature.tabularFigures()`). Income is **green with an explicit "+"**, for example `+ETB 1,200.00`. Expense is **neutral `onSurface`**, with either no sign or a "−"; do not paint all spending red. Optionally put a small balance-after line (`bodySmall`) under the amount, which suits SMS data since Ethiopian bank SMS usually include the resulting balance [inferred].
  - **Date section headers:** sticky "Today", "Yesterday", "Mon, 2 Dec". Style `titleSmall` or `labelLarge`, 40-48dp tall, optionally with a right-aligned daily net total.
  - **Dividers:** none between rows in the same day group. Whitespace and section headers do the grouping. If dividers are used, inset them to start at the text (72dp inset) instead of running full-bleed.
  - **Needs-attention state:** a small 8dp dot or a tonal "Review" chip in the trailing slot or beside the title. Uncategorised or unparsed SMS use the `tertiary` or `primary` colour, not red, which should be kept for errors such as failed transactions.
- **[inferred]** Copilot-style running totals in filtered views ("32 transactions · −ETB 14,200") are cheap to add and very useful for the Transactions and Calendar tabs.

### Gaps
- No authoritative source found for green "+" income colouring conventions or exact row heights in Monzo, Revolut or YNAB. The convention is widely observed but was not sourced here.
- I could not retrieve the official M3 list token page (m3.material.io is JS-rendered). The 56/72/88 and 40dp values are corroborated only by an M3 port and M2 docs.

## 4. Hiding / revealing balances (privacy mode)

### Takeaway
There are three families. Gesture toggles: Revolut shake or flip, and N26 wave over the proximity sensor. Explicit toggles: N26 long-press the balance, bunq long-press the account and set "Hide balances". Peek-to-reveal: bunq swipe and hold, which re-hides on release. All of them **blur** rather than use asterisks, and the state persists until toggled off. Monzo has no global balance hide (only hiding Pots), and users keep asking for one.

### Cited Findings
- **Revolut:** the "Hide balances" setting blurs balances whenever you **shake or flip** the phone, and shaking or flipping again reveals them. Toggle path: Profile, then Privacy, then "Hide balances with a flip gesture". One regional help page says it is on by default. — [Revolut help: Why is my balance blurry](https://help.revolut.com/en-NZ/help/profile-and-plan/security-and-personal-data/why-is-my-balance-blurry/); [Goosed.ie](https://goosed.ie/news/cant-see-revolut-balance-fix-blurred-balance/)
- **Revolut, Hidden accounts (separate feature):** long-press an account (or swipe left and tap the eye on some versions) to hide it from the main view. Hidden balances are excluded from total wealth. — [Revolut help: Hidden accounts](https://help.revolut.com/help/security-logging-in/hidden-accounts/)
- **N26 "Discreet mode":** **blurs** balance totals, transaction amounts and Spaces values. To turn it on, press the balance and tap "Discreet Mode" (iOS, Android, web), or wave a hand over the proximity sensor. Press the balance again to restore. — [N26 blog: discreet mode](https://n26.com/en-de/blog/discreet-mode) (via search snippet; the direct fetch returned a listing page, so the publication date was not confirmed and the feature is likely pre-2024)
- **bunq:** long-press the account on Home, tap View Options, then turn on "Hide Balances" (blur). **Swiping briefly over a hidden balance reveals it, and it hides again when you lift your finger.** The setting is per install: reinstalling or logging in on a new device turns it off. — [bunq help: How can I hide my balance](https://help.bunq.com/articles/how-can-i-hide-my-balance)
- **Monzo:** you can hide Pots with an eye icon, but the overall balance stays visible. Users have asked for a global "hide monetary values" toggle and a blur option. — [Monzo community: Ability to blur transactions/amounts](https://community.monzo.com/t/ability-to-blur-transactions-amounts/179585); [Monzo community: Account Balance Privacy Toggle](https://community.monzo.com/t/account-balance-privacy-toggle/167382); [Monzo help: hiding Pots](https://g-iiromfdtnykv85xzsuguheebk.public-web-projects-preview.monzo.com/help/budgeting-overdrafts-savings/hide-pots)
- **BudgetBakers (Wallet)** also offers a "Hide Account Balance" option. — [BudgetBakers support](https://support.budgetbakers.com/hc/en-us/articles/7184052562578-Hide-Account-Balance)

### Inferences
- **[inferred] Recommended implementation:**
  - **Primary control:** an eye / eye-off `IconButton` in the Home app bar. It toggles a global `privacyMode` that is persisted (shared_preferences), matching the persistent N26 and bunq toggle.
  - **Rendering:** blur (`ImageFiltered` with `ImageFilter.blur(sigmaX: 8, sigmaY: 8)`) or a fixed-width placeholder like `ETB ••••••`. Blur looks more polished but can leak the order of magnitude through the shape of the digits. A fixed-length "••••" masks the digit count and is safer. Do not show the real digit count.
  - **Peek:** long-press, or press and hold, on a hidden amount reveals it and it re-hides on release (bunq pattern).
  - **Scope:** apply it to the hero total, account balances, in/out tiles, transaction amounts and Reports totals. Keep category names and merchant names visible.
  - **Re-hide:** optionally auto-enable privacy mode on app resume after N minutes in the background. Also set `FLAG_SECURE` (or a recents-screen overlay) so balances do not show in the Android app switcher; Monzo users requested exactly this. — Source for the user request: [Monzo community: App switcher should hide contents](https://community.monzo.com/t/feature-request-app-switcher-should-hide-contents-of-monzo-account/31413)
  - A shake gesture (Revolut) is optional. It is fun but undiscoverable and triggers accidentally, so if added it should be an opt-in setting.

### Gaps
- No source states auto re-hide timing for any app. Current (2025-26) N26 behaviour was not confirmed from a primary page.

## 5. Bank / account filtering UI

### Takeaway
No fetched source documented filter UI for the named apps. Copilot confirms that filtered results show a running total. The common M3 approach is a horizontally scrolling row of filter chips under the app bar.

### Cited Findings
- Copilot: any search or filter on the Transactions tab shows the total of the results, and multi-select shows a combined total. — [Copilot changelog](https://copilot.money/changelog)
- Monzo uses "Edit layout" and per-Pot visibility rather than a filter bar on Home. — [Monzo help: home screen](https://monzo.com/ie/help/using-monzo/help-home-screen)

### Inferences
- **[inferred]** Use M3 `FilterChip`s in a horizontal `ListView`, 32dp tall with 8dp gaps and 16dp side padding: "All", "CBE", "telebirr", "Dashen", "Awash", each with an 18dp logo avatar inside the chip. Add a second chip row or a bottom sheet for type (In / Out) and category.
- **[inferred]** Use a `SegmentedButton` only for 2-3 mutually exclusive options, such as "In / Out / All" or "Week / Month / Year" in Reports. Do not use it for banks (more than 3 options, and the labels vary in length).
- **[inferred]** Keep the filter state across tabs (Transactions, Calendar, Reports) so that choosing "CBE" filters everywhere, and show it as a dismissible chip.

### Gaps
- No sourced screenshots or specs of Revolut, Wise or Emma account switchers.

## 6. Bottom navigation (4-5 tabs), labels, indicator, FAB

### Takeaway
The Flutter M3 `NavigationBar` defaults are: height 80dp, elevation 3, a 64×32dp stadium-shaped indicator in `secondaryContainer`, 24dp icons, `labelMedium` labels, and labels always shown. The label text scale is capped at 1.3×, and no `maxLines` or overflow handling was visible, so long labels must be kept short by design.

### Cited Findings
- Flutter `NavigationBar` defaults to height **80** when neither the widget nor the theme sets it. — [Flutter API: NavigationBar.height](https://api.flutter.dev/flutter/material/NavigationBar/height.html); [FlexColorScheme docs: "M3 spec 80dp"](https://pub.dev/documentation/flex_color_scheme/7.3.0/flex_color_scheme/FlexSubThemes/navigationBarTheme.html)
- Flutter M3 defaults: elevation 3.0. Indicator colour is `secondaryContainer` with a **StadiumBorder** shape, size **64 wide × 32 high** (`_kIndicatorWidth` / `_kIndicatorHeight`). Icons are **24**. Labels use `TextTheme.labelMedium`, `onSurface` when selected and `onSurfaceVariant` when not. `labelBehavior` defaults to **`alwaysShow`**. Label text scaling is capped at `_kMaxLabelTextScaleFactor = 1.3`. — [Flutter source: navigation_bar.dart](https://codebrowser.dev/flutter/flutter/packages/flutter/lib/src/material/navigation_bar.dart.html)
- A newer M3 Expressive "flexible" navigation bar is 64dp, but this is a third-party package, not the SDK default. — [pub.dev: navigation_bar_m3e](https://pub.dev/documentation/navigation_bar_m3e/latest/)

### Inferences
- **[inferred]** Five tabs (Home, Transactions, Calendar, Reports, Bank SMS) is the maximum M3 recommends for a navigation bar. On a 360dp-wide screen each destination is about 72dp wide. "Transactions" in `labelMedium` (12sp, about 0.5 letter-spacing) is close to that width, and "Bank SMS" fits. Options:
  - Shorten labels to one word: **Home · Activity · Calendar · Reports · SMS** ("Activity" is what Monzo calls its transaction feed).
  - Or keep "Transactions" and verify that it does not clip at 1.3× text scale, for example by wrapping the label in a custom destination with `maxLines: 1` and `overflow: TextOverflow.ellipsis`, or by using `labelBehavior: onlyShowSelected` (less discoverable; not recommended for 5 tabs).
- **[inferred]** Use outlined icons when unselected and filled icons when selected (for example `Icons.home_outlined` → `Icons.home`, `receipt_long_outlined`, `calendar_month_outlined`, `bar_chart_outlined`/`insights`, `sms_outlined`/`mark_email_unread_outlined`). Put a badge on Bank SMS for unparsed messages (`Badge` widget).
- **[inferred] FAB:** an SMS-driven tracker needs little manual entry, so do not put a permanent FAB on every tab. If manual add exists, show an `FloatingActionButton` (56dp, or `.extended` "Add") only on the Transactions tab, sitting 16dp above the nav bar, or put the action in the app bar. Monzo places its "+" (create) action in the top-right of Home rather than as a FAB. — [Monzo help: home screen](https://monzo.com/ie/help/using-monzo/help-home-screen)

### Gaps
- I could not fetch the m3.material.io navigation bar spec for official long-label guidance.

## 7. Empty states, onboarding / permission prompts, snackbars

### Takeaway
I found no sourced 2024-26 finance-specific measurements. The guidance below is inferred from general M3 practice and the SMS-permission context.

### Cited Findings
- Monzo rolled out its new home screen with a "snooze" option so users weren't interrupted mid-task. This is a precedent for deferrable, non-blocking prompts. — [Monzo blog: How we built the new home screen](https://www.monzo.com/blog/how-we-built-the-new-home-screen)
- Handle every row state, including a missing logo. — [Logo.dev](https://www.logo.dev/docs/use-cases/transaction-logos)

### Inferences
- **[inferred] SMS permission (Android `READ_SMS`):** show a priming screen *before* the system dialog. Content: an illustration, a one-line value statement ("Read bank SMS from CBE, telebirr, Dashen and Awash to track spending automatically"), privacy reassurance ("Messages stay on your device; only bank senders are read"), a primary button "Allow SMS access", and a secondary "Not now". If permission is denied, the Bank SMS tab shows an inline banner with "Open settings".
- **[inferred] Empty states:** center them vertically in the content area. Use a 96-120dp illustration or icon, a `titleMedium` headline, a `bodyMedium` explanation (at most 2 lines) and one tonal button. Write it specifically, for example "No transactions in December yet. New bank SMS will appear here automatically." On a filtered empty result, offer "Clear filters".
- **[inferred] Snackbars:** use the M3 `SnackBar` with `behavior: SnackBarBehavior.floating`, which sits above the 80dp `NavigationBar` (Scaffold handles the offset). Keep the message to one line, add "Undo" for deletes or recategorisation, and keep the default 4s duration. Use them for "12 new transactions imported" after a sync. Do not use toasts for errors that need action; use an inline banner instead.
- **[inferred] Loading:** use skeleton rows (shimmer) the same height as real rows (72dp) to avoid layout shift.

### Gaps
- No primary-source specs found for empty or onboarding states in Revolut, Monzo or Copilot.

## 8. Do / Don't list

### Takeaway
These are concrete rules synthesised from the cited patterns above. The rules are inferred; their bases are cited in sections 1-7.

### Cited Findings
- Blur-based hiding is the norm (Revolut, N26, bunq), and so is peek-while-holding (bunq). — see section 4 sources
- Use recognisable names and rounded-square logos, with detail deferred to the detail screen. — [Mastercard](https://developer.mastercard.com/consumer-clarity/documentation/clarity-in-clearing/cic-display-clarity/); [Logo.dev](https://www.logo.dev/docs/use-cases/transaction-logos)
- Flag "needs review" items with a calm accent colour and support bulk resolution (Copilot). — [Copilot changelog](https://copilot.money/changelog)
- Let users customise or hide Home sections (Monzo). — [Monzo blog](https://www.monzo.com/blog/how-we-built-the-new-home-screen)

### Inferences
**Do [inferred]**
- Make the total balance the only display-size number on Home. Show it with tabular figures and the currency (ETB) at a smaller size.
- Show income as green with "+", and keep expenses neutral (`onSurface`). Pair colour with a sign so the meaning does not rely on colour alone.
- Right-align amounts and keep decimals aligned, using `FontFeature.tabularFigures()`.
- Use 40dp rounded-square logos (radius about 25%) on a white container, with a monogram fallback.
- Group transactions by day with sticky headers, and leave rows without dividers inside a group.
- Keep one global privacy toggle (eye icon). Persist it, blur or mask every amount, offer press-and-hold to peek, and set `FLAG_SECURE` for the recents screen.
- Show data freshness, such as "Last SMS: 2 min ago", because this app's data comes from SMS parsing rather than a live API.
- Show a running total for any filtered list.
- Keep nav labels to one short word, and badge the SMS tab when messages are unparsed.
- Use M3 tokens such as `surfaceContainer*` for card fills, 12-16dp corner radii and 16dp gutters.

**Don't [inferred]**
- Don't colour all spending red, which turns normal spending into an alarm. Keep red for failures and errors.
- Don't use saturated full-bleed bank-brand gradients on several cards side by side. Use brand colour as an accent.
- Don't show raw SMS sender IDs or descriptors (for example "CBE-ETB-Debit Ref FT24…") as the row title. Parse them to a counterparty and category, and keep the raw SMS in the detail view.
- Don't hide the account switcher in a carousel when there are only 2-4 accounts. A vertical list shows every balance at once.
- Don't use asterisks that reveal the real digit count. Use a fixed-length mask or blur.
- Don't add a permanent FAB to all 5 tabs of a mostly automatic tracker.
- Don't request SMS permission on first launch without a priming screen.
- Don't use `labelBehavior: onlyShowSelected` with 5 tabs, because it is less discoverable.

### Gaps
- None of the Do/Don't items were validated by user research specific to Ethiopian users or SMS-based trackers.
