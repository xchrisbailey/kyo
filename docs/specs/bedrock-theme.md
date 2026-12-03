# Bedrock theme

Status: Product behavior confirmed. Specification only; implementation is broken into separate tickets.

## Problem Statement

Kyo's look is its own, separate from Bedrock (github.com/xchrisbailey/bedrock), the design system and rules every one of Chris's projects now shares. Kyo doesn't use Bedrock's tokens, fonts or iOS rules, so it looks unlike the other projects. Agents working on it also don't get Bedrock's rules.

## Solution

Adopt Bedrock in Kyo:

- Add a fourth **theme**, **Bedrock**, built from Bedrock's Swift package tokens with **Katagami Sans** as its header font. Make it the default.
- Show the Bedrock theme on the Apple Watch when the phone picks it, and before the Watch has heard from the phone.
- Bring Bedrock's agent rules into `AGENTS.md` and install the SwiftUI Pro skill.
- Audit Kyo's floating controls against Bedrock's Liquid Glass rules (B6).

Terms follow `GLOSSARY.md`: **Theme**, **Header font**, **Today**, **Month**, **Section**.

## User Stories

1. As a Kyo user, I want a Bedrock theme, so that Kyo looks like the rest of Chris's apps.
2. As a new Kyo user, I want to start in the Bedrock theme, so that I see Kyo's intended look first.
3. As a Kyo user who never picked a theme, I want to see the Bedrock theme after updating, since it is the new default.
4. As a Kyo user who picked the Kyo, Neko or Techo theme, I want to keep that theme after updating.
5. As a Kyo user, I want the Bedrock theme in light and dark to follow my palette preference, like every other theme.
6. As a Kyo user with a Watch, I want the Watch to show the Bedrock theme when my iPhone uses it.
7. As a Kyo user who uses a larger text size, I want Katagami headers to grow with it.
8. As a VoiceOver user, I want the Bedrock preview card to announce its name and whether it is selected, like the other cards.

## Implementation Decisions

### Bedrock package

- Add the `Bedrock` Swift package from `https://github.com/xchrisbailey/bedrock` in `project.yml`. Pin it to an exact revision, because Bedrock has no tags. Link the `Bedrock` library to the Kyo and KyoWatch targets, and to KyoTests wherever the theme code is compiled.
- Never edit Bedrock's generated files. If a role has no Bedrock token, list it in the PR as a token Bedrock should add, and don't invent a one-off.
- Kyo's `Palette` and Bedrock's `Palette` share a name. Qualify Bedrock's as `Bedrock.Palette` where both are visible. Don't rename Kyo's type.

### The Bedrock theme (phone)

- id `bedrock`, name `Bedrock`. It comes first in `Theme.all` and in the picker.
- Every palette role takes its value from a Bedrock token: the light value in `light` and the dark value in `dark`. Use a semantic token (`Colors.*`) where one fits. Where a role needs a single mode's value, take it from the token's ramp (`Bedrock.Palette.*`). Mapping:

| Kyo role | Bedrock token |
| --- | --- |
| screenBackground | `bg` |
| sheetBackground, card, listRow | `bg-surface` |
| primaryText | `text` |
| secondaryText, rowDetailText | `text-muted` |
| tertiaryText | `text-subtle` |
| separator | `border` |
| fill | `bg-subtle` |
| accent, controlTint | `primary` |
| onAccent, onAccentText, onControlTint, todayNumeral | `on-primary` |
| warning / onWarning | `warning` / `on-warning` |
| warningText (new) | `warning-text` |
| destructive / onDestructive | `danger` / `on-danger` |
| destructiveText (new) | `danger-text` |
| barBackground | `nil` (system Liquid Glass) |
| scrim | `graphite-900` at 60% (no Bedrock token; report it) |
| onScrim | `graphite-50` |
| kindEvents, kindTasks, kindHabits, kindMemos | raw ramps, since they are tags (B1). Choose distinct hues that meet the theme contrast floors, and review them from screenshots |

- Kyo draws text in `warning` and `destructive` as well as filling with them, and B1 forbids amber as a text colour (amber-400 on paper is 1.98:1). Add `warningText` and `destructiveText` roles to `Palette`. In the Kyo, Neko and Techo themes they equal `warning` and `destructive`, so nothing changes there. Every place text or a glyph is drawn in those colours on a background (not on their own fill) uses the new roles, e.g. "Paused" in `VoiceRecorderView` and the cap note in `MemoViews`.
- Bedrock cards have a `border` hairline (B3). Add an optional `cardBorder` role to `Palette`, `nil` in the other three themes so they don't change. When it is set, draw it on every card drawn on the screen background: Today's sections, memo rows and cards, and the Month's grid and Day summary. The theme's preview card in Settings shows it too.
- The contrast floors in `docs/specs/themes.md` apply. The existing contrast test covers the new theme without a new test. Where a Bedrock value misses a floor, record the pair, keep the token, and report it as a Bedrock token gap.
- Header font: Katagami Sans, bundled from Katagami's v1.9.1 release (`KatagamiSans[wght].ttf`, a variable font) with its OFL licence, and registered in `UIAppFonts`. Its named instances resolve by PostScript name, so use the existing `.bundled(semibold: "KatagamiSans-SemiBold", bold: "KatagamiSans-Bold")`. Sections and navigation titles use semibold, and the large title uses bold. Match the Kyo theme's apparent header size with `sizeScale` if needed, and keep the font's own tracking.
- Body text, numerals and the wordmark stay as `docs/specs/themes.md` sets them (system font). Applying `.bedrockType` app-wide is out of scope; the Project section of `AGENTS.md` records this exception to B6.

### Default

- `ThemeStore` falls back to Bedrock, not Kyo, when nothing is stored or the stored id names no shipped theme. So do the `theme` environment default and the isolated UI-test launches.
- The storage key `kyo.theme.v1` and its values don't change. A user who picked Kyo has `kyo` stored and keeps it. A user who never picked has nothing stored and moves to Bedrock. This is intended.
- This supersedes user story 7 and "With nothing stored, the theme is Kyo" in `docs/specs/themes.md`. Update that spec and `GLOSSARY.md`, where the Kyo theme is called the default.

### Watch

- Add a Bedrock `WatchPalette` with the phone Bedrock theme's dark values. `Shared/WatchPalette.swift` also compiles into the phone app and KyoTests, where Bedrock's semantic `Colors.*` are dynamic and resolve light by default, so build the Watch palette from the dark ramp members (`Bedrock.Palette.*`), which are fixed on every platform.
- Bedrock colours are stored at Float precision. Convert a Bedrock `Color` to a `UIColor` on the phone and to components on the Watch through one shared bridge, so both sides of the parity test go through the same rounding. Don't copy hex values.
- The Watch palette has `warningText` and `destructiveText` roles too, so text isn't drawn in a fill shade. They equal `warning` and `destructive` in the Kyo, Neko and Techo themes; Bedrock's are the phone's dark values. The recording dot is a status fill and stays `destructive` on both devices.
- The parity test requires a Watch palette for every phone theme, so the Watch palette ships in the same change as the phone theme.
- The Watch shows Bedrock before it has received an id. An id it doesn't know still falls back, now to Bedrock, and stays stored, as ADR 0007 describes. Amend ADR 0007's consequence lines to say this. An older phone sends `kyo` with its next snapshot write, so a new Watch beside it shows Bedrock only until the phone app next publishes.
- Watch fonts are unchanged: headers on the Watch already use the system font.

### Repo rules

- Copy Bedrock's `rules/AGENTS.md` into `AGENTS.md`. Kyo's current contents become its `## Project` section, which also records:
  - `Font: katagami` (for the Bedrock theme's headers);
  - the Kyo, Neko and Techo themes keep their own palette values, as an exception to B1;
  - text styles follow `docs/specs/themes.md`, as an exception to B6's `.bedrockType`.
- Add `CLAUDE.md` containing `@AGENTS.md`.
- Install the SwiftUI Pro skill at project scope.

### Liquid Glass audit

- Check every custom floating control against B6.
- Known: the Watch's Today capsule (`WatchTodayView`) draws `.regularMaterial` under `.glassEffect`. That is a faked fallback on an OS that always has glass, so remove the material. This supersedes the material exception in `docs/specs/watch-themes.md`; update those lines.
- Kept on purpose: the clear-glass + button (#274) and the audio player bar's opaque `barBackground` in Neko and Techo (themes spec). Report any other finding; don't change a recorded decision.

## Testing Decisions

- The theme choice: with nothing stored, or an unknown id, the theme is Bedrock. A stored `kyo` still gives Kyo.
- Contrast: the existing per-theme contrast test covers Bedrock.
- Watch: with no stored id the Watch store gives Bedrock, and the parity test includes Bedrock.
- UI: a Katagami header grows with the device text size, as the existing bundled-font UI test does for the other fonts. Update any UI test that assumed the default is Kyo.
- Review the look from PR screenshots of Today, the Month, Settings and a sheet, in light and dark, and of the Watch.

## Out of Scope

- `.bedrockType` and Katagami for body text, and restyling the Kyo, Neko or Techo themes.
- Widgets.
- Changing Bedrock itself. Missing tokens are reported, not added.