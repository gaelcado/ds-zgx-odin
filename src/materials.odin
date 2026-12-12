package studio

import k "../kit"
import "core:fmt"
import ui "libs:zgx"

materials_choice: k.Choice
material_items := [?]k.Option{{name = "Regular"}, {name = "Clear"}, {name = "Opaque"}}
Preview_Width :: 348

material_sample: ui.Ref

// Split the space left after measuring the sample. At either extreme
// its whole surface and controls stay inside the backdrop.
sample_lead :: proc(_: rawptr) -> ui.Prop {return ui.grow(ui.get(position.value))}
sample_trail :: proc(_: rawptr) -> ui.Prop {return ui.grow(1 - ui.get(position.value))}

material_stage :: proc(style: k.Material) -> ui.Node {
	return ui.row(
		{
			ui.w_full(),
			ui.dir("ltr"),
			ui.h(310),
			ui.px(k.gap.md),
			ui.when_container({max_w = 535}, {ui.h(190)}),
			ui.overflow(.Hidden),
			ui.rounded(k.well_radius()),
			backdrop(),
			ui.items(.Center),
			ui.row({ui.basis(0), ui.reactive_style(sample_lead)}),
			ui.column(
				{
					ui.ref(material_sample),
					ui.w(Preview_Width),
					ui.max_w(ui.pct(94)),
					ui.shrink(0),
					ui.rounded(24),
					k.depth(),
					k.sheet(style, 24),
					ui.row(
						{
							ui.dir("rtl" if k.rtl else "ltr"),
							ui.w_full(),
							ui.p(k.gap.lg),
							ui.rounded(24),
							ui.when_container({max_w = 400}, {ui.p(k.gap.sm)}),
							ui.bg(k.wash(.Panel, 108 if k.t.mode == .Dark else 178)),
							ui.border(0.5),
							ui.border_color(k.surface_edge()),
							agent(0),
						},
					),
				},
			),
			ui.row({ui.basis(0), ui.reactive_style(sample_trail)}),
		},
	)
}

material_code :: proc() -> string {
	return fmt.tprintf("k.sheet(.%v, 24)", k.Material(ui.get(materials_choice.value)))
}

material_menu: ui.Bool
window_popup, actions_popup: k.Menu_Position
material_names := [k.Material]string {
	.Regular = "Regular glass",
	.Clear   = "Clear glass",
	.Solid   = "Opaque background",
}

sync_appearance :: proc() {
	more_contrast := .More_Contrast in ui.prefers()
	width := k.display_focus_width(more_contrast)
	if k.t.material != k.current_material() || k.t.more_contrast != more_contrast ||
	   k.t.focus_width != width {
		k.configure(k.t.mode, k.t.accent, k.t.compact, &scope)
	}
	ui.set_window_glass(k.window_glass(k.current_material()))
	ui.set(revision, ui.peek(revision) + 1)
}

choose_window_material :: proc(item: ^k.Option) {
	ui.set(material_menu, false)
	k.choose(item)
	scope.material = k.Material(item.index)
	sync_appearance()
}

window_rows: [k.Material]ui.Ref
init_window_menu :: proc() {
	for &target in window_rows {target = ui.ref()}
	k.init_menu(&window_popup, material_menu)
	_ = ui.effect(proc() {
		if ui.get(material_menu) {ui.after(0, proc() {
				if ui.peek(material_menu) {ui.focus(window_rows[k.current_material()])}
			})}
	})
}

window_material_menu :: proc() -> ui.Node {
	active := k.current_material()
	reduced := .Reduced_Transparency in ui.prefers()
	anchor := k.motion_button(
		{
			ui.aria_label("Window material"),
			ui.description(material_names[active]),
			ui.on_key(k.open_dropdown, rawptr(material_menu)),
			ui.tooltip("Reduce Transparency is on in macOS") if reduced else nil,
			ui.disabled(reduced),
			ui.h(30),
			ui.px(9),
			ui.rounded(9),
			ui.border(0),
			ui.bg(ui.rgba(0)),
			ui.hover({ui.bg(k.wash(.Ink, 16))}),
			k.ring(),
			k.flip(material_menu),
			ui.expanded(material_menu),
			ui.row(
				{
					ui.items(.Center),
					ui.gap(5),
					k.with_chevron(
						ui.row(
							{
								ui.items(.Center),
								ui.gap(5),
								k.symbol("window-restore", .Secondary_Text, 15, true),
								ui.row(
									{
										k.hide_below(555),
										k.txt(material_names[active], .Label, .Secondary_Text),
									},
								),
							},
						),
						material_menu,
						&window_popup,
						13,
					),
				},
			),
		},
		reduced,
	)
	items := make([dynamic]ui.Arg, context.temp_allocator)
	append(&items, ui.ref(window_popup.popup), ui.placement(.Bottom, .End, 7))
	for &item, i in material_items {
		name := material_names[k.Material(i)]
		append(
			&items,
			k.menu_row(
				name,
				ui.on_click(choose_window_material, &item),
				ui.ref(window_rows[k.Material(i)]),
				selected = ui.state(int(active) == i),
			),
		)
	}
	return k.menu(material_menu, anchor, items[:])
}

apply_material :: proc() {
	choose_window_material(&material_items[ui.get(materials_choice.value)])
	notify("Material applied")
}

material_preview :: proc(v: int) -> ui.Node {
	reduced := .Reduced_Transparency in ui.prefers()
	return ui.column(
		{
			ui.w_full(),
			ui.gap(14),
			material_stage(k.Material(v)),
			k.code_text(material_code(), ui.on_click(proc() {copy(material_code())})),
			k.flow(
				{
					ui.justify(.Between),
					ui.row(
						{
							ui.dir("ltr"),
							ui.gap(8),
							ui.items(.Center),
							k.symbol("arrow-left"),
							k.slider(&position, "Glass position", 194, 0.01),
							k.symbol("arrow-right"),
						},
					),
					k.txt("Move the sample to compare reflections.", .Detail, .Muted),
				},
			),
			k.setting(
				"Window and panels",
				"Reduce Transparency is on in macOS" if reduced else "Glass shows a blurred view of the desktop behind the window.",
				k.btn("Apply", ui.on_click(apply_material), .Primary, reduced),
			),
		},
	)
}

materials :: proc() -> ui.Node {
	active := material_items[int(k.effective(scope.material))].name
	return ui.column(
		{
			ui.w_full(),
			ui.gap(16),
			k.flow(
				{
					ui.justify(.Between),
					k.segments(&materials_choice, "Material"),
					ui.row(
						{
							ui.items(.Center),
							ui.gap(k.gap.sm),
							k.caption("Active material"),
							k.badge(active, .Secondary_Text),
						},
					),
				},
			),
			ui.switch_view(materials_choice.value, material_preview),
		},
	)
}
