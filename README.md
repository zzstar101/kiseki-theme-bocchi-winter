# Bocchi Winter · 波奇酱 · 暖冬 (`@zzstar101/bocchi-winter`) — Kiseki Terminal v2 Theme

> **后藤独 暖冬 · 樱粉毛毯、冬夜窗雪与蓝金星瞳双栖主题**
> Hitori Gotoh cozy winter rose blanket, falling window snow, smartphone glow & cyan-gold gaze — a cross-platform **universal** (Terminal + Coding Agent) theme pack for Kiseki Terminal v2.

![Bocchi Winter Terminal Preview](./theme/previews/preview.png)

![Bocchi Winter Coding Agent Preview](./theme/previews/agent.png)

## Highlights

- **Bocchi Cozy-Winter Palette (WCAG 2.1 Verified, AAA Primary Text)**: Deep winter-night plum obsidian canvas (`#100B14` / `#1A1221`), sakura-cotton hair pink (`#FF85B3`), cyan hair-cube & winter sky eye (`#66CFFF`), golden hair-cube & iris sparkle (`#FFD466`), starry window lavender (`#D19EFF`), and winter mint (`#7BE5B4`) — `17.13:1` primary text contrast and every ANSI / Markdown / Agent contrast pair above WCAG recommended thresholds.
- **Cross-Platform 4K Bottom-Right Wallpaper Composition**: Native `3840 × 2160` artwork tucked cleanly into the bottom-right with a velvety `0%–52%` left `codeSafeZone` and cross-aspect framing safe across 16:9, 16:10 MacBook Retina, 21:9 ultrawide, and 4:3 split panes — looks balanced under both `bottom-right` (`Windows Terminal` / `Ghostty` / `WezTerm`) and centered (`Kitty` / `iTerm2`) wallpaper alignment.
- **3-Tier Dual-Backend Live Winter-Snow Shaders (`GLSL` + `HLSL`)**:
  - Falling parallax winter snow flurries, gentle starry-window bokeh twinkle, warm smartphone screen breathing glow, and cyan-gold eye sparkle across `eco`, `balanced`, and `ultra` tiers.
  - **Strict Cross-Platform Parity**: Canonical Top-Left Y-origin validated by `naga` for both macOS Metal and Linux OpenGL auto-bridge; aspect-aware `artUV` in GLSL matching Windows Terminal's `kiseki_wallpaper_uv` + transparent overlay bridge; DPI-normalized sizing via `kiseki_dip_unit` and narrow split-pane fade via `kiseki_narrow_factor`.
- **Universal Coding Agent Support (`transparent` Surface)**: Full L2 `markdown` + `agent` tokens and L5 fine-tuning for **Claude Code**, **OpenCode**, **Codex CLI**, and **Pi** (plus Gemini CLI, Crush, Kimi, etc.), letting Bocchi's cozy winter blanket subtly shine behind agent sessions while keeping diffs and code blocks razor sharp.
- **Cross-Platform Core Typography & Safe Glyphs**: Uses Kiseki's pre-installed core catalog stack (`maple-mono-nf-cn` + `jetbrains-mono-nf`) and universal geometric glyphs (`◆` / `◦` / `●` / `❯`) verified present in both fonts and OS titlebar fonts across Windows, macOS, and Linux — zero tofu boxes.

## Install

### Via Kiseki Gallery (recommended)

```bash
kiseki theme install @zzstar101/bocchi-winter
kiseki use bocchi-winter
```

*(Whenever unambiguous, the short slug `kiseki theme install bocchi-winter` works too.)*

### Direct from GitHub

```bash
kiseki theme install github:zzstar101/kiseki-theme-bocchi-winter#theme
kiseki use bocchi-winter
```

### 5-Layer Mix Examples (`compose`)

```bash
# Use Bocchi Winter's falling snow shader & 4K wallpaper with another palette
kiseki compose --atmosphere bocchi-winter

# Pair Bocchi Winter's cozy pink-cyan-gold palette with Kyoto Sakura atmosphere
kiseki compose --palette bocchi-winter --atmosphere kyoto-sakura

# Switch Coding Agent surface between transparent and solid anytime
kiseki agent surface solid
kiseki agent surface transparent
```

## Palette

| Role | Token | Hex |
| :--- | :--- | :--- |
| Base Surface | `surfaces.base` | `#100B14` |
| Elevated Surface | `surfaces.surface0` | `#1A1221` |
| Primary Text | `text.primary` | `#F7EEF5` |
| Primary Accent (Hair Pink) | `accents.primary` | `#FF85B3` |
| Secondary Accent (Cyan Cube) | `accents.secondary` | `#66CFFF` |
| Tertiary Accent (Gold Cube) | `accents.tertiary` | `#FFD466` |
| Keyword | `syntax.keyword` | `#FF85B3` |
| Function | `syntax.function` | `#66CFFF` |
| String | `syntax.string` | `#7BE5B4` |
| Number / Constant | `syntax.number` | `#FFD466` |
| Macro / Hint | `syntax.macro` | `#D19EFF` |

## Credits & License

Theme definitions, shaders, pixel logo, and preview renders are licensed under the [MIT License](./LICENSE). See [theme/CREDITS.md](./theme/CREDITS.md) for wallpaper attribution and font license references.
