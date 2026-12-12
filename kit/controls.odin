package kit

import "core:fmt"
import ui "libs:zgx"

// A selection model can drive a menu, a horizontal group and a content view.
// Initialise once per model. The host owns the storage for all its options.
Choice :: struct {
	value:  ui.Int,
	open:   ui.Bool,
	label:  ui.Str,
	items:  []Option,
	menu:   Menu_Position,
	marker: ui.Ref,
	anchor: ui.Ref,
	change: proc(index: int),
	mount:  u64,
}
Option :: struct {
	name:       string,
	harness_id: string,
	model:      ^Choice,
	index:      int,
	selected:   ui.Bool,
	target:     ui.Ref,
}

init_choice :: proc(c: ^Choice, items: []Option, start := 0, change: proc(index: int) = nil) {
	assert(start >= 0 && start < len(items))
	c^ = {
		ui.state(start),
		ui.state(false),
		ui.state(items[start].name),
		items,
		{},
		ui.ref(),
		ui.ref(),
		change,
		0,
	}
	init_menu(&c.menu, c.open)
	_ = ui.effect(proc(model: ^Choice) {
			if ui.get(model.open) {ui.after(0, focus_selection, model)}
		}, c)
	for &item, i in items {
		item.model, item.index = c, i
		item.target = ui.ref()
		item.selected = ui.computed(
			proc(p: ^Option) -> bool {return ui.get(p.model.value) == p.index},
			&item,
		)
	}
}

// Synchronize a controlled choice after a shortcut or host update.
sync_choice :: proc(o: ^Option) {
	ui.set(o.model.value, o.index)
	ui.set(o.model.label, o.name)
	ui.set(o.model.open, false)
}

choose :: proc(o: ^Option) {
	changed := ui.peek(o.model.value) != o.index
	sync_choice(o)
	if changed && o.model.change != nil {o.model.change(o.index)}
}

move_choice :: proc(e: ui.Event, data: rawptr) -> bool {
	current := (^Option)(data)
	options := current.model.items
	key := e.key
	if rtl {
		if key == "ArrowRight" {key = "ArrowLeft"} else if key == "ArrowLeft" {key = "ArrowRight"}
	}
	next := current.index
	switch key {
	case "Enter", " ", "Space":
		choose(current)
		return true
	case "ArrowRight", "ArrowDown":
		next = (next + 1) % len(options)
	case "ArrowLeft", "ArrowUp":
		next = (next + len(options) - 1) % len(options)
	case "Home":
		next = 0
	case "End":
		next = len(options) - 1
	case:
		return false
	}
	ui.focus(options[next].target)
	choose(&options[next])
	return true
}

// A single marker follows the chosen control. The layout engine owns its
// geometry, including unequal labels, wrapping, zoom and reversed order.
// Keep the shared layout ID stable only inside this mounted group.
// On a new shell the old marker belongs to a different coordinate space.
choice_context :: proc(c: ^Choice) -> ui.Prop {
	c.mount += 1
	return ui.provide("zeron.choice", c)
}
underline :: proc() -> ui.Node {return ui.component(build_underline)}
build_underline :: proc(_: rawptr) -> ui.Node {return choice_marker(false)}
thumb :: proc() -> ui.Node {return ui.component(build_thumb)}
build_thumb :: proc(_: rawptr) -> ui.Node {return choice_marker(true)}

choice_marker :: proc(filled: bool) -> ui.Node {
	data, found := ui.use_context("zeron.choice")
	assert(found)
	c := (^Choice)(data)
	return ui.row(
		{
			ui.ref(c.marker),
			ui.aria_hidden(),
			ui.pointer_events(false),
			ui.absolute(),
			ui.bottom(0),
			ui.inset_start(0),
			ui.w_full(),
			ui.h_full() if filled else ui.h(2),
			ui.rounded(radius.control if filled else 1),
			ui.bg(segment_fill() if filled else color(.Ink)),
			// A short mark moves with the thumb. Reserve the perimeter for focus.
			ui.justify(.Center) if filled else nil,
			ui.items(.End) if filled else nil,
			ui.pb(1) if filled else nil,
			ui.row({
				ui.w(12), ui.h(1.5), ui.rounded(1), ui.bg(segment_mark()),
			}) if filled else nil,
			ui.layout_id(fmt.tprintf("choice-%p-%d", c, c.mount)) if .Reduced_Motion not_in ui.prefers() else nil,
			ui.layout_duration(Normal),
			ui.layout_ease(Ease),
		},
	)
}

// Keep both text colors readable as the thumb passes underneath a label.
segment_track :: proc() -> Color {
	if current_material() == .Solid {
		return mix(color(.Canvas), color(.Ink), 0.055 if t.mode == .Dark else 0.10)
	}
	clear := current_material() == .Clear
	return alpha(ui.rgb(0), 36 if clear else 44) if t.mode == .Dark else wash(.Ink, 22 if clear else 23)
}

segment_fill :: proc() -> Color {
	if current_material() == .Solid {
		return mix(color(.Canvas), color(.Ink), 0.17) if t.mode == .Dark else color(.Panel)
	}
	clear := current_material() == .Clear
	return wash(.Ink, 29 if clear else 32) if t.mode == .Dark else light(161 if clear else 172)
}

segment_mark :: proc() -> Color {
	if t.more_contrast {return color(.Ink)}
	return wash(.Ink, material_inks[t.mode][t.material].mark)
}

tabs :: proc(c: ^Choice, name: string, counts: []ui.Int = nil) -> ui.Node {
	assert(len(counts) == 0 || len(counts) == len(c.items))
	return choices(c, name, true, counts)
}
segments :: proc(c: ^Choice, name: string) -> ui.Node {return choices(c, name, false)}

choices :: proc(c: ^Choice, name: string, navigation: bool, counts: []ui.Int = nil) -> ui.Node {
	args := make([dynamic]ui.Arg, context.temp_allocator)
	append(
		&args,
		choice_context(c),
		ui.focus_group(.Both),
		ui.aria_role("tablist" if navigation else "radiogroup"),
		ui.flex_wrap(),
		ui.aria_label(name),
		ui.items(.Center),
		ui.max_w(ui.pct(100)),
		ui.gap_x(gap.xl if navigation else 2),
		ui.gap_y(2),
	)
	if navigation {
		append(&args, ui.when_container({max_w = Column_Threshold}, {ui.gap_x(gap.md)}))
	} else {
		append(
			&args,
			ui.rounded(radius.control + 3),
			ui.bg(segment_track()),
			ui.p(3),
		)
	}
	for &item, i in c.items {
		label := styled_text(
			.Label,
			{
				ui.wrap(),
				ui.animated(
					.Color,
					ui.tween(item.selected, duration(Fast), Ease, color(.Muted), color(.Ink)),
				),
				item.name,
			},
		)
		if len(counts) != 0 {
			label = ui.row(
				{ui.items(.Center), ui.gap(gap.xs), label, number_flip(counts[i], 2, .Detail, .Muted)},
			)
		}
		append(
			&args,
			motion_button(
				{
					ui.ref(item.target),
					ui.on_key(move_choice, &item),
					ui.aria_label(item.name),
					ui.aria_role("tab" if navigation else "radio"),
					ui.selected(item.selected) if navigation else ui.checked(item.selected),
					ui.on_click(choose, &item),
					ui.p(0),
					ui.px(f32(0) if navigation else 10),
					ui.min_h(t.control + gap.xs if navigation else max(f32(24), t.control - 5)),
					ui.rounded(radius.small if navigation else radius.control),
					ui.border(0),
					ui.bg(ui.rgba(0)),
					ui.hover({ui.bg(color(.Tint))}),
					ui.active({ui.bg(color(.Tint))}),
					ring(.Default if navigation else .Flush),
					ui.show(item.selected, underline) if navigation else ui.show(item.selected, thumb),
					label,
				},
				static = true,
			),
		)
	}
	return ui.row(args[:])
}

// The system can flip a menu when there is too little space. Read its
// laid-out popup after opening, before the entering glyph is visible.
Menu_Position :: struct {
	trigger, popup: ui.Ref,
	open, above:    ui.Bool,
}

init_menu :: proc(m: ^Menu_Position, open: ui.Bool) {
	m^ = {ui.ref(), ui.ref(), open, ui.state(false)}
	_ = ui.effect(proc(pos: ^Menu_Position) {
			if !ui.get(pos.open) {return}
			w, h := ui.window_size()
			_ = ui.get(w)
			_ = ui.get(h)
			_ = ui.get(ui.window_zoom())
			ui.after(16, measure_menu, pos)
		}, m)
}

measure_menu :: proc(m: ^Menu_Position) {
	if ui.peek(m.open) {ui.set(m.above, menu_above(m))}
}

menu_above :: proc(m: ^Menu_Position) -> bool {
	a, has_trigger := ui.bounds(m.trigger)
	b, has_panel := ui.bounds(m.popup)
	return has_trigger && has_panel && b[1] < a[1]
}

// Metadata and flexible space belong outside the label and its marker.
with_chevron :: proc(
	label: ui.Node,
	open: ui.Bool = nil,
	menu: ^Menu_Position = nil,
	size: f32 = 14,
	angle: ui.Num = nil,
) -> ui.Node {
	marker := icon(.Right, .Muted, size)
	if angle != nil {
		marker = ui.row({ui.shrink(0), ui.pointer_events(false), ui.rotate(angle), marker})
	} else if open != nil {
		marker = ui.row(
			{
				ui.shrink(0),
				ui.pointer_events(false),
				ui.animated(.Rotate, ui.tween(open, duration(Normal), Ease, f32(0), f32(90))),
				marker,
			},
		)
		if menu != nil {
			marker = ui.row({ui.reactive_style(proc(p: rawptr) -> ui.Prop {
							return ui.scale_y(f32(-1) if ui.get((^Menu_Position)(p).above) else 1)
						}, menu), marker})
		}
	}
	return ui.row(
		{
			ui.ref(menu.trigger) if menu != nil else nil,
			ui.items(.Center),
			ui.gap(3),
			label,
			marker,
		},
	)
}

focus_selection :: proc(c: ^Choice) {
	if !ui.peek(c.open) {return}
	row := c.items[ui.peek(c.value)].target
	if ui.focus(row) {ui.scroll_into_view(row, .Nearest)}
}
open_dropdown :: proc(e: ui.Event, data: rawptr) -> bool {
	open := ui.Bool(data)
	switch e.key {
	case "ArrowDown", "ArrowUp":
		ui.set(open, true)
	case "Enter", " ", "Space":
		ui.toggle(open)
	case:
		return false
	}
	return true
}

dropdown :: proc(
	c: ^Choice,
	name: string,
	glyph := Glyph.Spark,
	custom: ui.Node = 0,
	above := false,
) -> ui.Node {
	items := make([dynamic]ui.Arg, context.temp_allocator)
	append(
		&items,
		ui.placement(.Top if above else .Bottom, .End, 7),
		ui.max_h(f32(282) if !t.compact else 250),
	)
	append(&items, ui.ref(c.menu.popup))
	for &o in c.items {
		lead := mark(o.harness_id, 19) if o.harness_id != "" else ui.Node(0)
		append(
			&items,
			menu_row(o.name, ui.on_click(choose, &o), ui.ref(o.target), lead, o.selected),
		)
	}

	anchor := motion_button(
		{
			ui.aria_label(name),
			ui.ref(c.anchor),
			ui.description(c.label),
			ui.on_key(open_dropdown, rawptr(c.open)),
			flip(c.open),
			ui.expanded(c.open),
			ui.h(t.control - 2),
			ui.px(10),
			ui.rounded(9),
			ui.border(0),
			ui.bg(secondary_fill()),
			ui.hover({ui.bg(secondary_hover())}),
			ui.active({ui.bg(secondary_hover())}),
			ring(.Flush),
			ui.row(
				{
					ui.items(.Center),
					ui.gap(8),
					custom if custom != 0 else icon(glyph, .Secondary_Text, 16),
					with_chevron(
						styled_text(
							.Label,
							{
								ui.color(color(.Ink)),
								ui.truncate(),
								c.label,
							},
						),
						c.open,
						&c.menu,
					),
				},
			),
		},
	)
	return menu(c.open, anchor, items[:], 220 if c.items[0].harness_id != "" else 184)
}

check :: proc(label: string, on: ui.Bool) -> ui.Node {
	return ui.button(
		{
			ui.aria_label(label),
			ui.aria_role("checkbox"),
			ui.checked(on),
			flip(on),
			ui.px(6),
			ui.min_h(t.control),
			ui.bg(ui.rgba(0)),
			ui.border(0),
			ui.rounded(9),
			ring(),
			ui.hover({ui.bg(wash(.Ink, 12))}),
			ui.row(
				{
					ui.gap(9),
					ui.items(.Center),
					ui.row(
						{
							ui.w(18),
							ui.shrink(0),
							ui.h(18),
							ui.rounded(6),
							ui.items(.Center),
							ui.justify(.Center),
							ui.animated(
								.Bg,
								ui.tween(
									on,
									duration(Fast),
									Ease,
									control_well(),
									color(.Control),
								),
							),
							ui.border(f32(1) if t.more_contrast else Hairline),
							ui.animated(
								.Border_Color,
								ui.tween(on, duration(Fast), Ease, color(.Control_Edge), color(.Control)),
							),
							icon_pose(on, true, icon(.Check, .On_Control, 15)),
						},
					),
					txt(label, .Label, .Ink, true),
				},
			),
		},
	)
}
Counter :: struct {
	value:                  ui.Int,
	low, high:              int,
	at_low, at_high:        ui.Bool,
	target, previous, next: ui.Ref,
	number:                 ui.Num,
}

init_counter :: proc(c: ^Counter, low, high, start: int) {
	assert(start >= low && start <= high)
	c.low, c.high, c.value = low, high, ui.state(start)
	c.target, c.previous, c.next = ui.ref(), ui.ref(), ui.ref()
	c.number = ui.computed(proc(s: ^Counter) -> f64 {return f64(ui.get(s.value))}, c)
	c.at_low = ui.computed(proc(s: ^Counter) -> bool {return ui.get(s.value) == s.low}, c)
	c.at_high = ui.computed(proc(s: ^Counter) -> bool {return ui.get(s.value) == s.high}, c)
}

set_count :: proc(c: ^Counter, value: f64) {
	ui.set(c.value, clamp(int(value), c.low, c.high))
}

// ZGX's adjust callback takes only a number. The host supplies the
// destination so assistive adjustments and keyboard changes share it.
stepper :: proc(s: ^Counter, name: string, adjust: proc(v: f64)) -> ui.Node {
	return ui.row(
		{
			ui.aria_label(name),
			ui.aria_role("spinbutton"),
			ui.ref(s.target),
			ui.focusable(),
			ring(),
			ui.numeric(s.number),
			ui.value_min(f64(s.low)),
			ui.value_max(f64(s.high)),
			ui.step(1),
			ui.adjust(adjust),
			ui.adjust_keys(),
			ui.items(.Center),
			ui.gap(2),
			ui.p(3),
			ui.bg(surface(.Inset)),
			ui.rounded(radius.control + 3),
			ui.border(Hairline),
			ui.border_color(color(.Edge)),
			step_action(
				.Minus,
				fmt.tprintf("Decrease %s", name),
				ui.on_click(
					proc(c: ^Counter) {ui.set(c.value, max(c.low, ui.get(c.value) - 1))},
					s,
				),
				s.at_low,
			),
			ui.row(
				{
					ui.w(46),
					ui.justify(.Center),
					number_flip(
						s.value,
						max(len(fmt.tprintf("%d", s.low)), len(fmt.tprintf("%d", s.high))),
					),
				},
			),
			step_action(
				.Plus,
				fmt.tprintf("Increase %s", name),
				ui.on_click(
					proc(c: ^Counter) {ui.set(c.value, min(c.high, ui.get(c.value) + 1))},
					s,
				),
				s.at_high,
			),
		},
	)
}

step_action :: proc(
	g: Glyph,
	s: string,
	click: ui.Arg,
	off: ui.Bool,
	target: ui.Ref = nil,
) -> ui.Node {
	button := motion_button(
		{
			ui.aria_label(s),
			ui.tooltip(s) if target == nil else nil,
			ui.ref(target) if target != nil else ui.focusable(false),
			ui.focus_on_press(false) if target == nil else nil,
			ui.disabled(off),
			ui.animated(.Opacity, ui.tween(off, duration(Fast), Ease, f32(1), f32(0.35))),
			ui.h(max(f32(24), t.control - 5)),
			ui.w(max(f32(24), t.control - 5)),
			ui.border(0),
			ui.p(0),
			ui.rounded(radius.control),
			ui.bg(color(.Panel)),
			ui.hover({ui.bg(color(.Hover))}),
			ring(),
			click,
			ui.items(.Center),
			ui.justify(.Center),
			icon(g, .Ink, 15),
		},
	)
	if target == nil {return button}
	return action_hint(s, button)
}

// The native slider owns accessibility, input, dragging and arrow keys.
// Its display layer follows the same value without remounting during drags.
Range :: struct {
	value:   ui.F32,
	focused: ui.Bool,
	target:  ui.Ref,
}

new_range :: proc(v: f32) -> Range {
	return {ui.state_f32(clamp(v, 0, 1)), ui.state(false), ui.ref()}
}

range_width :: proc(p: rawptr) -> ui.Prop {
	return ui.w(ui.pct(100 * clamp(ui.get(ui.F32(p)), 0, 1)))
}

range_left :: proc(p: rawptr) -> ui.Prop {
	return ui.inset_start(ui.pct(100 * clamp(ui.get(ui.F32(p)), 0, 1)))
}

range_focus :: proc(_: ui.Event, p: rawptr) -> bool {
	ui.set(ui.Bool(p), true)
	return false
}

range_blur :: proc(_: ui.Event, p: rawptr) -> bool {
	ui.set(ui.Bool(p), false)
	return false
}

bar :: proc(v: ui.F32, h: f32) -> ui.Node {
	return ui.row(
		{
			ui.w_full(),
			ui.h(h),
			ui.rounded(h),
			ui.bg(surface_edge()),
			ui.row(
				{
					ui.h_full(),
					ui.rounded(h),
					ui.reactive_style(range_width, rawptr(v)),
					ui.gradient(90, {0, color(.Control)}, {1, color(.Secondary_Text)}),
				},
			),
		},
	)
}

meter :: proc(v: ui.F32, name: string) -> ui.Node {
	return ui.column(
		{
			ui.w_full(),
			ui.h(6),
			bar(v, 6),
			ui.progress(
				{ui.absolute(), ui.w_full(), ui.h(6), ui.opacity(0), ui.label(name), ui.value(v)},
			),
		},
	)
}

slider :: proc(s: ^Range, name: string, w: f32 = 194, step: f64 = 0.05) -> ui.Node {
	return ui.row(
		{
			ui.w(w),
			ui.h(34),
			ui.items(.Center),
			ui.rounded(radius.panel),
			ui.max_w(ui.pct(100)),
			ui.px(12),
			ui.outline(t.focus_width),
			ui.outline_offset(Focus_Gap),
			animated_ring_color(s.focused),
			ui.row(
				{
					ui.grow(1),
					ui.h(6),
					ui.items(.Center),
					ui.pointer_events(false),
					bar(s.value, 6),
					ui.row(
						{
							ui.absolute(),
							ui.reactive_style(range_left, rawptr(s.value)),
							ui.ms(-9),
							ui.top(-6),
							ui.w(18),
							ui.h(18),
							ui.rounded(9),
							ui.bg(color(.Control)),
							ui.border(Hairline),
							ui.border_color(color(.On_Control)),
							ui.shadow({y = 1, blur = 4, color = ui.rgba(0x00000050)}),
						},
					),
				},
			),
			ui.slider(
				{
					ui.absolute(),
					ui.left(0),
					ui.top(0),
					ui.w_full(),
					ui.h_full(),
					ui.ref(s.target),
					ui.label(name),
					ui.value(s.value),
					ui.step(step),
					ui.opacity(0.001),
					ui.on_focus(range_focus, rawptr(s.focused)),
					ui.on_blur(range_blur, rawptr(s.focused)),
				},
			),
		},
	)
}
