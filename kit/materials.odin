package kit

import ui "libs:zgx"

// A scope belongs to the host and must live as long as its mounted descendants.
Material :: enum {
	Regular,
	Clear,
	Solid,
}
Scope :: struct {
	material: Material,
}

material_scope :: proc(scope: ^Scope) -> ui.Prop {
	return ui.provide("zeron.design.material", scope)
}

effective :: proc(requested: Material) -> Material {
	return .Solid if .Reduced_Transparency in ui.prefers() else requested
}

alpha :: proc(c: Color, value: u8) -> Color {
	return ui.rgba(c.rgba & 0xffffff00 | u32(value))
}

wash :: proc(r: Role, value: u8) -> Color {return alpha(color(r), value)}
light :: proc(a: u8) -> Color {return ui.rgba(0xffffff00 | u32(a))}
depth :: proc() -> ui.Prop {
	return ui.shadow(
		{y = 1, blur = 2, color = ui.rgba(0x0000001a)},
		{y = 1, blur = 3, spread = 0, color = ui.rgba(0x00000026)},
	)
}
// Mount beneath the content. The host can switch material for a whole subtree.
glass_layer :: proc(_: rawptr) -> ui.Node {
	style := Material.Regular
	if data, ok := ui.use_context("zeron.design.material"); ok {style = (^Scope)(data).material}
	return sheet(style, 24)
}

// A local blur is useful for content that overlaps artwork. Editors
// and toolbar controls already share the underlying window frost.
sheet :: proc(style: Material, r: f32) -> ui.Node {
	m := effective(style)
	tint := color(.Panel)
	if m != .Solid {tint = alpha(tint, 182 if m == .Clear else 215)}
	return ui.row(
		{
			ui.absolute(),
			ui.top(0),
			ui.left(0),
			ui.w_full(),
			ui.h_full(),
			ui.rounded(r),
			ui.pointer_events(false),
			ui.bg(tint),
			ui.backdrop_blur(f32(0) if m == .Solid else (15 if m == .Clear else 24)),
		},
	)
}

mix :: proc(a, b: Color, p: f32) -> Color {
	v: u32
	for i in 0 ..< 4 {
		shift := uint(8 * i)
		x, y := f32(a.rgba >> shift & 255), f32(b.rgba >> shift & 255)
		v |= u32(x + (y - x) * p) << shift
	}
	return ui.rgba(v)
}

// Use the same plain under-window frost as Zeron Desktop. The app supplies
// its own light/dark tint once, rather than stacking system and app tints.
window_glass :: proc(style: Material) -> Maybe(ui.Glass) {
	if style == .Solid {return nil}
	return ui.Glass{material = .Under_Window_Background, plain = true}
}

current_material :: proc() -> Material {
	return effective(t.scope.material) if t.scope != nil else .Solid
}

Surface :: enum {
	Rail,
	Canvas,
	Tile,
	Panel,
	Paper,
	Inset,
	Composer,
	Overlay,
}
surface :: proc(role: Surface) -> Color {
	m := current_material()
	dark := t.mode == .Dark
	clear := m == .Clear
	if m == .Solid {
		switch role {
		case .Rail:
			return color(.Rail)
		case .Canvas:
			return color(.Canvas)
		case .Tile:
			return color(.Panel if dark else .Recess)
		case .Panel, .Overlay:
			return color(.Panel)
		case .Inset:
			return color(.Recess)
		case .Paper, .Composer:
			return mix(color(.Panel), color(.Ink), 0.05) if dark else color(.Panel)
		}
	}
	// One continuous window tint, including the gutter around the canvas.
	// Cards inherit that blur. Only overlapping controls need another pass.
	switch role {
	case .Rail:
		return alpha(
			ui.rgb(0x0d0d0d if dark else 0xf3f3f5),
			(185 if dark else 190) if clear else 204,
		)
	case .Canvas:
		return wash(.Canvas, (52 if clear else 70) if dark else (84 if clear else 106))
	case .Tile, .Panel:
		return light(11) if dark else wash(.Ink, 12)
	case .Paper:
		return light(17) if dark else light(154)
	case .Inset:
		if t.more_contrast {
			return wash(.Recess, 120 if clear else 155) if dark else light(138 if clear else 178)
		}
		// DS2 glass fields lift the window tint with a light wash. Painting
		// the opaque theme's recess here would obscure the backdrop twice.
		return wash(.Ink, 12 if clear else 15) if dark else light(70 if clear else 89)
	case .Composer:
		return wash(.Composer, 133 if clear else 168) if dark else light(148 if clear else 188)
	case .Overlay:
		return wash(.Panel, 203 if clear else 225)
	}
	return color(.Panel)
}

// A blank checkbox and a field share the same backing in every mode.
control_well :: proc() -> Color {return surface(.Inset)}

input_edge :: proc() -> Color {return color(.Field_Edge)}

surface_edge :: proc() -> Color {
	return color(.Edge)
}

frost :: proc(radius: f32 = 24) -> ui.Prop {
	return ui.backdrop_blur(0 if current_material() == .Solid else radius)
}

paper_fill :: proc() -> Color {
	return surface(.Paper)
}
elevation :: proc() -> ui.Prop {
	if t.mode == .Dark {
		return ui.shadow({spread = 0.5, color = color(.Edge)})
	}
	return ui.shadow(
		{spread = 0.5, color = color(.Edge)},
		{y = 1, blur = 2, spread = -1, color = ui.rgba(0x0000000f)},
		{y = 2, blur = 4, color = ui.rgba(0x0000000a)},
	)
}
