# NIFTY Fundamentals Radar

A single-page dashboard that scores NSE-listed companies on six fundamentals, draws each as a spider chart, and gives a health verdict. It also shows a share price chart for the selected company.

The page is one self-contained file, `index.html`. It has no build step and no server. It was published as a Claude artifact, but it also works opened directly in a browser.

## Live site

Published with GitHub Pages at https://ritz123.github.io/StockAnalysis/ (served from the `main` branch root; `index.html` is the page and `.nojekyll` turns off Jekyll processing).

## Features

- **My dashboard** opens with the highest-scoring company in each of 13 sectors. "Reset to top scorers" restores that list.
- **Browse by sector** with the chips above the cards. There are about 128 built-in companies. Cement and Telecom have fewer than 10 because few large names are listed.
- **Spider chart and verdict** for the selected company: score out of 100, a label (Strong, Healthy, Watch, Weak), strengths and watch points.
- **Compare** two companies on the radar and on the price chart (prices are indexed to 100 at the start).
- **Share price chart** for 1M, 3M, 6M, 1Y, 3Y and 5Y, with hover values.
- **Custom symbols:** type an NSE symbol. Built-in symbols are added directly. Others open a form where you enter the six figures by hand. Custom stocks have no price chart.
- **Dark and light theme** toggle. Your choice, your list and custom stocks are saved in the browser's `localStorage`.

## How scoring works

Each axis scores 0 to 100 on a linear scale between two thresholds. The health score is the average of the axes that apply.

| Axis | Measure | Scores 0 at | Scores 100 at |
|---|---|---|---|
| Valuation | P/E (lower is better) | 60x or above | 10x or below |
| ROE | Return on equity | 0% | 25% |
| ROCE | Return on capital employed | 5% | 25% |
| Growth | 3-year revenue CAGR | 0% | 20% |
| Net margin | Net profit / revenue | 2% | 25% |
| Low debt | Debt / equity | 2x or above | 0x |

Verdicts: Strong 65 or more, Healthy 50 to 64, Watch 38 to 49, Weak below 38. A blank axis (ROCE and debt for banks and lenders) is drawn at the midpoint and left out of the average. Thresholds are absolute, not relative to sector peers, so capital-heavy sectors score lower on margin and debt.

## Data and its limits

- **Fundamentals are rough estimates.** They are rounded FY2025 figures typed in from memory of public filings and screeners. They were not checked against NSE or company reports, and smaller names are the least certain. Verify before relying on them.
- **Prices are a snapshot taken on 4 Dec 2026.** They are closing prices from Yahoo Finance (NSE), daily for the last year and weekly before that, embedded in the page. They do not update.
- Tata Motors and LTIMindtree appear under their new listings (TMPV and LTM). Their fundamentals predate the Tata Motors demerger and the LTM rename.
- Sector lists mix NIFTY 100, NIFTY Next 50 and a few mid caps.
- This is a screening aid, not investment advice.

## Refreshing prices

`tools/fetch_prices.py` reads the symbol list from the HTML, downloads prices for each symbol, and writes a JSON file. It needs network access and Python 3 with only the standard library.

```
python3 -I tools/fetch_prices.py index.html prices.json
```

Then replace the contents of the `<script>window.NFR_PRICES=...;</script>` block near the end of `index.html` with the new JSON. The script has no automatic splice step. It lists any symbol that failed to download. A symbol that Yahoo no longer serves (for example after a rename) needs its entry in the `LIB` array renamed.

## Updating fundamentals

Fundamentals live in the `LIB` array in the page script. Each row is:

```
[symbol, name, sector, P/E, ROE %, ROCE %, 3y revenue CAGR %, net margin %, debt/equity]
```

Use `null` for a figure that does not apply. The `DEFAULT` array is unused. The default dashboard is computed by `topPicks()`.

## Releases

`tools/bump_version.sh <major|minor|patch> [--push] [--dry-run]` creates the next `vX.Y.Z` git tag from the latest one. It refuses to run with uncommitted changes and only pushes with `--push`. Pushing a `vX.Y.Z` tag triggers `.github/workflows/release.yml`, which creates a GitHub Release with generated notes and `index.html` attached.

## License

GNU General Public License v3.0. See `LICENSE`.
