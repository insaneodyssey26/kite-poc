# Notes on Kite Android v3.12.1

I use Kite daily to track a small portfolio and noticed a few rough edges after the December 2026 update. Instead of just complaining on Twitter, I spent an hour running basic checks over ADB on my phone (no decompiling or anything invasive, just screenshots + `am start -W` + `dumpsys`) and wrote down what I found, plus a few ideas for how I'd clean up the new Home screen.

**Test setup:** Nothing Phone (2) (`AIN065`), Android 16 (`1080x2412`), `com.zerodha.kite3` v3.12.1 (`versionCode=255`, updated Dec 16, 2026).

---

## 1. Real bugs / glitches I spotted

### Top bar clips `NIFTY BANK` at the profile avatar
On Watchlist, Orders, and IPO & Bids, when the index point change gets slightly wider (`62,374.95 -364.05 (-0.58%)`), the closing `)` gets cut off right behind the circular profile picture. It fits fine when the number is narrower (like `-317.85 (-0.50%)`). Looks like a fixed-row overflow issue where the right block needs a tighter font scale or flex constraint.

### `NEP` (Neptune Holidays) is missing from Home → IPOs
Under **IPO & Bids → Ongoing (6)**, there are 6 open IPOs: `ECOFUEL`, `NEP`, `KBUILD`, `MAHARAJA`, `SDE`, and `SUPREET` (with price bands and `Apply` buttons).
On **Home → IPOs**, `NEP` (`21st - 23rd Dec`) doesn't show up at all, the sort order is different, and there are no price bands or apply buttons—just the listing date. Probably two different endpoints or filters backing the same list.

### Account overview truncates instead of rounding
On the Home screen, the summary card drops decimals instead of rounding to the nearest `0.01k`:
- Invested `19,708.45` shows as `19.70k` (should be `19.71k`)
- Current `24,626.25` shows as `24.62k` (should be `24.63k`)
- P&L `+4,917.80` shows as `+4.91k` (should be `+4.92k`)

Small thing, but it stands out immediately when you flip between Home and Portfolio.

### Minor formatting & casing inconsistencies
- **Space before `%`:** Portfolio's bottom `Day's P&L` bar shows `+0.33 %`, everywhere else is `+24.95%` (no space).
- **Missing `+` sign:** On Watchlist, positive day change is `(+0.72%)`. On Portfolio rows, it drops the `+` (`0.53%`, `0.26%`, `4.28%`).
- **Missing `₹`:** On Home, `Funds` shows `₹ 23.00`, right next to `Positions (1)` showing `P&L +2.50` with no `₹`.
- **Tab label:** `"High volatility Stocks"` has mixed casing, and the next tab cuts off at the right edge as `"5"`.

### Sparklines vs. daily % mismatch on Home
On Home → Top Gainers, `CGCL` is green at `+7.43%`, but the sparkline right next to it slopes down and ends in a green dot at the bottom. The explanation (`Charts indicate last 5 days trend`) is tucked in small grey text at the bottom of the card. Either default the sparkline to `1D` when showing `1D %`, or put the `5D` label next to the percentage/curve so it doesn't look broken at a glance.

---

## 2. Launch speed & stale prices

I expected to find a slow Android launch, so I timed a few starts with `am start -W`:

| Run | State | TotalTime | WaitTime |
| --- | --- | ---: | ---: |
| First cold start (after idle) | COLD | 535 ms | 540 ms |
| Cold start 1 | COLD | 431 ms | 439 ms |
| Cold start 2 | COLD | 425 ms | 428 ms |
| Cold start 3 | COLD | 458 ms | 461 ms |
| Bring back from background | HOT | 52 ms | 53 ms |

So the Android shell itself is actually fast and consistent. Since Kite is Flutter, `am start -W` only measures `MainActivity` coming up—not when the Dart isolate finishes hydrating state, hitting REST, and binding WebSocket ticks.

One thing from `dumpsys meminfo com.zerodha.kite3` right after launch:
- **Total PSS:** `228.7 MB` (`396.4 MB` RSS)
- Java Heap: `7.8 MB`
- Native Heap: `31.6 MB`
- Code: `33.4 MB`
- Private Other (mostly Dart/Flutter heap): `133.8 MB`

At `~229 MB` PSS, Android's background process killer is much more likely to evict the app on 6–8 GB phones. That's likely part of why the app sometimes snaps open instantly (HOT start) and other times feels sluggish or stuck waiting on a fresh socket/API cycle after resume.

What I'd consider on the client side:
- **Quiet stale-price handling:** Don't add a pulsing green "Live" dot—when ticks are healthy, show nothing. Only if no tick/heartbeat arrives for ~5–10s while the market is open, fade in a muted one-line note (`Prices delayed · Retrying` or `Updated 14s ago`), and hide it the moment ticks resume.
- **Hard timeouts + cached first frame:** Paint the last cached holdings immediately and keep socket recovery decoupled so a stalled handshake never forces a user to kill and reopen the app.
- **Measure post-shell TTFD:** Track actual time to interactive dashboard in Flutter (plus `reportFullyDrawn()`), rather than relying only on shell launch metrics.

---

## 3. Thoughts on the new Home screen

Right now, Home feels like four different screens stacked together: Account summary, Screeners (Top Gainers/Losers/High Volatility/52W), a full IPO list (even though `IPO & Bids` already has its own bottom tab), and Economic/Earnings calendars.

If I were trimming it down:
- **Keep Home focused on what's actually mine:** Compact Account card (overall P&L + Day's P&L together, not split across top and bottom of the screen), followed by my own holdings' top movers with small sparklines.
- **Move screeners to a separate Discover view:** Keep Gainers / Losers / High Volatility / 52W breakouts together in one dedicated place with matching `1D` sparklines.
- **Replace the duplicate IPO list on Home** with a single compact row (`6 IPOs open · View in Bids`) that jumps straight to the existing `IPO & Bids` tab.
- **Portfolio sparklines:** Kite already builds and renders sparklines on Home—letting users toggle compact inline sparklines on Holdings rows would give visual scanners what they like about apps like Groww without bloating the screen for power users.

*(Also, credit where it's due: the Orders tab is super clean—clear status pills, timestamps, zero clipping.)*

---

## POC screenshots

Simulated demo data only—no live APIs connected.

<table>
  <tr>
    <td><img src="poc_screenshots/poc_home.png" alt="Home" width="230" /></td>
    <td><img src="poc_screenshots/poc_portfolio.png" alt="Portfolio" width="230" /></td>
    <td><img src="poc_screenshots/poc_screeners.png" alt="Screeners" width="230" /></td>
  </tr>
  <tr>
    <td align="center"><sub>Home</sub></td>
    <td align="center"><sub>Portfolio</sub></td>
    <td align="center"><sub>Screeners</sub></td>
  </tr>
</table>

<table>
  <tr>
    <td><img src="poc_screenshots/poc_home_bottom.png" alt="Home (scrolled)" width="230" /></td>
    <td><img src="poc_screenshots/poc_demo_notes.png" alt="What changed" width="230" /></td>
    <td><img src="poc_screenshots/poc_privacy.png" alt="Privacy mode" width="230" /></td>
  </tr>
  <tr>
    <td align="center"><sub>Home (scrolled)</sub></td>
    <td align="center"><sub>What changed</sub></td>
    <td align="center"><sub>Privacy mode</sub></td>
  </tr>
</table>

---

— Masum. A small Flutter POC (`kite_redesign_poc/`, demo data only) is in this repo, with release APKs under Releases. Personal screenshots of my real Kite account are intentionally kept out of the public repo.
