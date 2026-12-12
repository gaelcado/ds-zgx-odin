package studio
import k "../kit"
import ui "libs:zgx"

Chat :: struct {
	name, request, answer: string,
	harness:               int,
}
chats := [?]Chat {
	{
		"Composer spacing",
		"Which files changed?",
		"In layout.odin, k.gap.md increases the spacing from 10 to 12 points.",
		0,
	},
	{
		"Layout review",
		"Why replace the fixed 10-point gap?",
		"The row now uses k.gap.md, so its spacing follows the theme.",
		1,
	},
	{
		"File review",
		"How much code changed?",
		"Only layout.odin changed. Line 10 now uses the medium spacing of 12 points.",
		2,
	},
}
conversation: ui.Int
project_open, log_open, status_open, diff_open: ui.Bool
init_trees :: proc() {
	conversation = ui.state(0)
	project_open, log_open = ui.state(true), ui.state(true)
	status_open, diff_open = ui.state(false), ui.state(false)
}
open_chat :: proc(c: ^Chat) {
	k.choose(&model_items[c.harness])
	ui.set(conversation, c.harness)
	ui.set(reply_id, c.harness)
	ui.set(expanded, true)
	ui.set(status_open, false)
	ui.set(diff_open, false)
	go(&pages[.Thread])
}

chat_list :: proc() -> ui.Node {return project_chats(false)}
project_chats :: proc(compact: bool) -> ui.Node {
	rows := make([dynamic]ui.Arg, context.temp_allocator)
	append(&rows, ui.w_full())
	for &c, i in chats {
		h := k.harnesses[c.harness]
		row := ui.button(
			{
				ui.aria_label(c.name),
				ui.on_click(open_chat, &c),
				ui.w_full(),
				ui.h(38),
				ui.px(7),
				ui.rounded(8),
				ui.border(0),
				ui.bg(ui.rgba(0)),
				ui.hover({ui.bg(k.wash(.Ink, 15))}),
				k.ring(),
				ui.row(
					{
						ui.w_full(),
						ui.gap(10),
						ui.items(.Center),
						k.mark(h.id, 22),
						k.with_chevron(k.txt(c.name, .Body, wrap = false)),
						k.space(),
						k.caption(h.label) if !compact else nil,
					},
				),
			},
		)
		append(&rows, k.tree_row(i == len(chats) - 1, row, 40))
	}
	return ui.column(rows[:])
}
tool_children :: proc() -> ui.Node {
	return ui.column(
		{
			ui.w_full(),
			k.tree_row(
				false,
				k.disclosure("git status", .Terminal, status_open, "1 file changed"),
			),
			k.fold(
				status_open,
				proc() -> ui.Node {return k.tree_detail(
						false,
						ui.column(
							{
								ui.w_full(),
								ui.gap(6),
								ui.bg(k.surface(.Inset)),
								ui.rounded(9),
								ui.p(13),
								k.txt("On branch main", .Code, .Secondary_Text, false, true),
								k.txt(" M layout.odin", .Code, .Ink, false, true),
							},
						),
					)},
			),
			k.tree_row(
				true,
				k.disclosure("git diff -- layout.odin", .Terminal, diff_open, "+1  −1"),
			),
			k.fold(
				diff_open,
				proc() -> ui.Node {return k.tree_detail(
						true,
						ui.column(
							{ui.w_full(), ui.rounded(9), ui.overflow(.Hidden), change_lines()},
						),
					)},
			),
		},
	)
}
tool_calls :: proc(open: ui.Bool) -> ui.Node {
	return ui.column(
		{
			ui.w_full(),
			k.disclosure("Ran 2 commands", .Check, open, "", .Success),
			k.fold(open, tool_children),
		},
	)
}
trees :: proc() -> ui.Node {
	return k.stack(
		{
			k.section(
				"Project conversations",
				k.box(
					{
						k.disclosure("Zeron", .Folder, project_open, "3 conversations"),
						k.fold(project_open, chat_list),
					},
					gap = 0,
				),
			),
			k.section("Tool calls", k.box({tool_calls(log_open)})),
		},
	)
}
