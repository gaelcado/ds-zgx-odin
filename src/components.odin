package studio

import k "../kit"
import "core:fmt"
import ui "libs:zgx"

variant, button_key: ui.Int
disabled: ui.Bool

Button_Example :: struct {
	label, hint, action: string,
	run:                 proc(),
}
button_examples := [k.Variant]Button_Example {
	.Primary     = {
		"New task",
		"Give the main action the strongest contrast.",
		"new_task",
		proc() {go(&pages[.Composer])},
	},
	.Secondary   = {
		"Preferences",
		"Offer an alternative without competing with the main action.",
		"open_settings",
		proc() {go(&pages[.Settings])},
	},
	.Quiet       = {
		"View changes",
		"Keep a frequent action close to the work it affects.",
		"view_changes",
		proc() {go(&pages[.Changes])},
	},
	.Destructive = {
		"Delete draft…",
		"Name what will be lost. Confirm before deleting it.",
		"confirm_delete",
		proc() {ui.set(show_modal, true)},
	},
	.Glass       = {
		"View agents",
		"Use glass when the action sits over artwork.",
		"show_agents",
		proc() {go(&pages[.Agents])},
	},
}

field_code :: `k.form_input(form, Field.Name, "Project name", "Zeron", "At least three characters.")`
toggle_code :: `k.toggle("Notifications", alerts, "Notify me when a task finishes.")`

button_code :: proc() -> string {
	style := k.Variant(ui.get(variant))
	item := button_examples[style]
	return fmt.tprintf(
		`k.btn("%s", ui.on_click(%s), .%v, %v)`,
		item.label,
		item.action,
		style,
		ui.get(disabled),
	)
}

button_stage :: proc(_: int) -> ui.Node {
	style := k.Variant(ui.get(variant))
	item := button_examples[style]
	glass := style == .Glass
	click := ui.on_click(item.run)
	return k.annotated(
		"Preview",
		k.stack(
			{
				ui.row(
					{
						ui.w_full(),
						ui.min_h(96),
						ui.items(.Center),
						ui.justify(.Center),
						ui.rounded(k.radius.control) if glass else nil,
						ui.overflow(.Hidden) if glass else nil,
						backdrop() if glass else nil,
						k.btn(item.label, click, style, ui.get(disabled)),
					},
				),
				k.code_text(button_code(), ui.on_click(proc() {copy(button_code())})),
			},
			k.gap.sm,
		),
		item.hint,
	)
}

buttons :: proc() -> ui.Node {
	return k.stack(
		{
			k.flow(
				{
					ui.justify(.Between),
					ui.when_container({max_w = 510}, {ui.direction(.Column), ui.items(.Start)}),
					k.segments(&variants, "Variant"),
					k.check("Disabled", disabled),
				},
			),
			ui.switch_view(button_key, button_stage),
			k.line(),
			k.annotated(
				"Leading icons",
				k.flow(
					{
						k.btn("Create", link(.Composer), leading = .Plus),
						k.btn(
							"Copy code",
							ui.on_click(proc() {copy(button_code())}),
							.Secondary,
							leading = .Copy,
						),
					},
					k.gap.sm,
				),
				"Pair a familiar symbol with a short verb.",
			),
			k.annotated(
				"Toolbar",
				k.flow(
					{
						k.action(.Plus, "New message", link(.Composer), true),
						k.action(.Search, "Search pages", ui.on_click(toggle_commands)),
						k.action(.Gear, "Open settings", link(.Settings)),
					},
					k.gap.xs,
				),
				"Hover over an icon to read its action.",
			),
			k.annotated(
				"Confirmation",
				k.flow({k.btn("Delete", k.flip(show_modal), .Destructive)}),
				"Ask before deleting the current draft.",
			),
			confirmation(),
		},
	)
}

notes_editor: ui.Ref
fields :: proc() -> ui.Node {
	return k.stack(
		{
			k.annotated(
				"Single line",
				k.form_input(
					project_form,
					Name_Field.Name,
					"Project name",
					"Zeron",
					"At least three characters.",
				),
				"Try a two-letter name to see the correction.",
			),
			k.annotated(
				"Multiline",
				k.stack(
					{
						k.stack(
							{
								k.field_label("Description", notes_editor),
								k.textarea(
									notes,
									"Description",
									"Describe the project…",
									notes_editor,
								),
							},
							k.gap.xs,
						),
						k.flow(
							{
								ui.justify(.End),
								k.btn("Clear", ui.on_click(clear_project), .Secondary),
								k.btn("Validate", ui.on_click(ui.form_submit, project_form)),
							},
							k.gap.sm,
						),
					},
					k.gap.md,
				),
				"Return adds a line. Validation keeps your description.",
			),
			k.line(),
			k.annotated("Odin", k.code_text(field_code, ui.on_click(proc() {copy(field_code)}))),
		},
	)
}

progress_meter :: proc() -> ui.Node {
	return ui.row(
		{
			ui.items(.Center),
			ui.w_full(),
			ui.gap(k.gap.md),
			ui.column({ui.grow(1), ui.min_w(0), k.meter(level.value, "Progress")}),
			ui.row(
				{
					ui.w(44),
					ui.justify(.End),
					ui.items(.Center),
					k.number_flip(percent, 3, .Detail, .Secondary_Text),
					k.txt("%", .Detail, .Secondary_Text),
				},
			),
		},
	)
}

controls :: proc() -> ui.Node {
	return k.stack(
		{
			k.section(
				"Options",
				k.box(
					{
						k.toggle("Notifications", alerts, "Notify me when a task finishes."),
						k.setting(
							"Scope",
							"Projects shown in the picker",
							k.check("Local only", local_only),
						),
						k.setting("Harness", "Used by the composer", picker()),
						k.code_text(toggle_code, ui.on_click(proc() {copy(toggle_code)})),
					},
				),
			),
			k.section(
				"Values",
				k.box(
					{
						k.setting(
							"Parallel tasks",
							"Run 1 to 8 tasks at a time",
							k.stepper(&limit, "Parallel tasks",proc(v:f64){k.set_count(&limit,v)}),
						),
						k.setting(
							"Progress",
							"Shared with the alerts example",
							k.slider(&level, "Progress"),
						),
						progress_meter(),
					},
				),
			),
		},
	)
}

route :: proc(title: string, page_id: Page, typ := k.Type.Label, label := "") -> ui.Node {
	return ui.button(
		{
			ui.aria_label(label if label != "" else title),
			link(page_id),
			ui.min_h(k.t.control),
			ui.px(4),
			ui.rounded(k.radius.control),
			ui.bg(ui.rgba(0)),
			ui.border(0),
			ui.hover({ui.bg(k.wash(.Ink, 16))}),
			k.ring(),
			k.with_chevron(k.txt(title, typ)),
		},
	)
}

tabs :: proc() -> ui.Node {
	return k.stack(
		{
			k.section(
				"Task views",
				k.box(
					{
						k.tab_strip(k.tabs(&sections, "Views")),
						ui.switch_view(tab, proc(v: int) -> ui.Node {
								if v == 1 {return k.txt("14:12   Starting local process", .Code)}
								if v == 2 {
									return k.setting(
										"layout.odin",
										"One change",
										k.btn("Review", link(.Changes), .Secondary),
									)
								}
								return agent(0)
							}),
					},
				),
			),
			k.section(
				"Breadcrumbs",
				k.box(
					{
						ui.row(
							{
								ui.items(.Center),
								route("Zeron", .Home),
								route("Agents", .Agents),
								k.txt("Claude Code", .Label),
							},
						),
					},
				),
			),
		},
	)
}

confirmation :: proc() -> ui.Node {
	return k.confirm(
		show_modal,
		"Delete draft?",
		"This clears the unsent message in the composer. You can’t undo this.",
		"Delete draft",
		ui.on_click(proc() {
				ui.set(draft, "")
				ui.set(show_modal, false)
				notify("Draft deleted")
			}),
	)
}

details_open: ui.Bool
details_position: k.Menu_Position
details_popover :: proc() -> ui.Node {
	anchor := k.motion_button(
		{
			k.flip(details_open),
			ui.aria_label("Details about context usage"),
			ui.expanded(details_open),
			k.ring(),
			ui.h(k.t.control),
			ui.px(10),
			ui.rounded(k.radius.control),
			ui.bg(k.surface(.Inset)),
			ui.border(k.Hairline),
			ui.border_color(k.surface_edge()),
			ui.hover({ui.bg(k.color(.Hover))}),
			k.with_chevron(k.txt("Details", .Label), details_open, &details_position),
		},
	)
	return k.popover(
		details_open,
		anchor,
		{
			ui.label("Context details"),
			ui.ref(details_position.popup),
			ui.placement(.Bottom, .End, 7),
			ui.dismiss_on_backdrop(),
			ui.column(
				{
					ui.w_full(),
					ui.gap(12),
					ui.row(
						{
							ui.w_full(),
							ui.items(.Center),
							k.txt("Context window", .Title),
							k.space(),
							k.action(.Close, "Close details", k.flip(details_open)),
						},
					),
					k.token_meter(budget),
					k.line(),
					k.btn(
						"Edit context",
						ui.on_click(proc() {ui.set(details_open, false); go(&pages[.Context])}),
						.Secondary,
					),
				},
			),
		},
	)
}

overlays :: proc() -> ui.Node {
	return k.box(
		{
			k.setting(
				"Action menu",
				"Choose a destination.",
				k.menu(
					show_menu,
					k.motion_button(
						{
							ui.expanded(show_menu),
							ui.aria_label("Open menu"),
							k.flip(show_menu),
							ui.px(10),
							ui.h(k.t.control),
							ui.rounded(k.radius.control),
							ui.bg(k.surface(.Inset)),
							ui.border(k.Hairline),
							ui.border_color(k.surface_edge()),
							ui.hover({ui.bg(k.wash(.Ink, 22))}),
							k.ring(),
							k.with_chevron(k.txt("Open menu", .Label), show_menu, &actions_popup),
						},
					),
					{
						ui.placement(.Bottom, .End, 7),
						ui.ref(actions_popup.popup),
						k.menu_row("Agents", link(.Agents), leading = k.icon(.Bot)),
						k.menu_row("Conversation", link(.Thread), leading = k.icon(.Chat)),
						k.menu_row("Settings", link(.Settings), leading = k.icon(.Gear)),
					},
				),
			),
			k.setting("Popover", "Inspect usage without leaving the page.", details_popover()),
			k.setting(
				"Tooltip",
				"Hover over the button to see what it does.",
				k.action(.Gear, "Open settings", link(.Settings)),
			),
			k.setting(
				"Confirmation",
				"Press Esc to close the dialog.",
				k.btn("Delete draft…", k.flip(show_modal), .Destructive),
			),
			confirmation(),
		},
		gap = k.gap.xl,
	)
}

feedback :: proc() -> ui.Node {
	return k.stack(
		{
			k.section(
				"Statuses",
				k.flow(
					{
						ui.gap(k.gap.sm),
						k.badge("Queued"),
						k.badge("Running", .Info),
						k.badge("Completed", .Success),
						k.badge("Needs review", .Caution),
						k.badge("Error", .Danger),
					},
				),
			),
			k.box(
				{
					k.setting(
						"Progress",
						"Move the slider to simulate progress.",
						k.slider(&level, "Progress"),
					),
					progress_meter(),
					k.setting(
						"Notifications",
						"Errors stay visible until you dismiss them.",
						ui.row(
							{
								ui.gap(10),
								k.btn(
									"Success",
									ui.on_click(proc() {notify("Changes saved")}),
									.Secondary,
								),
								k.btn(
									"Error",
									ui.on_click(
										proc() {ui.toast(
												{
													title = "Sync failed",
													body = "Check your connection and try again.",
													kind = .Error,
												},
											)},
									),
									.Secondary,
								),
							},
						),
					),
				},
			),
			k.section("Empty state", k.box({ui.show(deleted, proc() -> ui.Node {
								return k.empty(
									.Folder,
									"No tasks",
									"Create a task to get started.",
									k.btn("Add", k.flip(deleted), leading = .Plus),
								)}, proc() -> ui.Node {
								return k.setting(
									"One task",
									"Clear the list to test the empty state.",
									k.btn("Clear list", k.flip(deleted), .Secondary),
								)})})),
		},
	)
}

files :: proc() -> ui.Node {
	return k.box(
		{
			k.flow(
				{
					ui.justify(.Between),
					k.section_heading("Project files"),
					k.segments(&orders, "Sort and filter"),
				},
			),
			ui.switch_view(sort, proc(v: int) -> ui.Node {
					names := [?]string{"agent.odin", "layout.odin", "main.odin", "theme.odin"}
					rows := make([dynamic]ui.Arg, context.temp_allocator)
					append(&rows, ui.w_full(), ui.gap(k.gap.sm))
					for _, i in names {
						j := 3 - i if v == 1 else i
						if v == 2 && j != 1 {continue}
						append(
							&rows,
							k.line(),
							ui.row(
								{
									ui.w_full(),
									ui.items(.Center),
									ui.gap(10),
									ui.h(34),
									k.icon(.Code),
									route(names[j], .Changes, .Code, "View change") if j == 1 else ui.row({ui.px(4), k.txt(names[j], .Code)}),
									k.space(),
									k.badge("Modified", .Caution) if j == 1 else k.badge("Up to date", .Success),
								},
							),
						)
					}
					return ui.column(rows[:])
				}),
		},
	)
}
