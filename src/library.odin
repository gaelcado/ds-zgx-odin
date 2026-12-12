package studio

import k "../kit"
import "core:fmt"
import "core:strings"
import ui "libs:zgx"

family, group: k.Choice
groups := [?]k.Option{{name = "Layout"}, {name = "Actions"}, {name = "States and tools"}}
families := [?]k.Option{{name = "Zeron v3 · 131"}, {name = "Studio · 135"}}
selected_clip, clip_duration: ui.Int
flip_sample: k.Counter
clip_selected: [len(k.animations)]ui.Bool
preview, appearance: k.Player
icon_query: ui.Str
icon_revision, asset_columns, motion_key: ui.Int
measure_library :: proc(e: ui.Event) -> bool {
	n := k.fitting_columns(e.width, 166, k.gap.md, 5)
	if ui.get(asset_columns) != n {ui.set(asset_columns, n)}
	return false
}
filtered: [len(k.atelier)]^k.Symbol

init_icons :: proc() {
	fade_sample_offset = ui.scroll_state()
	k.init_choice(&family, families[:])
	k.init_choice(&group, groups[:])
	asset_columns = ui.state(5)
	motion_key = ui.computed(
		proc() -> int {return ui.get(group.value) * 10 + ui.get(asset_columns)},
	)
	icon_query = ui.state("")
	icon_revision = ui.computed(proc() -> int {
			key := ui.get(family.value) * 10 + ui.get(asset_columns)
			for ch in ui.get(icon_query) {key = key * 31 + int(ch)}
			return key
		})
	k.reset(&appearance, &k.animations[0])
	selected_clip = ui.state(0)
	k.init_counter(&flip_sample, 0, 999, 99)
	clip_duration = ui.computed(proc() -> int {return k.animations[ui.get(selected_clip)].ms})
	for &flag, i in clip_selected {
		flag = ui.computed(proc(clip: ^k.Transition) -> bool {
				return &k.animations[ui.get(selected_clip)] == clip
			}, &k.animations[i])
	}
	k.reset(&preview, &k.animations[0])
}

picker_mark :: proc(v: int) -> ui.Node {return k.mark(k.harnesses[v].id, 20)}
reply_identity :: proc(v: int) -> ui.Node {
	return ui.row(
		{ui.items(.Center), ui.gap(8), picker_mark(v), k.txt(k.harnesses[v].label, .Label)},
	)
}
select_harness :: proc(h: ^k.Harness) {
	for &item, i in k.harnesses {
		if &item == h {k.choose(&model_items[i]); go(&pages[.Composer]); return}
	}
}
// Resource lists share a leading sample, an accessible name and a full row hit target.
resource_row :: proc(label: string, click: ui.Arg, preview, caption: ui.Node, hint := "") -> ui.Node {
	return k.motion_button(
		{
			ui.w_full(),
			ui.min_h(48),
			ui.p(8),
			ui.rounded(8),
			ui.border(0),
			ui.bg(ui.rgba(0)),
			ui.hover({ui.bg(k.wash(.Ink, 15))}),
			ui.aria_label(label),
			ui.tooltip(hint) if hint != "" else nil,
			click,
			k.ring(),
			ui.row(
				{
					ui.w_full(),
					ui.items(.Center),
					ui.gap(10),
					ui.row({ui.aria_hidden(), ui.pointer_events(false), preview}),
					ui.column({ui.grow(1), ui.min_w(0), caption}),
				},
			),
		},
	)
}

harness_cell :: proc(n: int) -> ui.Node {
	h := &k.harnesses[n]
	return resource_row(
		h.label,
		ui.on_click(select_harness, h),
		k.mark(h.id, 26),
		k.with_chevron(k.txt(h.label, .Label), size = 13),
		hint = h.id,
	)
}
harness_page :: proc() -> ui.Node {
	return ui.column(
		{
			ui.w_full(),
			ui.on_resize(measure_library),
			ui.switch_view(asset_columns, harness_groups, keep_focus = true),
		},
	)
}

harness_groups :: proc(columns: int) -> ui.Node {
	tracks := min(3, columns)
	return k.stack(
		{
			k.section("Built-in", k.grid(11, tracks, harness_cell)),
			k.section(
				"ACP registry",
				k.grid(
					len(k.harnesses) - 11,
					tracks,
					proc(n: int) -> ui.Node {return harness_cell(n + 11)},
				),
			),
		},
	)
}
copy_symbol :: proc(g: ^k.Symbol) {
	if ui.get(family.value) ==
	   1 {copy(fmt.tprintf(`k.symbol("%s", study = true)`, g.name))} else {copy(fmt.tprintf(`k.symbol("%s")`, g.name))}
}
symbol_cell :: proc(n: int) -> ui.Node {
	study := ui.get(family.value) == 1
	g := filtered[n]
	return resource_row(
		g.name,
		ui.on_click(copy_symbol, g),
		k.symbol(g.name, .Ink, 24, study),
		ui.row(
			{
				ui.w_full(),
				ui.gap(4),
				ui.items(.Center),
				ui.column({ui.min_w(0), ui.grow(1), k.caption(g.name)}),
				k.icon(.Copy, .Muted, 14),
			},
		),
		hint = g.name,
	)
}
matching_icons :: proc(_: int) -> ui.Node {
	entries := k.atelier[:] if ui.get(family.value) == 1 else k.library[:]
	term := strings.to_lower(strings.trim_space(ui.get(icon_query)), context.temp_allocator)
	count := 0
	for &g in entries {
		if term != "" && !strings.contains(g.name, term) {continue}
		filtered[count] = &g
		count += 1
	}
	if count ==
	   0 {return k.empty(.Search, "No icons found", "Search by symbol name.", k.btn("Show all", ui.on_click(proc() {ui.set(icon_query, "")}), .Secondary))}
	return k.grid(count, ui.get(asset_columns), symbol_cell)
}
icons :: proc() -> ui.Node {
	return ui.column(
		{
			ui.on_resize(measure_library),
			ui.w_full(),
			ui.gap(16),
			k.flow(
				{
					k.segments(&family, "Library"),
					ui.row(
						{
							ui.grow(1),
							ui.min_w(166),
							k.field(icon_query, "Symbol name", "Filter icons…"),
						},
					),
					k.btn("Transitions", link(.Motion), .Secondary, leading = .Motion),
				},
			),
			ui.switch_view(icon_revision, matching_icons),
		},
	)
}

select_clip :: proc(clip: ^k.Transition) {
	if preview.clip == clip {k.reverse(&preview); return}
	for &c, i in k.animations {if &c == clip {ui.set(selected_clip, i); break}}
	k.reset(&preview, clip)
	k.play(&preview, true)
}
clip_cell :: proc(n: int) -> ui.Node {
	clip := &k.animations[n]
	label := fmt.tprintf("%s → %s", clip.from, clip.to)
	// Keep the persistent selection underneath the native button's hover
	// and focus layers. zgx supplies a default fill on the button itself.
	selected := clip_selected[n]
	return ui.row(
		{
			ui.w_full(),
			ui.rounded(10),
			ui.border(k.Hairline),
			ui.animated(
				.Bg,
				ui.tween(selected, k.duration(k.Fast), k.Ease, ui.rgba(0), k.color(.Tint)),
			),
			ui.animated(
				.Border_Color,
				ui.tween(
					selected, k.duration(k.Fast), k.Ease,
					k.wash(.Control_Edge, 0), k.color(.Control_Edge),
				),
			),
			k.motion_button(
				{
					ui.w_full(),
					ui.p(k.gap.md),
					ui.rounded(9),
					ui.border(0),
					ui.bg(ui.rgba(0)),
					ui.hover({ui.bg(k.wash(.Ink, 15))}),
					ui.aria_label(label),
					ui.tooltip(label),
					ui.pressed(selected),
					ui.on_click(select_clip, clip),
					k.ring(),
					ui.row(
						{
							ui.w_full(),
							ui.gap(10),
							ui.items(.Center),
							k.symbol(clip.from, .Ink, 20, true),
							k.icon(.Arrow, .Muted, 13),
							k.symbol(clip.to, .Ink, 20, true),
							ui.column({ui.min_w(0), ui.grow(1), k.caption(clip.from)}),
						},
					),
				},
			),
		},
	)
}
clip_title :: proc(i: int) -> ui.Node {
	c := k.animations[i]
	return k.txt(fmt.tprintf("%s → %s", c.from, c.to), .Title, .Ink, true)
}
clip_grid :: proc(_: int) -> ui.Node {
	tracks := ui.get(asset_columns)
	return k.grid(12, 1 if tracks == 1 else 2 if tracks <= 3 else 3, proc(n: int) -> ui.Node {
		return clip_cell(ui.get(group.value) * 12 + n)
	})
}
fade_sample_offset: ui.Scroll
fade_sample :: proc() -> ui.Node {
	rows := make([dynamic]ui.Arg, context.temp_allocator)
	append(&rows, ui.w_full(), ui.gap(12), ui.py(6))
	for h in k.harnesses[:6] {
		append(&rows, ui.row({ui.items(.Center), ui.gap(10), k.mark(h.id, 22), k.txt(h.label, .Label)}))
	}
	return k.scroll({ui.w_full(), ui.h(102), ui.overscroll_contain(), ui.column(rows[:])}, 24, fade_sample_offset)
}

motion :: proc() -> ui.Node {
	return k.stack(
		{
			ui.on_resize(measure_library),
			k.annotated(
				"Activity",
				k.flow(
					{
						ui.row(
							{
								ui.items(.Center),
								ui.gap(k.gap.sm),
								k.loader(38),
								k.txt("Agent", .Label),
							},
						),
						ui.row(
							{
								ui.items(.Center),
								ui.gap(k.gap.sm),
								k.loader(24, true),
								k.txt("Subagent", .Label),
							},
						),
					},
					k.gap.xl,
				),
				"Use the smaller indicator for a nested task.",
			),
			k.annotated(
				"Number Flip",
				k.flow(
					{
						k.stepper(
							&flip_sample,
							"Number Flip",
							proc(v: f64) {k.set_count(&flip_sample, v)},
						),
					},
				),
				"Step past 99 to see the digits roll together.",
			),
			k.annotated(
				"Edge Fade",
				fade_sample(),
				"Scroll the list. Only edges with more content fade.",
			),
			k.line(),
			k.annotated(
				"Icon studio",
				k.flow(
					{
						ui.switch_view(preview.frame, k.frame_preview),
						k.stack(
							{
								ui.w(174),
								ui.max_w(ui.pct(100)),
								ui.switch_view(selected_clip, clip_title),
								ui.row(
									{
										ui.items(.Center),
										ui.gap(k.gap.xs),
										k.number_flip(clip_duration, 4, .Code, .Muted),
										k.txt("ms", .Code, .Muted),
									},
								),
							},
							k.gap.xs,
						),
						k.btn("Reverse", ui.on_click(k.reverse, &preview), .Secondary),
					},
					k.gap.lg,
				),
				"Choose a transition below. Reverse it midflight to test interruption.",
			),
			k.tab_strip(k.tabs(&group, "Transition families")),
			ui.switch_view(motion_key, clip_grid),
		},
	)
}
