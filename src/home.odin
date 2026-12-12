package studio

import k "../kit"
import "core:fmt"
import ui "libs:zgx"

night: ui.Bitmap

brand :: proc() -> ui.Node {
	return ui.row(
		{ui.items(.Center), ui.gap(7), k.symbol("zeron-logo", .Ink, 22), k.txt("Zeron", .Title)},
	)
}
draw_plate :: proc(c: ui.Canvas, w, h: f32) {
	if night != nil {ui.canvas_image(c, night, 0, 0, w, h, .Cover)}
}
backdrop :: proc() -> ui.Node {
	return ui.canvas(
		{
			ui.absolute(),
			ui.left(0),
			ui.top(0),
			ui.w_full(),
			ui.h_full(),
			ui.draw(draw_plate),
			ui.outline(1),
			ui.outline_offset(-1),
			ui.outline_color(k.surface_edge()),
			ui.pointer_events(false),
		},
	)
}
categories := [?]k.Option {
	{name = "All"},
	{name = "Foundations"},
	{name = "Components"},
	{name = "Interfaces"},
}
counts: [len(categories)]ui.Int
collection: k.Choice
list_mode, grid_mode, only_saved: ui.Bool
saved: [Page]ui.Bool
Sample_Width :: 268
cols, gallery_key: ui.Int

init_gallery :: proc() {
	k.init_choice(&collection, categories[:])
	list_mode, only_saved = ui.state(false), ui.state(false)
	grid_mode = ui.computed(proc() -> bool {return !ui.get(list_mode)})
	for &f in saved {f = ui.state(false)}
	cols = ui.state(3)
	for &c, i in categories {
		counts[i] = ui.computed(proc(item: ^k.Option) -> int {
				count := 0
				for m, id in pages {
					if id == .Home {continue}
					if item.index != 0 && m.group != item.name {continue}
					if !ui.get(only_saved) || ui.get(saved[id]) {count += 1}
				}
				return count
			}, &c)
	}
	gallery_key = ui.computed(proc() -> int {
		key := ui.get(collection.value) * 10 + ui.get(cols) * 2 + int(ui.get(list_mode))
		if ui.get(only_saved) {
			key += 100
			for f in saved {key = key * 2 + int(ui.get(f))}
		}
		return key
	})
}

gallery_resize :: proc(e: ui.Event) -> bool {
	if restore_y > 0 {ui.set(library_offset, restore_y); restore_y = 0}
	n := k.fitting_columns(e.width, Sample_Width, k.gap.lg, 4)
	if n != ui.get(cols) {ui.set(cols, n)}
	return false
}
// A stable pair of view controls exposes both destinations, including the
// current one. The pressed state stays visible after the pointer moves away.
view_button :: proc(list: bool) -> ui.Node {
	label := "List view" if list else "Grid view"
	selected := list_mode if list else grid_mode
	chosen := k.color(.Selection)
	return k.motion_button(
		{
			ui.aria_label(label),
			ui.tooltip(label),
			ui.pressed(selected),
			ui.on_click(proc() {ui.set(list_mode, true)}) if list else ui.on_click(proc() {ui.set(list_mode, false)}),
			ui.w(30),
			ui.h(28),
			ui.p(0),
			ui.border(0),
			ui.rounded(6),
			ui.items(.Center),
			ui.justify(.Center),
			ui.bg(ui.rgba(0)),
			ui.hover({ui.bg(k.wash(.Ink, 18))}),
			k.ring(),
			ui.row(
				{
					ui.w_full(),
					ui.h_full(),
					ui.items(.Center),
					ui.justify(.Center),
					ui.rounded(6),
					ui.pointer_events(false),
					ui.animated(
						.Bg,
						ui.tween(selected, k.duration(k.Fast), k.Ease, k.alpha(chosen, 0), chosen),
					),
					k.swap_icon(
						selected,
						k.symbol("list" if list else "widget", .Secondary_Text, 16),
						k.symbol("list" if list else "widget", .On_Selection, 16),
					),
				},
			),
		},
	)
}

gallery_tools :: proc() -> ui.Node {
	return ui.row(
		{
			ui.items(.Center),
			ui.gap(k.gap.md),
			star(only_saved, "Favorites"),
			ui.row(
				{
					ui.bg(k.surface(.Inset)),
					ui.border(0.5),
					ui.border_color(k.surface_edge()),
					ui.rounded(9),
					ui.p(3),
					ui.gap(2),
					view_button(false),
					view_button(true),
				},
			),
		},
	)
}

star :: proc(value: ui.Bool, label: string) -> ui.Node {
	return k.motion_button(
		{
			ui.aria_label(label),
			ui.tooltip(label),
			ui.pressed(value),
			k.flip(value),
			ui.w(30),
			ui.h(30),
			ui.p(0),
			ui.border(0),
			ui.rounded(7),
			ui.bg(ui.rgba(0)),
			ui.hover({ui.bg(k.wash(.Ink, 18))}),
			ui.items(.Center),
			ui.justify(.Center),
			k.ring(),
			k.swap_icon(value, k.symbol("star", .Muted, 16), k.symbol("star-bold", .Ink, 16)),
		},
	)
}

favorite :: proc(id: Page) -> ui.Node {
	return star(saved[id], fmt.tprintf("Favorite · %s", pages[id].title))
}

home :: proc() -> ui.Node {
	actions := ui.row(
		{
			ui.items(.Center),
			ui.gap(k.gap.md),
			ui.flex_wrap(),
			ui.max_w(ui.pct(100)),
			k.btn("Zeron v4", ui.on_click(open_v4), .Secondary, leading = .Play),
			gallery_tools(),
		},
	)
	return ui.column(
		{
			ui.w_full(),
			ui.on_resize(gallery_resize),
			k.page(
				"Library", "",
				ui.switch_view(gallery_key, gallery, keep_focus = true),
				actions = actions,
				tabs = k.tabs(&collection, "Categories", counts[:]),
			),
		},
	)
}

// Use the sidebar's actual sections. A partially filled row never
// mixes two categories or stretches the last preview to fill the gap.
gallery :: proc(_: int) -> ui.Node {
	filter := ui.get(collection.value)
	list := ui.get(list_mode)
	width := 1 if list else ui.get(cols)
	sections := make([dynamic]ui.Arg, context.temp_allocator)
	for &group, i in nav_sections {
		if filter != 0 && filter != i + 1 {continue}
		cells := make([dynamic]ui.Node, context.temp_allocator)
		for id in group.ids[:group.count] {
			if ui.get(only_saved) && !ui.get(saved[id]) {continue}
			append(&cells, specimen(id, list))
		}
		if len(cells) == 0 {continue}
		content := k.grid(cells[:], width, k.gap.xs if list else k.gap.lg)
		if filter == 0 {content = k.section(categories[i + 1].name, content)}
		append(&sections, content)
	}
	if len(sections) > 0 {return k.stack(sections[:], k.gap.xl)}
	return k.empty(
		.Home,
		"No favorites in this selection",
		"Star a preview to find it here.",
		k.btn(
			"Show all",
			ui.on_click(proc() {ui.set(only_saved, false); k.choose(&categories[0])}),
			.Secondary,
		),
	)
}

specimen :: proc(id: Page, list: bool) -> ui.Node {
	m := pages[id]
	fav := favorite(id)
	if list {
		return ui.row(
			{
				ui.w_full(),
				ui.items(.Center),
				ui.gap(6),
				ui.button(
					{
						ui.aria_label(fmt.tprintf("Open · %s", m.title)),
						link(id),
						ui.grow(1),
						ui.min_h(46),
						ui.py(k.gap.sm),
						ui.px(12),
						ui.rounded(9),
						ui.bg(ui.rgba(0)),
						ui.border(0),
						ui.hover({ui.bg(k.color(.Panel))}),
						k.ring(),
						ui.row(
							{
								ui.w_full(),
								ui.items(.Center),
								ui.gap(12),
								k.icon(m.icon),
								ui.column(
									{
										ui.grow(1),
										ui.min_w(0),
										ui.gap(2),
										k.with_chevron(k.txt(m.title, .Label)),
										ui.row({k.hide_below(k.Column_Threshold), k.txt(m.hint,.Detail,.Muted,true)}),
									},
								),
							},
						),
					},
				),
				fav,
			},
		)
	}
	return ui.column(
		{
			ui.w_full(),
			library_button(
				fmt.tprintf("Open · %s", m.title),
				link(id),
				sample(id),
				k.txt(m.title, .Label),
			),
			ui.row({ui.absolute(), ui.inset_end(11), ui.bottom(11), fav}),
		},
	)
}

// Keep the preview decorative and the caption accessible.
library_button :: proc(label: string, click: ui.Arg, preview, caption: ui.Node) -> ui.Node {
	return k.motion_button(
		{
			ui.w_full(),
			ui.aria_label(label),
			click,
			ui.p(k.Frame_Inset),
			ui.rounded(k.radius.large),
			ui.bg(k.frame_fill()),
			ui.border(0.5),
			ui.border_color(k.surface_edge()),
			ui.hover({ui.border_color(k.color(.Stroke)), ui.bg(k.wash(.Ink, 9))}),
			k.ring(),
			ui.column(
				{
					ui.w_full(),
					ui.column(
						{
							ui.w_full(),
							ui.h(f32(142) if k.t.compact else 174),
							ui.when_container({max_w = 510}, {ui.h(116)}),
							ui.overflow(.Hidden),
							ui.rounded(k.well_radius()),
							ui.bg(k.surface(.Tile)),
							ui.items(.Center),
							ui.justify(.Center),
							ui.pointer_events(false),
							ui.aria_hidden(),
							preview,
						},
					),
					ui.row(
						{
							ui.w_full(),
							ui.min_h(44),
							ui.pt(3),
							ui.ps(10),
							ui.pe(44),
							ui.items(.Center),
							caption,
						},
					),
				},
			),
		},
		true,
	)
}
