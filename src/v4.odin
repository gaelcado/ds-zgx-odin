package studio

import k "../kit"
import ui "libs:zgx"

// The shell is a second presentation of the catalogue's live interfaces.
// A single editor, conversation, review and theme survive switching modes.
v4, start_in_v4: bool
project_nav: Nav_Section
active_agents: ui.Int
has_message: ui.Bool
last_harness: int

init_v4 :: proc() {
	v4 = start_in_v4
	project_nav = {
		open    = ui.state(true),
		visible = ui.state(0),
		angle   = ui.state(f64(90)),
	}
	active_agents = ui.computed(proc() -> int {
		count := 0
		for flag in running {if ui.get(flag) {count += 1}}
		return count
	})
	has_message = ui.computed(proc() -> bool {return ui.get(message) != ""})
	last_harness = 0
}

shell_destination :: proc(id: Page) -> bool {
	return(
		id in
		bit_set[Page] {
				.Composer,
				.Thread,
				.Agents,
				.Changes,
				.Permission,
				.Settings,
				.Table,
				.Trees,
			} \
	)
}

open_v4 :: proc() {
	already_here := ui.get(page) == int(Page.Thread)
	v4 = true
	go(&pages[.Thread])
	if already_here {ui.add(revision, 1)}
}

open_latest :: proc() {
	k.choose(&model_items[last_harness])
	ui.set(reply_id, last_harness)
	ui.set(conversation, -1)
	go(&pages[.Thread])
}

shell_link :: proc(id: Page, title: string, icon: k.Glyph, trailing: ui.Node = 0) -> ui.Node {
	selected := ui.get(page) == int(id)
	return ui.button(
		{
			ui.aria_label(title),
			ui.selected(selected),
			link(id),
			ui.w_full(),
			ui.h(k.t.item + 6),
			ui.px(10),
			ui.border(0),
			ui.rounded(k.radius.control),
			ui.bg(k.color(.Tint) if selected else ui.rgba(0)),
			ui.hover({ui.bg(k.wash(.Ink, 15))}),
			k.ring(.Rail),
			ui.row(
				{
					ui.items(.Center),
					ui.w_full(),
					ui.gap(9),
					k.icon(icon, .Ink if selected else .Muted, 17),
					k.txt(title, .Label),
					k.space(),
					trailing if trailing != 0 else nil,
				},
			),
		},
	)
}

project_threads :: proc(i: int) -> ui.Node {
	if i < 0 {return ui.row(nil)}
	return project_chats(true)
}

v4_navigation :: proc() -> ui.Node {
	project_nav.height = 40 * len(chats)
	return ui.column(
		{
			ui.w_full(),
			ui.px(10),
			ui.pb(16),
			ui.gap(3),
			shell_link(.Composer, "New task", .Plus),
			shell_link(.Agents, "Agents", .Bot, k.number_flip(active_agents, 1, .Detail, .Muted)),
			shell_link(.Changes, "Changes", .Branch),
			shell_link(.Permission, "Permissions", .Shield),
			ui.row({ui.h(12)}),
			section_header(&project_nav, "Zeron project", .Folder),
			section_clip(&project_nav, project_threads),
			ui.show(has_message, proc() -> ui.Node {
					return k.btn(
						"Latest message",
						ui.on_click(open_latest),
						.Quiet,
						leading = .Chat,
					)
				}),
			ui.row({ui.py(10), k.line()}),
			shell_link(.Settings, "Settings", .Gear),
			shell_link(.Home, "Library", .Grid),
		},
	)
}

thread_title :: proc(i: int) -> ui.Node {
	return k.page_header(chats[i].name if i >= 0 else "Latest message")
}

v4_content :: proc(id: Page) -> ui.Node {
	if id == .Thread {
		return k.stack({ui.switch_view(conversation, thread_title), transcript()})
	}
	if id == .Composer {return composer_page()}
	title := "Files" if id == .Table else pages[id].title
	return k.stack({k.page_header(title), pages[id].draw()})
}

composer_dock :: proc() -> ui.Node {return k.page_frame(composer(), dock = true)}
