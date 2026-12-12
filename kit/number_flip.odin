package kit

import "core:fmt"
import ui "libs:zgx"

// Zeron 0.3.30 ds/roll_text.luau. Numbers are end-aligned, so a carry
// through the tens column leaves an unchanged units glyph in place.
Flip_Ms :: 550
Flip_Stagger :: 0.30

Flip_Place :: struct {
	pair:             ui.Int,
	current, next:    u8,
	delay:            ui.Timer,
	width:            ui.F32,
	digit, point, em: f32,
	typ:              Type,
	ink:              Role,
}

Flip_Number :: struct {
	source:         ui.Int,
	format:         proc(_: int) -> string,
	label:          ui.Str,
	plain, rolling: ui.Bool,
	places:         []Flip_Place,
	effect:         ui.Effect,
}

place_at :: proc(s: string, place: int) -> u8 {
	return s[len(s) - 1 - place] if place < len(s) else 0
}

glyph_text :: proc(value: u8) -> string {
	if value == 0 {return ""}
	return fmt.tprintf("%c", value)
}
glyph_width :: proc(p: ^Flip_Place, value: u8) -> f32 {
	if value == 0 {return 0}
	if value == '.' {return p.point}
	return p.digit
}

// The outgoing layer always travels up. A boolean tween reversed the
// direction on every other change, exposing the previous glyph on a carry.
// switch_view takes one integer. The low bytes contain the old and new
// ASCII glyphs, then the type and ink. A matching pair mounts at rest.
pair_key :: proc(from, to: u8, typ: Type, ink: Role) -> int {
	return int(from) | int(to) << 8 | int(typ) << 16 | int(ink) << 24
}
settle_place :: proc(p: ^Flip_Place, still: bool) {
	ui.set(p.width, glyph_width(p, p.next))
	ui.set(p.pair, pair_key(p.next if still else p.current, p.next, p.typ, p.ink))
	p.current = p.next
}
turn_place :: proc(p: ^Flip_Place) {
	p.delay = nil
	settle_place(p, false)
}

update_number :: proc(n: ^Flip_Number) {
	text := n.format(ui.get(n.source))
	ui.set(n.label, text)
	plain := len(text) > len(n.places) || .Reduced_Motion in ui.prefers()
	ui.set(n.plain, plain)
	ui.set(n.rolling, !plain)
	changes := 0
	for &p, i in n.places {
		next := place_at(text, i)
		if p.delay != nil {
			if next == p.next && !plain {continue}
			ui.stop(p.delay)
			p.delay = nil
		}
		p.next = next
		if p.next != p.current {changes += 1}
	}
	// Retarget just the changed columns. Cancel pending carries on a fast
	// reversal so a delayed glyph can never overwrite the new value.
	index := 0
	#reverse for &p in n.places {
		if p.delay != nil || p.current == p.next {continue}
		if plain {
			settle_place(&p, plain)
		} else {
			p.delay = ui.after(
				Flip_Ms * Flip_Stagger * f64(index) / f64(max(changes - 1, 1)),
				turn_place,
				&p,
			)
		}
		index += 1
	}
}

release_number :: proc(data: rawptr) {
	n := (^Flip_Number)(data)
	ui.release_effect(n.effect)
	for p in n.places {if p.delay != nil {ui.stop(p.delay)}}
	delete(n.places)
	free(n)
}

digit_pair :: proc(key: int) -> ui.Node {
	old, next := u8(key & 255), u8((key >> 8) & 255)
	typ, ink := Type((key >> 16) & 255), Role(key >> 24)
	f := type_scale[typ]
	still := old == next
	run := ui.state(still)
	return ui.row(
		{
			ui.h(f.height),
			ui.on_mount(begin_motion, rawptr(run)) if !still else nil,
			flip_layer(old, false, run, typ, ink) if !still && old != 0 else nil,
			flip_layer(next, true, run, typ, ink) if next != 0 else nil,
		},
	)
}
flip_layer :: proc(value: u8, enter: bool, run: ui.Bool, typ: Type, ink: Role) -> ui.Node {
	f := type_scale[typ]
	move := proc(run: ui.Bool, enter: bool, start, end: f32) -> ui.Binding {
		return ui.tween(
			run,
			duration(Flip_Ms),
			"outQuint",
			start if enter else end,
			end if enter else start,
		)
	}
	sign: f32 = 1 if enter else -1
	return ui.row(
		{
			ui.absolute(),
			ui.top(0),
			ui.left(0),
			ui.shrink(0),
			ui.animated(.Opacity, move(run, enter, 0, 1)),
			ui.animated(.Scale, move(run, enter, 0.6, 1)),
			ui.animated(.Y, move(run, enter, sign * 0.35 * f.size, 0)),
			ui.animated(.Rotate, move(run, enter, sign * 2, 0)),
			ui.animated(.Blur, move(run, enter, 0.1 * f.size, 0)),
			styled_text(
				typ,
				{
					ui.tabular(),
					ui.color(color(ink)),
					glyph_text(value),
				},
			),
		},
	)
}

decimal_number :: proc(v: int) -> string {return fmt.tprintf("%d", v)}

// The formatter must return ASCII, one character per column.
// Reserve a column for each possible digit (and sign) in the control's
// range. Unused leading columns collapse. A wider value falls back to
// the whole formatted string so callers can never lose a digit.
number_flip :: proc(
	value: ui.Int,
	places := 3,
	typ := Type.Label,
	ink := Role.Ink,
	format: proc(_: int) -> string = decimal_number,
) -> ui.Node {
	n := new(Flip_Number)
	n.source = value
	n.format = format
	text := format(ui.get(value))
	n.label = ui.state(text)
	n.plain, n.rolling = ui.state(false), ui.state(true)
	n.places = make([]Flip_Place, max(1, places))
	f := type_scale[typ]
	row := make([dynamic]ui.Arg, context.temp_allocator)
	append(
		&row,
		ui.hidden(n.plain),
		ui.dir("ltr"),
		ui.aria_hidden(),
		ui.overflow(.Hidden),
		ui.h(f.height),
	)
	style := ui.Text_Style {
		font           = Mono_Family if f.family == .Mono else Sans_Family,
		size           = f.size,
		weight         = f.weight,
		letter_spacing = f.tracking,
		line_height    = f.height,
		tabular        = true,
	}
	digit, _ := ui.measure_text("0", style)
	point, _ := ui.measure_text(".", style)
	if digit <= 0 {digit = f.size * 0.62}
	if point <= 0 {point = digit}
	#reverse for &p, i in n.places {
		p.typ, p.ink = typ, ink
		p.digit, p.point, p.em = digit, point, f.size
		p.current = place_at(text, i)
		p.next = p.current
		p.width = ui.state_f32(glyph_width(&p, p.current))
		p.pair = ui.state(pair_key(p.current, p.current, typ, ink))
		append(
			&row,
			ui.row(
				{
					ui.animated(.W, ui.tween(p.width, duration(Flip_Ms), "outQuint")),
					ui.h(f.height),
					ui.shrink(0),
					ui.switch_view(p.pair, digit_pair),
				},
			),
		)
	}
	n.effect = ui.effect(update_number, n)
	return ui.row(
		{
			ui.on_cleanup(release_number, n),
			ui.aria_label(n.label),
			ui.aria_role("group"),
			ui.row(row[:]),
			styled_text(
				typ,
				{
					ui.hidden(n.rolling),
					ui.aria_hidden(),
					ui.tabular(),
					ui.color(color(ink)),
					n.label,
				},
			),
		},
	)
}
