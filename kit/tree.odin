package kit

import "core:math"
import ui "libs:zgx"

// Zeron 0.3.30 ds/tree_line.luau. A single silhouette per row keeps
// translucent ink at exactly one coat where the elbow leaves the trunk.
Trunk :: 8.5
Half :: 0.5
Bend :: 6
Tip :: 20

tree_ink :: proc() -> Color {return color(.Stroke)}

branch_path :: proc(c: ui.Canvas, h: f32, more: bool) {
	mid := f32(int(h / 2)) + Half
	p := ui.path()
	defer ui.release_path(p)
	ui.path_move(p, Trunk - Half, 0)
	if more {
		// Split the outside quadratic at its intersection with the
		// right edge of the trunk. Keep only the segment outside it.
		cut := 1 - math.sqrt(f32(2 * Half / (Bend + Half)))
		cx := Trunk + Bend - (Bend + Half) * cut
		cy := mid + Half
		y := cy - (Bend + Half) * cut * cut
		ui.path_line(p, Trunk - Half, h)
		ui.path_line(p, Trunk + Half, h)
		ui.path_line(p, Trunk + Half, y)
		ui.path_quad(p, cx, cy, Trunk + Bend, cy)
	} else {
		ui.path_line(p, Trunk - Half, mid - Bend)
		ui.path_quad(p, Trunk - Half, mid + Half, Trunk + Bend, mid + Half)
	}
	ui.path_line(p, Tip, mid + Half)
	ui.path_line(p, Tip, mid - Half)
	ui.path_line(p, Trunk + Bend, mid - Half)
	ui.path_quad(p, Trunk + Half, mid - Half, Trunk + Half, mid - Bend)
	ui.path_line(p, Trunk + Half, 0)
	ui.path_close(p)
	ui.canvas_fill(c, p, tree_ink())
}
branch_next :: proc(c: ui.Canvas, w, h: f32) {branch_path(c, h, true)}
branch_end :: proc(c: ui.Canvas, w, h: f32) {branch_path(c, h, false)}

branch :: proc(last: bool, height: f32 = 32) -> ui.Node {
	return ui.canvas(
		{
			ui.aria_hidden(),
			ui.pointer_events(false),
			ui.w(24),
			ui.scale_x(-1) if rtl else nil,
			ui.h(height),
			ui.shrink(0),
			ui.draw(branch_end if last else branch_next),
		},
	)
}

// Use a disclosure rather than a nested button. The caller owns the state
// so expanding a sibling never erases a selection or a running operation.
disclosure :: proc(
	title: string,
	glyph: Glyph,
	open: ui.Bool,
	detail: string = "",
	tone := Role.Secondary_Text,
) -> ui.Node {
	return ui.button(
		{
			ui.aria_label(title),
			ui.expanded(open),
			flip(open),
			ring(),
			ui.p(0),
			ui.h(34),
			ui.w_full(),
			ui.bg(ui.rgba(0)),
			ui.border(0),
			ui.rounded(7),
			ui.hover({ui.bg(wash(.Ink, 12))}),
			ui.row(
				{
					ui.w_full(),
					ui.items(.Center),
					ui.gap(8),
					ui.pe(8),
					icon(glyph, tone, 17),
					with_chevron(txt(title, .Code if glyph == .Terminal else .Label), open),
					space(),
					caption(detail) if detail != "" else nil,
				},
			),
		},
	)
}
tree_row :: proc(last: bool, content: ui.Node, height: f32 = 36) -> ui.Node {
	return ui.row(
		{
			ui.items(.Center),
			ui.w_full(),
			ui.h(height),
			branch(last, height),
			ui.column({ui.grow(1), ui.min_w(0), content}),
		},
	)
}
// A styled 1 pt rectangle snaps differently from a canvas at fractional
// scales. Use the same filled path and origin through the expanded detail.
draw_trunk :: proc(c: ui.Canvas, w, h: f32) {
	p := ui.path()
	defer ui.release_path(p)
	ui.path_move(p, Trunk - Half, 0)
	ui.path_line(p, Trunk - Half, h)
	ui.path_line(p, Trunk + Half, h)
	ui.path_line(p, Trunk + Half, 0)
	ui.path_close(p)
	ui.canvas_fill(c, p, tree_ink())
}

tree_detail :: proc(last: bool, body: ui.Node) -> ui.Node {
	return ui.column(
		{
			ui.w_full(),
			ui.ps(42),
			ui.pb(6),
			ui.canvas({ui.absolute(), ui.inset_start(0), ui.top(0), ui.w(24), ui.scale_x(-1) if rtl else nil, ui.bottom(0), ui.draw(draw_trunk), ui.aria_hidden(), ui.pointer_events(false)}) if !last else nil,
			body,
		},
	)
}
