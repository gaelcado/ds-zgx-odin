package kit

import ui "libs:zgx"

// Match Zeron's ds/sidebar.luau. At either end keep the last visible
// line sharp. Short lists and elastic overscroll never get a false edge.
fade_depths :: proc(offset, extent, viewport, depth: f32) -> (top, bottom: f32) {
	limit := max(0, extent - viewport)
	y := clamp(offset, 0, limit)
	return min(y, depth), min(limit - y, depth)
}

Edge_Fade :: struct {
	offset:           ui.Scroll,
	extent, viewport: ui.F32,
	depth:            f32,
	resized:          proc(e: ui.Event) -> bool,
}

release_edges :: proc(data: rawptr) {free((^Edge_Fade)(data))}
measure_view :: proc(e: ui.Event, data: rawptr) -> bool {
	f := (^Edge_Fade)(data)
	ui.set(f.viewport, e.height)
	return f.resized(e) if f.resized != nil else false
}
measure_content :: proc(e: ui.Event, data: rawptr) -> bool {
	ui.set((^Edge_Fade)(data).extent, e.height)
	return false
}
edge_fade :: proc(data: rawptr) -> ui.Prop {
	f := (^Edge_Fade)(data)
	top, bottom := fade_depths(ui.get(f.offset), ui.get(f.extent), ui.get(f.viewport), f.depth)
	return ui.fade(top, bottom)
}

// Measure the moving column independently of the fixed scrollbar. The
// native mask follows wheel, keyboard and programmatic scrolling alike.
scroll :: proc(
	args: []ui.Arg,
	edge: f32 = 24,
	offset: ui.Scroll = nil,
	resized: proc(e: ui.Event) -> bool = nil,
) -> ui.Node {
	f := new(Edge_Fade)
	f^ = {
		offset if offset != nil else ui.scroll_state(),
		ui.state_f32(0),
		ui.state_f32(0),
		edge,
		resized,
	}
	view := make([dynamic]ui.Arg, context.temp_allocator)
	children := make([dynamic]ui.Arg, context.temp_allocator)
	append(
		&view,
		ui.offset(f.offset),
		ui.on_resize(measure_view, f),
		ui.on_cleanup(release_edges, f),
		ui.reactive_style(edge_fade, f),
		ui.scroll_padding(edge),
	)
	append(&children, ui.w_full(), ui.shrink(0), ui.on_resize(measure_content, f))
	for arg in args {
		if _, child := arg.(ui.Node); child {append(&children, arg)} else {append(&view, arg)}
	}
	append(&view, ui.column(children[:]))
	return ui.scroll_view(view[:])
}

// Menus and native editors own their scroll offsets. Let zgx trim each
// mask to the actual overflow on its scrolling axis.
overflow_edges :: proc(args: []ui.Arg, depth: f32, horizontal := false) -> []ui.Arg {
	a := make([dynamic]ui.Arg, context.temp_allocator)
	append(
		&a,
		ui.fade_x(depth, depth) if horizontal else ui.fade(depth, depth),
		ui.fade_overflow(),
	)
	append(&a, ..args)
	return a[:]
}
editor_input :: proc(args: []ui.Arg, multiline := false, typ := Type.Body) -> ui.Node {
	styled := face_args(type_scale[typ], args)
	if multiline {return ui.textarea(overflow_edges(styled, 10))}
	return ui.input(overflow_edges(styled, 8, true))
}
