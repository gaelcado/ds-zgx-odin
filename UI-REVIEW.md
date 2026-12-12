# Zeron Design System · Interface reviews

Locations refer to the source at the time of each review. Later changes can supersede earlier design decisions.

## Library and page presentation

### Scope and coverage

The reviewed flow runs from the Library grid and list through Example and Usage, then back to the Library. It covers shared presentation across all 38 destinations, with deeper checks on Buttons and Text fields. The native Odin and ZGX implementation follows the kit and the DS2 page and tab conventions. The repository references are README.md and UI-REVIEW.md. The v4 shell and individual application workflows were outside this layout pass.

| Domain | Evidence inspected | Result |
| --- | --- | --- |
| Accessibility | Tab order through illustrations, favorite toggle, heading levels, arrow navigation | Clear |
| Layout | Page edges, grid, inline help, narrow panes, mirrored geometry | 2 fixed |
| Writing | Action names, button examples and field instructions | 1 fixed |
| Typography | Copyable Odin, stacked labels and type specimens | 1 fixed |
| Colors | Shared control surfaces, accent preview, existing material contrast suite | Clear |
| UI | Library illustrations, empty favorites, menu placement and tab movement | 1 fixed |

### Findings

| Severity | Domain | Location | Before | After | Why |
| --- | --- | --- | --- | --- | --- |
| Medium | Layout | `src/home.odin:199`, `src/main.odin:510` | A separate list interleaved categories and reversed the sidebar order. | The grid, list and filters follow sidebar sections. | The same page has a predictable place in both views. |
| Medium | Layout | `kit/layout.odin:152`, `src/main.odin:821`, `src/usage.odin:283` | Tabs sat beside titles and long instructions used a separate column. | Put tabs below the description. Align instructions and examples with `k.annotated`. | Readers can change views without losing the leading edge. |
| Medium | UI | `src/samples.odin:61`, `kit/components.odin:102` | Miniature controls and typed chevrons had separate styling. | Share button surfaces, toggle tracks, chevrons and status indicators with the kit. | Updating a primitive also updates its representation in the Library. |
| Low | Writing | `src/components.odin:62` | Every variant said “Test” and showed the same generic action. | Give each variant a named destination or a draft confirmation and a matching snippet. | The label shows how the variant works in context. |
| Low | Typography | `kit/response.odin:81`, `src/foundations.odin:230` | Code examples and usage snippets had different padding and type treatments. Font samples put names below disconnected rules. | Use the same selectable code row with an optional copy action. Align Geist and Geist Mono samples with their family names. | The reader can compare examples at a consistent scale. |

### Verification

On macOS ARM64, `./dev check`, `./dev test`, `./dev build` and `./dev app` passed. The nine tests include native headless layout checks. The app signature and Info.plist passed verification.

- At 320, 600, 601 and 960 pt window widths, [presentation checks](src/reflow_test.odin) compared field and Usage positions in both directions. The 600 and 601 pt windows leave 560 and 561 pt for content. Switching tabs preserved a multiline draft. All five button variants fit above their snippets.
- All 38 illustrations fit the tested 116 pt height in a 264 pt column. One Tab moved from the input before the illustrations to the input after them. The catalogue exercise also covered keyboard favorites, the empty filter, restoring the list, menu placement and form validation.
- The development window loaded UI build 14 in place. Visual signoff, real glass over moving content and VoiceOver remain unverified.

**Approve** for the measured flow. No high-severity findings remain in scope.

## Shared typography and narrow controls

### Findings

- The [type scale](kit/theme.odin) now supplies family, size, weight, line height and tracking to text, editors, choice controls, floating panels and live values. Settings pair 13/18 medium labels with 12/16 hints. Validation keeps the same Detail metrics. Preview weights match the bundled fonts.
- Plain Reading paragraphs previously stopped at 540 points, highlighted replies at 660 and streams at the container edge. [All three](kit/components.odin) now use the available width up to 660. A rich text node can shrink to its longest shaped line, so the regression measures the paragraph column and checks multiline height. Inline code remains part of one selectable sentence.
- Compact diffs used larger signs and line numbers than code. All three now use 11/16 Geist Mono and align at the first line. The standard row uses 13/20.
- At 465 × 330 on Linux, the Disabled checkbox and Glass variant fit on the same line in both directions. The [Buttons page](src/components.odin) now puts Disabled below the variants in containers up to 510 points wide. This resolves the existing layout assertion without changing it.
- The action menu tracked its first row and the details popover tracked an inner column. Both now expose full panel bounds to the chevron. The trigger reference covers the label and marker. ZGX owns final placement and can move a panel against the window edge.

### Verification

The Cloud run used Linux AMD64, Odin dev-2026-12 and ZGX 0.3.0-rc.1 from the revisions in `odin.lock`. Checked release archive digests, ran `odin check src` for Linux and Darwin ARM64 with the matching collections, ran all nine tests with the Linux ZGX library and checked the diff for whitespace errors. All nine passed.

- [Catalogue tests](src/catalog_test.odin) check role hierarchy, emitted style properties, level-two color headings and a single inline code sentence. The existing 465 × 330 traversal models the minimum window at 200% zoom.
- [Reflow tests](src/reflow_test.odin) cover 310-point settings, wrapping help and errors, compact metadata, diff alignment and 310- and 820-point reading containers in both directions. The page and dock sweep checks every integer width from 600 through 670, including the 576-point column held between 608 and 640.
- At 320 × 480 the action menu opened below its trigger and the popover above. Both panels stayed in bounds in both directions. At 310 points with reduced motion, a long selected value kept its full accessible description. Its menu row wrapped. Escape, reopen, Arrow Down and Return reached the next option.

**Pending macOS verification** — The Darwin check covered types only. This run did not build or launch the Mac app, exercise live zoom or inspect rendering, VoiceOver, physical glass contrast, motion frames or popup placement at every size. Mirrored tests use English. Visual signoff remains with Gaël.

## Catalogue navigation, appearance and form controls

### Scope and coverage

This pass follows Library → search → a detail page → Example or Usage, with focused checks on Spacing, Typography, Materials, Selection, Text fields, Interaction, Menus and dialogs, and Settings. The shared Odin kit renders through ZGX on macOS. README.md and earlier entries here describe the conventions. The repository has no separate contribution or agent guide.

The shared page frame follows the [Zeron page layout work](https://github.com/zeronsh/zeron/pull/1235) and DS2’s page and settings primitives. The [tab strip work](https://github.com/zeronsh/zeron/pull/1232) and the DS1 and DS2 segmented controls informed the single selection marker. The [Settings work](https://github.com/zeronsh/zeron/pull/449) informed the focus and grouping checks.

| Domain | Evidence inspected | Result |
| --- | --- | --- |
| Accessibility | Keyboard traversal, invalid, pending, cancellation, focus return, mirrored layout | 3 fixed |
| Layout | Page edges, settings, toolbar, material travel, modal and Library bounds | 2 fixed |
| Writing | Confirmation, validation and recovery actions | 1 fixed |
| Typography | Specimen bounds, role styles, headings and reading measure | 1 fixed |
| Colors | Selected, idle and hover pairs across 96 combinations | Clear |
| UI | Selection, interrupted input, reduced motion and initial mount | 1 fixed |

### Findings addressed

| Severity | Domain | Location | Before | After | Why |
| --- | --- | --- | --- | --- | --- |
| HIGH | Layout | `src/main.odin:771`, `src/home.odin:275`, `src/commands.odin:287`, `kit/patterns.odin:146`, `src/materials.odin:18` | At 320 pt the toolbar ended at x=355.4 and the launch label occupied two lines. The material sample assumed 348 pt. | Keep direct access to search, Library, material and Preferences. Wrap the Library tools as a group. Size dialogs and sample travel to available space. | All tested actions and sample endpoints now fit in the narrow pane. |
| HIGH | Accessibility | `kit/form.odin:19`, `src/forms.odin:18`, `src/components.odin:140`, `src/layers.odin:264` | Invalid input disabled submission. During the first fix, blur moved Validate up 17 pt before click release. | Bind each input to its ZGX field and show one helper or correction in place. Focus the first invalid field. Lock submission only while pending. | A click or Return reaches validation. Correction preserves the editor. Cancel and retry work. |
| MEDIUM | Accessibility | `kit/controls.odin:128`, `src/home.odin:133`, `src/main.odin:653`, `src/faces.odin:112`, `src/commands.odin:354` | Each option competed for a Tab stop. | Use focus groups, explicit activation and directional navigation. Separate tabs from value selection. | Tab leaves the group. Repeated arrows still work after an appearance change. |
| MEDIUM | Accessibility | `kit/components.odin:206`, `kit/controls.odin:512`, `kit/overlays.odin:53` | The switch excluded its description. A faint wash indicated slider or menu focus. | Make the labelled switch one target. Show a two-point focus outline. | The label and hint both toggle the setting. Keyboard focus has a distinct shape. |
| MEDIUM | Layout | `kit/layout.odin:48`, `kit/layout.odin:78`, `src/patterns.odin:432` | Nested settings added centered insets. Controls could squeeze the description to zero width. | Use shared gutters and a 180 pt minimum for copy. Move the control below when needed. | Labels share the heading edge and remain readable across pane widths. |
| MEDIUM | Writing | `src/components.odin:290` | “Confirm” and “demo message” obscured which draft would be lost. | Name the unsent composer message, explain permanence and use “Delete draft”. | Cancel is the default and the destructive action names its consequence. |
| MEDIUM | Typography | `src/foundations.odin:165`, `kit/components.odin:5`, `kit/layout.odin:63` | Metrics competed with the sample for a single row. All text used tabular digits. | Place metrics above the specimen in narrow panes. Use proportional prose, tabular changing digits and native heading levels. | All eight samples have over 220 pt of space at the 465 pt test width. |
| MEDIUM | UI | `kit/controls.odin:97`, `src/usage.odin:283`, `kit/interaction.odin:11` | Each label faded independently. Remounting a guide replayed a page entrance. | Use one ZGX layout marker per group. Skip travel with reduced motion and remove the guide entrance. | Selection has a stationary cue when motion is off. Remounts show content immediately. |

### Verification

- `./dev check` and `./dev test` passed. The eight tests include native headless scenarios in `src/reflow_test.odin` and `src/catalog_test.odin`. The latter traverses each detail header and both documentation views at 465 × 330 in both directions. This simulates the minimum window at 200% zoom.
- At 320 × 480, search for a missing term, clear search, open Menus and dialogs, then dismiss the confirmation with Escape and Return in separate runs. Both kept the draft. Material travel, row sizing, pending controls and appearance choices stayed within the tested horizontal bounds.
- Tab into a group with its middle choice selected, arrow to the next item, press Home, End and Home, then Tab out. Both variants reached the following input. The final marker matched the chosen target. The mirrored run enabled reduced motion.
- Across two themes, three materials, eight accents and black and white desktops, the tested choice indicators measured at least 8.34:1 and labels at least 6.39:1. These are sRGB composites from `src/contrast_test.odin:9`.
- `./dev build`, `./dev app` and the bundle signature and property list checks passed. The watcher’s prepare and publish functions compiled a host and two guest generations.

**Not verified** — VoiceOver speech, live desktop blur, animation frames on a physical display, a live reload session in this pass and final visual quality. The deeper AI interface blocks and v4 shell are outside this review. Header traversal does not certify every component state.

**Approve** for the measured flow.

## Material and color review

### Measure the adjacent surfaces

| Severity | Location | Before | After | Why |
| --- | --- | --- | --- | --- |
| HIGH, fixed | kit/controls.odin:69, src/home.odin:188 | Light selected tab against its track measured 1.090:1 opaque, 1.017:1 Regular and 1.025:1 Clear, below 3:1. | 13.058:1, 14.135:1 and 13.096:1 respectively. The lowest selected or idle label contrast across all six modes is 7.121:1. | A dedicated selection and foreground pair makes the active view distinguishable. |
| HIGH, fixed | kit/theme.odin:182, kit/inks.odin:12, src/materials.odin:70 | The minimum text contrast across tested roles and layers was 2.410:1 on light Clear and 2.421:1 on dark Clear. The badge minimum was 2.973:1. | Text measures at least 4.802:1 and badges at least 5.883:1, above 4.5:1. | Adapt semantic inks to the background while preserving the original accent swatches. |
| MEDIUM, fixed | kit/materials.odin:138, kit/components.odin:249 | The weakest field edge against its inset measured 1.425:1, below 3:1. | The minimum is 3.427:1. | A dedicated boundary separates editable areas from the surrounding material. |

### Avoid stacking materials

| Severity | Location | Before | After | Why |
| --- | --- | --- | --- | --- |
| MEDIUM, fixed | kit/materials.odin:44, kit/components.odin:249, src/main.odin:579 | Native glass was layered on the frosted window for fields and the floating toolbar. | Editors share the window frost. Toolbar controls sit directly on the canvas. Overlapping specimens use a tinted local blur. | Keep the text, focus indicator and toolbar independent of system glass highlights. |

The ratios are computed from sRGB tokens and composited layers in src/contrast_test.odin:9. The matrix covers two themes, three materials, eight accents and black and white desktop backdrops. Text tests include the rail, canvas, paper, overlay, inset, composer, tile and tinted rail. Badge tests use their own wash over the canvas. The field comparison uses the declared backing, excluding native highlights in the old implementation.

**Not verified** — GPU pixel output against actual desktops, photography, transient animation frames, full VoiceOver navigation and visual sign-off.

**Approve** for the measured pairs.

## 0.8.1 · Navigation and layout

| Severity | Location | Before | After | Why |
| --- | --- | --- | --- | --- |
| MEDIUM, fixed | src/main.odin:249–326, kit/controls.odin:166, src/catalog_test.odin:123–164 | Sidebar categories started with Interfaces, included counts and snapped open. | Foundations, Components and Interfaces appear in order without counts. The chevron rotates with the section height and reverses with it. | Follow the progression from design tokens to complete screens and keep the open state legible. |
| MEDIUM, fixed | kit/components.odin:378–436, src/home.odin:411, src/library.odin:57, src/foundations.odin:33 | Detail pages and resources repeated the Library card borders and fills. | Constrained examples sit on the page. A rule separates code or actions. Resource rows highlight on interaction. | Keep the examples prominent and reserve preview cards for browsing. |
| MEDIUM, fixed | src/main.odin:37, src/commands.odin, src/usage.odin, examples/ | UI, keyboard search, accessibility names and examples used French. | English labels, commands, guides and sample content share the same terminology. | Keep visible and spoken controls consistent with the documentation. |

### Checks

- Verified section order using rendered bounds and tested collapse, reversal, final angles and reduced motion. Exercised search, editing, usage guides and navigation in the catalogue suite.
- Reviewed the English app at 1250 × 884 and a 930 × 660 test build, including Colors, Icons, Settings and Text fields at 200% in the smaller window. Inspected glass editors and tree views over a separate backdrop.
- Ran type checks, catalogue, journal and sync tests, built both examples and checked the signed bundle. Confirmed watcher recovery from a deliberate compiler error.
- **Not verified** — A complete VoiceOver pass, every hover and press state, all zoom levels and every combination of material, density and desktop background.

**Approve** for the views and interactions inspected.

## 0.8.0

### Make opening direction visible

| Severity | Location | Before | After | Why |
| --- | --- | --- | --- | --- |
| HIGH, fixed | kit/controls.odin:143, kit/controls.odin:193, src/patterns.odin:148 | The 24-harness menu covered its trigger and extended past the test window. | A scrollable list caps at 240 points. The composer prefers to open upward and the picker downward. The chevron follows the measured menu position. | Keep the trigger visible and all options reachable. |
| MEDIUM, fixed | kit/controls.odin:166, kit/tree.odin:89, src/main.odin:270, src/main.odin:603, src/home.odin:388, src/trees.odin:69, src/library.odin:63, src/components.odin:252, src/components.odin:336, src/components.odin:462, src/materials.odin:104, src/samples.odin:117, src/samples.odin:431 | Chevrons sat beside a count, logo or row edge. Menu glyphs stayed fixed. | Each label and chevron share a 3-point gap. Closed chevrons point right and open branches point down. | Associate the indicator with its action in previews and lists. |

### Separate glass from text

| Severity | Location | Before | After | Why |
| --- | --- | --- | --- | --- |
| HIGH, fixed | kit/components.odin:249, kit/components.odin:273, kit/components.odin:316, kit/patterns.odin:76 | Applying blur directly to the text area softened glyphs on focus. | Native glass mounts below the transparent editor. Text, caret and focus outline stay in front. | Keep typing legible. |
| MEDIUM, fixed | kit/materials.odin:147, kit/controls.odin:69, src/components.odin:139, src/main.odin:366, src/home.odin:257, src/trees.odin:96, src/foundations.odin:302, src/samples.odin:309, src/usage.odin:192 | Fields and several controls kept their opaque fills. | Regular and Clear have separate tints. Reduce Transparency restores solid fills. | Follow the selected material while preserving drafts. |

### Match preview and example proportions

| Severity | Location | Before | After | Why |
| --- | --- | --- | --- | --- |
| MEDIUM, fixed | kit/components.odin:379, kit/components.odin:394, kit/components.odin:413, kit/components.odin:440, src/components.odin:42, src/components.odin:139, src/components.odin:201, src/components.odin:262, src/components.odin:315, src/components.odin:382, src/components.odin:436, src/patterns.odin:68, src/patterns.odin:209, src/patterns.odin:372, src/patterns.odin:419, src/patterns.odin:485, src/materials.odin:156, src/trees.odin:135, src/library.odin:231 | Forms stretched across the page and code occupied a second card. | A 5-point inset paired 16- and 11-point radii. Forms were limited to 468 points. Code and actions shared the example frame. | Keep controls at realistic sizes and related examples close together. |
| MEDIUM, fixed | src/home.odin:419, src/library.odin:59, src/library.odin:101, src/foundations.odin:35, src/foundations.odin:223 | Resource galleries mixed titles, previews and actions. | Centered previews used aligned captions below the content, following the Library layout. | Make resources easier to compare and find. |

### Checks

- Mounted the catalogue headlessly in both reading directions, including at 465 × 330 points. Compared chevron direction with menu placement in src/catalog_test.odin:154, 300 and 381. Checked multiline text during material changes and reduced transparency at line 410.
- Inspected macOS windows at 930 × 660 and 1250 × 884 in dark and light themes with both glass styles and opaque surfaces. Checked fields at 200%, mirrored branches and chevron reversal at 10% speed in a test build.
- Checked types, catalogue and journal tests, shared build, minimal example, signed app and manifest. Tested `./dev watch fields --glass` in an isolated copy with an intentional error, recovery, relaunch and child shutdown.
- **Not verified** — Full VoiceOver navigation, every zoom, density and material combination, all hover and press states, every desktop background and all animations in slow motion.

**Approve** for the views and interactions inspected.

## 0.7.0

### Keep content and actions accessible

| Severity | Location | Before | After | Why |
| --- | --- | --- | --- | --- |
| HIGH, fixed | src/main.odin:217, src/main.odin:439, src/main.odin:519, src/main.odin:649, src/materials.odin:81 | At 930 × 660 and 200% zoom, the sidebar left under 180 points for content. Controls disappeared. | Search replaces the sidebar below 811 logical points. The previous sidebar state returns when both columns fit. Secondary toolbar labels yield to icons. | Keep destinations and settings accessible at high zoom. |
| HIGH, fixed | src/commands.odin:126, src/commands.odin:225, src/commands.odin:288, src/commands.odin:294 | The 640-point palette placed the last result and close control off screen. | The palette follows window dimensions. Search, close and shortcuts frame scrolling results. Scroll calculations account for fades and resizing. | Show which command Return will run. |
| HIGH, fixed | src/home.odin:117, src/home.odin:123, src/home.odin:366, src/foundations.odin:17, src/foundations.odin:77, src/library.odin:16, src/library.odin:87, src/library.odin:159 | The Library required at least two columns and some galleries required three or four. | Column counts use cell and gutter widths. Filters wrap. | Prevent clipped previews and selectors. |
| HIGH, fixed | kit/layout.odin:14, kit/components.odin:66, kit/components.odin:283, kit/controls.odin:67, src/components.odin:7, src/components.odin:74, src/components.odin:361, src/components.odin:430, src/materials.odin:137, src/patterns.odin:67, src/patterns.odin:198, src/patterns.odin:365, src/patterns.odin:412 | Variants, disabled state and action groups shared one row. | Groups wrap. Buttons have a minimum height, labels can grow and paired examples stack in narrow panes. | Keep long choices readable and actions reachable. |

### Group and align related content

| Severity | Location | Before | After | Why |
| --- | --- | --- | --- | --- |
| MEDIUM, fixed | kit/layout.odin:21, kit/layout.odin:25, src/components.odin:146, src/components.odin:226, src/components.odin:270, src/components.odin:329, src/components.odin:361, src/patterns.odin:337, src/patterns.odin:471, src/trees.odin:131, src/usage.odin:164 | Dividers separated settings without distinguishing groups. Field labels and help were as far from their fields as from adjacent ones. | Sections have 24-point spacing, headings 12 and field help 8. Agent replies group identity, tools and changes. | Show which explanation belongs to each control. |
| MEDIUM, fixed | src/main.odin:332, src/main.odin:654, src/home.odin:366, kit/icons.odin:146, kit/tree.odin:62, kit/tree.odin:126, kit/controls.odin:42, kit/controls.odin:382, kit/components.odin:202 | Insets and icons assumed left-to-right reading. | The `--rtl` preview uses logical insets, mirrored branches and arrows, and adapted horizontal keys. macOS controls stay on the left. | Preserve reading order and trunk connections when mirrored. |
| MEDIUM, fixed | src/foundations.odin:154, src/foundations.odin:270, src/library.odin:253, kit/patterns.odin:7, kit/patterns.odin:150 | Fixed dimensions clipped specimens and explanations. | Flexible rows, stacked specimens and multiline help accommodate longer content. | Allow real content to fit. |

### Surfaces, state and motion

| Severity | Location | Before | After | Why |
| --- | --- | --- | --- | --- |
| MEDIUM, fixed | kit/materials.odin:56, src/materials.odin:81 | At 200% zoom the glass radius stayed at its initial size and produced a second outline. | Recalculate the radius in window points on zoom changes. Unsubscribe on unmount. | Align glass with the toolbar background. |
| MEDIUM, fixed | kit/materials.odin:197, kit/components.odin:43, kit/patterns.odin:59, src/patterns.odin:316, src/samples.odin:13 | Surfaces combined strokes and shadows. | Dark mode uses an 8% white stroke. Light mode uses three subtle black layers. Composer focus is independent. | Match elevation in previews and full controls. |
| MEDIUM, fixed | src/home.odin:216, src/home.odin:282, src/library.odin:189, kit/motion.odin:125, kit/controls.odin:192, kit/tree.odin:62 | The view button only indicated the alternative. Favorites and chevrons snapped between states. The selected transition lost its highlight. | Both views show pressed state and the selected transition retains its outline. Reversible icon fades scale from 0.25 to 1 and blur from 4 to 0 over 300 ms. | Make state visible at rest and with reduced motion. |
| LOW, fixed | kit/components.odin:36, kit/components.odin:66, kit/components.odin:156, kit/controls.odin:67, kit/controls.odin:248, src/home.odin:17, src/home.odin:366 | Icon buttons and nested outlines used unrelated dimensions. | Icon-side padding drops by 2 points. Radii follow insets. A neutral stroke sits over photography and `static` disables the 0.96 press scale. | Balance content and align nested edges. |

### Checks

- Ran `./dev check`, `./dev test`, `./dev test-journal`, `./dev build` and `./dev app`. Checked the local signature and manifest. Size tests appear in src/catalog_test.odin:420 and 491.
- Mounted at 465 × 330 in both reading directions. Tested headings, the Usage switch, all 21 guides, variants, arrow keys, reduced motion and the last palette result. Also checked grid widths of 810, 811, 930, 1160 and 1860 points.
- Inspected macOS windows at 930 × 660 and 1250 × 884. Tried 50%, 100% and 200% zoom, opaque and glass, light and dark themes, regular and compact density. Tested an extended German settings title. Replayed favorites and sidebar reversal at 10% speed in a test build.
- **Not verified** — All intermediate sizes, zoom above 200%, every material and density combination, every hover and press, all animations at 10%, VoiceOver or full right-to-left localization. Mirroring retained the original language.

**Approve** for the views and interactions inspected.

## 0.6.1

### Additional review

| Severity | Location | Before | After | Why |
| --- | --- | --- | --- | --- |
| HIGH, fixed | src/main.odin:607, src/main.odin:662, src/materials.odin:68, kit/materials.odin:107 | An opaque background hid the blur. Windows launched opaque could not switch to glass. | Enable transparency at creation, apply native blur by mode and keep the menu available. | Change the window and panel material from any page. |
| MEDIUM, fixed | kit/tree.odin:15, kit/tree.odin:113 | Branches overlapped at joints and shifted at half scale. | Use one filled contour cut at the join and the same trunk position in details. | Keep the line continuous and evenly lit. |
| MEDIUM, fixed | kit/materials.odin:125, kit/theme.odin:154, src/catalog_test.odin:49 | Metadata faded against bright desktops. | Adjust tint and text contrast for glass. | Maintain label legibility. |
| MEDIUM, fixed | src/main.odin:328 | At 50% the macOS window controls covered the brand. | Adjust the brand offset with zoom. | Respect the system control area. |

Checked the desktop behind the window using a separate night-sky window. Switched from opaque to glass after launch and inspected branches at 50% and 100% on Retina. Checked both themes including 930 × 660. The headless test exercised the menu, toggled simulated Reduce Transparency and measured three text colors on five surfaces against contrasting backgrounds.

**Not verified** — Physical non-Retina display, every intermediate scale and background, the actual macOS preference switch, hover and focus on every new menu item. Reduced zoom was tested on Retina.

### Scope

Reviewed the Odin kit, zgx views and macOS catalogue against Zeron Desktop 0.3.30’s opaque dark theme, fonts, navigation branches and fades. Each page paired an interactive example with usage guidance.

| Area | Reviewed | Fixes |
| --- | --- | --- |
| Accessibility | Palette focus, keyboard input, selection and scrolling | 2 |
| Typography | Families, scale, line length and leading | 1 |
| Layout | Scrolling areas, conversations and tool details | 2 |
| Components | Thumbnails and full-size examples | 1 |
| Writing | Usage on all 21 pages | 1 |
| Colors | Contrast on raised and tinted surfaces | 1 |

### Findings

| Severity | Area | Location | Before | After | Why |
| --- | --- | --- | --- | --- | --- |
| HIGH, fixed | Accessibility | kit/patterns.odin:51, src/catalog_test.odin:115 | Focus drew two outlines and typing did not reliably resume. | One composer outline. Typing resumes when the palette closes. | Preserve keyboard focus and the caret. |
| HIGH, fixed | Accessibility | src/commands.odin:80, src/commands.odin:109 | Search depended on the sidebar and wrapping could put selection off screen. | Global palette with reset selection and scrolling to the active result. | Keep keyboard navigation visible. |
| MEDIUM, fixed | Typography | kit/theme.odin:67, kit/theme.odin:160, kit/components.odin:29 | Implicit fonts and similar rhythm for labels and replies. | Bundled Geist and Geist Mono, eight roles and 15/24 reading text. | Distinguish controls from longer passages. |
| MEDIUM, fixed | Components | kit/materials.odin:106, kit/components.odin:311, src/samples.odin:12 | Thumbnails had separate fills and shadows. Examples stretched. | Shared surfaces and elevation, with widths suited to each example. | Keep previews representative. |
| MEDIUM, fixed | Layout | kit/materials.odin:123, src/main.odin:232 | Content ended abruptly at the edges. | Conditional fades and scrolling insets. | Indicate overflow while keeping the first and last rows visible. |
| MEDIUM, fixed | Layout | kit/tree.odin:22, kit/tree.odin:76, src/trees.odin:81 | Flat lists detached details from commands. | Continuous branches with expandable results under the parent. | Connect output with its command. |
| MEDIUM, fixed | Writing | src/usage.odin:164 | Help stopped at one sentence per page. | Purpose, behavior, checks, a copyable snippet and a related page. | Help readers choose and test components. |
| MEDIUM, fixed | Colors | src/catalog_test.odin:22 | Tests only covered base fills. | A 4.5 contrast threshold for seven roles on raised and tinted surfaces in both themes and three accents. | Catch low contrast across variants. |

### Checks

- Inspected text, composer, branches and scroll boundaries in a dark 1250 × 884 macOS window and a light 930 × 660 test build. Test views could open both tool results at launch.
- Mounted headlessly at 1160 × 820. Covered 22 pages, 21 guides, conversation selection, tool calls, Library return and contrast. The palette had 49 entries. Tested opening with the sidebar hidden, wrapping, reopening and empty results.
- Typed a two-word phrase, placed the caret after the first word, opened ⌘K, searched for Settings without accents, pressed Escape and inserted another word at the saved caret. Repeated in Description after a newline and in Conversation immediately after ⌘Return.
- Ran `./dev check`, `./dev test`, `./dev test-journal`, `./dev build`, `./dev app` and `./dev minimal`. Verified the signature with `codesign --verify --strict` and the manifest with `plutil -lint`.

**Not verified** — Full VoiceOver navigation, 200% zoom, animations at 10% speed, extended scrolling in native text areas and every combination of material, menu and density.

**Approve** for the views and interactions inspected.
