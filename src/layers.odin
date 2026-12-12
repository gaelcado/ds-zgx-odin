package studio
import k "../kit"
import "core:fmt"
import ui "libs:zgx"

desktop, ink_choice: k.Choice
desktop_options := [?]k.Option{{name = "Black"}, {name = "White"}}
text_roles := [?]k.Role{.Ink, .Secondary_Text, .Muted, .Link, .Success, .Info, .Danger, .Caution}
text_options := [?]k.Option {
	{name = "Primary"},
	{name = "Secondary"},
	{name = "Muted"},
	{name = "Link"},
	{name = "Success"},
	{name = "Info"},
	{name = "Danger"},
	{name = "Caution"},
}
Layer :: struct {
	role:       k.Surface,
	name, hint: string,
	ratio:      ui.Int,
}
layers := [?]Layer {
	{.Rail, "Rail", "Window tint beneath navigation and content.", nil},
	{.Canvas, "Canvas", "Main reading surface above the rail.", nil},
	{.Paper, "Paper", "Messages and raised panels.", nil},
	{.Inset, "Inset", "Fields, code and steppers.", nil},
	{.Composer, "Composer", "Draft and attachment area.", nil},
	{.Overlay, "Overlay", "Menus and dialogs above content.", nil},
	{.Panel, "Panel", "Secondary controls on the canvas.", nil},
	{.Tile, "Tile", "Library previews.", nil},
}
layer_key: ui.Int
Probe :: enum {
	Selected_Tab,
	Tab_Label,
	Idle_Label,
	Field_Edge,
	Field_Hover,
	Focus_Canvas,
}
probes: [Probe]Probe
probe_ratios: [Probe]ui.Int
probe_selected: ui.Bool

init_layers :: proc() {
	k.init_choice(&desktop, desktop_options[:])
	k.init_choice(&ink_choice, text_options[:], 2)
	layer_key = ui.computed(
		proc() -> int {return ui.get(ink_choice.value) * 2 + ui.get(desktop.value)},
	)
	for &layer in layers {
		layer.ratio = ui.computed(
			proc(l: ^Layer) -> int {
				_ = ui.get(revision)
				ink := k.color(text_roles[ui.get(ink_choice.value)])
				bg := k.resolved_surface(l.role, underlay())
				// Truncate to avoid rounding a failure up to a passing ratio.
				return int(k.contrast(ink, bg) * 100)
			},
			&layer,
		)
	}
	for &value, id in probe_ratios {
		probes[id] = id
		value = ui.computed(proc(p: ^Probe) -> int {
				_ = ui.get(revision)
				canvas := k.resolved_surface(.Canvas, underlay())
				track := k.over(k.segment_track(), canvas)
				thumb := k.over(k.segment_fill(), track)
				inset := k.resolved_surface(.Inset, underlay())
				switch p^ {
				case .Selected_Tab:
					return int(k.contrast(k.over(k.segment_mark(), thumb), thumb) * 100)
				case .Tab_Label:
					return int(k.contrast(k.color(.Ink), thumb) * 100)
				case .Idle_Label:
					return int(k.contrast(k.color(.Muted), track) * 100)
				case .Field_Edge:
					return int(k.contrast(k.over(k.input_edge(), inset), inset) * 100)
				case .Field_Hover:
					return int(k.contrast(k.over(k.color(.Field_Hover), inset), inset) * 100)
				case .Focus_Canvas:
					return int(k.contrast(k.over(k.color(.Focus_Ring), canvas), canvas) * 100)
				}
				unreachable()
			}, &probes[id])
	}
	probe_selected = ui.state(true)
}

underlay :: proc() -> k.Color {return(
		ui.rgb(0) if ui.get(desktop.value) == 0 else ui.rgb(0xffffff) \
	)}
copy_layer :: proc(layer: ^Layer) {copy(k.hex(k.surface(layer.role)))}
layer_spec :: proc(layer: ^Layer) -> ui.Node {
	return k.setting(
		layer.name,
		layer.hint,
		k.motion_button(
			{
				ui.on_click(copy_layer, layer),
				ui.aria_label(fmt.tprintf("Copy %s tint", layer.name)),
				ui.tooltip("Copy RGBA"),
				ui.p(6),
				ui.bg(ui.rgba(0)),
				ui.border(0),
				ui.rounded(6),
				k.ring(),
				ui.hover({ui.bg(k.wash(.Ink, 12))}),
				ui.row(
					{
						ui.gap(8),
						ui.items(.Center),
						k.txt(k.hex(k.surface(layer.role)), .Code, .Secondary_Text),
						ui.row(
							{
								ui.w(36),
								ui.h(28),
								ui.rounded(6),
								ui.bg(k.surface(layer.role)),
								ui.border(0.5),
								ui.border_color(k.surface_edge()),
							},
						),
						k.icon(.Copy),
					},
				),
			},
		),
	)
}
surface_roles :: proc() -> ui.Node {
	rows := make([dynamic]ui.Arg, context.temp_allocator)
	for &layer in layers {append(&rows, layer_spec(&layer))}
	return k.stack(
		{
			k.flow(
				{
					k.badge(material_names[k.current_material()], .Info),
					k.txt("Click a tint to copy it.", .Detail, .Muted),
				},
			),
			k.stack(rows[:], 14),
			k.line(),
			k.setting(
				"Check readability",
				"Measure each layer against a desktop color.",
				k.btn("Contrast", link(.Contrast), .Secondary),
			),
		},
	)
}
ratio_text :: proc(value: int) -> string {return fmt.tprintf("%d.%02d", value / 100, value % 100)}
layer_samples :: proc(_: int) -> ui.Node {
	rows := make([dynamic]ui.Arg, context.temp_allocator)
	for layer in layers {
		bg := k.resolved_surface(layer.role, underlay())
		append(
			&rows,
			ui.row(
				{
					ui.w_full(),
					ui.bg(bg),
					ui.h(46),
					ui.px(12),
					ui.items(.Center),
					k.txt(layer.name, .Label, text_roles[ui.get(ink_choice.value)]),
					k.space(),
					k.txt(k.hex(bg), .Code, .Muted),
				},
			),
		)
	}
	return k.stack(rows[:], 4)
}
ratio_label :: proc(v: ui.Int) -> ui.Node {
	return ui.row(
		{
			ui.dir("ltr"),
			ui.items(.Center),
			k.number_flip(v, 5, .Code, .Ink, ratio_text),
			k.txt(":1", .Code, .Muted),
		},
	)
}
contrast_lab :: proc() -> ui.Node {
	results := make([dynamic]ui.Arg, context.temp_allocator)
	for layer in layers {
		append(&results, ui.row({ui.h(46), ui.items(.Center), ratio_label(layer.ratio)}))
	}
	return k.stack(
		{
			k.flow(
				{
					k.dropdown(&ink_choice, "Text role", .Type),
					k.segments(&desktop, "Desktop color"),
				},
			),
			k.prose(
				"Calculated sRGB contrast on a black or white desktop. The minimum for normal text is 4.5:1. Change the window material, theme or accent to compare.",
				.Body,
				.Secondary_Text,
			),
			ui.row(
				{
					ui.w_full(),
					ui.gap(12),
					ui.column({ui.min_w(0), ui.grow(1), ui.switch_view(layer_key, layer_samples)}),
					ui.column({ui.w(86), k.stack(results[:], 4)}),
				},
			),
			k.section(
				"Controls",
				k.stack(
					{
						k.setting(
							"Selected segment marker",
							"Minimum 3:1",
							ratio_label(probe_ratios[.Selected_Tab]),
						),
						k.setting(
							"Label on selected segment",
							"Minimum 4.5:1",
							ratio_label(probe_ratios[.Tab_Label]),
						),
						k.setting(
							"Idle label",
							"Minimum 4.5:1",
							ratio_label(probe_ratios[.Idle_Label]),
						),
						k.setting(
							"Input edge on inset",
							"Minimum 3:1" if k.t.more_contrast else "Increase Contrast strengthens the field boundary.",
							ratio_label(probe_ratios[.Field_Edge]),
						),
						k.setting(
							"Input edge on hover",
							"Minimum 3:1" if k.t.more_contrast else "Hover strengthens the idle edge.",
							ratio_label(probe_ratios[.Field_Hover]),
						),
						k.setting(
							"Focus ring on canvas",
							"Minimum 3:1" if k.t.more_contrast else "Uses the shared stroke. Increase Contrast strengthens the ring.",
							ratio_label(probe_ratios[.Focus_Canvas]),
						),
					},
					12,
				),
			),
		},
	)
}
interaction :: proc() -> ui.Node {
	return k.stack(
		{
			k.section(
				"Focus and selection",
				k.stack(
					{
						k.flow(
							{
								k.kbd("tab"),
								k.kbd("shift+tab"),
								k.txt("Move focus", .Body, .Secondary_Text),
							},
						),
						k.check("Keep context", probe_selected),
						k.prose(
							"The outline follows keyboard focus. The checkmark stays with the selection.",
							.Body,
							.Secondary_Text,
						),
					},
					12,
				),
			),
			k.section(
				"Validation and saving",
				k.stack(
					{
						k.form_input(
							agent_form,
							Name_Field.Name,
							"Agent name",
							"Atlas",
							"Enter a name to save locally.",
						),
						ui.row(
							{
								ui.items(.Center),
								ui.w_full(),
								ui.gap(k.gap.sm),
								ui.show(agent_form.pending, proc() -> ui.Node {return k.loader()}),
								k.styled_text(
									.Label,
									{
										ui.live(.Polite),
										save_status,
										ui.wrap(),
										ui.color(k.color(.Secondary_Text)),
									},
								),
								k.space(),
								ui.show(
									agent_form.pending,
									proc() -> ui.Node {return ui.row(
											{
												ui.shrink(0),
												ui.gap(k.gap.sm),
												k.btn(
													"Cancel",
													ui.on_click(cancel_save),
													.Secondary,
												),
												k.btn("Save", nil, .Primary, true),
											},
										)},
									proc() -> ui.Node {return k.btn(
											"Save",
											ui.on_click(ui.form_submit, agent_form),
										)},
								),
							},
						),
					},
					k.gap.md,
				),
			),
		},
	)
}
