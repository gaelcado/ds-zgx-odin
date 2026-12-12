package studio

import k "../kit"
import "core:fmt"
import ui "libs:zgx"

copy :: proc(s: string) {
	if ui.clipboard_write(
		s,
	) {notify("Copied to clipboard")} else {ui.toast({title = "Couldn’t copy to clipboard", kind = .Error})}
}
roles: [k.Role]k.Role

copy_color :: proc(r: ^k.Role) {copy(k.hex(k.color(r^)))}
swatch :: proc(r: k.Role) -> ui.Node {
	roles[r] = r
	return resource_row(
		fmt.tprintf("Copy %v", r),
		ui.on_click(copy_color, &roles[r]),
		ui.row(
			{
				ui.w(32),
				ui.h(32),
				ui.rounded(8),
				ui.bg(k.color(r)),
				ui.border(k.Hairline),
				ui.border_color(k.color(.Stroke)),
			},
		),
		ui.column(
			{
				ui.w_full(),
				ui.gap(3),
				ui.py(5),
				ui.row(
					{
						ui.w_full(),
						ui.items(.Center),
						ui.column({ui.grow(1), ui.min_w(0), k.txt(fmt.tprintf("%v", r), .Label, .Ink, true)}),
						k.icon(.Copy, .Muted, 14),
					},
				),
				k.txt(k.hex(k.color(r)), .Code, .Muted),
			},
		),
	)
}
colors :: proc() -> ui.Node {
	return ui.column(
		{ui.w_full(), ui.on_resize(measure_library), ui.switch_view(asset_columns, color_groups)},
	)
}

color_group :: proc(title: string, columns: int, tokens: []k.Role) -> ui.Node {
	cells := make([]ui.Node, len(tokens), context.temp_allocator)
	for role, i in tokens {cells[i] = swatch(role)}
	return k.section(title, k.grid(cells, min(columns, 4)))
}

color_groups :: proc(columns: int) -> ui.Node {
	return k.stack(
		{
			k.annotated(
				"Accent colors",
				k.stack(
					{
						k.flow(
							{
								accent_picker(),
								k.txt(k.accent_names[k.t.accent], .Label),
								k.txt(k.hex(k.color(.Accent)), .Code, .Muted),
							},
						),
						k.transcript_line("The spacing change is in ", "layout.odin", "."),
					},
					k.gap.sm,
				),
				"Change the accent to preview a file reference in a reply.",
			),
			color_group(
				"Surfaces and borders",
				columns,
				{.Canvas, .Rail, .Panel, .Composer, .Recess, .Hover, .Edge, .Stroke},
			),
			color_group(
				"Text and actions",
				columns,
				{
					.Ink,
					.Secondary_Text,
					.Muted,
					.Link,
					.Primary,
					.On_Primary,
					.Accent,
					.On_Accent,
					.Tint,
				},
			),
			color_group(
				"Controls and selection",
				columns,
				{
					.Control,
					.On_Control,
					.Control_Edge,
					.Control_Hover,
					.Control_Selected,
					.Field_Edge,
					.Field_Hover,
					.Focus_Ring,
					.Rail_Focus,
					.Selection,
					.On_Selection,
					.Keycap,
					.Disabled,
				},
			),
			color_group("States", columns, {.Success, .Caution, .Danger, .Info}),
		},
	)
}

type_ids: [k.Type]k.Type
copy_type :: proc(id: ^k.Type) {copy(fmt.tprintf("k.txt(\"Zeron\", .%v)", id^))}
type_examples := [k.Type]string {
	.Display = "Hello, Zeron",
	.Heading = "New conversation",
	.Title   = "Proposed changes",
	.Reading = "The new version is ready to test.",
	.Body    = "3 files changed in the project",
	.Label   = "Create a task",
	.Detail  = "Last active 2 minutes ago",
	.Code    = "git diff -- layout.odin",
}
type_roles := [k.Type]string {
	.Display = "Display",
	.Heading = "Page heading",
	.Title   = "Section",
	.Reading = "Response",
	.Body    = "Explanation",
	.Label   = "Control",
	.Detail  = "Metadata",
	.Code    = "Terminal",
}
typography :: proc() -> ui.Node {
	rows := make([dynamic]ui.Arg, context.temp_allocator)
	append(
		&rows,
		ui.w_full(),
		ui.gap(k.gap.xs),
		type_preview(),
		ui.row({ui.pt(k.gap.lg), k.section_heading("Type scale")}),
		k.prose(
			"Each row shows the size, line height and weight. Select a row to copy its Odin code.",
			.Body,
			.Muted,
		),
	)
	for f, i in k.type_scale {
		type_ids[i] = i
		append(
			&rows,
			k.motion_button(
				{
					ui.aria_label(fmt.tprintf("Copy %s style", type_roles[i])),
					ui.on_click(copy_type, &type_ids[i]),
					ui.w_full(),
					ui.min_h(60),
					ui.py(k.gap.md),
					ui.px(k.gap.sm),
					ui.rounded(k.radius.control),
					ui.border(0),
					ui.bg(ui.rgba(0)),
					ui.hover({ui.bg(k.color(.Hover))}),
					k.ring(),
					ui.row(
						{
							ui.w_full(),
							ui.items(.Center),
							ui.gap(k.gap.lg),
							ui.when_container(
								{max_w = k.Column_Threshold},
								{ui.direction(.Column), ui.items(.Start), ui.gap(k.gap.sm)},
							),
							ui.row(
								{
									ui.w(248),
									ui.max_w(ui.pct(100)),
									ui.items(.Center),
									ui.gap(k.gap.sm),
									ui.when_container({max_w = k.Column_Threshold}, {ui.w_full()}),
									ui.column(
										{
											ui.grow(1),
											ui.min_w(0),
											ui.gap(1),
											k.txt(type_roles[i], .Label, .Ink, true),
											k.txt(fmt.tprintf(".%v", i), .Detail, .Muted, false),
										},
									),
									k.txt(
										fmt.tprintf(
											"%.0f / %.0f   ·   %.0f",
											f.size,
											f.height,
											f.weight,
										),
										.Code,
										.Muted,
									),
									k.icon(.Copy, .Muted, 15),
								},
							),
							ui.column(
								{
									ui.grow(1),
									ui.min_w(0),
									ui.when_container({max_w = k.Column_Threshold}, {ui.w_full()}),
									k.txt(type_examples[i], i, .Ink, true),
								},
							),
						},
					),
				},
				static = true,
			),
		)
	}
	return ui.column(rows[:])
}

type_preview :: proc() -> ui.Node {
	return k.annotated(
		"Typefaces",
		k.stack(
			{
				type_specimen("Geist", "Aa Bb 0123", false),
				type_specimen("Geist Mono", "0O 1l {}", true),
			},
			k.gap.md,
		),
		"Use Geist for the interface and Geist Mono for code, paths and commands.",
	)
}

type_specimen :: proc(family, sample: string, mono: bool) -> ui.Node {
	face := k.type_scale[.Display]
	if mono {
		face.family = .Mono
		face.weight = 400
	}
	return k.flow(
		{
			ui.justify(.Between),
			ui.text(k.face_args(face, {ui.color(k.color(.Ink)), sample})),
			k.txt(family, .Label, .Secondary_Text),
		},
		k.gap.sm,
	)
}
sample_width: k.Range
sample_points, sample_room: ui.Int
sample_tasks: k.Counter

init_spacing :: proc() {
	sample_width = k.new_range(0.65)
	sample_points, sample_room = ui.state(0), ui.state(0)
	k.init_counter(&sample_tasks, 1, 8, 3)
}

sample_measure :: proc(e: ui.Event) -> bool {
	ui.set(sample_points, int(e.width + 0.5))
	return false
}

sample_size :: proc(_: rawptr) -> ui.Prop {
	room := f32(ui.get(sample_room))
	minimum := min(f32(244), room)
	return ui.w(minimum + (room - minimum) * ui.get(sample_width.value))
}

layout_specimen :: proc() -> ui.Node {
	return k.stack(
		{
			k.setting(
				"Row width",
				"Narrow the row until the stepper moves below the label.",
				ui.row(
					{
						ui.items(.Center),
						ui.gap(k.gap.xs),
						k.slider(&sample_width, "Row width", 178, 0.025),
						k.number_flip(sample_points, 3, .Code),
						k.caption("pt"),
					},
				),
			),
			ui.row(
				{
					ui.w_full(),
					ui.justify(.Center),
					ui.on_resize(
						proc(e: ui.Event) -> bool {ui.set(sample_room, int(e.width)); return(
								false \
							)},
					),
					ui.column(
						{
							ui.max_w(ui.pct(100)),
							ui.reactive_style(sample_size),
							ui.on_resize(sample_measure),
							ui.py(k.gap.sm),
							ui.px(k.gap.md),
							ui.row(
								{
									ui.absolute(),
									ui.inset_start(0),
									ui.top(0),
									ui.bottom(0),
									ui.w(1),
									ui.bg(k.color(.Stroke)),
									ui.pointer_events(false),
								},
							),
							ui.row(
								{
									ui.absolute(),
									ui.inset_end(0),
									ui.top(0),
									ui.bottom(0),
									ui.w(1),
									ui.bg(k.color(.Stroke)),
									ui.pointer_events(false),
								},
							),
							k.setting(
								"Parallel tasks",
								"Run up to eight tasks at a time.",
								k.stepper(
									&sample_tasks,
									"Parallel tasks",
									proc(v: f64) {k.set_count(&sample_tasks, v)},
								),
							),
						},
					),
				},
			),
		},
		k.gap.md,
	)
}

spacing :: proc() -> ui.Node {
	ruler := make([dynamic]ui.Arg, context.temp_allocator)
	append(&ruler, ui.w_full(), ui.items(.End), ui.justify(.Between))
	for v in k.Space {
		append(
			&ruler,
			ui.column(
				{
					ui.items(.Center),
					ui.gap(k.gap.sm),
					ui.grow(1),
					ui.basis(0),
					ui.row(
						{
							ui.w(12),
							ui.h(v),
							ui.rounded(min(v / 2, 3)),
							ui.bg(k.color(.Secondary_Text)),
						},
					),
					k.txt(fmt.tprintf("%.0f", v), .Code, .Secondary_Text),
				},
			),
		)
	}
	return k.stack(
		{
			k.section("Adaptive rows", layout_specimen()),
			k.line(),
			k.annotated(
				"Spacing in points",
				ui.row(ruler[:]),
				"Use 4 points below a label, 12 between related controls and 24 between sections.",
			),
			k.annotated("Corner radii", k.grid(len(k.Corner), 5, proc(i: int) -> ui.Node {
						v := k.Corner[i]
						return ui.column(
							{
								ui.gap(k.gap.sm),
								ui.items(.Center),
								ui.row(
									{
										ui.rounded(v + 4),
										ui.p(3),
										ui.border(1),
										ui.border_color(k.color(.Stroke)),
										ui.row(
											{
												ui.w(36),
												ui.h(36),
												ui.rounded(v),
												ui.bg(k.surface(.Inset)),
												ui.border(1),
												ui.border_color(k.color(.Muted)),
											},
										),
									},
								),
								k.txt(fmt.tprintf("%.0f pt", v), .Code, .Secondary_Text),
							},
						)
					}), "Add the inset to the inner radius. Each outer corner here adds 4 points."),
		},
	)
}
