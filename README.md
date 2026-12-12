# Zeron Design System

An experimental native macOS catalogue built with Odin and [zgx](https://github.com/zeronsh/zgx) to explore a possible Zeron v4. Its starting point is the opaque dark theme in **Zeron Desktop 0.3.30**. The app has its own bundle identifier and runs independently of Zeron. Agents, messages, file changes and permission requests are simulated in memory.

![Zeron Library](assets/preview.png)

## Run the catalogue

On an Apple Silicon Mac with Git and the Xcode command line tools, run `./dev`. On first launch the script downloads opm 0.3.0 and verifies its SHA-256 checksum. opm installs Odin dev-2026-12 and the dependencies in [odin.lock](odin.lock).

To work on a page, start the watcher with Python 3.8 or later.

```sh
./dev watch fields --glass
```

Save changes under `src/`, `kit/` or `assets/zeron/` to reload the UI in the same window. A failed build leaves the current UI running. The host carries over the current page, theme, material, density, sidebar groups, favorites, scroll offsets, draft, notes and latest message. Transient menus, running animations and individual component experiments can reset. Close the window or press Ctrl+C to stop watching. Restart the watcher after changing the toolchain, dependencies or host.

### Zeron v4 app shell

Choose **Zeron v4** in the Library or search for it with **⌘K**. Run `./dev run shell --glass` to launch it directly, or `./dev watch shell --glass` during development. **⌘[** or **Design System** returns to the Library.

The [shell](src/v4.odin) is the only app demo. It uses the same composer, project conversations, agent controls, change review, permissions and settings as the catalogue. The composer stays below the scrolling conversation. Drafts, the latest local message, theme, accent, material and density are shared for the session. Sending a prompt simulates a reply and never starts an agent.

### How reload works

Zeron v3 [reloads Luau through ScriptHost](https://github.com/zeronsh/zeron/blob/v0.3.30/apps/zgx/src/main.rs#L858-L876). This project and [Tasks in Zeron v4](https://github.com/zeronsh/zeron/blob/ed6291d1a9a45ed4e7c3cafac273efd72d97b8e4/apps/tasks/odin.toml#L8) both use the Odin bindings for zgx 0.3.0-rc.1. [ZGX_SHARED](https://github.com/zeronsh/zgx/blob/718cafbfb8e02d4c1ca1d72ccdb5727e35d64548/docs/odin.md#L100-L104) shares the engine while the interface still needs compilation.

The [watcher](scripts/watch.py) compiles the interface as a dynamic library. A persistent [development host](scripts/live/host.odin) swaps in the new tree through a focus-preserving ZGX switch. Its [bridge](scripts/live/bridge.odin) extends a temporary copy of the pinned bindings. Old code remains mapped until the host exits because native callbacks can outlive a view. Memory use can grow in long sessions. The signed app and ordinary `./dev run` use the standard bindings without this loader.

## Explore the Library

The Library and sidebar share the same 38 entries in the same order. Browse **Foundations** (11), **Components** (21) and **Interfaces** (6), or choose a category to see it alone. Switch between grid and list, or star a page from its preview or title. Favorites last for the session. The list includes a short description when space allows.

Each page pairs **Example** with **Usage**. Try the control, then open Usage for guidance on when to use it, how it should behave and what to test. Copy the Odin snippet or follow the link to a related page.

**⌘K** opens search from anywhere. Find any of the 39 pages, 24 harnesses or catalogue actions. Use ↑ and ↓ to move, Return to select and Escape to restore the previous field and caret. Press **⌘[** or click Design System to return to the same scroll position in the Library.

Below 811 logical points after zoom, the search button replaces the sidebar and the palette hides the sidebar toggle. Widening the window restores the previous sidebar state.

- **Surface roles** shows the eight material tints. **Contrast** calculates the selected text role against each composited surface on a black or white desktop. The control measurements cover the segment marker, selected and idle labels, the input edge at rest and on hover, and the focus ring on the canvas. **Interaction** lets you try keyboard focus, selection, validation and pending states.
- **Bot faces** offers Quiet, Round, Solo, Sly, Wide, Bold, Smile, Kawaii and Plain. Choose from 15 shader hues, 3 finishes and 13 activities. The identity follows you to Conversation. **Voice** previews eight call states with simulated levels and no microphone access.
- **Keyboard shortcuts** shows DS2 keycaps. Use `k.kbd("cmd+shift+n")` for one cap per key with a single spoken label.
- **Model picker** and **Context** share a simulated budget. Select Swift and add the build log to trigger an overage. **Prompt choices** accepts a suggestion or written answer. **Slash commands** replaces the command while preserving the task.
- **Streaming** plays a local answer in chunks. Stop and resume it without losing text. **Task plans** tracks completed steps while collapsed. **Tool activity** lets you inspect output, retry a failed run and grant one-time approval.
- **Code blocks** copies the entire sample when folded. **Citations** links excerpts to the change and spacing pages. **Message actions** keeps feedback with each reply version.
- **Composer** offers three sample prompts. Use + to attach a simulated file. Return inserts a line and **⌘Return** sends locally. The demo reads no files from your Mac.
- **Transcript** previews selectable inline highlights. **Conversation** displays your latest message or the selected sample conversation. Expand a simulated command, then open the change to accept or reject it.
- **Trees** shows project conversations and tool calls. Open a thread or expand a command to read its result inline.
- **Spacing** lets you resize a settings row, compare actual point sizes and inspect how a 4-point inset changes nested corners.
- **Typography** copies the Odin call for a text style. **Colors** copies the active theme value for a role. Colors and Settings share the eight v3 accents — Default, Zeron, Orange, Amber, Green, Cyan, Blue and Pink.
- **Icons** contains 131 v3 symbols and 135 drawings from Zeron Icon Atelier, including small-size variants. Filter by name and click a symbol to copy its Odin call.
- **Motion** lets you try Edge Fade, Number Flip and the v3 activity indicators. Use `k.number_flip(value, 3)` for a changing three-digit integer. The kit staggers changed digits, preserves unchanged places and respects Reduce Motion. Click any of the 36 Study 02 transitions twice to play it in both directions.
- **Harnesses** lists 11 built-in harnesses and 13 ACP brands bundled with this release. Pick one to open the composer and send a local message to see its identity in the conversation. The catalogue makes no registry requests.
- **Materials** compares Regular, Clear and Opaque against the Zeron night sky. Drag the slider or use the arrow keys to move the sample. Click Apply to change the window and panels. The toolbar also offers all three materials on every page for the current session.
- **Buttons** lets you compare variants and copy their code. Switching theme or density preserves your draft.

![Multiline editing on Clear glass](assets/fields.png)

![Conversation trees and command output](assets/trees.png)

![Simulated conversation and code review](assets/conversation.png)

![Studio transitions and activity indicators](assets/motion.png)

## Reuse the components

[Prompt controls](kit/prompt.odin) take host-owned choices, text and token counts. [Response controls](kit/response.odin) take state, callbacks and detail views. The catalogue supplies local fixtures in [prompts](src/prompts.odin), [responses](src/responses.odin) and [plans](src/plan.odin). Model names, capacities and execution results are illustrative. No provider is contacted.

The [kit](kit) provides Odin procedures that return zgx nodes. The host owns state and animation players.

```odin
player: k.Player

// Mount the view after configuring the theme.
active := ui.state(true)
k.init_assets()
k.init_agent(&player, active)
return k.agent_row("Codex", "Reviewing tests", "codex", active, &player)
```

Use `k.symbol("zeron-logo")` for the Zeron symbol, `k.mark("codex")` for a harness and `k.loader(18)` for the animated indicator. Each animated control needs its own `k.Player`. Call `k.shutdown()` when the app exits. Lists and segmented controls share the [k.Choice](kit/controls.odin) model.

### Type and layout

The [theme](kit/theme.odin) loads Geist and Geist Mono from [bundled assets](assets/zeron/Geist-OFL.txt). Eight roles in `k.type_scale` set family, size, line height, weight and tracking. The bundled faces cover Geist at 400, 500 and 600 and Geist Mono at 400.

| Role | Size / line height | Weight | Use |
| --- | --- | --- | --- |
| Display | 32 / 37 | 600 | Welcome heading |
| Heading | 24 / 29 | 600 | Page heading |
| Title | 17 / 23 | 600 | Section heading |
| Reading | 15 / 24 | 400 | Agent response or guide |
| Body | 14 / 21 | 400 | Short description |
| Label | 13 / 18 | 500 | Control |
| Detail | 12 / 16 | 400 | Hints, corrections and metadata |
| Code | 13 / 20 | 400 | Command or path |

![Type scale](assets/typography.png)

Use `k.txt` for strings and `k.styled_text` for bound text or animated properties. For other ZGX nodes, `k.face_args(k.type_scale[.Body], args)` prepends all five properties to a temporary argument slice. Editors default to Body. The composer and command search use Reading. Compact diffs use 11/16 Geist Mono for line numbers, signs and code.

Body, Reading and Detail wrap by default in `k.txt`. Pair a Label with a Detail hint in settings. Keep corrections visible across lines. Use `k.caption` or `wrap = false` for one-line metadata. Pass `ui.wrap()` or `ui.truncate()` explicitly to `k.styled_text` when the layout depends on it.

`k.prose`, `k.transcript_line` and the text in `k.stream_output` share a selectable column capped at `k.Measure` (660 logical points). `k.rich_line` keeps an inline span in the same paragraph. A short line can occupy less than the available width.

Use `k.paper_fill()` and `k.elevation()` for raised elements in previews and live examples.

Use `k.scroll` for a scrolling column. Edge Fade tracks the visible viewport, content height and offset. Pass a shared scroll state using `offset = position` to restore or change the scroll position. `k.menu` and `k.editor_input` mask overflow on their native scroll axis. To build a [tree](kit/tree.odin), pair `k.tree_row` with `k.disclosure` and place expanded content in `k.tree_detail`. Pass the same `last` flag to the row and its detail. The trunk and branch share one filled path. The detail continues the trunk at the same coordinates to preserve thickness across scales. See [tool calls](src/trees.odin).

The [layout primitives](kit/layout.odin) use `k.stack` between sections (24 points), `k.section` between a heading and its content (12 points) and `k.flow` to wrap actions. Use `k.page` for a title, description, actions and optional tabs. It combines `k.page_header` with `k.tab_strip`, which places the rule behind the active underline. Use `k.section_heading` for a level-two heading in a custom layout.

Use `k.annotated` to align several examples with their explanations. Above 560 points of available column width, headings and hints occupy 180 points and examples start after a 24-point gap. At 560 points or less the heading moves above the example. For a single preference with a trailing control, use `k.setting`.

```odin
return k.page(
    "Buttons",
    "Compare variants and copy the button code.",
    ui.switch_view(guide.value, guide_page),
    actions = favorite(.Buttons),
    tabs = k.tabs(&guide, "Documentation"),
)
```

For collections, pass either a slice of nodes or a count and cell builder to `k.grid`. Calculate tracks with `k.fitting_columns(width, cell, gutter, limit)` using the same gutter as the grid. A partial row keeps each item at the same width as the row above. [The Library](src/home.odin) and [Icons](src/library.odin) use both forms.

Put `k.page_frame` in a sized container. The page and composer dock share 16-point gutters through 608 points. From 608 to 640 the column stays 576 points wide as each gutter grows to 32. Above 640 the column grows to its page limit and stays centered. In `k.setting`, a control moves under its description when the copy would have less than 180 points.

```odin
return k.stack({
    k.section("Notifications", k.box({
        k.toggle("Alerts", alerts, "Notify me when a task finishes."),
    })),
    k.flow({ui.justify(.End), k.btn("Save", ui.on_click(save))}),
})
```

Reserve cards for the Library grid, where each preview has a 5-point inset. Draw decorative controls with `k.button_face` and `k.toggle_track` so they share the live visuals and leave keyboard focus on the preview link. Use `k.stage` to constrain an example, `k.box` to group settings and `k.frame` to place code or actions below a custom example. These helpers lay out content directly on the page.

### Interaction and direction

Use `k.tabs` to navigate views and `k.segments` to set a value. Both take a `k.Choice`. Tab visits each group once, arrows move and select, and Home and End reach the first and last choices. Use `k.sync_choice` to reflect a host update without firing its change callback. The underline and segment marker share a layout ID within one mounted group. Rebuilding the group for an appearance change puts the marker directly on the selected item.

For validated text, bind `k.form_input` to a ZGX form. Supply the visible label, an example and help text. Leaving the field or submitting reveals corrections. See [the form definitions](src/forms.odin) and [the cancellable save](src/layers.odin).

Group labels and chevrons with `k.with_chevron` before any flexible space or count. Closed chevrons point right, even in mirrored layouts. Open tree branches point down. Menu and popover chevrons follow the full panel relative to the label and chevron group. Attach `ui.ref(position.popup)` to the popup arguments. ZGX can flip the requested placement. The kit measures after opening and on window size or zoom changes. Dropdowns focus the selected row and scroll it into view. Their height cap is 282 points in regular density and 250 in compact density. Sidebar sections animate their height and chevron together and can reverse mid-transition.

Pass `static = true` to `k.btn` or `k.action` to keep button content still. Use `k.swap_icon` with a boolean and two equal-size icons to signal a state change. Both drawings stay mounted during the transition.

Run `./dev run trees --rtl` to mirror positions, branches and directional arrows. Text stays in English. In another host, set `k.rtl` before mounting and apply `ui.dir("rtl")` at the root.

### Color and contrast

Use `k.color(.Accent)` for the brand swatch. Reserve `.Link` for transcript references and activity indicators. Use `.Selection` with `.On_Selection` for selected view icons. Segments use a borderless thumb with a short selection mark. On glass the track and thumb are translucent. Measure the label and mark over the thumb, track and canvas in paint order. Buttons and dropdowns share a translucent secondary fill. Only the primary button and floating glass use elevation.

Control borders use the same material scale as the rest of the kit. Use `.Edge` for idle fields and separators. Hover sits halfway between `.Edge` and `.Stroke`. The latter supplies focus, unchecked boxes and selected clip edges. Use the role aliases for each control so Increase Contrast can strengthen them together. Standard focus and checkbox outlines fall below 3:1. Increase Contrast provides the stronger 3:1 treatment.

Keep the editor transparent so scrolling affects only its contents. Its stationary frame handles hover, focus and validation. `k.ring()` leaves a 1 pt gap. Use `k.ring(.Flush)` on segments and secondary actions and `k.ring(.Rail)` on navigation. Fields and menu rows draw focus inside their frames. At 100% zoom the outline is 1 pt on a 2× display and 2 pt on a 1× display. Increase Contrast uses 2 pt on both.

[Semantic inks](kit/inks.odin) vary by theme, material and accent. [Contrast tests](src/contrast_test.odin) exercise 96 combinations at each of two contrast settings, including both extremes of desktop brightness. The [Contrast page](src/layers.odin) uses the same [sRGB calculations](kit/contrast.odin). Ratios describe token composites and exclude live blur, screen color management and transient animation frames.

### Window and control materials

The default is dark and opaque. Try `./dev run trees --clear` or `./dev run trees --glass` in front of another window. Dark and light are themes. Regular and Clear are material choices available in either theme.

- **Window.** Both presets use the [plain under-window blur from Zeron v3](https://github.com/zeronsh/zeron/blob/v0.3.30/apps/zgx/src/main.rs#L1014-L1026). In dark mode, Regular uses the [v3 default tint](https://github.com/zeronsh/zeron/blob/v0.3.30/apps/zgx/ui/ds/themes/zeron-dark.json#L14-L18) of `#0d0d0dcc` (80%). Clear uses a local tint of `#0d0d0db9` (about 73%). The catalogue also varies its canvas and panel overlays.
- **Controls.** Fields and the composer use a tinted backing over the window frost. The toolbar sits directly on the canvas. For overlapping artwork, `k.sheet` combines backdrop blur and a material tint, following the [v3 floating controls](https://github.com/zeronsh/zeron/blob/v0.3.30/apps/zgx/ui/ds/island.luau#L26-L31). The kit does not mount native macOS glass widgets.

Create the window with `transparent = true` and `glass = k.window_glass(scope.material)`. Pass the same scope to `k.configure(.Dark, .Default, false, &scope)` and `k.material_scope(&scope)`. Apply `k.surface(.Rail)` at the root and `k.surface(.Canvas)` to the main pane. The window blur shows through both. The glass sits beneath `k.field`, `k.textarea` and the composer so the caret, selection and text stay sharp. Dialogs add local blur. See [runtime switching](src/materials.odin).

Reduce Transparency forces opaque surfaces. Reduce Motion stops the indicators and skips to the final animation pose.

![Material comparison against the Zeron night sky](assets/materials.png)

## Development

For quick iterations, run `./dev check` and `./dev test` alongside the watcher. The [reflow checks](src/reflow_test.odin) exercise narrow settings, long corrections, dropdowns, popup bounds and reading columns in both directions. The [catalogue tests](src/catalog_test.odin) also check the type scale, ZGX properties and heading levels. See [verification limits](UI-REVIEW.md#shared-typography-and-narrow-controls) for the latest run.

Keep the existing README images as reference. Leave final visual validation to the maintainer and refresh screenshots only on request.

| Command | Result |
| --- | --- |
| `./dev run trees`, `./dev run type` | Open trees or typography |
| `./dev run icons`, `./dev run motion`, `./dev run harnesses`, `./dev run glass` | Open a gallery directly |
| `./dev run faces --glass`, `./dev run contrast --clear` | Inspect bot identities or material contrast |
| `./dev watch fields --glass` | Reload Text fields in place on save |
| `./dev build` | Build without launching |
| `./dev check` | Check types |
| `./dev test` | Check contrast, assets and catalogue interactions |
| `./dev app` | Build and locally sign `build/Zeron Design System.app` with statically linked zgx |

## Refresh the bundled assets

The repository includes all assets. Regeneration requires Node.js, Zeron 0.3.30 in Applications, the [Zeron v0.3.30 sources](https://github.com/zeronsh/zeron/tree/v0.3.30) and the local Study 02 workspace.

```sh
node scripts/import-zeron.cjs /path/to/zeron /path/to/design/icons
./dev test
```

The [importer](scripts/import-zeron.cjs) generates the [kit data](kit/zeron_data.odin) and copies reference files to [assets/zeron](assets/zeron). The Odin theme adapts the JSONC palette roles. Transitions are sampled from studio paths. zgx compiles the activity shaders at launch.

The separate [bot shader](assets/zeron/bot-face.wgsl) comes from `gael/bots`. To reproduce the pinned import, run the following command from this checkout with a local Zeron clone containing the branch. If you update the revision, check the uniform packing and enum order in [faces.odin](kit/faces.odin) against both `orch_face.luau` and `orch_face_fluid.luau`.

```sh
git -C /path/to/zeron show a78635cdd5c54b1798eebfa9dcf5220de46672de:apps/zgx/ui/ds/orch_face_fluid.luau |
  sed -n '/^M.shader = ui.shader(/,/^]],/p' |
  sed '1,2d;$d;s/[[:space:]]*$//' > assets/zeron/bot-face.wgsl
```

See [sources and credits](assets/zeron/NOTICES.md) and the [interface review](UI-REVIEW.md).
