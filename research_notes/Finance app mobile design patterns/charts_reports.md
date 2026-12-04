# Spending Reports & Charts in Personal-Finance Mobile Apps (2024-2026), with fl_chart implementation notes

Context: target is a private Flutter (Material 3) Android expense tracker for Ethiopian bank/wallet SMS (ETB), Reports tab with Week/Month switch, summary, category donut, daily bars.

Source-quality caveat (applies throughout): official help centers rarely publish pixel-level specs (sizes, colors). Screen-level details below come from help docs; numeric styling values come mainly from fl_chart defaults and Datawrapper guidance. Anything marked **[inferred]** is my recommendation, not a sourced fact. Mobbin screens could not be fetched (login-gated), and Dribbble/Behance concepts turned up only thin portfolio pages.

---

## Q1. How do leading apps present weekly vs monthly spending (period switcher, navigation, summary metrics, vs previous period)?

### Takeaway
Leading apps default to a **month** (or month-to-date) view, compare against the **same-length previous period** (often drawn as a dotted line), and put a single headline number ("spent so far" or net) above the chart. Weekly views mostly appear as preset ranges like "Last 4 weeks" or as weekly recaps, not as a primary toggle. A Week/Month segmented control is reasonable for this app's small dataset, but the shown sources do not document it as a standard.

### Cited Findings
- **Copilot Money – Dashboard:** the spending graph is a cumulative line. A **dotted line** shows the ideal pace for the monthly budget, and a **solid line** shows actual spending through the month. The solid line's color depends on the current day versus the ideal percentage used (current day / days in month) — [Copilot help: Dashboard](https://help.copilot.money/en/articles/6045480-dashboard-tab-overview)
- **Copilot, no budget set:** the chart compares against **last month** instead. The dotted line is last month's spend spread evenly across the month, and the label on the solid line says whether you're on track to spend more or less than last month "if the month were to end today" — [Copilot help: Dashboard](https://help.copilot.money/en/articles/6045480-dashboard-tab)
- **Copilot:** large early-month payments like rent spike the line, so Copilot excludes "Recurrings" from the spending graph — [Copilot help: Dashboard](https://help.copilot.money/en/articles/6045480-dashboard-tab)
- **Copilot – Cash Flow tab (2024):** preset ranges are Year-to-date, Month-to-date, Last 12 months, Last 3 months, and Last 4 weeks. It compares with the same-length previous range ("The dotted line charts the previous period against the current period"), and month-to-date compares with the same day span of last month. The comparison can be hidden. On iOS the range switcher sits in a **bottom bar**. Tapping a bar shows its value plus the comparison, and double-tapping opens category and transaction detail — [Copilot help: Cash Flow](https://help.copilot.money/en/articles/9682232-cash-flow-tab-overview); review of the iPad Cash Flow launch, Oct 2024 — [9to5Mac](https://9to5mac.com/2024/10/31/copilot-money-review-ipad-cash-flow-tags/)
- **Monzo Trends:** has Spending, Balance, and Targets views. Spending gives **monthly or yearly** overviews with a category breakdown that can be split by category or merchant. Monzo is sunsetting the old "Summary" on 21 Dec 2025, which makes Trends the main analytics surface — [Monzo help: Trends](https://monzo.com/help/budgeting-overdrafts-savings/what-trends-tab-web); [Monzo help: Spending/Balance/Targets](https://monzo.com/help/budgeting-overdrafts-savings/trends-spending-and-balance-web)
- **Monzo Trends at its 2021 launch [older]:** a headline "Spent so far" figure above a list of categories with totals, and a **calendar icon** for jumping to previous months. Graphs and a yearly view came in later updates — [Monzo blog, Oct 2021](https://monzo.com/blog/trends); [Monzo community, Aug 2021](https://community.monzo.com/t/trends-a-big-update-to-the-monzo-experience/121013/1)
- **Monzo Targets:** you set a monthly budget for chosen accounts and categories, and a graph tracks progress against it — [Monzo help](https://monzo.com/help/budgeting-overdrafts-savings/trends-spending-and-balance-web)
- **Revolut Analytics:** a spending chart with a list underneath. A dropdown switches the breakdown between **category, merchant, country, and currency**, and tapping an item opens its transactions for the selected period. Per a regional help page, users can choose **bar, pie, or line** charts. Internal transfers and Pocket top-ups are excluded from spend — [Revolut help: breakdown](https://help.revolut.com/en-AU/help/app-features/budgeting-and-analytics/how-can-i-see-a-spending-breakdown-by-category-or-merchant-or-country/); [Revolut help: analytics](https://help.revolut.com/help/accounts/budget-and-analytics/how-can-i-see-my-spending-and-income-analytics/)
- **YNAB Reflect:** mobile "Income vs. Spending" is a fixed snapshot of the **last 6 months** that can't be filtered. The web version has the full Income v Expense table, where **monthly totals** are described as the most useful part — [YNAB support: Income v Expense](https://support.ynab.com/en_us/income-v-expense-Byu1BYWRq.md); [YNAB: Reflect](https://support.ynab.com/en_us/reflect-in-ynab-B1GJsrWkj)
- **Emma:** monthly category pie, a line chart comparing **this month with last month**, cash-flow timelines, and "weekly reports" listed as a feature. An older Finder review says Emma had no week or month comparison, which conflicts with this, so the review is probably outdated — [Emma analytics](https://emma-app.com/features/tracking/analytics); [App Store](https://apps.apple.com/gb/app/id1270062373); [Finder review](https://www.finder.com/uk/emma-review)
- **Cleo:** offers "a daily and weekly breakdown" to help you stay on track, and spending can be viewed by date, category, or merchant, often through the chat assistant — [Cleo FAQ](https://faqs.meetcleo.com/en/articles/385633-why-do-i-need-cleo)
- **Spendee:** a category spending chart on the overview. Per a secondary code analysis, it also has a pie of expenses by category and a dual-line income-vs-expense chart — [spendee.com](https://www.spendee.com/); [deepwiki, secondary](https://deepwiki.com/Keyyard/Spendee-app/4-features)

### Inferences
- **[inferred]** The most consistent pattern is a headline total, then a chart with a dotted previous-period or pace reference, then a ranked category list. Copilot, Monzo, Revolut, and YNAB all end in a ranked, tappable list.
- **[inferred]** For this app, a recommended layout:
  - M3 `SegmentedButton` (Week | Month) at the top.
  - A period header below it, with `<` and `>` chevrons, a label ("This week", "Nov 2026"), and horizontal swipe for the same action. Disable `>` on the current period. Tapping the label could open a picker, which mirrors Monzo's calendar icon.
- **[inferred]** A summary row of 3 tiles (Out, In, Net), plus a caption line: "Avg/day ETB X · ↑12% vs last week". Comparisons should use the **same day span** (month-to-date vs the same days last month), as Copilot does. Comparing a partial period with a full one is misleading.
- **[inferred]** Exclude transfers between your own accounts or wallets from spend, as Revolut and Monzo do. This matters for SMS data (for example, CBE to telebirr top-ups).

### Gaps
- No source documents swipe gestures for period navigation in these apps, or the exact segmented-control styling. Mobbin was inaccessible.
- The Revolut blog ("new and improved Analytics") returned 403.
- No official description of Monzo's current graph styling or Emma's weekly report contents.

---

## Q2. Income vs expense visualization: paired bars, net line, diverging bars — what reads best on a phone?

### Takeaway
Shipped apps keep income and spending on **separate charts or cards**, with net shown as a number. Examples are Copilot Cash Flow's separate Spending, Income, and Net cards, and YNAB's income-on-top, expenses-below table. Paired bars per day become cramped on phones. Use paired or diverging bars only at week or month granularity (about 6 to 12 groups).

### Cited Findings
- **Copilot Cash Flow:** Spending is a **stacked bar** where "each region of the bar represent[s] a category". Income is a separate chart, and Net income (income minus spend) is its own tappable bar view. No net line is documented — [Copilot help: Cash Flow](https://help.copilot.money/en/articles/9682232-cash-flow-tab-overview)
- **Copilot users requested** an income vs expenses cash-flow graph as a feature, which suggests it wasn't originally a combined chart — [Copilot feedback](https://feedback.copilot.money/feature-requests/p/income-vs-expenses-cash-flow-graph)
- **YNAB Income v Expense (web):** income rows across the top, expenses at the bottom, monthly totals. Mobile shows a 6-month snapshot — [YNAB support](https://support.ynab.com/en_us/income-v-expense-Byu1BYWRq.md)
- **Spendee:** a dual-line income vs expense chart over time (secondary source) — [deepwiki](https://deepwiki.com/Keyyard/Spendee-app/4-features)

### Inferences
- **[inferred]** Weekly view: show income and net as numbers in the summary tiles, and keep the 7 daily bars **expense-only**. Income from SMS (salary credits) arrives on one or two days, which would dwarf the expense bars.
- **[inferred]** Month view (optional): a small "Cash flow" card with paired bars per week (4-5 groups). In fl_chart, use `BarChartGroupData(barRods: [income, expense], barsSpace: 4)` with rods about 10-12dp wide.
- **[inferred]** Alternatively, a diverging bar with income above 0 and expense below, using `fromY`/`toY` with negative values and `baselineY: 0`.
- **[inferred]** Use a **net line** only for 6+ month trends.

### Gaps
- No usability study comparing paired, diverging, and net-line charts for finance on phones.

---

## Q3. Category breakdown: donut vs horizontal bars vs ranked list; thickness, center label, max slices, "Other", legend, fixed colors

### Takeaway
Use a donut with **at most 5-6 slices**, largest first, with the rest folded into "Other". Put the total in the center, and **always pair it with a ranked list** (amount + %), which carries the real reading load. Bars and lists beat donuts for ranking. Donuts are about as good as bars for part-to-whole.

### Cited Findings
- **Datawrapper on slice count:** a donut "should not have too many slices". With more than 5 parts, "consider grouping them or using a bar chart instead". The "Maximum number of slices" setting **defaults to 5**, and extra slices group into "Other" — [Datawrapper: donut](https://www.datawrapper.de/docs/how-to-create-a-donut-chart)
- **Datawrapper on geometry:** inner radius defaults to **50%** (larger means a thinner ring), outer radius to **75%** of the space. Slices sort **largest first** by default. The center can show the "Total" or a selected slice's value. Outside labels are off by default — [Datawrapper: donut](https://www.datawrapper.de/docs/how-to-create-a-donut-chart)
- **2024 study (SAGE):** bar charts were more precise for **ranking** elements, while pie and donut charts were about as accurate for **part-to-whole** — [Information Visualization 2024](https://journals.sagepub.com/doi/10.1177/14738716241259432)
- **Kosara (Observable):** donuts aren't inherently worse than pies, because people don't read pies purely by angle — [Observable blog](https://observablehq.com/blog/truth-about-pie-charts)
- **EU data-viz guide:** when comparing values across slices, a bar chart works better — [data.europa.eu](https://data.europa.eu/apps/data-visualisation-guide/alternatives-to-pie-charts)
- **YNAB Spending Breakdown on mobile (Jul 2024):** described as a "**stack-ranked view of top categories**" with **percentages per category** and the month's total spending — [YNAB what's new](https://www.ynab.com/whats-new/spending-breakdown-on-mobile); [YNAB support](https://support.ynab.com/en_us/spending-breakdown-H1H7YxmD0.md)
- **Revolut:** a breakdown list under the chart, switchable to merchant, country, or currency, with tap-through to transactions — [Revolut help](https://help.revolut.com/en-AU/help/app-features/budgeting-and-analytics/how-can-i-see-a-spending-breakdown-by-category-or-merchant-or-country/)
- **Copilot Categories tab:** progress bars per category that are **green** when on pace, **yellow to orange** when on pace to go over, and **red** once over. You can tap the budget-line label to edit the budget — [Copilot help: Categories](https://help.copilot.money/en/articles/9504513-categories-tab-overview)
- **Design concept (RISEO, Contra):** donut on the main Analytics screen with **4 categories** and a monochrome palette, "color used only where it carries meaning" — [Contra](https://contra.com/p/3kF3vlkO-riseo-fintech-mobile-app) (portfolio, not tested)
- **fl_chart `PieChartData` defaults:**
  - `centerSpaceRadius` defaults to `double.infinity` (auto-sized) and `sectionsSpace` to **2**.
  - Section `radius` defaults to **40**, `cornerRadius` to 0, and `showTitle` to true. `badgeWidget` and `badgePositionPercentageOffset` (0.5) are available.
  - There is **no built-in center-label widget**, so you need a `Stack` — [fl_chart pie docs](https://github.com/imaNNeo/fl_chart/blob/main/repo_files/documentations/pie_chart.md)

### Inferences
- **[inferred]** Donut spec for a phone, with a chart box of about 180-200dp square:
  - `centerSpaceRadius` around 60-64 and section `radius` around 22-28. That gives a ring about 30% of the outer radius, thinner than Datawrapper's 50% default and in line with typical fintech styling.
  - `sectionsSpace: 2` and `startDegreeOffset: -90` (start at 12 o'clock).
  - `showTitle: false`: no labels on slices, the legend list does that work.
  - On touch, enlarge the selected section's `radius` by about 4-6dp.
- **[inferred]** Center label: a `Stack` with a `Column`: the "Spent" caption in `labelMedium`, then "ETB 12,430" in `titleLarge` or `headlineSmall`. When a slice is selected, switch to the category name, amount, and %.
- **[inferred]** Show the top 5 categories plus "Other", which uses a neutral `outline`/grey color. Fold any category under about 3-5% into Other even if it's in the top 5.
- **[inferred]** Ranked list under the donut, one row per category:
  - A 10-12dp color dot or the category icon.
  - The name, then amount right-aligned in tabular figures, then %.
  - Optionally a thin 4dp horizontal bar proportional to the share.
  - Tap opens the category's transactions.
  - This list is where readers actually compare values. The donut is a glanceable summary.
- **[inferred]** Fixed colors: map each category ID to a constant color (e.g., Food = orange, Transport = blue, Airtime/Telecom = purple, Bills/Utilities = teal, Transfers = grey). Never assign colors by rank order, or colors shift between weeks. Store the color on the category model.
- **[inferred]** Use a horizontal bar list instead of a donut when there are more than 6 categories, or when the user is comparing periods.

### Gaps
- No published donut thickness or center-label typography for Monzo, Revolut, or Emma.

---

## Q4. Daily/weekly bar charts: width, rounded tops, gridlines, axis density, highlighting today/selected, tooltips

### Takeaway
Keep it minimal: one hue, rounded bars, no vertical grid, few or no horizontal gridlines, short weekday labels, and emphasis on today or the selected bar. Tapping shows the exact amount.

### Cited Findings
- **fl_chart `BarChartRodData` defaults:**
  - `width` **8**. `borderRadius` null, which means **fully rounded** (radius = width/2).
  - `backDrawRodData` (background "track" bar), `gradient`, `rodStackItems` (stacked segments), and `borderDashArray` are available.
  - `BarChartGroupData.barsSpace` defaults to **2**. `BarChartData.groupsSpace` defaults to **16** (applies only with start/center/end alignment), and `alignment` to `spaceEvenly`.
  - `extraLinesData` supports **horizontal lines only**.
  - `showingTooltipIndicators` needs the built-in touch handling disabled.

  — [fl_chart bar docs](https://github.com/imaNNeo/fl_chart/blob/main/repo_files/documentations/bar_chart.md)
- **fl_chart `BarTouchTooltipData` defaults:**
  - `tooltipBorderRadius` 4, `tooltipPadding` (h16, v8), `tooltipMargin` 16, `maxContentWidth` 120.
  - `fitInsideHorizontally` and `fitInsideVertically` are false by default. **Set them to true on phones** so edge tooltips don't clip.
  - `getTooltipColor` is a callback.
  - `BarTouchData.touchExtraThreshold` is `EdgeInsets.all(4)`.

  — [fl_chart bar docs](https://github.com/imaNNeo/fl_chart/blob/main/repo_files/documentations/bar_chart.md)
- **Latest fl_chart** is 1.x (1.3.2 per the pub.dev docs page). Chart types: Line, Bar, Pie, Scatter, Radar, Candlestick — [pub.dev fl_chart](https://pub.dev/documentation/fl_chart/latest/)
- **Copilot iOS:** tap a bar for its value and comparison, double-tap for detail — [Copilot help: Cash Flow](https://help.copilot.money/en/articles/9682232-cash-flow-tab-overview)
- **Concepts:** bar charts are used for weekly, monthly, and yearly spending with period filters, and use "subtle color contrast and emphasis states" — [Contra concepts](https://contra.com/p/ER6X2r7O-budget-tracking-mobile-app). The Frontend Mentor "expenses chart" challenge (a widely copied pattern: 7 weekday bars, today's bar highlighted in a different color, amount on hover) — [Frontend Mentor](https://frontendmentor.io/solutions/expenses-chart-react-scss-1fKcVCpWDW)
- **Datawrapper emphasis guidance:** use the same hue for less important items, desaturated, and a strong color for the focus — [Datawrapper blog](https://www.datawrapper.de/blog/emphasize-with-color-in-data-visualizations)

### Inferences
- **[inferred]** Week view (7 bars):
  - Bar width 20-28dp, `borderRadius: BorderRadius.vertical(top: Radius.circular(6))`, so only the top is rounded and the bars sit flat on the axis.
  - Alignment `spaceAround`.
  - Optional `backDrawRodData` track to the max Y in `surfaceContainerHighest`.
- **[inferred]** Month view (28-31 bars):
  - Width 6-8dp with fully rounded or 3dp corners.
  - X labels only on days 1, 8, 15, 22, 29, or every 7th day. Labels on all 31 days collide.
  - Use `SideTitles(interval: 7)` or return an empty widget from `getTitlesWidget` for the rest.
- **[inferred]** Y axis:
  - Hide left titles entirely, or show 2-3 compact ticks ("0", "2K", "4K"). Use compact ETB formatting via `NumberFormat.compact()`.
  - `FlGridData(drawVerticalLine: false, horizontalInterval: niceStep)` with a 1px `outlineVariant` line at about 50% opacity, dashed `[4,4]`.
  - `FlBorderData(show: false)`.
  - Round `maxY` up to a nice number so the top bar doesn't touch the edge.
- **[inferred]** Highlight:
  - Today or selected bar in `primary`. Other bars in `primary` at about 35-45% opacity, or `primaryContainer`.
  - Future days in the current week: no bar, or only the background track. Don't draw zero bars that look like "spent nothing".
- **[inferred]** Tooltip:
  - `inverseSurface` background and `onInverseSurface` text.
  - Content: "Tue 12 Nov" plus "ETB 1,250".
  - `fitInsideHorizontally: true`.
  - Alternatively, show the selected bar's value in a fixed label above the chart, which avoids occlusion and works better for TalkBack.
- **[inferred]** Average or budget reference: `ExtraLinesData(horizontalLines: [HorizontalLine(y: avgPerDay, dashArray: [6,4], strokeWidth: 1, color: onSurfaceVariant, label: HorizontalLineLabel(show: true, labelResolver: (_) => 'avg'))])`.
- **[inferred]** Animate with `BarChart(duration: 250-300ms, curve: Curves.easeOutCubic)` on period change. Keep it short so swiping between periods stays snappy.

### Gaps
- No primary source gives bar widths or corner radii for Monzo, Revolut, or Copilot. All numeric styling above is my recommendation, checked against fl_chart's API.

---

## Q5. Comparison to previous period, budget lines, highlighting top merchants/categories

### Takeaway
The proven patterns:

- A **dotted reference line**: previous-period or budget pace (Copilot).
- A **"vs last period" delta** next to the headline.
- **Traffic-light status** for category budgets (Copilot).
- **Ranked lists switchable to merchants** (Revolut, Monzo).

### Cited Findings
- Copilot's dotted ideal-pace line (budget) or last-month-spread-evenly line (no budget), with a "more/less than last month" label on the solid line — [Copilot help](https://help.copilot.money/en/articles/6045480-dashboard-tab)
- Copilot Cash Flow compares with the same-length previous range, shown as a dotted line, with the comparison value in the tap tooltip — [Copilot help: Cash Flow](https://help.copilot.money/en/articles/9682232-cash-flow-tab-overview)
- Copilot category bars go green, then yellow/orange, then red against budget — [Copilot help: Categories](https://help.copilot.money/en/articles/9504513-categories-tab-overview)
- Monzo Targets graph progress against a monthly budget, and Plus/Premium users get a suggested target based on past behaviour — [Monzo help](https://monzo.com/help/budgeting-overdrafts-savings/trends-spending-and-balance-web); [Monzo blog: targets](https://monzo.com/blog/targets-in-trends)
- Revolut and Monzo let you break spending down by merchant — [Revolut help](https://help.revolut.com/en-AU/help/app-features/budgeting-and-analytics/how-can-i-see-a-spending-breakdown-by-category-or-merchant-or-country/); [Monzo help](https://monzo.com/help/budgeting-overdrafts-savings/what-trends-tab-web)
- Emma's month-over-month line chart compares this month with last — [Emma](https://emma-app.com/features/tracking/analytics)

### Inferences
- **[inferred]** For SMS data, "merchant" can be the counterparty name parsed from SMS (e.g., the telebirr payee). Add a "Top merchants" card with the top 3-5 rows (name, count of transactions, amount).
- **[inferred]** Delta chip:
  - Content: "↑ 18% vs last week". The arrow plus sign plus text means it doesn't rely on color.
  - For spending, up is bad, so use `error`-tinted text with an arrow. Down uses a success/tertiary tint.
  - Hide the chip when the previous period has no data, to avoid "∞%".
- **[inferred]** Previous-period overlay on the daily bars: a ghost bar behind each bar (fl_chart `backDrawRodData` with the previous value, `surfaceContainerHighest`), or a second thin rod. Keep this optional, because it adds clutter.
- **[inferred]** Per-category comparison in the ranked list: a small "+ETB 320" or "−12%" under each amount.

### Gaps
- No sources on how users perceive dotted pace lines vs ghost bars.

---

## Q6. Accessibility & dark mode

### Takeaway
Pair color with **labels, icons, and text deltas**. Meet **3:1** contrast for chart marks and **4.5:1** for text. Design a **separate dark palette** instead of inverting the light one.

### Cited Findings
- **WCAG thresholds as cited by UK gov:** **3:1** for graphical elements and **4.5:1** for text — [UK GSS colours guidance](https://gss.civilservice.gov.uk/policy-store/data-visualisation-colours-in-charts/)
- **Atlassian:** add other indicators such as shapes, textures, patterns, or **direct labels**, and don't rely on color alone. Its chart colors meet WCAG AA 3:1 on all elevation surfaces — [Atlassian data-viz color](https://atlassian.design/foundations/color/data-visualization-color); Morningstar says the same — [Morningstar](https://design.morningstar.com/systems/data-visualization/guidelines/accessibility)
- **EU guide:** color is a weak channel for decoding data — [data.europa.eu colour guidelines](https://data.europa.eu/apps/data-visualisation-guide/colour-guidelines)
- **Dark mode:**
  - Most visualizations were designed for light mode, and switching to dark creates visibility problems — [Chameleon, arXiv 2025](https://arxiv.org/html/2512.00516v2)
  - Datawrapper's automatic dark mode makes elements brighter, with an option to keep the original colors — [Datawrapper dark mode](https://www.datawrapper.de/academy/dark-mode-in-embedded-datawrapper-visualizations)
  - Inverting a light palette harms data viz first, so dark needs its own chroma and lightness adjustments — [Fuselab](https://fuselabcreative.com/dark-mode-color-palette/) (unverified authority)
- **Material:** the Material data-viz page is marked beta (M2-era). Per a secondary GitLab issue, M3 has no dedicated data-viz palette. M3 color is built on luminance and tone, so contrast can be reasoned about from tonal differences — [material.io data viz](https://material.io/design/communication/data-visualization.html); [GitLab issue](https://gitlab.com/gitlab-org/gitlab-services/design.gitlab.com/-/work_items/3378); [Google codelab](https://codelabs.developers.google.com/color-contrast-accessibility)
- Material's tips say interactive charts need accessibility markup so assistive tech can read them — [Material blog](https://m2.material.io/blog/data-visualization-accessibility)

### Inferences
- **[inferred]** Flutter:
  - Wrap each chart in `Semantics(label: 'Spending this week ETB 8,420. Highest Tuesday ETB 2,100…')`. fl_chart canvases aren't exposed to TalkBack.
  - The ranked list and summary tiles are real widgets, so they're accessible by default. Another reason to keep the list.
- **[inferred]** Category colors: define each as a pair (light: M3 tone ~40-50, dark: tone ~70-80 of the same hue), e.g., via `ColorScheme.fromSeed(seedColor: hue).primary` in each brightness. Check that every color has at least 3:1 against `surface` and `surfaceContainer`.
- **[inferred]** Always show the category icon next to its color dot. Use text or arrows for deltas. Don't use red and green alone for in vs out; add "+" / "−" signs and labels.
- **[inferred]** Use tabular figures (`FontFeature.tabularFigures()`) for amounts. Respect text scaling, and let summary tiles wrap rather than truncate at 200% font scale.

### Gaps
- No official M3 chart palette or token spec found.

---

## Q7. Do / Don't list (synthesis — sourced where noted, otherwise [inferred])

**Do**
- Cap donut slices at about 5 and fold the rest into "Other". Sort largest first and put the total in the center — [Datawrapper](https://www.datawrapper.de/docs/how-to-create-a-donut-chart)
- Pair the donut with a ranked list (amount + %), because bars and lists are better for ranking — [SAGE 2024](https://journals.sagepub.com/doi/10.1177/14738716241259432); [YNAB](https://www.ynab.com/whats-new/spending-breakdown-on-mobile)
- Compare with the same-length previous period, and month-to-date with the same days of last month — [Copilot](https://help.copilot.money/en/articles/9682232-cash-flow-tab-overview)
- Use a dashed reference line for pace, budget, or average — [Copilot](https://help.copilot.money/en/articles/6045480-dashboard-tab)
- Exclude own-account transfers and top-ups from spending — [Revolut](https://help.revolut.com/help/accounts/budget-and-analytics/how-can-i-see-my-spending-and-income-analytics/); [Monzo community](https://community.monzo.com/t/trends-a-big-update-to-the-monzo-experience/121013/1)
- Make every chart element and list row tappable through to its transactions — [Revolut](https://help.revolut.com/en-AU/help/app-features/budgeting-and-analytics/how-can-i-see-a-spending-breakdown-by-category-or-merchant-or-country/); [Copilot](https://help.copilot.money/en/articles/9682232-cash-flow-tab-overview)
- Keep category colors fixed per category, and use one accent hue plus a muted version for bars [inferred]
- Highlight today or the selected bar, and label sparsely: 7 weekday letters, or every 7th day for a month [inferred]
- Use the compact ETB format on axes ("2K") and full amounts in tooltips and lists ("ETB 2,150.00") [inferred]
- Design an empty state ("No spending recorded this week") instead of an empty axis [inferred]

**Don't**
- Don't use more than 6 donut slices, slice labels on the ring, or 3D or exploded pies — [Datawrapper](https://www.datawrapper.de/docs/how-to-create-a-donut-chart) / [inferred]
- Don't encode in/out or over/under by red and green alone — [Atlassian](https://atlassian.design/foundations/color/data-visualization-color)
- Don't invert the light palette for dark mode — [Fuselab](https://fuselabcreative.com/dark-mode-color-palette/); [Chameleon](https://arxiv.org/html/2512.00516v2)
- Don't let one big payment (rent, school fees) flatten the chart. Consider excluding recurring payments or capping the axis — [Copilot](https://help.copilot.money/en/articles/6045480-dashboard-tab) / [inferred]
- Don't put paired income and expense bars per day on a phone, or put salary on the same daily axis [inferred]
- Don't use vertical gridlines, chart borders, or heavy axis lines (fl_chart's defaults show a border and grid, so turn them off explicitly) [inferred]
- Don't leave `fitInsideHorizontally` false, or edge tooltips clip — [fl_chart docs](https://github.com/imaNNeo/fl_chart/blob/main/repo_files/documentations/bar_chart.md)
- Don't assign colors by rank or index, or Food turns blue next week [inferred]
- Don't show "%" deltas when the previous period is empty or tiny [inferred]
