package studio

import k "../kit"
import "core:strings"
import ui "libs:zgx"

running: [3]ui.Bool
players: [3]k.Player
reply_id: ui.Int
editor: ui.Ref
draft, message, name, notes: ui.Str
expanded, alerts, local_only, show_modal, show_menu, moving, deleted: ui.Bool
tab, sort, decision, review: ui.Int
level, position: k.Range
percent: ui.Int
limit: k.Counter
models, variants, sections, orders: k.Choice
model_items: [len(k.harnesses)]k.Option
variant_items := [?]k.Option {
	{name = "Primary"},
	{name = "Secondary"},
	{name = "Quiet"},
	{name = "Danger"},
	{name = "Glass"},
}
section_items := [?]k.Option{{name = "Preview"}, {name = "Log"}, {name = "Files"}}
order_items := [?]k.Option{{name = "A → Z"}, {name = "Z → A"}, {name = "Modified"}}
empty_draft, attachment_menu, attached, sent_attachment: ui.Bool
init_interfaces :: proc() {
	for h, i in k.harnesses {model_items[i].name = h.label; model_items[i].harness_id = h.id}
	reply_id = ui.state(0)
	editor = ui.ref()
	notes_editor = ui.ref()
	init_icons()
	k.init_choice(&models, model_items[:])
	k.init_choice(&variants, variant_items[:], int(k.Variant.Primary))
	k.init_choice(&sections, section_items[:])
	k.init_choice(&orders, order_items[:])
	k.init_counter(&limit, 1, 8, 3)
	variant, disabled = variants.value, ui.state(false)
	button_key = ui.computed(proc() -> int {return ui.get(variant) * 2 + int(ui.get(disabled))})
	for &flag, i in running {flag = ui.state(i == 0); k.init_agent(&players[i], flag)}
	draft, message = ui.state(""), ui.state("")
	attachment_menu, attached, sent_attachment = ui.state(false), ui.state(false), ui.state(false)
	empty_draft = ui.computed(proc() -> bool {return strings.trim_space(ui.get(draft)) == ""})
	notes = ui.state("")
	expanded, alerts, local_only = ui.state(false), ui.state(true), ui.state(true)
	show_modal, show_menu, moving, deleted =
		ui.state(false), ui.state(false), ui.state(false), ui.state(false)
	tab, sort, decision, review = sections.value, orders.value, ui.state(0), ui.state(0)
	level, position = k.new_range(0.65), k.new_range(0.5)
	percent = ui.computed(proc() -> int {return int(ui.get(level.value) * 100 + 0.5)})
}

notify :: proc(title: string) {ui.toast({title = title, kind = .Success, duration_ms = 2100})}
agent :: proc(n: int) -> ui.Node {
	tasks := [?]string{"Review the composer", "Test keyboard shortcuts", "Document the components"}
	return k.agent_row(k.harnesses[n].label, tasks[n], k.harnesses[n].id, running[n], &players[n])
}

agents :: proc() -> ui.Node {
	return k.stage(
		k.paper(
			{
				ui.row({route("Zeron project", .Trees, .Title, "Trees")}),
				agent(0),
				agent(1),
				agent(2),
			},
			20,
			18,
		),
		486,
		footer = k.flow(
			{
				ui.px(8),
				ui.py(6),
				ui.justify(.End),
				k.btn(
					"Pause all",
					ui.on_click(proc() {for &p in players {k.set_agent(&p, false)}}),
					.Secondary,
				),
				k.btn(
					"Resume all",
					ui.on_click(proc() {for &p in players {k.set_agent(&p, true)}}),
				),
			},
		),
	)
}

send :: proc() {
	s := strings.trim_space(ui.get(draft))
	if s == "" {
		ui.toast({title = "Write a message to continue", kind = .Warning, duration_ms = 1800})
		return
	}
	last_harness = ui.get(models.value)
	ui.set(reply_id, last_harness)
	ui.set(message, s)
	ui.set(conversation, -1)
	ui.set(status_open, false)
	ui.set(diff_open, false)
	k.choose(&rating_items[0][0])
	ui.set(sent_attachment, ui.get(attached))
	ui.set(attached, false)
	ui.set(expanded, false)
	ui.set(draft, "")
	go(&pages[.Thread])
	ui.after(0, focus_draft)
}

picker :: proc(above := false) -> ui.Node {return k.dropdown(
		&models,
		"Harness",
		custom = ui.switch_view(models.value, picker_mark),
		above = above,
	)}
focus_draft :: proc() {
	if !ui.get(palette_open) &&
	   (ui.get(page) == int(Page.Thread) || ui.get(page) == int(Page.Composer)) {ui.focus(editor)}
}
attach :: proc() {
	ui.set(attachment_menu, false)
	ui.set(attached, true)
	ui.after(0, focus_draft)
}
attachment :: proc() -> ui.Node {
	return k.context_chip(
		"layout.odin",
		.Code,
		ui.on_click(proc() {ui.set(attached, false); ui.focus(editor)}),
	)
}
composer :: proc() -> ui.Node {
	add := k.menu(
		attachment_menu,
		k.action(.Plus, "Add context", k.flip(attachment_menu)),
		{
			ui.placement(.Top, .Start, 7),
			k.menu_row("Attach layout.odin", ui.on_click(attach), leading = k.icon(.Code)),
			k.menu_row("View files", link(.Table), leading = k.icon(.Folder)),
		},
	)
	return k.composer(
		draft,
		picker(above = true),
		proc(_: string) {send()},
		ui.on_click(send),
		"Send locally · ⌘Return",
		add,
		ui.show(attached, proc() -> ui.Node {return ui.row({attachment()})}),
		empty_draft,
		editor,
	)
}

suggest :: proc(s: string) {ui.set(draft, s); ui.focus(editor); ui.set_selection_bytes(
		editor,
		len(s),
	)}
composer_page :: proc() -> ui.Node {
	return ui.column(
		{
			ui.w_full(),
			ui.gap(k.gap.xl),
			k.stage(
				ui.column(
					{
						ui.w_full(),
						ui.gap(14),
						ui.row(
							{
								ui.gap(9),
								ui.items(.Center),
								k.symbol("zeron-logo", .Ink, 22),
								k.page_header("New task") if v4 else k.section_heading("New task"),
							},
						),
						composer(),
						ui.row(
							{
								ui.w_full(),
								ui.items(.Center),
								ui.gap(8),
								k.icon(.Folder, .Muted, 15),
								k.caption("Zeron"),
								k.icon(.Branch, .Muted, 14),
								k.caption("main"),
								k.space(),
								k.caption("Local demo"),
							},
						),
					},
				),
			),
			k.section(
				"Sample prompts",
				k.flow(
					{
						ui.gap(k.gap.sm),
						k.suggestion(
							"Changed files",
							.Branch,
							ui.on_click(proc() {suggest("Which files changed?")}),
						),
						k.suggestion(
							"Code review",
							.Code,
							ui.on_click(
								proc() {attach(); suggest("Explain the change in layout.odin.")},
							),
						),
						k.suggestion(
							"Spacing",
							.Grid,
							ui.on_click(proc() {suggest("What spacing does the new line use?")}),
						),
					},
				),
			),
		},
	)
}
change_lines :: proc(compact := false) -> ui.Node {
	return ui.column(
		{
			ui.w_full(),
			k.diff_row(10, true, "ui.gap(10),", compact),
			k.diff_row(10, false, "ui.gap(k.gap.md),", compact),
		},
	)
}
change_header :: proc() -> ui.Node {
	return ui.row(
		{
			ui.w_full(),
			ui.px(15),
			ui.h(44),
			ui.items(.Center),
			ui.gap(9),
			k.symbol("file-diff", .Muted, 17),
			k.txt("layout.odin", .Label),
			k.space(),
			k.txt("+1", .Code, .Success),
			k.txt("−1", .Code, .Danger),
		},
	)
}
request_bubble :: proc(id: int) -> ui.Node {
	return ui.row(
		{
			ui.w_full(),
			ui.justify(.End),
			ui.column(
				{
					ui.max_w(490),
					ui.min_w(0),
					ui.gap(k.gap.sm),
					ui.rounded(k.radius.large),
					ui.px(k.gap.lg),
					ui.py(k.gap.md),
					ui.bg(k.paper_fill()),
					ui.show(sent_attachment, proc() -> ui.Node {
						return ui.row({ui.gap(k.gap.sm), k.icon(.Code), k.caption("layout.odin")})
					}) if id < 0 else nil,
					k.styled_text(.Reading, {ui.wrap(), ui.selectable(), ui.color(k.color(.Ink)), message}) if id < 0 else k.txt(chats[id].request, .Reading, .Ink, true, true),
				},
			),
		},
	)
}

change_preview :: proc() -> ui.Node {
	return ui.column(
		{
			ui.w_full(),
			ui.bg(k.paper_fill()),
			k.elevation(),
			ui.rounded(k.radius.control + k.gap.sm),
			change_header(),
			change_lines(),
			ui.row(
				{
					ui.w_full(),
					ui.p(k.gap.sm),
					ui.justify(.End),
					k.btn("View change", link(.Changes), .Secondary),
				},
			),
		},
	)
}

thread :: proc() -> ui.Node {return k.stack({transcript(), composer()})}

transcript :: proc() -> ui.Node {
	return k.stack(
		{
			ui.switch_view(conversation, request_bubble),
			k.stack(
				{
					ui.row(
						{
							ui.items(.Center),
							ui.gap(k.gap.sm),
							ui.switch_view(
								identity_key,
								proc(_: int) -> ui.Node {return selected_face(28, .Done, false)},
							),
							ui.switch_view(reply_id, reply_identity),
							k.caption("Local demo"),
						},
					),
					tool_calls(expanded),
					ui.switch_view(
						conversation,
						proc(id: int) -> ui.Node {return answer_text(max(id, 0))},
					),
					ui.switch_view(conversation, reply_actions),
					change_preview(),
				},
				k.gap.md,
			),
		},
	)
}

changes :: proc() -> ui.Node {
	return k.frame(
		ui.column(
			{
				ui.w_full(),
				change_header(),
				k.line(),
				ui.row({ui.px(16), ui.py(12), k.txt(" 9     ui.row({", .Code, .Muted)}),
				change_lines(),
				ui.row({ui.px(16), ui.py(12), k.txt("11     })", .Code, .Muted)}),
			},
		),
		ui.column(
			{ui.px(10), ui.py(6), ui.w_full(), ui.switch_view(review, proc(v: int) -> ui.Node {
						if v != 0 {
							return k.setting(
								"Accepted" if v == 1 else "Rejected",
								"No files were changed.",
								k.btn(
									"Review again",
									ui.on_click(proc() {ui.set(review, 0)}),
									.Secondary,
								),
							)
						}
						return ui.row(
							{
								ui.gap(k.gap.md),
								ui.flex_wrap(),
								ui.w_full(),
								ui.items(.Center),
								k.caption("Local demo"),
								k.space(),
								k.btn(
									"Reject",
									ui.on_click(proc() {ui.set(review, 2)}),
									.Secondary,
								),
								k.btn("Accept", ui.on_click(proc() {ui.set(review, 1)})),
							},
						)})},
		),
	)
}

permission :: proc() -> ui.Node {
	return k.stage(
		k.paper(
			{
				ui.row(
					{
						ui.items(.Center),
						ui.gap(9),
						k.icon(.Shield, .Caution, 20),
						k.txt("Allow Claude Code to read this folder?", .Title, .Ink, true),
					},
				),
				k.txt("~/Projects/Example", .Code, .Muted),
				k.txt("This demo won’t grant access to your files.", .Detail, .Muted, true),
				k.line(),
				ui.switch_view(decision, proc(v: int) -> ui.Node {
						if v != 0 {
							labels := [?]string {
								"",
								"Access denied",
								"Allowed once",
								"Allowed for this session",
							}
							return k.setting(
								labels[v],
								"Simulated decision",
								k.btn(
									"Reset",
									ui.on_click(proc() {ui.set(decision, 0)}),
									.Secondary,
								),
							)
						}
						return ui.row(
							{
								ui.gap(k.gap.md),
								ui.flex_wrap(),
								k.btn(
									"Deny",
									ui.on_click(proc() {ui.set(decision, 1)}),
									.Secondary,
								),
								k.space(),
								k.btn(
									"Allow for session",
									ui.on_click(proc() {ui.set(decision, 3)}),
									.Secondary,
								),
								k.btn("Allow once", ui.on_click(proc() {ui.set(decision, 2)})),
							},
						)}),
			},
		),
		490,
	)
}

settings :: proc() -> ui.Node {
	return k.stack(
		{
			k.section(
				"Appearance",
				k.stack(
					{
						k.setting(
							"Theme",
							"Applies to the Library and Zeron v4.",
							k.segments(&theme_choices, "Theme"),
						),
						k.setting(
							"Density",
							"Adjust the height of controls and rows.",
							k.segments(&density_choices, "Density"),
						),
						k.setting(
							"Accent color",
							"Highlights in transcripts and agent activity.",
							accent_picker(),
						),
					},
					k.gap.lg,
				),
			),
			k.section(
				"Agent preferences",
				k.stack(
					{
						k.setting("Harness", "Shared with the composer.", picker()),
						k.toggle("Notifications", alerts, "Notify me when a task finishes."),
					},
					k.gap.lg,
				),
			),
		},
	)
}
