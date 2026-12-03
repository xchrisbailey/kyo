# Project rules (Bedrock)

Chris's rules for coding agents (Claude Code, Codex, OpenCode) on every project. This file is the core: Part A applies to all projects, and Part B is Bedrock's design system for anything with a UI. Platform rules live beside it and are added only where they apply.

| Platform file | For                                                              |
| ------------- | ---------------------------------------------------------------- |
| `swift.md`    | Swift and SwiftUI apps (iOS, iPadOS, macOS, watchOS, visionOS)   |
| `web.md`      | Web apps and sites (Rat Stack, Vite+, Electron). Add `js.md` too |
| `expo.md`     | Expo and React Native apps. Add `js.md` too                      |
| `js.md`       | Any JavaScript or TypeScript: tooling and, for UI, motion skills |

**Setup:** a project's `AGENTS.md` is this file up to `## Project`, then each platform file that applies, in the table's order, then the project's own `## Project` section. In `CLAUDE.md`, add the line `@AGENTS.md`. Where the project section conflicts with these rules, the project section wins.

These rules override defaults or habits you bring. If a rule blocks the task, stop and ask; don't work around it.

# Part A: General

## A1. Dependencies

- Install with the project's package manager (look at the lockfile). Don't switch package managers.
- If a release-age, security or other install policy blocks a package, stop and ask. Don't change the policy.
- Use the docs that ship with the installed version (`node_modules/<pkg>/docs`, skills, `llms.txt`) over memory.

## A2. Workflow: Matt Pocock's skills

Matt Pocock's skills (https://github.com/mattpocock/skills) are the default way work moves from idea to shipped code.

**Install** (once per agent, one method each; installing twice duplicates every skill):

- Claude Code: `claude plugin install mattpocock-skills@claude-plugins-official`
- Codex: `codex plugin marketplace add mattpocock/skills`, then `codex plugin add mattpocock-skills@mattpocock`
- OpenCode and others: `npx skills@latest add mattpocock/skills -a opencode`, including `setup-matt-pocock-skills`

**Per repo, once:** run `/setup-matt-pocock-skills` before the other skills. It asks which issue tracker to use, the triage labels, and where docs go. Ask Chris; don't choose for him.

**The flow** for any feature or non-trivial change:

1. `grill-with-docs`: stress-test the idea and update the domain docs (glossary, ADRs).
2. `to-spec`: turn the conversation into a spec on the tracker.
3. `to-tickets`: break the spec into tracer-bullet tickets with blocking edges.
4. `implement-spec`: build the spec ticket by ticket, ending with its code review.
5. `retro`: suggest improvements to the environment after the session.

- Don't skip ahead. Without a spec and tickets from this flow, don't start implementing a feature. Small, self-contained fixes such as a typo or a one-file bug can go straight to code; say that you did.
- Move to the next step only when Chris says to, unless he asked for the whole flow end to end.
- Read the glossary and ADRs that `grill-with-docs` maintains before planning, and use their terms in code, specs and tickets.
- `implement-spec`'s review doesn't replace the gate: A9 still applies before you report done.
- If `retro` suggests something that would help every project, such as a new rule or check, say so, so it can go into Bedrock.
- Other skills in the set, such as `diagnosing-bugs` and `tdd`, are fine where they fit. The five-step flow stays the default.

## A9. Before you finish

- The gate in each platform file that applies passes.
- Report what you ran, what passed, and anything you couldn't check. Don't claim something works if you didn't run it.

# Part B: Design

## B1. Tokens only

- **Do not write raw colour values** in app code: no hex, `rgb()`, `hsl()`, `oklch()`, SwiftUI `Color.blue` or `Color(red:…)`, and no Tailwind default palette classes (`bg-gray-100`, `text-blue-600`). Every colour comes from Bedrock's tokens.
- **Use semantic tokens first:** `bg`, `bg-surface`, `bg-subtle`, `bg-muted`, `border`, `border-strong`, `text`, `text-muted`, `text-subtle`, `primary`, `primary-hover`, `on-primary`, `primary-subtle`, `primary-text`, `accent*`, `reward*`, `info*`, `success*`, `warning*`, `on-warning`, `danger*`, `on-danger`, `scrim`, `on-scrim`.
- **Use raw ramps only for** charts, tags, avatars and illustration (`teal-500`, `clay-300`…). Never use a ramp for text, backgrounds or borders of standard UI.
- **Spacing is a 4px grid**: Tailwind `p-1`…`p-16`, Swift `Space.s1`…`Space.s16`. No arbitrary values (`p-[13px]`, `mt-[7px]`).
- **Radius**: `xs` 4 · `sm` 6 · `md` 10 · `lg` 14 · `xl` 20 · `full`. Buttons and cards use `md`, sheets use `lg`, pills and avatars use `full`.
- **Type styles only**: `hero`, `display`, `title1`, `title2`, `title3`, `body`, `callout`, `caption`, `code`. No ad-hoc font sizes or weights. `hero` is for one glanceable number per screen at most.
- **Numbers that must line up** (timers, weights, counts, tables) use the style's mono variant: Swift `.bedrockType(.title2.numeric)`, web `font-mono` with the type class.
- **Pairings that pass contrast:**
  - Text on a fill: `on-primary` on `primary`, `on-danger` on `danger`, `on-accent` on `accent`, `on-reward` on `reward`, `on-warning` on `warning`, `on-scrim` on `scrim` (only over photos and media). Never put `text` on `accent`, `warning` or `reward`: it turns light in dark mode.
  - Tinted fills: `*-text` on `*-subtle`.
  - `text-subtle` is for placeholders and disabled states only.
- **Missing token?** Don't invent a one-off. Name the role you need in your summary so it can be added to Bedrock (`design/tokens/semantic.json`, then `npm run build`). Never edit Bedrock's generated files inside a project.

## B2. Fonts: chosen per project

Chris picks the font at project creation. It's either **Geist** (https://vercel.com/font) or **Katagami** (https://github.com/Kevin-Liu-01/Katagami).

- **When creating a project,** ask which one, and record the answer in the `## Project` section as `Font: geist` or `Font: katagami`.
- **For an existing project without one,** ask before adding it. Until Chris answers, the system font set is the fallback.
- **Never mix sets or add other font families.** Type styles (B1) stay the same whichever set is chosen.
- Both are SIL Open Font License 1.1, so the font files can be bundled. Each platform file says how to install and activate them.
- Geist's families: Geist, Geist Mono, Geist Serif, Geist Pixel (display only). Katagami's: Katagami Sans, Round, Text, Serif, Mono, plus CJK companions.
- **Geist Pixel** is for display text only: a logo, hero numbers or a splash screen. Never use it for body or UI text.
- **Katagami's extra members:**
  - Text: long reading (articles, books, notes), applied to reading views only.
  - Round: softer interfaces, only if Chris asks for it.
  - CJK: add the companions only when the app shows Chinese, Japanese or Korean text.

## B3. Look and feel

- The canvas is `bg` (warm paper), and cards sit on `bg-surface` with a `border` hairline. Use no pure white backgrounds.
- **Borders over shadows.** Shadows belong only on floating layers: menus, popovers, dialogs, toasts.
- **One primary action per view**, in `primary`. Secondary actions are neutral: `bg-subtle` fill or `border-strong` outline, with `text`.
- Signal colours (`danger`, `warning`, `success`, `info`) mean state. Don't use them as decoration. `accent` (coral) is for highlights and empty states, never body text. `reward` (gold) is for achievements only, such as a personal record or a milestone; its text uses `reward-text`.
- No gradients, no emoji as icons, no coloured left-border cards, no blue-to-purple "AI" styling.
- Icons: SF Symbols on Apple, `lucide-react` on the web. Default colour is `text-muted`; use the signal token when an icon shows state.
- Motion: default to 150–200ms ease-out for enter and exit. On web and Expo, Emil's skills (A7) decide the details. Always honour `prefers-reduced-motion` / `accessibilityReduceMotion`.

# Never

- Never start implementing a feature without going through the A2 flow, unless it's a small, self-contained fix.
- Never change an install policy or package manager to get a dependency in.
- Never report a check as passing without running it.
- Never hard-code a font family or add a font outside the project's chosen set (B2).
- Never use raw colour values in app code (B1).
- Never edit Bedrock's generated files (`design.css`, `tokens.js`, `Palette.swift`…) inside a project.
- Never use `warning` (amber), `accent` (coral) or `reward` (gold) as text colours; use their `*-text` tokens.

# Platform: Swift and SwiftUI

## A6. Swift / SwiftUI: SwiftUI Pro skill

- Every SwiftUI project uses Paul Hudson's **SwiftUI Pro** skill (`swiftui-pro`, https://github.com/twostraws/SwiftUI-Agent-Skill).
- If it isn't installed, install it at **project scope** so it's committed with the repo, then select Claude Code, Codex and any other agents in use:
  `npx skills add https://github.com/twostraws/swiftui-agent-skill --skill swiftui-pro`
  (Claude Code plugin alternative: `/plugin marketplace add twostraws/SwiftUI-Agent-Skill`, then `/plugin install swiftui-pro@swiftui-agent-skill`.)
- If `npx` is missing, stop and ask. Don't install Node or Homebrew yourself.
- Load and follow the skill for any SwiftUI work: views, navigation, state, layout, animation, accessibility.
- Before finishing a SwiftUI change, run a SwiftUI Pro review of the files you touched (`/swiftui-pro` in Claude Code, `$swiftui-pro` in Codex) and fix what it finds.
- **Precedence:** SwiftUI Pro decides _how_ to write SwiftUI (modern APIs, state, navigation, performance, deprecated API). Bedrock's design rules (Part B) decide _what it looks like_ (colours, type, spacing, radius, component choices). If the two conflict, the design rules win on appearance and SwiftUI Pro wins on API usage. Mention any conflict in your summary.

## Fonts in SwiftUI

- Bundle the chosen set's release files (Geist's GitHub release, or Katagami's), register them, then call `.bedrockFontSet(.geist)` or `.bedrockFontSet(.katagami)` once at the app root.
- On iOS, list the files under `UIAppFonts` in Info.plist; on macOS, set `ATSApplicationFontsPath`. `.bedrockType(_:)` then uses the chosen family and still scales with Dynamic Type.

## B6. SwiftUI UI

- Add the `Bedrock` Swift package from the repo URL (Package.swift is at its root) and `import Bedrock`. Use `Colors.*`, `Palette.*` (ramps only, per B1), `Space.*`, `Radius.*` and `.bedrockType(_:)`.
- **Native controls first**: `Button`, `Toggle`, `Picker`, `Menu`, `List`, `Form`, `NavigationStack` / `NavigationSplitView`, `.sheet`, `.inspector`, `.searchable`, `.toolbar`, `.contextMenu`. Theme them with Bedrock's tokens rather than rebuilding them.
- Set `.tint(Colors.primary)` once at the app root. Backgrounds use `Colors.bg`, and grouped content uses `Colors.bgSurface` with `.scrollContentBackground(.hidden)` where needed.
- Button styles in content: `.borderedProminent` for the one primary action, `.bordered` or `.plain` for the rest, and `role: .destructive` for destructive actions. Write a custom `ButtonStyle` only to match a Bedrock design pattern, and put it in `DesignSystem/`. Floating buttons follow Liquid Glass below.
- Text uses `.bedrockType(...)` plus `Colors.text` / `Colors.textMuted`. Never write `.font(.system(size:))` with a literal size; Dynamic Type has to work.
- Floating chrome uses Liquid Glass (below). Content surfaces stay on Bedrock colours.
- Build a custom component only when no native control fits. It must support Dynamic Type, VoiceOver labels and traits, Reduce Motion, and both appearances, with a `#Preview` for light and one for dark.
- No hardcoded colours, magic-number paddings or corner radii outside `Space` / `Radius`.

### Liquid Glass

Apps on iOS 26 / macOS 26 or later use Liquid Glass for every floating control layer.

- **Where:** tab bars, toolbars and navigation bars, sidebars, floating buttons, toolbar search fields, and sheets at partial heights. Content (lists, cards, forms, reading text, photos) stays on Bedrock surfaces (`Colors.bg`, `Colors.bgSurface`) and scrolls under the glass.
- **System first:** standard `TabView`, `NavigationStack` / `NavigationSplitView`, `.toolbar`, `.searchable` and `.sheet` are glass on their own. Don't cover them with `.toolbarBackground(...)`, an opaque `.background` or a `.presentationBackground` colour.
- **Custom floating controls** use `.glassEffect()` (`.regular`, in a `Capsule` or `.rect(cornerRadius: Radius.lg)`). Group neighbouring glass controls in one `GlassEffectContainer` so they blend and morph together.
- **Buttons on glass:** `.buttonStyle(.glass)`, and `.buttonStyle(.glassProminent)` for the one primary action, which picks up `.tint(Colors.primary)`. Buttons inside content keep `.borderedProminent` / `.bordered`.
- **Tint sparingly:** only the primary action is tinted. Signal colours tint glass only to show state.
- **Never fake it:** on iOS 26 / macOS 26, no `.blur`, materials or translucent Bedrock colours standing in for glass, and never glass on glass.
- **Accessibility:** leave Reduce Transparency and Increase Contrast to the system. Check each glass screen with both on, in light and dark.
- **Older OS versions:** an app that also runs before iOS 26 / macOS 26 gates custom glass with `if #available(iOS 26, macOS 26, *)` and falls back to `.regularMaterial`.

### watchOS

- Bedrock's tokens build for watchOS. The watch is always dark: `Colors` resolve to their dark values, and `Colors.bg` is true black. Platters and cards use `Colors.bgSurface`.
- Words use the system font (SF Compact) at the watch's own text-style sizes; `.bedrockType` does this for any role without a family. Apply `.bedrockFontSet(FontSet.geist.monoOnly)` (or `.katagami.monoOnly`) at the watch app root, so `.numeric` styles keep the set's figures.
- Prefer the system's watch controls and layouts: `List`, `NavigationStack`, `TabView` with `.verticalPage`, `.toolbar`. watchOS 26 controls and toolbars are glass on their own; the Liquid Glass rules above apply. Keep one glanceable number per screen, in `.hero.numeric`.

## Before you finish (Swift)

- The project builds, the relevant tests pass, and the SwiftUI Pro review (A6) is done on the files you touched.

## Never (Swift)

- Never write `.font(.system(size:))` with a literal size.
- Never fake Liquid Glass with blur, materials or translucent colours, or hide system glass behind an opaque bar background (B6).

## Project

Kyo: a SwiftUI planner for iPhone, iPad and Apple Watch. These rules win over Parts A and B where they conflict.

### Design exceptions

- Font: katagami. It is the Bedrock theme's header font (`docs/specs/bedrock-theme.md`).
- Kyo has several **themes** (`docs/specs/themes.md`). The Bedrock theme takes every colour from Bedrock's tokens. The Kyo, Neko and Techo themes keep their own palette values, as an exception to B1. Views still take every colour from the current theme, never a literal.
- Text styles follow `docs/specs/themes.md`: headers use the theme's header font, and body text, numerals and the wordmark use the system font. This is an exception to B6's `.bedrockType`.
- Bedrock comes in as a Swift package pinned to a revision in `project.yml`. Bump the pin on purpose, in its own change.
- These rules are Bedrock's core `rules/AGENTS.md` plus `rules/swift.md`. To update them, rebuild everything above `## Project` from Bedrock's current files.

### Agent skills

#### Issue tracker

Issues and specs live in GitHub Issues for `xchrisbailey/kyo`. See `docs/agents/issue-tracker.md`.

#### Triage labels

Use the five default triage labels. See `docs/agents/triage-labels.md`.

#### Domain docs

Use a single-context layout. See `docs/agents/domain.md`.

#### Git workflow

Use Conventional Commits for every commit, such as `feat: add task entry` or `docs: specify daily tasks`.
Commit and push completed changes to the GitHub remote. Before pushing, check the working tree and confirm the branch is up to date with its remote counterpart.

#### Merging and releases

A PR merges once `scripts/check --show <head>` prints `RESULT: PASS` (`docs/development.md`, CI). A release bumps `MARKETING_VERSION` in `project.yml`, runs `xcodegen generate`, merges, then pushes the tag `v<version>`, which starts the TestFlight upload (`docs/development.md`, TestFlight).

Screenshots: `scripts/screenshot` (see docs/development.md)

#### Coding standards

Review a diff against `CODING_STANDARDS.md`.
