package studio

import k "../kit"
import "core:fmt"
import "core:os"

import ui "libs:zgx"

Page :: enum {
	Home,
	Materials,
	Palette,
	Type,
	Space,
	Icons,
	Motion,
	Harnesses,
	Faces,
	Surfaces,
	Contrast,
	Interaction,
	Buttons,
	Fields,
	Controls,
	Tabs,
	Trees,
	Overlays,
	Feedback,
	Table,
	Keys,
	Voice,
	Models,
	Context,
	Questions,
	Slash,
	Stream,
	Tools,
	Code,
	Sources,
	Actions,
	Plan,
	Transcript,
	Agents,
	Composer,
	Thread,
	Changes,
	Permission,
	Settings,
}
Meta :: struct {
	title, group, slug, hint: string,
	icon:                     k.Glyph,
	draw:                     proc() -> ui.Node,
}
// Keep the leading edge fixed while moving between neighbours in one group.
column_width :: proc(m: Meta) -> k.Page_Width {
	if m.group == "Foundations" {return .Wide}
	if m.slug == "home" {return .Gallery}
	return .Reading
}

pages := [Page]Meta {
	.Home        = {"Library", "Zeron", "home", "Design system", .Home, home},
	.Materials   = {
		"Materials",
		"Foundations",
		"glass",
		"Compare regular glass, clear glass and an opaque surface.",
		.Layers,
		materials,
	},
	.Palette     = {
		"Colors",
		"Foundations",
		"colors",
		"Copy a color value from the active theme.",
		.Palette,
		colors,
	},
	.Type        = {
		"Typography",
		"Foundations",
		"type",
		"Click a role to copy its Odin style.",
		.Type,
		typography,
	},
	.Space       = {
		"Spacing",
		"Foundations",
		"space",
		"Test row widths, spacing and nested corners.",
		.Grid,
		spacing,
	},
	.Icons       = {
		"Icons",
		"Foundations",
		"icons",
		"Click a symbol to copy its Odin call.",
		.Feather,
		icons,
	},
	.Motion      = {
		"Motion",
		"Foundations",
		"motion",
		"Icon transitions from Zeron’s design studio and activity indicators from v3.",
		.Motion,
		motion,
	},
	.Harnesses   = {
		"Harnesses",
		"Foundations",
		"harnesses",
		"Choose an agent for the composer. This demo runs locally.",
		.Bot,
		harness_page,
	},
	.Faces       = {
		"Bot faces",
		"Foundations",
		"faces",
		"Choose the identity used in the conversation.",
		.Bot,
		faces,
	},
	.Surfaces    = {
		"Surface roles",
		"Foundations",
		"surfaces",
		"Inspect the tint and alpha of every surface.",
		.Layers,
		surface_roles,
	},
	.Contrast    = {
		"Contrast",
		"Foundations",
		"contrast",
		"Measure text against each composited surface.",
		.Sun,
		contrast_lab,
	},
	.Interaction = {
		"Interaction",
		"Foundations",
		"interaction",
		"Compare focus, selection, validation and pending states.",
		.Pointer,
		interaction,
	},
	.Buttons     = {
		"Buttons",
		"Components",
		"buttons",
		"Compare variants and copy the button code.",
		.Pointer,
		buttons,
	},
	.Fields      = {
		"Text fields",
		"Components",
		"fields",
		"Single-line inputs, multiline text and live validation.",
		.Input,
		fields,
	},
	.Controls    = {
		"Selection",
		"Components",
		"controls",
		"Single-choice controls, switches and numeric inputs.",
		.Choice,
		controls,
	},
	.Trees       = {
		"Trees",
		"Components",
		"trees",
		"Open a conversation or expand a command to inspect its output.",
		.Branch,
		trees,
	},
	.Tabs        = {
		"Navigation",
		"Components",
		"navigation",
		"Switch views without losing your place.",
		.Tabs,
		tabs,
	},
	.Overlays    = {
		"Menus and dialogs",
		"Components",
		"overlays",
		"Context menus, tooltips and confirmations.",
		.Layers,
		overlays,
	},
	.Feedback    = {
		"States and alerts",
		"Components",
		"feedback",
		"Progress indicators, notifications and empty states.",
		.Bell,
		feedback,
	},
	.Table       = {
		"Tables",
		"Components",
		"table",
		"Sort and filter files in the demo project.",
		.Table,
		files,
	},
	.Keys        = {
		"Keyboard shortcuts",
		"Components",
		"keys",
		"Key combinations, spoken labels and availability.",
		.Input,
		shortcuts,
	},
	.Voice       = {
		"Voice",
		"Components",
		"voice",
		"Preview the eight states of a voice session.",
		.Motion,
		voice,
	},
	.Models      = {
		"Model picker",
		"Components",
		"models",
		"Compare sample models and set reasoning effort.",
		.Spark,
		model_picker,
	},
	.Context     = {
		"Context",
		"Components",
		"context",
		"Add files and mentions to a shared token budget.",
		.Folder,
		context_editor,
	},
	.Questions   = {
		"Prompt choices",
		"Components",
		"questions",
		"Offer a short list and accept a written answer.",
		.Choice,
		prompt_choices,
	},
	.Slash       = {
		"Slash commands",
		"Components",
		"slash",
		"Insert a command without losing the draft.",
		.Terminal,
		commands_page,
	},
	.Stream      = {
		"Streaming",
		"Components",
		"stream",
		"Start, stop and resume a simulated reply.",
		.Play,
		streaming,
	},
	.Tools       = {
		"Tool activity",
		"Components",
		"tools",
		"Inspect results, approve a write and retry a failed run.",
		.Terminal,
		tool_activity,
	},
	.Code        = {
		"Code blocks",
		"Components",
		"code",
		"Inspect, fold and copy a complete code sample.",
		.Code,
		code_blocks,
	},
	.Sources     = {
		"Citations",
		"Components",
		"citations",
		"Trace a claim back to a source and its excerpt.",
		.Book,
		sources,
	},
	.Actions     = {
		"Message actions",
		"Components",
		"actions",
		"Copy, rate and regenerate an answer.",
		.Chat,
		message_actions,
	},
	.Plan        = {
		"Task plans",
		"Components",
		"plans",
		"Track the active step, pause work and resume a plan.",
		.Table,
		task_plan,
	},
	.Transcript  = {
		"Transcript",
		"Components",
		"transcript",
		"Compare highlighted references in selectable text.",
		.Chat,
		transcript_page,
	},
	.Agents      = {
		"Agents",
		"Interfaces",
		"agents",
		"Pause or resume a task in this local demo.",
		.Bot,
		agents,
	},
	.Composer    = {
		"Composer",
		"Interfaces",
		"composer",
		"Choose a harness and press ⌘Return to send your request.",
		.Send,
		composer_page,
	},
	.Thread      = {
		"Conversation",
		"Interfaces",
		"thread",
		"Inspect the agent’s commands and proposed change.",
		.Chat,
		thread,
	},
	.Changes     = {
		"Changes",
		"Interfaces",
		"changes",
		"Review a code change before accepting it.",
		.Branch,
		changes,
	},
	.Permission  = {
		"Permissions",
		"Interfaces",
		"access",
		"Request access to a folder for a local task.",
		.Shield,
		permission,
	},
	.Settings    = {
		"Settings",
		"Interfaces",
		"settings",
		"These preferences apply to the current session.",
		.Gear,
		settings,
	},
}
scope := k.Scope{.Solid}
initial: Page
page, revision: ui.Int
query: ui.Str
finder: ui.Ref
// Keep the user's choice while zoom temporarily takes the rail out of flow.
Rail_Width :: 218
// Two sample columns, one gap, compact page margins, frame and gutter.
Min_Canvas :: 2 * Sample_Width + 16 + 2 * 16 + 2 + 7
rail_open, rail_visible, rail_mounted, narrow: ui.Bool
rail_extent: ui.F32
library_offset, detail_offset, rail_offset: ui.Scroll
revealed_page: int
restore_y: f32
active_nav: ui.Ref
nav_targets: [Page]ui.Ref

group_icons := [?]k.Glyph{.Palette, .Box, .Tabs}
Nav_Section :: struct {
	open:         ui.Bool,
	index, count: int,
	ids:          [len(pages)]Page,
	visible:      ui.Int, // Group index while visible, -1 once fully collapsed.
	angle:        ui.Num,
	height:       f32,
}
nav_sections: [len(group_icons)]Nav_Section

reveal_active :: proc(_: ui.Event) -> bool {
	// A remount for appearance or disclosure keeps the reader's place.
	if revealed_page == ui.peek(page) {return false}
	revealed_page = ui.peek(page)
	ui.scroll_into_view(active_nav, .Nearest)
	return false
}

go :: proc(m: ^Meta) {
	k.choose(&guide_items[0])
	if ui.get(page) == 0 {restore_y = ui.get(library_offset)}
	for section, i in categories[1:] {if m.group == section.name {ui.set(nav_sections[i].open, true)}}
	for &p, i in pages {
		if &p != m {continue}
		if v4 && !shell_destination(i) {v4 = false}
		if ui.get(page) != int(i) {ui.set(detail_offset, f32(0))}
		ui.set(page, int(i))
		break
	}
}

link :: proc(id: Page) -> ui.Arg {return ui.on_click(go, &pages[id])}
// Keep each header mounted while its group moves. The clip changes
// height, the rows keep their natural size and the tree stays connected.
nav_header :: proc(i: int) -> ui.Node {
	return section_header(&nav_sections[i], categories[i + 1].name, group_icons[i])
}

section_header :: proc(group: ^Nav_Section, label: string, glyph: k.Glyph) -> ui.Node {
	open := group.open
	return ui.button(
		{
			ui.aria_label(label),
			ui.expanded(open),
			ui.w_full(),
			ui.h(28),
			ui.p(0),
			ui.rounded(7),
			ui.border(0),
			ui.bg(ui.rgba(0)),
			ui.hover({ui.bg(k.wash(.Ink, 12))}),
			k.ring(.Rail),
			k.flip(open),
			ui.row(
				{
					ui.w_full(),
					ui.px(10),
					ui.gap(9),
					ui.items(.Center),
					k.icon(glyph, .Muted, 17),
					k.with_chevron(k.txt(label, .Label), angle = group.angle),
				},
			),
		},
	)
}

nav_resize :: proc(e: ui.Event, data: rawptr) -> bool {
	// Follow the clipped height so a reversal changes both at once.
	group := (^Nav_Section)(data)
	ui.set(group.angle, f64(90 * clamp(e.height / group.height, 0, 1)))
	ui.set(group.visible, group.index if e.height > 0 else -1)
	return false
}

// Keep the full set of rows until the closing clip reaches zero, then
// unmount them so a collapsed destination cannot take keyboard focus.
nav_children :: proc(i: int) -> ui.Node {
	if i < 0 {return ui.row(nil)}
	items := make([dynamic]ui.Arg, context.temp_allocator)
	append(&items, ui.w_full(), ui.shrink(0))
	group := &nav_sections[i]
	for id, j in group.ids[:group.count] {append(&items, nav_item(id, j == group.count - 1))}
	return ui.column(items[:])
}

nav_group :: proc(i: int) -> ui.Node {
	group := &nav_sections[i]
	group.height = f32(group.count) * k.t.item
	return section_clip(group, nav_children)
}

section_clip :: proc(group: ^Nav_Section, children: proc(i: int) -> ui.Node) -> ui.Node {
	height: ui.Arg
	if .Reduced_Motion in ui.prefers() {
		height = ui.reactive_style(proc(data: rawptr) -> ui.Prop {
				section := (^Nav_Section)(data)
				return ui.h(section.height if ui.get(section.open) else 0)
			}, group)
	} else {
		height = ui.animated(
			.H,
			ui.tween(group.open, k.duration(k.Normal), k.Ease, f32(0), group.height),
		)
	}
	return ui.column(
		{
			ui.w_full(),
			ui.shrink(0),
			ui.overflow(.Hidden),
			ui.pointer_events(group.open),
			height,
			ui.on_resize(nav_resize, group),
			ui.switch_view(group.visible, children),
		},
	)
}

nav :: proc(_: int) -> ui.Node {
	if v4 {return v4_navigation()}
	rows := make([dynamic]ui.Arg, context.temp_allocator)
	append(&rows, ui.w_full(), ui.px(10), ui.pb(14), ui.gap(0))
	append(&rows, nav_item(.Home, true), ui.row({ui.h(k.gap.sm)}))
	for _, i in group_icons {
		append(&rows, nav_header(i), nav_group(i), ui.row({ui.h(k.gap.sm)}))
	}
	return ui.column(rows[:])
}

nav_item :: proc(id: Page, last: bool) -> ui.Node {
	m := pages[id]
	selected := ui.get(page) == int(id)
	root := id == .Home
	return ui.button(
		{
			ui.aria_label(m.title),
			ui.selected(selected),
			ui.ref(nav_targets[id]),
			ui.on_resize(reveal_active) if selected else nil,
			ui.w_full(),
			ui.h(f32(34) if root else k.t.item),
			ui.p(0),
			ui.rounded(7),
			ui.border(0),
			k.ring(.Rail),
			link(id),
			ui.bg(k.wash(.Ink, 21) if selected else ui.rgba(0)),
			ui.hover({ui.bg(k.wash(.Ink, 15))}),
			ui.row(
				{
					ui.w_full(),
					ui.px(10),
					ui.ref(active_nav) if selected else nil,
					ui.gap(f32(9) if root else 2),
					ui.items(.Center),
					k.icon(.Home, .Ink, 17) if root else k.branch(last, k.t.item),
					k.txt(m.title, .Label, .Ink if selected || root else .Secondary_Text),
				},
			),
		},
	)
}

keys :: proc(e: ui.Event) -> bool {
	if .Cmd in e.held && (e.key == "k" || e.key == "K") && !ui.get(show_modal) {
		toggle_commands()
		return true
	}
	if ui.get(palette_open) || ui.get(show_modal) {return false}
	if .Cmd in e.held && e.key == "[" && ui.get(page) != 0 {go(&pages[.Home]); return true}
	return false
}

// ZGX initially clamps an unmeasured scroll view to zero. Reapply the
// offset once the first viewport has a size, only on same-page remounts.
restore_rail: f32
rail_ready :: proc(_: ui.Event) -> bool {
	if restore_rail > 0 {
		ui.set(rail_offset, restore_rail)
		restore_rail = 0
	}
	return false
}

rail :: proc() -> ui.Node {
	restore_rail = ui.get(rail_offset) if revealed_page == ui.peek(page) else 0

	return ui.column(
		{
			ui.w(Rail_Width),
			ui.shrink(0),
			ui.h_full(),
			ui.gap(10),
			ui.row(
				{
					ui.window_drag(),
					ui.items(.Center),
					ui.min_h(44),
					// Traffic lights stay at macOS scale when the catalogue zooms out.
					ui.reactive_style(proc(_: rawptr) -> ui.Prop {
						zoom := ui.get(ui.window_zoom())
						return ui.ps(16 if k.rtl || zoom < 0.7 else f32(86 / min(zoom, 1)))
					}),
					ui.reactive_style(proc(_: rawptr) -> ui.Prop {
						zoom := ui.get(ui.window_zoom())
						return ui.pt(f32(38 / zoom) if !k.rtl && zoom > 0 && zoom < 0.7 else 0)
					}),
					brand(),
				},
			),
			ui.row(
				{
					ui.px(12),
					ui.w_full(),
					ui.button(
						{
							ui.aria_label("Search"),
							ui.w_full(),
							ui.h(34),
							ui.px(9),
							ui.bg(k.surface(.Inset)),
							ui.border(0.5),
							ui.border_color(k.surface_edge()),
							ui.hover({ui.bg(k.color(.Hover))}),
							ui.rounded(9),
							k.ring(.Rail),
							ui.on_click(toggle_commands),
							ui.row(
								{
									ui.w_full(),
									ui.items(.Center),
									ui.gap(7),
									k.icon(.Search, .Muted, 15),
									k.txt("Search", .Label, .Muted),
									k.space(),
									k.kbd("cmd+k", .Quiet),
								},
							),
						},
					),
				},
			),
			k.scroll(
				{
					ui.grow(1),
					ui.min_h(0),
					ui.w_full(),
					ui.switch_view(page, nav, keep_focus = true),
				},
				offset = rail_offset,
				resized = rail_ready,
			),
		},
	)
}

update :: proc(mode: k.Mode, accent: k.Accent, compact: bool) {k.configure(
		mode,
		accent,
		compact,
		&scope,
	)
	ui.add(revision, 1)}
theme :: proc() {
	k.play(&appearance, k.t.mode == .Dark)
	update(.Light if k.t.mode == .Dark else .Dark, k.t.accent, k.t.compact)}
density :: proc() {update(k.t.mode, k.t.accent, !k.t.compact)}
theme_choices, density_choices, accent_choices: k.Choice
themes := [?]k.Option{{name = "Light"}, {name = "Dark"}}
densities := [?]k.Option{{name = "Comfortable"}, {name = "Compact"}}
accents: [len(k.accent_names)]k.Option

init_appearance :: proc() {
	for a in k.Accent {accents[int(a)].name = k.accent_names[a]}
	k.init_choice(
		&theme_choices,
		themes[:],
		change = proc(i: int) {if (i == 1) != (k.t.mode == .Dark) {theme()}},
	)
	k.init_choice(
		&density_choices,
		densities[:],
		change = proc(i: int) {if (i == 1) != k.t.compact {density()}},
	)
	k.init_choice(
		&accent_choices,
		accents[:],
		change = proc(i: int) {update(k.t.mode, k.Accent(i), k.t.compact)},
	)
}

accent_picker :: proc() -> ui.Node {
	items := make([dynamic]ui.Arg, context.temp_allocator)
	append(
		&items,
		ui.items(.Center),
		ui.flex_wrap(),
		ui.gap(4),
		ui.aria_role("radiogroup"),
		ui.focus_group(.Both),
		ui.aria_label("Accent colors"),
	)
	for a in k.Accent {
		append(&items, pick(a))
	}
	return ui.row(items[:])
}

pick :: proc(a: k.Accent) -> ui.Node {
	c := k.accent_colors[k.t.mode][a]
	name := fmt.tprintf("Accent · %s", k.accent_names[a])
	return k.motion_button(
		{
			ui.aria_label(name),
			ui.aria_role("radio"),
			ui.checked(accents[int(a)].selected),
			ui.ref(accents[int(a)].target),
			ui.on_key(k.move_choice, &accents[int(a)]),
			ui.w(28),
			ui.h(28),
			ui.rounded(14),
			ui.border(0.5),
			ui.border_color(c if k.t.accent == a else ui.rgba(0)),
			ui.bg(ui.rgba(0)),
			ui.p(0),
			ui.items(.Center),
			ui.justify(.Center),
			ui.hover({ui.bg(k.color(.Hover))}),
			k.ring(),
			ui.on_click(k.choose, &accents[int(a)]),
			ui.row(
				{
					ui.tooltip(name),
					ui.w(20),
					ui.h(20),
					ui.bg(c),
					ui.rounded(10),
					ui.items(.Center),
					ui.justify(.Center),
					k.icon(.Check, .On_Accent, 14) if k.t.accent == a else nil,
				},
			),
		},
	)
}

sidebar_control :: proc() -> ui.Node {
	return ui.row(
		{
			ui.show(
				narrow,
				proc() -> ui.Node {return k.action(
						.Search,
						"Search · ⌘K",
						ui.on_click(toggle_commands),
					)},
				rail_button,
			),
		},
	)
}

rail_button :: proc() -> ui.Node {
	return k.motion_button(
		{
			ui.aria_label("Sidebar"),
			ui.tooltip("Sidebar"),
			ui.tooltip_placement(.Bottom, .Center, 8),
			ui.pressed(rail_open),
			k.flip(rail_open),
			ui.p(0),
			ui.h(30),
			ui.w(30),
			ui.rounded(7),
			ui.bg(ui.rgba(0)),
			ui.border(0),
			ui.items(.Center),
			ui.justify(.Center),
			ui.hover({ui.bg(k.color(.Hover))}),
			k.ring(),
			k.sidebar_icon(rail_open),
		},
	)
}

appearance_control :: proc() -> ui.Node {
	hint := "Light theme" if k.t.mode == .Dark else "Dark theme"
	return k.motion_button(
		{
			ui.aria_label(hint),
			ui.tooltip(hint),
			ui.tooltip_placement(.Bottom, .Center, 8),
			ui.on_click(theme),
			ui.w(32),
			ui.h(32),
			ui.p(0),
			ui.rounded(16),
			ui.border(0),
			ui.bg(ui.rgba(0)),
			ui.items(.Center),
			ui.justify(.Center),
			ui.hover({ui.bg(k.color(.Hover))}),
			k.ring(),
			ui.switch_view(appearance.frame, k.frame_icon),
		},
	)
}

tool_row, home_link: ui.Ref
tools :: proc() -> ui.Node {
	contents := ui.row(
		{
			ui.items(.Center),
			ui.gap(4),
			ui.ref(tool_row),
			ui.row({k.hide_below(280), window_material_menu()}),
			ui.row(
				{
					k.hide_below(390),
					ui.items(.Center),
					ui.gap(k.gap.xs),
					k.action(
						.Density,
						"Comfortable layout" if k.t.compact else "Compact layout",
						ui.on_click(density),
					),
					appearance_control(),
				},
			),
			k.action(.Gear, "Preferences", link(.Settings)),
		},
	)
	return contents
}
body :: proc(id: int) -> ui.Node {
	m := pages[Page(id)]
	contents: ui.Node
	if v4 {contents = v4_content(Page(id))} else if id == 0 {contents = m.draw()} else {
		contents = k.page(
			m.title,
			m.hint,
			ui.switch_view(guide.value, guide_page),
			actions = favorite(Page(id)),
			tabs = k.tabs(&guide, "Documentation"),
		)
	}
	return ui.column(
		{
			ui.grow(1),
			ui.min_w(0),
			ui.h_full(),
			ui.pt(7),
			ui.pb(7),
			ui.pe(7),
			ui.column(
				{
					ui.w_full(),
					ui.grow(1),
					ui.min_h(0),
					ui.container(),
					ui.bg(k.surface(.Canvas)),
					ui.rounded(16),
					ui.border(0.5),
					ui.border_color(k.surface_edge()),
					ui.overflow(.Hidden),
					ui.row(
						{
							ui.w_full(),
							ui.h(50),
							ui.when_container({max_h = 435}, {ui.h(44)}),
							ui.shrink(0),
							ui.px(16),
							// macOS places its window buttons on the physical left.
							ui.reactive_style(proc(_: rawptr) -> ui.Prop {
								occupied := f32(0) if k.rtl else ui.get(rail_extent)
								limit := f32(86 / max(ui.get(ui.window_zoom()), 0.25))
								return ui.pl(max(k.gap.lg, limit - occupied))
							}),
							ui.window_drag(),
							ui.gap(6),
							ui.items(.Center),
							sidebar_control(),
							ui.row(
								{
									k.hide_below(470),
									ui.w(1),
									ui.h(15),
									ui.mx(4),
									ui.bg(k.color(.Edge)),
								},
							),
							ui.row(
								{
									ui.ref(home_link),
									ui.shrink(0),
									ui.button(
										{
											ui.aria_label("Design System · Library home"),
											ui.tooltip("Library · ⌘["),
											ui.tooltip_placement(.Bottom, .Center, 8),
											link(.Home),
											ui.rounded(6),
											ui.px(5),
											ui.min_h(30),
											ui.min_w(30),
											ui.border(0),
											ui.bg(ui.rgba(0)),
											ui.items(.Center),
											ui.justify(.Center),
											ui.hover({ui.bg(k.color(.Hover))}),
											k.ring(),
											ui.row(
												{
													k.hide_below(470),
													ui.items(.Center),
													ui.gap(3),
													k.txt("Design System", .Label),
													ui.row({k.hide_below(630), k.icon(.Right, .Muted, 13)}) if id != 0 else nil,
												},
											),
											ui.row(
												{
													ui.when_container(
														{min_w = 471},
														{ui.hidden()},
													),
													k.icon(.Home, .Ink, 17),
												},
											),
										},
									),
								},
							),
							ui.row({k.hide_below(630), ui.items(.Center), k.txt("Zeron v4" if v4 else m.group, .Label, .Muted)}) if id != 0 else nil,
							k.space(),
							tools(),
						},
					),
					k.scroll(
						{
							ui.w_full(),
							ui.grow(1),
							ui.min_h(0),
							k.page_frame(contents, column_width(m)),
						},
						offset = library_offset if id == 0 else detail_offset,
					),
					composer_dock() if v4 && Page(id) == .Thread else nil,
				},
			),
		},
	)
}

// Keep the navigation in the closing rail until it has actually left
// the screen, then remove its focus stops.
rail_resize :: proc(e: ui.Event) -> bool {
	ui.set(rail_extent, e.width)
	return false
}

shell :: proc(_: int) -> ui.Node {
	k.sync_choice(&themes[int(k.t.mode == .Dark)])
	k.sync_choice(&densities[int(k.t.compact)])
	k.sync_choice(&accents[int(k.t.accent)])
	return ui.row(
		{
			ui.theme(k.t.native),
			ui.dir("rtl" if k.rtl else "ltr"),
			k.material_scope(&scope),
			ui.bg(k.surface(.Rail)),
			ui.w_full(),
			ui.h_full(),
			ui.capture_keys(),
			ui.on_key(keys),
			ui.unfocused_keys(),
			ui.column(
				{
					ui.overflow(.Hidden),
					ui.h_full(),
					ui.shrink(0),
					ui.animated(
						.W,
						ui.tween(rail_visible, k.duration(200), k.Ease, f32(0), f32(Rail_Width)),
					),
					ui.on_resize(rail_resize),
					ui.show(rail_mounted, rail),
				},
			),
			ui.switch_view(page, body),
			command_dialog(),
		},
	)
}

transparency_effect: ui.Effect
app :: proc() -> ui.Node {
	k.configure(.Dark, .Default, false, &scope)
	k.init_assets()
	rail_open = ui.state(true)
	narrow = ui.computed(proc() -> bool {
		width, _ := ui.window_size()
		return ui.get(width) < Rail_Width + Min_Canvas
	})
	rail_visible = ui.computed(proc() -> bool {return !ui.get(narrow) && ui.get(rail_open)})
	rail_extent = ui.state_f32(Rail_Width if ui.get(rail_visible) else 0)
	rail_mounted = ui.computed(proc() -> bool {return !ui.get(narrow) && ui.get(rail_extent) > 0})
	library_offset, detail_offset = ui.scroll_state(), ui.scroll_state()
	rail_offset, revealed_page = ui.scroll_state(), -1
	active_nav = ui.ref()
	tool_row, home_link = ui.ref(), ui.ref()
	for &target in nav_targets {target = ui.ref()}
	init_appearance()
	init_gallery()
	if night == nil {night, _ = ui.decode_image(#load("../assets/zeron/night.jpg"))}
	page, revision, query, finder = ui.state(int(initial)), ui.state(0), ui.state(""), ui.ref()
	for &group, i in nav_sections {
		group = {
			index   = i,
			open    = ui.state(true),
			visible = ui.state(i),
			angle   = ui.state(f64(90)),
		}
		for m, id in pages {
			if m.group != categories[i + 1].name {continue}
			group.ids[group.count] = id
			group.count += 1
		}
		assert(group.count > 0)
	}
	init_spacing()
	init_forms()
	init_layers()
	init_plan()
	init_responses()
	init_prompts()
	init_faces()
	init_interfaces()
	init_v4()
	init_trees()
	init_commands()
	k.init_choice(&guide, guide_items[:])
	k.init_choice(&materials_choice, material_items[:], int(scope.material))
	material_sample = ui.ref()
	material_menu = ui.state(false)
	init_window_menu()
	k.init_menu(&actions_popup, show_menu)
	details_open = ui.state(false)
	k.init_menu(&details_position, details_open)
	ui.set_tooltip_timing(ui.Tooltip_Timing{480, 550, 100, false})
	// Repaint both the native backing and the kit on a system preference change.
	transparency_effect = ui.effect(sync_appearance)
	return ui.column(
		{
			ui.w_full(),
			ui.h_full(),
			ui.on_cleanup(release_forms, nil),
			ui.switch_view(revision, shell, keep_focus = true),
		},
	)
}

parse_args :: proc(args: []string) {
	for arg in args {
		switch arg {
		case "shell":
			start_in_v4 = true
		case "--rtl":
			k.rtl = true
		case "--glass":
			scope.material = .Regular
		case "--clear":
			scope.material = .Clear
		case:
			for p, i in pages {if arg == p.slug {initial = i}}
		}
	}
	if start_in_v4 {initial = .Thread}
}

main :: proc() {
	parse_args(os.args[1:])
	result := ui.run(
		{
			title       = "Zeron · Design System",
			width       = 1250,
			height      = 884,
			min_width   = 930,
			min_height  = 660,
			titlebar    = .Inset,
			// A solid launch still needs an alpha-capable backing for live glass.
			transparent = true,
			glass       = k.window_glass(scope.material),
		},
		app,
	)
	if night != nil {ui.release_bitmap(night)}
	k.shutdown()
	if result != 0 {os.exit(1)}
}
