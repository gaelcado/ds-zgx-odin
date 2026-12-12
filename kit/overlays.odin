package kit
import ui "libs:zgx"

// Use a denser tint than content panes. Text in a popup can cross
// arbitrary artwork, other windows and the edge of the app.
popup_fill :: proc() -> Color {
	switch current_material() {
	case .Clear:
		return wash(.Panel, 238)
	case .Regular:
		return wash(.Panel, 246)
	case .Solid:
		return color(.Panel)
	}
	unreachable()
}

popup_shadow :: proc() -> ui.Prop {
	dark := t.mode == .Dark
	return ui.shadow(
		{y = 2, blur = 4, color = ui.rgba(0x00000036 if dark else 0x0000000e)},
		{y = 8, blur = 20, spread = -3, color = ui.rgba(0x00000048 if dark else 0x0000001a)},
	)
}

panel :: proc(args: []ui.Arg, width, padding: f32) -> []ui.Arg {
	a := make([dynamic]ui.Arg, context.temp_allocator)
	append(
		&a,
		ui.w(width),
		ui.p(padding),
		ui.gap(2),
		ui.rounded(radius.control + padding if padding <= gap.sm else radius.large),
		ui.bg(popup_fill()),
		frost(16),
		ui.border(0.5),
		ui.border_color(color(.Edge)),
		popup_shadow(),
		ui.color(color(.Ink)),
	)
	append(&a, ..args)
	return face_args(type_scale[.Label], a[:])
}

menu :: proc(open: ui.Bool, anchor: ui.Node, args: []ui.Arg, width: f32 = 194) -> ui.Node {
	return ui.menu(open, anchor, overflow_edges(panel(args, width, 5), 10))
}
popover :: proc(open: ui.Bool, anchor: ui.Node, args: []ui.Arg, width: f32 = 280) -> ui.Node {
	return ui.popover(open, anchor, panel(args, width, 14))
}

menu_row :: proc(
	label: string,
	click: ui.Arg,
	first: ui.Arg = nil,
	leading: ui.Node = 0,
	selected: ui.Bool = nil,
) -> ui.Node {
	return ui.menu_item(
		label,
		{
			first,
			click,
			ui.min_h(t.control + 2),
			ui.shrink(0),
			ui.rounded(radius.control),
			ui.px(9),
			ui.py(4),
			ui.hover({ui.bg(color(.Tint))}),
			ring(.Menu_Item),
			ui.checked(selected) if selected != nil else nil,
			ui.menu_radio() if selected != nil else nil,
			ui.row(
				{
					ui.items(.Center),
					ui.gap(9),
					ui.w_full(),
					leading if leading != 0 else nil,
					txt(label, .Label, .Ink, true),
					space(),
					icon_pose(selected, true, icon(.Check, .Ink, 15)) if selected != nil else nil,
				},
			),
		},
	)
}
