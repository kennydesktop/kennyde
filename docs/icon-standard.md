# KennyDE icon set standard

_Kept in the kennyde repo (docs/icon-standard.md); this copy is the one to edit. Last updated 2026-12-25._

Every KennyDE icon set (Kenny Glow, the gemstone themes, and future ones) follows this standard: the same names, sizes and delivery format, so any set drops into the KennyDE build and works with every Look.

## Deliverables

A set hands over **one master image per icon name**; the KennyDE build makes every size, alias and folder from those masters, so nothing is resized or renamed by hand.

| Item | Rule |
| --- | --- |
| Master | PNG, 1024 × 1024 px, transparent background (RGBA), sRGB |
| File name | The icon’s name exactly, lower case: `folder-documents.png`, `audio-volume-high.png` |
| Symbolic icons | Only where asked for: a flat single-colour SVG named `<name>-symbolic.svg` (16 × 16 grid) |
| Small-size masters | Optional: a bolder drawing for tray and menu sizes, named `<name>@small.png` (same 1024 canvas), used for 16–48 px in place of the shrunk master, when thin details don't survive shrinking |
| Baseline for app icons | Wide app drawings (a terminal, a folder) sit low, with their bottom about 93% of the way down the canvas, like the round icons, so the dock's reflection meets them. The centred drawing can be kept as `<name>@small.png` for menus |
| Batches | A folder per batch named `<set>-<batch>-<date>` (`kenny-glow-cyan-folders-2026-12-25`) |
| Manifest | One CSV per batch: name, context, which master, notes (see Naming) |

The build exports every master to 16, 22, 24, 32, 48, 64, 96, 128, 256 and 512 px in the standard folders (`48x48/places/`), writes the aliases from the manifest, and generates `index.theme`. Masters are kept in the repo’s `art/` folder and never overwritten by exports.

**Masters smaller than 1024 px** (existing approved artwork) are accepted as they are, never enlarged into a fake 1024 master. The build makes every size up to the master’s real size and records which larger sizes were scaled up from it; a redraw is only asked for where an icon fails the small-size or edge checks.

**Faint edge pixels**: the build clears near-invisible pixels (alpha below 16/255) touching the canvas edge and logs each icon it cleaned. Solid artwork touching the edge is never cleaned automatically; it is flagged for review.

## Canvas and drawing rules

Every icon must read clearly at **16 px in a menu and 24 px in a tray**, not just look good at 1024 px.

- **Canvas**: 1024 × 1024, the artwork centred. Keep 64 px clear on every side (artwork inside 896 × 896); glows may run into the margin but never touch the edge.
- **Background**: fully transparent. No baked-in square, shadow box, checkerboard or colour fill behind the icon.
- **One subject per icon**, viewed straight on or at the set’s fixed angle, with the same light direction across the whole set (top-left).
- **Shapes by context**, so families line up: folders share one folder body; file types share one page shape with a corner fold; devices are drawn as objects; tray and status icons are compact symbols with no tile behind them.
- **Small-size test**: shrink the master to 16 and 24 px before accepting it. If the meaning is lost (thin lines vanish, text unreadable), simplify the shape or deliver a small-size master.
- **No text** inside icons, except a number where the number is the point (battery or volume percent, Wi-Fi strength badge).
- **Badges** (lock, warning, plus, check) sit in the bottom-right quarter, the same size and position in every icon that uses them.
- **States and series** (battery 0–100, volume steps, signal strength) are drawn as one batch from the same base image, changing only what the state changes.

## Naming

Apps find icons only by name, so **the standard freedesktop name always comes first**; other names are aliases pointing at the same artwork.

1. **Standard names** (freedesktop Icon Naming Specification, about 290 names in 10 groups: actions, apps, categories, devices, emblems, emotes, mimetypes, places, status, animations). Every set aims to cover all of them; the master icon list tracks which are done.
2. **App names**: the app’s own icon name from its `.desktop` file (`firefox`, `org.gnome.Calculator`, `steam`). Use the exact spelling, including reverse-domain names.
3. **Aliases**: other names that should show the same picture (`folder-pictures` and `folder-images`; `network-vpn` and `nm-vpn-active-lock`). Listed in the manifest’s alias column; the build creates them, never duplicate artwork.
4. **KennyDE’s own names**: the tray series (`kenny-volume-*`, `kenny-battery-*`), the KennyDE logo and app icons. Every set provides these too, so KennyDE’s trays match whichever Look is chosen.
5. **Symbolic names** (`-symbolic`): flat single-colour versions that GTK recolours. Only for icons that need them (toolbar buttons, tray fallbacks).

**Not in a published set**: other companies’ game or brand artwork beyond normal app icons (game box art, game logos). Those go in the personal add-on (kenny-personal), which is never published.

## The collection’s styles

Four sets share one list of names and differ only in finish; colours below are read from the current artwork.

| Set | Finish | Main colours | Base shape |
| --- | --- | --- | --- |
| Kenny Glow Cyan | Dark smoked-glass tile with a soft neon edge glow; bright line art and flat colour inside | Glow cyan #3FD8FF and #5EF2FF, highlight #C4F9FF; tile #0C0F16 to #1B2029; accents amber #FFB347, gold #FFD166, orange #FF7A3D, blue #2F7BFF, magenta #F05CFF | Rounded-square glass tile for apps; tray and status icons drawn without the tile |
| Kenny Glow Denim | The same glass and glow, cooler and calmer | Denim blue #3D82E6, light #5F9FF2 and #CFE2FB, deep #1550B0; same tile and accents as Cyan | Same as Cyan: redraw Cyan’s icons, changing only the glow colour |
| Faceted Gemstone | Cut, faceted gemstones with sharp reflections, set in brushed platinum | Sapphire blues #000080 to #0020C0 with cyan glints #60C0E0, plus a jewel colour per subject (emerald, ruby, amethyst, topaz) | Object icons; folders are faceted sapphire, files are platinum pages with a gem symbol |
| Cabochon Gemstone | Smooth, domed, polished stones (no facets), brushed platinum | The same jewel palette as Faceted, with smooth gradients and one soft highlight | Same shapes as Faceted; tray icons in both gemstone sets are cabochons |

**Family rules**: Denim is a recolour of Cyan, so every Cyan icon gets a Denim twin. Faceted and Cabochon share shapes; icons with no gem surface (some tray symbols) may be identical in both.

**States (on/off, up to date / updates available)**: Kenny Glow marks a state with a badge (check, download arrow, lock). The gemstone sets never use badges for states: the stone changes colour instead (e.g. Arch-Update: sapphire when up to date, ruby when updates are available).

## ChatGPT instructions

Set the brief once per project (ChatGPT Project instructions or the first message), then send one short prompt per batch; attach 3–4 approved icons from the same set as style references every time.

### Standing brief (paste once)

```
You are drawing icons for a Linux icon theme in the KennyDE collection.

Set: <SET NAME>. Style: <one line from the styles table>.
Colours: <the set's main colours>.

Rules for every icon:
- One icon per image, 1024 x 1024 px, PNG with a fully transparent background.
- Artwork centred inside 896 x 896 px; glows may extend into the margin but never touch the edge.
- Light from the top left. Same base shapes as the attached reference icons.
- No text, except a number when the number is the point (battery %, volume %).
- Badges (lock, warning, plus, check) in the bottom-right quarter, same size every time.
- It must still read at 16 x 16 px: bold simple shapes, no fine detail that disappears.
- Name each file exactly as the icon name I give, e.g. folder-documents.png.
- Draw series (battery levels, volume steps) from one base image, changing only the state.
- Do not draw other companies' logos unless I ask for that app's icon.
```

### Per-batch prompt (template)

```
Batch: <set> / <group>, <date>.
Draw these icons, one image each, named exactly:
- <icon-name>: <what it shows, one line>
- <icon-name>: <what it shows>
(... up to 8 per batch)
Match the attached references. After drawing, list each file name with a one-line description.
```

**Batch size**: 6–8 icons per prompt keeps the style consistent; series (battery 0–100) go in one batch. Each icon’s “what it shows” line comes from the master icon list.

## Review checklist

An icon is accepted only when every box is ticked; the KennyDE build checks the first three automatically and flags the rest for a look.

- [ ] 1024 × 1024 PNG, transparent background (no square, shadow box or checkerboard)
- [ ] File name is the exact icon name, lower case, no spaces
- [ ] Artwork inside the 896 px safe area, nothing touching the edge
- [ ] Reads at 16 px and 24 px (checked on the contact sheet)
- [ ] Matches the set’s finish, colours and base shape next to approved icons
- [ ] Same light direction and badge position as the rest of the set
- [ ] In a series: same base as its siblings, only the state changes
- [ ] No stray text or watermark; numbers only where the number is the point
- [ ] Not third-party game or brand artwork (or marked for kenny-personal)
- [ ] Added to the master icon list, with any aliases
