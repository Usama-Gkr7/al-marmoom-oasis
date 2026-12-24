# Al Marmoom Oasis brand guide (always apply)

Every screen in every app (guest, staff, kitchen, admin) uses this guide. Values are taken from the approved prototype (`prototype/index.html`). Do not invent new colours, fonts or logo versions. If something is missing here, match the prototype and add it to this file.

Assets: `assets/brand/`

| File | Use |
|---|---|
| `logo-mark.svg` | Leaf-and-palm mark, gold outline with black palm. On light backgrounds |
| `logo-mark-on-dark.svg` | Same mark, gold outline with light-gold palm. On black and dark backgrounds |
| `logo-full-light.png`, `logo-full-dark.png` | Full lockup preview: mark, Arabic name, English name |
| `app-icon-1024.png` | App icon master (gold mark on black), 1024 x 1024 |
| `fonts/` | Plus Jakarta Sans (Regular 400, Medium 500, SemiBold 600, Bold 700, ExtraBold 800) and Reem Kufi (SemiBold 600, Bold 700) as static TTF files, with their OFL licences |

The mark and lockup are the prototype's versions. If the company has an official logo file, it replaces these and this table is updated.

## 1. Personality

Heritage, royal, warm desert luxury. Calm and premium, never loud. Black and royal gold carry the brand; warm neutrals carry everything else. Real photos of food, horses, camels and the oasis are the colour in the app. Gold is trim, not a wash: gold edges, icons, badges and one showpiece per screen. No green anywhere. (Royal look approved by the owner on 23 Dec 2026; it replaced the olive dark theme.)

## 2. Logo

- Lockup: mark on top, Arabic name **واحة المرموم** in Reem Kufi Bold in gold, then **AL MARMOOM OASIS** in Plus Jakarta Sans ExtraBold, uppercase, letter spacing 0.32 em.
- On light backgrounds: mark `logo-mark.svg`, Arabic text solid gold `#B8862F`, English text `#111111`.
- On dark backgrounds: mark `logo-mark-on-dark.svg`, Arabic text with the gold gradient, English text `#F3EEE5`.
- Small spaces (app bar, sign-in header): mark plus Arabic name side by side, mark 28 to 32 px.
- Clear space around the logo: at least half the mark's height. Never stretch, recolour, outline, add shadows or put it on a busy photo without a dark scrim.
- App icon: gold mark on the black radial background (`app-icon-1024.png`). Splash: the same mark animating in, then the Arabic name.

## 3. Colour

### Light theme (default, Stage 1)

| Token | Hex | Use |
|---|---|---|
| `background` | `#F5F4F1` | App background |
| `surface` | `#FFFFFF` | Cards, sheets, inputs (with glass fill, see section 6) |
| `surfaceAlt` | `#ECEBE7` | Secondary surfaces, inactive chips |
| `ink` | `#111111` | Main text, primary buttons, active nav pill |
| `inkSoft` | `#3A3A3A` | Top of black gradients |
| `muted` | `#666666` | Secondary text, captions |
| `line` | `rgba(0,0,0,0.10)` | Dividers and borders |
| `gold` | `#B8862F` | Brand accent: icons, highlights, Arabic logotype, small accents |
| `goldLight` | `#F6DC98` | Gold gradient start, highlights on black |
| `goldMid` | `#D9A94E` | Gold gradient middle |
| `goldDeep` | `#B9852E` | Gold gradient end |
| `goldTint` | `#FFF2CF` | Soft gold backgrounds (points badge, invite card) |
| `goldTextOnTint` | `#8A5A12` | Text on gold tint backgrounds |
| `coral` | `#FF6F5B` | Rare warm accent (notification dot, sale tag) |
| `success` | `#1D6B3A` on `#E7F2EA` | Success status |
| `warning` | `#8A5A12` on `#FFF1D2` | Waiting and warning status |
| `danger` | `#D13F3F` (text), `#A8432A` on `#FDECEA` (chips) | Errors |

Gradients:
- **Black (primary buttons, wallet card, active chip, nav pill):** `#3A3A3A` -> `#111111` (55%) -> `#0A0A0A`, 135 degrees.
- **Royal gold (heritage carousel, premium highlights, dark-theme primary buttons):** `#F6DC98` -> `#D9A94E` (55%) -> `#B9852E`, 135 degrees.

### Dark theme ("Midnight Majlis": black with a touch of navy, indigo and ember light, ivory accents)

Chosen 24 Dec 2026 (option A). Matte throughout: no glossy highlights.

| Token | Value |
|---|---|
| `background` | `#14151C` -> `#0D0D11` over the charcoal stone texture, with a faint indigo light top right (`rgba(80,72,160,0.30)`), a warm ember glow on the left (`rgba(201,130,60,0.14)`) and a soft indigo glow low right |
| Cards | `#1F2029` -> `#191A22`, an indigo glow in the top corner and a faint ember at the bottom, `rgba(255,255,255,0.09)` hairline, soft shadow |
| `surface` / `surfaceAlt` | `#1B1C24` / `#23242E` |
| `ink` / `inkSoft` / `muted` | `#F3EEE6` / `#D6D1C8` / `#A09C95` |
| `accent` | Ivory `#EDE7DC` (selection, progress, icons) |
| Primary buttons, Review order, selected tab | Matte ivory `#F1EBDF` -> `#DDD5C6`, dark text `#14161F` |
| Gold | Membership card; carousels (offer title, tag, frame, dots and button; dish-carousel tags and dots) in matte gold `#D6BC85` -> `#C5A86E` |
| `danger` | `#FF9E92` |

QR codes stay dark on white in both themes so cameras can scan them.

### Contrast rules (checked)

- Gold text on white fails (about 2.4:1). Use gold for icons, badges, borders, button fills and large display text only; body text, prices and labels on light surfaces are `#111111` or `#666666`.
- Black text on the gold gradient passes. White text on black passes.
- Every text and background pair must reach 4.5:1 (3:1 for text 24 px and larger). Check with `node .claude/skills/apple-design/scripts/contrast.mjs --fg "#hex" --bg "#hex"`.

## Gold policy (CEO direction, 24 Dec 2026)

The app should feel mature, like a native Apple app, not decorated. Gold appears **only** on the membership card (its trim, chip, bar and tier name), on card details (a card chip, figures printed on a card) and in the logo. On the **dark theme** a flat matte gold (`#D6BC85` -> `#C5A86E`; trim `#D0B47C`) is also used in the carousels (offer banner title, tag, frame, dots and its button; dish carousel tags and dots). Other calls to action on the dark theme are matte ivory. Everything else uses one matte monochrome accent:

| Role | Light | Dark |
|---|---|---|
| `accent` (selection, progress, current step, switches, small highlights) | graphite `#1C1C1E` | warm ivory `#EDE7DC` |
| `onAccent` | `#FFFFFF` | `#111111` |
| Soft tint (points pill, highlighted panels) | `#F0EEEA` | `#242424` |
| Text on black panels (cart bar, photo tags) | white | white |

- No shimmering or animated gold text, no gold glows, no gold borders on controls, no sparkles.
- Dark theme surfaces are matte: flat fills, a fine hairline and a soft shadow; no glossy top highlights or glaze.
- The phone nav is a floating frosted-glass capsule with icons only (labels kept for screen readers) and a clear glass lens under the active icon.
- The guest avatar is a plain monogram circle.
- `OasisGradients.gold` keeps its name for now but is the accent fill; real gold is `OasisGradients.brandGold`, for cards only.

## 4. Typography

- Interface font: **Plus Jakarta Sans**. Screen and section titles: **Cormorant Garamond** (bundled, OFL, one weight), set larger because its letters run small. The Arabic name واحة المرموم on the member card in **Reem Kufi**. Arabic brand name and, from Stage 2, Arabic interface text: **Reem Kufi** (headings) with a readable Arabic body face chosen then.
- Fonts are bundled from `assets/brand/fonts/` (no runtime download from Google Fonts).
- Prices and numbers use tabular figures.

| Style | Size / line height | Weight | Letter spacing | Use |
|---|---|---|---|---|
| `display` | 34 / 38 | 800 | -0.8 | Wallet balance, splash |
| `h1` | 28 / 31 | 800 | -0.7 | Screen titles |
| `h2` | 18 / 22 | 700 | -0.2 | Section titles |
| `title` | 16 / 22 | 700 | 0 | Card titles, list item titles |
| `body` | 16 / 24 | 400 | 0 | Body text |
| `bodyStrong` | 16 / 24 | 800 | 0 | Prices, primary button labels |
| `label` | 13 / 19.5 | 700 | 0 | Chips, nav labels, small buttons |
| `caption` | 13 / 19.5 | 400 | 0 | Secondary text (`muted`) |
| `micro` | 11 / 16 | 800 | 0.3 | Tags, badges (never smaller than 11) |

## 5. Shape and spacing

- Spacing on a 4 px grid: 4, 8, 12, 16, 20, 24, 32, 40. Screen side padding 20.
- Radius (royal look, tighter corners): small 10, inputs 12, list rows and buttons 14, cards 16, sheets and hero cards 20, nav bar 22, chips and pills 999. `packages/oasis_ui` tokens are the source of truth.
- Heights: primary button 54, input 56, chip 40, bottom nav 70 (active pill 56).
- Touch targets at least 44 x 44.

## 6. Surfaces and liquid glass

- Glass card (cards, list rows, inputs, chips): fill gradient `rgba(255,255,255,0.58)` -> `rgba(255,255,255,0.34)` at 145 degrees, 1 px border `rgba(255,255,255,0.85)`, shadow: inner top highlight plus soft drop `0 12 32 -14 rgba(40,30,10,0.28)` and `0 2 6 -2 rgba(40,30,10,0.08)`.
- Real blur (`BackdropFilter`, sigma about 24, saturation 1.8) only on floating layers: bottom nav, sheets, toasts, app bar on scroll. Lists and cards use the glass fill without blur, for speed on older phones.
- Black cards (wallet): black gradient, radius 28, inner top highlight `rgba(255,255,255,0.35)`, drop shadow `0 28 50 -26 rgba(0,0,0,0.55)`.

## 7. Motion

- Calm motion with no overshoot: `Cubic(0.22, 1, 0.36, 1)` for taps, pills, sheets and charts drawing in. Standard ease: `Cubic(0.2, 0.8, 0.2, 1)`.
- Durations: press feedback 150 to 200 ms (scale to 0.96), chip and toggle 350 to 450 ms, nav pill slide 550 ms, sheet 600 ms, toast 600 ms.
- Signature micro-animations: sliding liquid nav pill, add-to-cart flying dot, balance and points count-up, points burst after an order, gold shimmer on the heritage carousel.
- Respect the system "reduce motion" setting: replace movement with a fade.

## 8. Icons and imagery

- Line icons, 2 px stroke, rounded ends, 20 to 24 px (one icon set across the app, no emoji as icons).
- Photos: real Al Marmoom food, rides and venue photos (`prototype/img/`), rounded to the card radius, never stretched. Dark scrim under any text on a photo.
- Heritage carousel artwork uses the royal gold palette.

## 9. Voice

Warm, short and clear. Sentence case. Prices as `AED 79` (prices include 5% VAT). Points as `+79 pts`. English first; Arabic in Stage 2.

## 10. Flutter tokens (starting point for `packages/oasis_ui`)

```dart
abstract final class OasisColors {
  static const background = Color(0xFFF5F4F1);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceAlt = Color(0xFFECEBE7);
  static const ink = Color(0xFF111111);
  static const inkSoft = Color(0xFF3A3A3A);
  static const muted = Color(0xFF666666);
  static const line = Color(0x1A000000);
  static const gold = Color(0xFFB8862F);
  static const goldLight = Color(0xFFF6DC98);
  static const goldMid = Color(0xFFD9A94E);
  static const goldDeep = Color(0xFFB9852E);
  static const goldTint = Color(0xFFFFF2CF);
  static const goldTextOnTint = Color(0xFF8A5A12);
  static const coral = Color(0xFFFF6F5B);
  static const danger = Color(0xFFD13F3F);
}

abstract final class OasisGradients {
  static const black = LinearGradient(
    begin: Alignment.topLeft, end: Alignment.bottomRight,
    colors: [Color(0xFF3A3A3A), Color(0xFF111111), Color(0xFF0A0A0A)],
    stops: [0, 0.55, 1],
  );
  static const gold = LinearGradient(
    begin: Alignment.topLeft, end: Alignment.bottomRight,
    colors: [Color(0xFFF6DC98), Color(0xFFD9A94E), Color(0xFFB9852E)],
    stops: [0, 0.55, 1],
  );
}

abstract final class OasisRadius {
  static const input = 16.0, row = 18.0, button = 18.0, card = 22.0,
      nav = 26.0, hero = 28.0, pill = 999.0;
}

abstract final class OasisMotion {
  static const spring = Cubic(0.34, 1.56, 0.64, 1);
  static const ease = Cubic(0.2, 0.8, 0.2, 1);
}
```

pubspec fonts (in `packages/oasis_ui`, with the TTFs copied from `assets/brand/fonts/`):

```yaml
flutter:
  fonts:
    - family: PlusJakartaSans
      fonts:
        - asset: fonts/PlusJakartaSans-Regular.ttf
          weight: 400
        - asset: fonts/PlusJakartaSans-Medium.ttf
          weight: 500
        - asset: fonts/PlusJakartaSans-SemiBold.ttf
          weight: 600
        - asset: fonts/PlusJakartaSans-Bold.ttf
          weight: 700
        - asset: fonts/PlusJakartaSans-ExtraBold.ttf
          weight: 800
    - family: ReemKufi
      fonts:
        - asset: fonts/ReemKufi-SemiBold.ttf
          weight: 600
        - asset: fonts/ReemKufi-Bold.ttf
          weight: 700
```
