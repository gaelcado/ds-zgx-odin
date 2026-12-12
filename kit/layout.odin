package kit

import ui "libs:zgx"

// Set before mounting the host tree with ui.dir("rtl"). Physical geometry
// (window controls, artwork and code) keeps its original direction.
rtl: bool

hide_below :: proc(width: f32) -> ui.Group {
	return ui.when_container({max_w = width}, {ui.hidden()})
}

// Preserve the reading order when adjacent controls no longer fit.
flow :: proc(children: []ui.Arg, spacing: f32 = 12) -> ui.Node {
	args := make([dynamic]ui.Arg, context.temp_allocator)
	append(&args, ui.w_full(), ui.flex_wrap(), ui.items(.Center), ui.gap(spacing))
	append(&args, ..children)
	return ui.row(args[:])
}

section_heading :: proc(title: string) -> ui.Node {
	return txt(title, .Title, .Ink, true, heading = 2)
}

section :: proc(title: string, content: ui.Node) -> ui.Node {
	return ui.column(
		{ui.w_full(), ui.gap(gap.md), section_heading(title), content},
	)
}

stack :: proc(children: []ui.Arg, spacing: f32 = 24) -> ui.Node {
	args := make([dynamic]ui.Arg, context.temp_allocator)
	append(&args, ui.w_full(), ui.gap(spacing))
	append(&args, ..children)
	return ui.column(args[:])
}

// Keep the last row on the same tracks as the rows above it. The
// width calculation uses the same gutter as the rendered grid.
fitting_columns :: proc(width, cell, gutter: f32, limit: int) -> int {
	return clamp(int((width + gutter) / (cell + gutter)), 1, limit)
}

grid :: proc {
	grid_nodes,
	grid_cells,
}
grid_nodes :: proc(cells: []ui.Node, columns: int, gutter: f32 = 12) -> ui.Node {
	assert(columns > 0)
	rows := make([dynamic]ui.Arg, context.temp_allocator)
	for start := 0; start < len(cells); start += columns {
		row := make([dynamic]ui.Arg, context.temp_allocator)
		append(&row, ui.w_full(), ui.gap(gutter))
		for i in start ..< start + columns {
			cell := cells[i] if i < len(cells) else ui.Node(0)
			append(&row, ui.column({ui.basis(0), ui.min_w(0), ui.grow(1), cell}))
		}
		append(&rows, ui.row(row[:]))
	}
	return stack(rows[:], gutter)
}

grid_cells :: proc(
	count, columns: int,
	cell: proc(n: int) -> ui.Node,
	gutter: f32 = 12,
) -> ui.Node {
	cells := make([]ui.Node, count, context.temp_allocator)
	for &node, i in cells {node = cell(i)}
	return grid_nodes(cells, columns, gutter)
}

// Page widths and gutters follow the available canvas, including split panes.
Page_Width :: enum {
	Reading,
	Wide,
	Gallery,
}
page_width := [Page_Width]f32 {
	.Reading = 738,
	.Wide    = 960,
	.Gallery = 1280,
}
Narrow_Page :: 640
Min_Copy :: 180

// From 608 to 640 pt the column holds at 576. Each new pair of points
// buys one point of gutter on each side before the column grows again.
// This keeps pane layouts from folding twice as the window widens.
Column_Threshold :: 560
Page_Gutter :: 32
Gutter_Hold :: Narrow_Page - 2 * Page_Gutter

page_frame :: proc(content: ui.Node, width: Page_Width = .Reading, dock := false) -> ui.Node {
	return ui.column(
		{
			ui.w_full(),
			ui.items(.Center),
			ui.shrink(0),
			ui.px(Page_Gutter),
			ui.when_container({max_w = Narrow_Page}, {ui.px(gap.lg)}),
			ui.pt(gap.sm if dock else gap.xl),
			ui.when_container({max_h = 435}, {ui.pt(gap.sm)}),
			ui.pb(f32(22) if dock else 40),
			ui.when_container({max_w = Narrow_Page}, {ui.pb(10)}) if dock else nil,
			ui.column(
				{
					ui.w_full(),
					ui.max_w(page_width[width]),
					ui.when_container({max_w = Narrow_Page}, {ui.max_w(Gutter_Hold)}),
					ui.container(),
					content,
				},
			),
		},
	)
}

page_header :: proc(title: string, description := "", actions: ui.Node = 0) -> ui.Node {
	heading := txt(title, .Heading, .Ink, true, heading = 1)
	if actions == 0 && description == "" {return heading}
	return stack(
		{
			flow({ui.justify(.Between), heading, actions}, gap.sm) if actions != 0 else heading,
			prose(description, .Body, .Secondary_Text) if description != "" else nil,
		},
		gap.xs,
	)
}

// The rule sits behind the underline, with no second stroke below it.
// The tab row can wrap independently of the page title and its actions.
tab_strip :: proc(tabs: ui.Node) -> ui.Node {
	return ui.column(
		{
			ui.w_full(),
			ui.row(
				{
					ui.absolute(),
					ui.bottom(0),
					ui.w_full(),
					ui.h(Hairline),
					ui.bg(color(.Stroke)),
					ui.pointer_events(false),
				},
			),
			tabs,
		},
	)
}

page :: proc(
	title, description: string,
	content: ui.Node,
	actions: ui.Node = 0,
	tabs: ui.Node = 0,
) -> ui.Node {
	header := page_header(title, description, actions)
	if tabs == 0 {return stack({header, content})}
	return stack({stack({header, tab_strip(tabs)}, gap.md), content}, gap.lg)
}

// Give related sections one shared start for their examples. At narrow
// widths the heading takes its own row and the example keeps the full
// measure. The content is a container so its children reflow locally.
annotated :: proc(title: string, content: ui.Node, hint := "") -> ui.Node {
	return ui.row(
		{
			ui.w_full(),
			ui.flex_wrap(),
			ui.items(.Start),
			ui.gap_x(gap.xl),
			ui.gap_y(gap.sm),
			ui.column(
				{
					ui.w(Min_Copy),
					ui.shrink(0),
					ui.when_container({max_w = Column_Threshold}, {ui.w_full()}),
					ui.gap(gap.xs),
					section_heading(title),
					txt(hint, .Detail, .Muted, true, true) if hint != "" else nil,
				},
			),
			ui.column({ui.basis(0), ui.grow(1), ui.min_w(1), ui.container(), content}),
		},
	)
}

// A control keeps its natural size until it needs a line of its own.
// The minimum belongs to the copy, not to the window or the page.
setting :: proc(name, hint: string, control: ui.Node, selectable := true) -> ui.Node {
	return ui.row(
		{
			ui.w_full(),
			ui.flex_wrap(),
			ui.items(.Center),
			ui.gap_x(gap.lg),
			ui.gap_y(gap.sm),
			ui.column(
				{
					ui.basis(0),
					ui.grow(1),
					ui.min_w(Min_Copy),
					ui.max_w(ui.pct(100)),
					ui.gap(gap.xs),
					txt(name, .Label, .Ink, true),
					txt(hint, .Detail, .Muted, true, selectable) if hint != "" else nil,
				},
			),
			ui.row({ui.shrink(0), ui.max_w(ui.pct(100)), ui.items(.Center), control}),
		},
	)
}
