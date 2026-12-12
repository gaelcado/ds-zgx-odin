package kit

import ui "libs:zgx"

// A press interrupted by dragging off the control must also release.
// Keep input and focus semantics on the button, including its whole hit area.
press_event :: proc(e: ui.Event, data: rawptr) -> bool {
	if e.kind != .Hover || .On not_in e.held {ui.set(ui.Bool(data), e.kind == .Press)}
	return false
}
motion_button :: proc(args: []ui.Arg, static := false) -> ui.Node {
	if static || .Reduced_Motion in ui.prefers() {return ui.button(args)}
	down := ui.state(false)
	a := make([dynamic]ui.Arg, context.temp_allocator)
	append(&a, ..args)
	append(
		&a,
		ui.on_press(press_event, rawptr(down)),
		ui.on_release(press_event, rawptr(down)),
		ui.on_hover(press_event, rawptr(down)),
		ui.animated(.Scale, ui.spring(down, 610, 38, f32(1), f32(0.96))),
	)
	return ui.button(a[:])
}

begin_motion :: proc(_: ui.Event, data: rawptr) -> bool {
	ui.set(ui.Bool(data), true)
	return false
}

// Measure inside a non-shrinking column so nested changes and wrapping
// update the destination while a disclosure is in flight.
Fold :: struct {
	open, mounted: ui.Bool,
	height:        ui.F32,
	progress:      ui.Num,
	run:           ui.Spring_Run,
	watch:         ui.Effect,
	remove:        ui.Timer,
}
fold_measure :: proc(e: ui.Event, data: rawptr) -> bool {
	ui.set((^Fold)(data).height, e.height)
	return false
}
fold_finish :: proc(f: ^Fold) {
	f.remove = nil
	if !ui.peek(f.open) {ui.set(f.mounted, false)}
}
fold_update :: proc(f: ^Fold) {
	open := ui.get(f.open)
	if f.run == nil && ui.peek(f.mounted) == open {return}
	if f.remove != nil {ui.stop(f.remove); f.remove = nil}
	v := 0.0
	if f.run != nil {v = ui.spring_stop(f.run)}
	if open {ui.set(f.mounted, true)} else {f.remove = ui.after(240, fold_finish, f)}
	f.run = ui.spring_to(
		f.progress,
		1 if open else 0,
		{stiffness = 800, damping = 52, velocity = v, most = 215},
	)
}
fold_release :: proc(data: rawptr) {
	f := (^Fold)(data)
	ui.release_effect(f.watch)
	if f.run != nil {ui.spring_stop(f.run)}
	if f.remove != nil {ui.stop(f.remove)}
	free(f)
}
fold_height :: proc(data: rawptr) -> ui.Prop {
	f := (^Fold)(data)
	// Animate the fraction. An open parent tracks its nested children
	// at their current height without restarting a second animation.
	return ui.h(ui.get(f.height) * clamp(f32(ui.get(f.progress)), 0, 1))
}
fold :: proc(open: ui.Bool, build: proc() -> ui.Node) -> ui.Node {
	if .Reduced_Motion in ui.prefers() {return ui.show(open, build)}
	f := new(Fold)
	f.open, f.mounted, f.height = open, ui.state(ui.get(open)), ui.state_f32(0)
	f.progress = ui.state(f64(1) if ui.get(open) else 0)
	f.watch = ui.effect(fold_update, f)
	// ZGX uses the same style slot for reactive layout and animation.
	// Keep the fade on the child so the outer height continues to update.
	return ui.column(
		{
			ui.w_full(),
			ui.shrink(0),
			ui.overflow(.Hidden),
			ui.on_cleanup(fold_release, f),
			ui.pointer_events(open),
			ui.reactive_style(fold_height, f),
			ui.column(
				{
					ui.animated(.Opacity, ui.tween(open, Fast, Ease, f32(0), f32(1))),
					ui.shrink(0),
					ui.w_full(),
					ui.on_resize(fold_measure, f),
					ui.show(f.mounted, build),
				},
			),
		},
	)
}
