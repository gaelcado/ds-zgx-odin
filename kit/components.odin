package kit

import ui "libs:zgx"

txt :: proc(
	s: string,
	typ := Type.Body,
	ink := Role.Ink,
	wrap: Maybe(bool) = nil,
	selectable := false,
	heading := 0,
) -> ui.Node {
	multiline := wrap.(bool) or_else (typ == .Body || typ == .Reading || typ == .Detail)
	return styled_text(
		typ,
		{
			ui.heading(heading) if heading > 0 else nil,
			ui.color(color(ink)),
			ui.wrap() if multiline else ui.truncate(),
			ui.selectable() if selectable else nil,
			s,
		},
	)
}

// A rich node can shrink to its longest shaped line. Give each kind of
// paragraph the same column so the next line has the full measure.
reading_column :: proc(content: ui.Node) -> ui.Node {
	return ui.column({ui.w_full(), ui.max_w(Measure), content})
}

prose :: proc(s: string, typ := Type.Reading, ink := Role.Ink) -> ui.Node {
	return reading_column(txt(s, typ, ink, true, true))
}

caption :: proc(s: string) -> ui.Node {return txt(s, .Detail, .Muted, false)}
line :: proc() -> ui.Node {return ui.row({ui.w_full(), ui.h(1), ui.bg(color(.Edge))})}
space :: proc() -> ui.Node {return ui.row({ui.grow(1)})}

Hairline :: 0.5
Focus_Gap :: 1

Ring_Style :: enum {
	Default,
	Flush,
	Rail,
	Menu_Item,
}

// Keep the original ring(menu_item = true) call available to kit clients.
ring :: proc{standard_ring, styled_ring}
standard_ring :: proc(menu_item := false) -> ui.Group {
	return styled_ring(.Menu_Item if menu_item else .Default)
}

// A glass control keeps focus flush with its fill. A menu item at the
// scroll clip draws its ring entirely inside the hit area.
styled_ring :: proc(style: Ring_Style) -> ui.Group {
	offset: f32 = Focus_Gap
	if style == .Flush {offset = 0}
	if style == .Menu_Item {offset = -t.focus_width}
	return ui.focus_style(
		{
			ui.outline(t.focus_width),
			ui.outline_color(color(.Rail_Focus if style == .Rail else .Focus_Ring)),
			ui.outline_offset(offset),
			ui.border(0) if style == .Menu_Item else nil,
			ui.bg(color(.Tint)) if style == .Menu_Item else nil,
		},
	)
}

// A compound control draws the same ring around its outer surface while
// the native input inside it owns keyboard focus.
animated_ring_color :: proc(active: ui.Bool) -> ui.Prop {
	return ui.animated(
		.Outline_Color,
		ui.tween(active, duration(Fast), Ease, wash(.Focus_Ring, 0), color(.Focus_Ring)),
	)
}

paper :: proc(kids: []ui.Arg, pad: f32 = 20, gap: f32 = 16, corner: f32 = 16) -> ui.Node {
	args := make([dynamic]ui.Arg, context.temp_allocator)
	append(
		&args,
		ui.w_full(),
		ui.bg(paper_fill()),
		elevation(),
		ui.rounded(corner),
		ui.container(),
		ui.p(pad),
		ui.gap(gap),
	)
	append(&args, ..kids)
	return ui.column(args[:])
}
Variant :: enum {
	Primary,
	Secondary,
	Quiet,
	Destructive,
	Glass,
}

secondary_fill :: proc() -> Color {return wash(.Ink, 24 if t.mode == .Dark else 18)}
secondary_hover :: proc() -> Color {return wash(.Ink, 34)}

btn :: proc(
	s: string,
	click: ui.Arg,
	variant := Variant.Primary,
	off := false,
	leading: Maybe(Glyph) = nil,
	static := false,
) -> ui.Node {
	return button_view(s, click, variant, off, leading, static, motion_button)
}

// Illustrations use the control's exact surface and content. They must
// never introduce a second button or Tab stop inside a clickable preview.
button_face :: proc(
	s: string,
	variant := Variant.Primary,
	leading: Maybe(Glyph) = nil,
) -> ui.Node {
	return button_view(
		s,
		nil,
		variant,
		false,
		leading,
		true,
		proc(args: []ui.Arg, _: bool) -> ui.Node {
			return ui.row(args)
		},
	)
}

@(private)
button_view :: proc(
	s: string,
	click: ui.Arg,
	variant: Variant,
	off: bool,
	leading: Maybe(Glyph),
	static: bool,
	build: proc(args: []ui.Arg, static: bool) -> ui.Node,
) -> ui.Node {
	fill, ink := color(.Primary), Role.On_Primary
	over := light(255) if t.mode == .Dark else ui.rgb(0x2d2d31)
	#partial switch variant {
	case .Glass:
		ink = .Ink
	case .Secondary:
		fill, ink, over = secondary_fill(), .Ink, secondary_hover()
	case .Quiet:
		fill, ink, over = ui.rgba(0), .Muted, color(.Hover)
	case .Destructive:
		fill, over, ink = wash(.Danger, 23), wash(.Danger, 38), .Danger
	}
	content := txt(s, .Label, ink, true)
	g, has_icon := leading.?
	if has_icon {content = ui.row({ui.gap(7), ui.items(.Center), icon(g, ink, 16), content})}
	if variant == .Glass {
		return ui.column(
			{
				ui.rounded(24),
				ui.opacity(0.5 if off else 1),
				depth(),
				ui.component(glass_layer),
				build(
					{
						ui.aria_label(s),
						ui.min_h(t.control + 6),
						ui.ps(f32(20) if has_icon else 22),
						ui.pe(22),
						ui.rounded(24),
						ui.bg(wash(.Panel, 142 if t.mode == .Dark else 197)),
						ui.border(0),
						ring(),
						ui.hover({ui.bg(wash(.Panel, 215))}),
						ui.active({ui.bg(wash(.Panel, 240))}),
						ui.disabled(off),
						click,
						ui.items(.Center),
						ui.justify(.Center),
						content,
					},
					static || off,
				),
			},
		)
	}
	raised := variant == .Primary && !off

	return build(
		{
			ui.aria_label(s),
			ui.min_h(t.control),
			ui.py(4),
			ui.ps(f32(11) if has_icon else 13),
			ui.pe(13),
			ui.rounded(radius.control),
			ui.bg(fill),
			ui.shadow(
				{
					y = 1,
					blur = 3,
					spread = -1,
					color = ui.rgba(0x00000035) if raised else ui.rgba(0),
				},
			),
			ui.border(0),
			ui.items(.Center),
			ui.justify(.Center),
			ui.hover({ui.bg(fill if off else over)}),
			ui.active({ui.bg(over)}),
			ring(.Flush if variant == .Secondary || variant == .Destructive else .Default),
			ui.disabled(off),
			ui.opacity(0.46 if off else 1),
			click,
			content,
		},
		static || off,
	)
}

action :: proc(
	id: Glyph,
	hint: string,
	click: ui.Arg,
	primary := false,
	static := false,
	target: ui.Ref = nil,
) -> ui.Node {
	button := motion_button(
		{
			ui.aria_label(hint),
			ui.ref(target) if target != nil else nil,
			ui.tooltip(hint) if target == nil else nil,
			ui.tooltip_placement(.Bottom, .Center, 8) if target == nil else nil,
			ui.w(t.control),
			ui.shrink(0),
			ui.h(t.control),
			ui.p(0),
			ui.rounded(20),
			ui.items(.Center),
			ui.justify(.Center),
			ui.border(0),
			ui.bg(color(.Primary) if primary else ui.rgba(0)),
			ui.hover({ui.bg(wash(.Primary, 220) if primary else color(.Hover))}),
			ui.active({ui.bg(wash(.Primary, 210) if primary else color(.Tint))}),
			ring(),
			click,
			icon(id, .On_Primary if primary else .Muted, 17),
		},
		static,
	)
	if target == nil {return button}
	return action_hint(hint, button)
}

// ZGX uses its own ref for tooltip placement. Keep that ref on the
// wrapper so the focus target still points at the button.
action_hint :: proc(hint: string, button: ui.Node) -> ui.Node {
	return ui.row(
		{ui.shrink(0), ui.tooltip(hint), ui.tooltip_placement(.Bottom, .Center, 8), button},
	)
}

dot :: proc(tone: Role, d: f32 = 7) -> ui.Node {
	return ui.row({ui.w(d), ui.h(d), ui.bg(color(tone)), ui.rounded(d)})}
badge :: proc(s: string, tone := Role.Muted) -> ui.Node {
	return ui.row(
		{
			ui.bg(ui.rgba(color(tone).rgba & 0xffffff00 | 0x18)),
			ui.px(7),
			ui.py(2),
			ui.gap(6),
			ui.rounded(6),
			ui.items(.Center),
			dot(tone, 5),
			txt(s, .Detail, tone, false),
		},
	)
}

toggle_track :: proc(flag: ui.Bool) -> ui.Node {
	travel := ui.spring(flag, 610, 38, f32(2), f32(16))
	if .Reduced_Motion in ui.prefers() {travel = ui.tween(flag, 0, Ease, f32(2), f32(16))}
	return ui.row(
		{
			ui.shrink(0),
			ui.w(34),
			ui.h(20),
			ui.rounded(radius.control + 2),
			ui.pointer_events(false),
			ui.animated(.Bg, ui.tween(flag, duration(Fast), Ease, color(.Control_Selected), color(.Control))),
			ui.row(
				{
					ui.absolute(),
					ui.top(2),
					ui.animated(.Inset_Start, travel),
					ui.w(16),
					ui.h(16),
					ui.rounded(radius.control),
					ui.bg(color(.On_Control)),
					ui.shadow({y = 1, blur = 4, color = ui.rgba(0x00000062)}),
				},
			),
		},
	)
}

toggle :: proc(s: string, flag: ui.Bool, hint := "") -> ui.Node {
	track := toggle_track(flag)
	return ui.button(
		{
			ui.aria_label(s),
			ui.aria_role("switch"),
			ui.checked(flag),
			flip(flag),
			ui.bg(ui.rgba(0)),
			ui.border(0),
			ui.p(0),
			ui.min_h(t.control),
			ui.rounded(radius.control),
			ui.justify(.Center),
			ui.items(.Center),
			ring(),
			ui.w_full() if hint != "" else nil,
			ui.description(hint) if hint != "" else nil,
			ui.hover({ui.bg(color(.Tint))}),
			setting(s, hint, track, selectable = false) if hint != "" else track,
		},
	)
}

// A single tinted backing under the text and caret. The native window
// already blurs the desktop, so an editor needs no extra glass layer.
editor_backing :: proc(r: f32, role: Surface) -> ui.Node {
	return ui.row(
		{
			ui.absolute(),
			ui.top(0),
			ui.inset_start(0),
			ui.w_full(),
			ui.h_full(),
			ui.rounded(r),
			ui.bg(surface(role)),
			ui.pointer_events(false),
		},
	)
}

// Keep the scroll mask on the editor. Its stationary frame owns one
// keyline, including validation, and hands off to the ring on focus.
@(private)
Editor_Frame :: struct {
	focused, hovered, invalid: ui.Bool,
}

field_edge :: proc(focused, hovered, invalid: bool) -> Color {
	if invalid {return color(.Danger)}
	if focused {return ui.rgba(0)}
	return color(.Field_Hover) if hovered else input_edge()
}

@(private)
editor_frame :: proc(args: []ui.Arg, multiline: bool, invalid: ui.Bool = nil) -> ui.Node {
	f := new(Editor_Frame)
	f^ = {ui.state(false), ui.state(false), invalid}
	input := make([dynamic]ui.Arg, context.temp_allocator)
	append(&input, ..args)
	append(
		&input,
		ui.w_full(),
		ui.rounded(radius.control),
		ui.bg(ui.rgba(0)),
		ui.color(color(.Ink)),
		ui.placeholder_color(color(.Muted)),
		ui.border(0),
		ui.focus_style({ui.outline(0), ui.border(0)}),
		ui.on_focus(edit_focus, rawptr(f.focused)),
		ui.on_blur(edit_blur, rawptr(f.focused)),
		ui.on_hover(proc(e: ui.Event, p: rawptr) -> bool {
			ui.set(ui.Bool(p), .On in e.held)
			return false
		}, rawptr(f.hovered)),
	)
	return ui.column(
		{
			ui.w_full() if multiline else ui.grow(1),
			ui.min_w(0),
			ui.on_cleanup(proc(data: rawptr) {free((^Editor_Frame)(data))}, f),
			ui.rounded(radius.control),
			ui.bg(surface(.Inset)),
			ui.outline(t.focus_width),
			ui.outline_offset(-t.focus_width),
			animated_ring_color(f.focused),
			editor_input(input[:], multiline = multiline),
			ui.row(
				{
					ui.absolute(),
					ui.top(0),
					ui.inset_start(0),
					ui.w_full(),
					ui.h_full(),
					ui.pointer_events(false),
					ui.aria_hidden(),
					ui.rounded(radius.control),
					ui.border(Hairline),
					ui.reactive_style(proc(p: rawptr) -> ui.Prop {
						state := (^Editor_Frame)(p)
						return ui.border_color(field_edge(
							ui.get(state.focused),
							ui.get(state.hovered),
							state.invalid != nil && ui.get(state.invalid),
						))
					}, f),
				},
			),
		},
	)
}

field :: proc(
	s: ui.Str,
	name, hint: string,
	submit: ui.Arg = nil,
	invalid: ui.Bool = nil,
	binding: ^ui.Form_Field = nil,
	help := "",
	pending: ui.Bool = nil,
) -> ui.Node {
	return editor_frame(
		{
			s,
			ui.field(binding) if binding != nil else nil,
			ui.description(help) if help != "" else nil,
			ui.disabled(pending) if pending != nil else nil,
			ui.label(name),
			ui.placeholder(hint),
			ui.h(t.control),
			ui.px(10),
			submit,
		},
		false,
		invalid,
	)
}

textarea :: proc(s: ui.Str, name, hint: string, editor: ui.Ref, height: f32 = 112) -> ui.Node {
	return editor_frame(
		{s, ui.ref(editor), ui.label(name), ui.placeholder(hint), ui.h(height), ui.p(10)},
		true,
	)
}

flip :: proc(flag: ui.Bool) -> ui.Arg {
	return ui.on_click(proc(p: rawptr) {ui.toggle(ui.Bool(p))}, rawptr(flag))}

// Only Library thumbnails use an inset preview and an outer surface.
Frame_Inset :: 5
well_radius :: proc() -> f32 {return radius.large - Frame_Inset}
frame_fill :: proc() -> Color {return(
		color(.Canvas) if current_material() == .Solid else ui.rgba(0) \
	)}

// Keep live examples directly on the canvas. A single rule separates
// the optional caption, code or actions from the interactive content.
frame :: proc(content: ui.Node, footer: ui.Node = 0) -> ui.Node {
	if footer == 0 {return content}
	return ui.column({ui.w_full(), content, line(), ui.column({ui.w_full(), ui.pt(4), footer})})
}

// A named presentation width keeps live controls close to their real working
// size instead of stretching them to fill the documentation pane.
stage :: proc(
	content: ui.Node,
	width: f32 = 580,
	inset: f32 = 40,
	footer: ui.Node = 0,
	pad: f32 = 24,
) -> ui.Node {
	return frame(
		ui.column(
			{
				ui.w_full(),
				ui.items(.Center),
				ui.px(pad),
				ui.py(inset),
				ui.when_container(
					{max_w = 510},
					{ui.px(min(pad, gap.md)), ui.py(min(inset, gap.lg))},
				),
				ui.column({ui.container(), ui.w_full(), ui.max_w(width), content}),
			},
		),
		footer,
	)
}

box :: proc(kids: []ui.Arg, gap: f32 = 16, footer: ui.Node = 0) -> ui.Node {
	return frame(stack(kids, gap), footer)
}
