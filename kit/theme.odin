// Zeron 0.3.30. Opaque colors are composited once against the shell.
package kit

import "core:fmt"
import ui "libs:zgx"

Color :: ui.Rgba
Role :: enum {
	Canvas,
	Rail,
	Panel,
	Recess,
	Hover,
	Edge,
	Stroke,
	Ink,
	Muted,
	Secondary_Text,
	Accent,
	On_Accent,
	Selection,
	On_Selection,
	Control,
	On_Control,
	Control_Edge,
	Control_Hover,
	Control_Selected,
	Field_Edge,
	Field_Hover,
	Focus_Ring,
	Rail_Focus,
	Keycap,
	Disabled,
	Primary,
	On_Primary,
	Link,
	Composer,
	Tint,
	Success,
	Caution,
	Danger,
	Info,
}
Palette :: [Role]Color
Mode :: enum {
	Dark,
	Light,
}
// ds/look.luau order. The Zeron preset resolves to the violet scale.
// Values come from zeron.{dark,light} accents and ds/palette.luau, steps 400/600.
Accent :: enum {
	Default,
	Zeron,
	Orange,
	Amber,
	Green,
	Cyan,
	Blue,
	Pink,
}
accent_names := [Accent]string {
	.Default = "Default",
	.Zeron   = "Zeron",
	.Orange  = "Orange",
	.Amber   = "Amber",
	.Green   = "Green",
	.Cyan    = "Cyan",
	.Blue    = "Blue",
	.Pink    = "Pink",
}
accent_colors := [Mode][Accent]Color {
	.Dark = {
		.Default = {0x9277b0ff},
		.Zeron = {0xad98feff},
		.Orange = {0xf4925eff},
		.Amber = {0xe9a64bff},
		.Green = {0x73c580ff},
		.Cyan = {0x51bfceff},
		.Blue = {0x74acfeff},
		.Pink = {0xec83b7ff},
	},
	.Light = {
		.Default = {0x7a55c4ff},
		.Zeron = {0x7c5fd0ff},
		.Orange = {0xc25a14ff},
		.Amber = {0xb47501ff},
		.Green = {0x329248ff},
		.Cyan = {0x058a98ff},
		.Blue = {0x3375d4ff},
		.Pink = {0xb84984ff},
	},
}
// Logical points. The catalogue renders the same scales used in the controls.
Gap :: struct {
	xs, sm, md, lg, xl: f32,
}
gap := Gap{4, 8, 12, 16, 24}
Space := [?]f32{2, gap.xs, 6, gap.sm, 10, gap.md, gap.lg, gap.xl, 32, 48, 64}
Radii :: struct {
	small, control, panel, large: f32,
}
radius := Radii{4, 8, 12, 16}
Corner := [?]f32{radius.small, 6, radius.control, radius.panel, radius.large}
// Use Reading for transcripts, Body for descriptions and Label for controls.
// Changing numbers use Number Flip. Tracking is in logical points.
Type :: enum {
	Display,
	Heading,
	Title,
	Reading,
	Body,
	Label,
	Detail,
	Code,
}
Face :: struct {
	size, height, weight, tracking: f32,
	family:                         ui.Font_Token,
}
type_scale := [Type]Face {
	.Display = {32, 37, 600, -0.75, .Sans},
	.Heading = {24, 29, 600, -0.42, .Sans},
	.Title   = {17, 23, 600, -0.18, .Sans},
	.Reading = {15, 24, 400, 0, .Sans},
	.Body    = {14, 21, 400, 0, .Sans},
	.Label   = {13, 18, 500, 0, .Sans},
	.Detail  = {12, 16, 400, 0.06, .Sans},
	.Code    = {13, 20, 400, 0, .Mono},
}

// Small fixed-size surfaces use the same properties as the page scale.
compact_code := Face{11, 16, 400, 0, .Mono}
keycap_face := Face{11, 14, 500, 0, .Sans}

// Prepend the face to the node's arguments without changing the caller's
// slice. ZGX consumes this temporary slice when building the node.
face_args :: proc(f: Face, args: []ui.Arg) -> []ui.Arg {
	result := make([]ui.Arg, len(args) + 5, context.temp_allocator)
	result[0] = ui.font(f.family)
	result[1] = ui.text_size(f.size)
	result[2] = ui.weight(f.weight)
	result[3] = ui.line_height(f.height)
	result[4] = ui.letter_spacing(f.tracking)
	copy(result[5:], args)
	return result
}

styled_text :: proc(typ: Type, args: []ui.Arg) -> ui.Node {
	return ui.text(face_args(type_scale[typ], args))
}

Measure :: 660
Fast :: 120
Normal :: 180
Slow :: 300
Ease :: "cubicBezier(.2,0,0,1)"
Theme :: struct {
	scope:         ^Scope,
	colors:        Palette,
	mode:          Mode,
	material:      Material,
	accent:        Accent,
	compact:       bool,
	more_contrast: bool,
	focus_width:   f32,
	control, item: f32,
	native:        ui.Theme,
}
t: Theme

base_palette :: proc(mode: Mode, accent: Accent) -> Palette {
	tone := accent_colors[mode][accent]
	if mode == .Dark {
		return #partial Palette {
			.Canvas = {0x0b0b0dff},
			.Rail = {0x141416ff},
			.Panel = {0x171719ff},
			.Recess = {0x111113ff},
			.Hover = {0x27272aff},
			.Ink = {0xededefff},
			.Accent = tone,
			.On_Accent = {0x08080aff},
			.Primary = {0xececeeff},
			.On_Primary = {0x0b0b0cff},
			.Composer = {0x18181bff},
		}
	}
	// Preserve the original swatch. Choose contrasting foregrounds separately.
	dark_ink := accent in bit_set[Accent]{.Orange, .Amber, .Green, .Cyan}
	return #partial Palette {
		.Canvas = {0xffffffff},
		.Rail = {0xf4f4f5ff},
		.Panel = {0xffffffff},
		.Recess = {0xf5f5f6ff},
		.Hover = {0xe8eaedff},
		.Ink = {0x1b1b1dff},
		.Accent = tone,
		.On_Accent = ui.rgb(0x08080a if dark_ink else 0xffffff),
		.Primary = {0x1b1b1dff},
		.On_Primary = {0xffffffff},
		.Composer = {0xf7f7f8ff},
	}
}

// Keep the original accent chip exact. Interactive and status inks
// use the matching material step in the same hue family.
palette :: proc(mode: Mode, accent: Accent, material: Material = .Solid, more_contrast := false) -> Palette {
	p := base_palette(mode, accent)
	dark := mode == .Dark
	step := material_inks[mode][material]
	p[.Muted], p[.Secondary_Text] = step.muted, step.secondary
	p[.Link] = step.links[accent]
	p[.Success], p[.Caution], p[.Danger], p[.Info] =
		step.success, step.caution, step.danger, step.info
	p[.Control_Selected] = step.selected
	// Neutral strokes pick up the surface underneath. Frost already separates
	// layers, so progressively reduce the keyline on Regular and Clear.
	edges := [Material]u8 {
		.Solid   = 21,
		.Regular = 18,
		.Clear   = 15,
	}
	if dark {edges = {
			.Solid   = 26,
			.Regular = 22,
			.Clear   = 19,
		}}
	p[.Edge] = alpha(p[.Ink], edges[material])
	p[.Stroke] = alpha(p[.Ink], edges[material] + 17)
	// Controls share the same two edges as every other surface. Focus
	// changes the perimeter width. Only Increase Contrast adds more ink.
	p[.Field_Edge] = p[.Edge]
	p[.Field_Hover] = alpha(p[.Ink], edges[material] + 8)
	p[.Control_Edge] = p[.Stroke]
	p[.Control_Hover] = p[.Stroke]
	p[.Focus_Ring] = p[.Stroke]
	if more_contrast {
		p[.Control_Edge] = alpha(p[.Ink], step.edge)
		p[.Control_Hover] = alpha(p[.Ink], step.hover)
		p[.Focus_Ring] = alpha(p[.Ink], step.focus)
		p[.Field_Edge] = p[.Control_Edge]
		p[.Field_Hover] = p[.Control_Hover]
	}
	p[.Rail_Focus] = p[.Focus_Ring]
	p[.Tint] = alpha(p[.Ink], 19 if dark else 14)
	p[.Control] = mix(p[.Ink], p[.Canvas], 0.07)
	p[.On_Control] = p[.Canvas]
	p[.Selection] = mix(p[.Ink], p[.Canvas], 0.13)
	p[.On_Selection] = p[.Canvas]
	p[.Keycap] = ui.rgba(0xffffff14 if dark else 0x0000000d)
	p[.Disabled] = mix(p[.Muted], p[.Canvas], 0.16)
	return p
}

color :: proc(role: Role) -> Color {return t.colors[role]}
hex :: proc(c: Color) -> string {
	if c.rgba & 255 == 255 {return fmt.tprintf("#%06X", c.rgba >> 8)}
	return fmt.tprintf("#%08X", c.rgba)
}

Sans_Family :: "Geist"
Mono_Family :: "Geist Mono"
fonts_loaded: bool
load_faces :: proc() {
	if fonts_loaded {return}
	for bytes in ([4][]u8{#load("../assets/zeron/Geist.ttf"), #load("../assets/zeron/Geist-Medium.ttf"), #load("../assets/zeron/Geist-SemiBold.ttf"), #load("../assets/zeron/GeistMono.ttf")}) {
		names, why := ui.load_font(bytes, context.temp_allocator)
		if len(names) == 0 {fmt.eprintln(why); return}
	}
	fonts_loaded = true
}

// At normal zoom use at least two device pixels. Leave page zoom to ZGX
// so magnifying the content magnifies its focus indicator too.
focus_width :: proc(scale: f64, more_contrast: bool) -> f32 {
	if more_contrast || scale <= 1 {return 2}
	return max(f32(1), f32(2 / scale))
}

display_focus_width :: proc(more_contrast: bool) -> f32 {
	info, ok := ui.window_info()
	if ok {
		for display in ui.displays() {
			if display.index == info.display {return focus_width(display.scale, more_contrast)}
		}
	}
	return focus_width(1, more_contrast)
}

configure :: proc(mode: Mode, accent: Accent, compact: bool, scope: ^Scope = nil) {
	load_faces()
	if t.native != nil {ui.release_theme(t.native)}
	material := effective(scope.material) if scope != nil else Material.Solid
	more_contrast := .More_Contrast in ui.prefers()
	t = {
		more_contrast = more_contrast,
		focus_width = display_focus_width(more_contrast),
		material = material,
		scope    = scope,
		mode     = mode,
		accent   = accent,
		compact  = compact,
		control  = 28 if compact else 32,
		item     = 24 if compact else 27,
		colors   = palette(mode, accent, material, more_contrast),
	}
	aliases := [?]struct {
		id:   ui.Color_Token,
		role: Role,
	} {
		{.Input_Bg, .Recess},
		{.Button_Bg, .Hover},
		{.Button_Hover, .Hover},
		{.Button_Pressed, .Tint},
		{.Menu_Bg, .Panel},
		{.Menu_Hover, .Tint},
		{.Popover_Bg, .Panel},
		{.Background, .Canvas},
		{.Surface_Base, .Panel},
		{.Surface_Sunken, .Recess},
		{.Surface_Overlay, .Panel},
		{.Text_Primary, .Ink},
		{.Text_Secondary, .Muted},
		{.Text_Tertiary, .Muted},
		{.Border, .Edge},
		{.Border_Subtle, .Edge},
		{.Accent_Hover, .Primary},
		{.Pressed, .Tint},
		{.Selection_Item, .Tint},
		{.Selection, .Stroke},
		{.Selection_Inactive, .Tint},
		{.Selection_Text, .Ink},
		{.Selection_Text_Inactive, .Ink},
		{.Border_Strong, .Stroke},
		{.Accent, .Control},
		{.Focus_Ring, .Focus_Ring},
		{.Accent_Text, .On_Control},
		{.Hover, .Hover},
		{.Success, .Success},
		{.Danger, .Danger},
		{.Warning, .Caution},
		{.Info, .Info},
	}
	tokens: [len(aliases) + 5]ui.Theme_Token
	tokens[len(aliases) + 2] = {{u32(ui.Font_Size.XS)}, "12"}
	tokens[len(aliases) + 3] = {{u32(ui.Radius.SM)}, "7"}
	tokens[len(aliases) + 4] = {{u32(ui.Radius.MD)}, "12"}
	tokens[len(aliases)] = {{u32(ui.Font_Token.Sans)}, Sans_Family}
	tokens[len(aliases) + 1] = {{u32(ui.Font_Token.Mono)}, Mono_Family}
	for pair, i in aliases {tokens[i] = {{u32(pair.id)}, hex(color(pair.role))}}
	t.native = ui.make_theme("zgx-dark" if mode == .Dark else "zgx-light", tokens[:])
}

duration :: proc(ms: f32) -> f32 {return 0 if .Reduced_Motion in ui.prefers() else ms}

// Release after the last window has closed.
shutdown :: proc() {
	release_assets()
	if t.native != nil {ui.release_theme(t.native); t.native = nil}
}
