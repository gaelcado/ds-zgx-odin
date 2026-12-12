package studio
import k "../kit"
import "core:fmt"
import "core:strings"
import ui "libs:zgx"

// Keep the editor mounted while its results change. One focus stop for the
// input, with Up/Down operating on the selection rather than the caret.
Command_Kind :: enum {
	Destination,
	Harness,
	Appearance,
	Density,
	Rail,
	App_Shell,
}
Command :: struct {
	kind:                 Command_Kind,
	index:                int,
	title, detail, alias: string,
	icon:                 k.Glyph,
}
Max_Commands :: len(pages) + len(k.harnesses) + 4
commands: [Max_Commands]Command
results: [Max_Commands]^Command
matches_count: int
cursor_index, search_key: ui.Int
last_search_key: int
palette_open: ui.Bool
active_result: ui.Str
palette_scroll: ui.Scroll
matched: [Max_Commands]ui.Bool
Command_Row :: 38
Command_Inset :: 8
Command_Fade :: 18
palette_view: f32 = 312
positions: [Max_Commands]int
command_scopes: k.Choice
scope_choices := [?]k.Option {
	{name = "All"},
	{name = "Pages"},
	{name = "Harnesses"},
	{name = "Actions"},
}

init_commands :: proc() {
	last_search_key, matches_count = 0, 0
	palette_open = ui.state(false)
	active_result = ui.state("")
	palette_scroll = ui.scroll_state()
	cursor_index = ui.state(0)
	k.init_choice(&command_scopes, scope_choices[:])
	for id in Page {
		p := pages[id]
		commands[int(id)] = {.Destination, int(id), p.title, p.group, p.slug, p.icon}
	}
	n := len(pages)
	commands[n] = {.Appearance, 0, "Switch theme", "Action", "light dark appearance", .Sun}
	commands[n + 1] = {.Density, 0, "Change density", "Action", "compact comfortable", .Density}
	commands[n + 2] = {.Rail, 0, "Toggle sidebar", "Action", "sidebar navigation", .Tabs}
	commands[n + 3] = {.App_Shell, 0, "Zeron v4", "Action", "open app shell demo", .Play}
	for h, i in k.harnesses {commands[n + 4 + i] = {.Harness, i, h.label, "Harness", h.id, .Bot}}
	for &index, i in positions {
		index = i

		matched[i] = ui.computed(
			proc(pos: ^int) -> bool {return ui.get(cursor_index) == pos^},
			&index,
		)
	}
	search_key = ui.computed(proc() -> int {
			hash := ui.get(command_scopes.value) + 1
			for c in ui.get(query) {hash = hash * 31 + int(c)}
			return hash * 2 + int(ui.get(narrow))
		})
}

toggle_commands :: proc() {
	if ui.get(palette_open) {ui.set(palette_open, false); return}
	last_search_key = 0
	ui.set(query, "")
	k.choose(&scope_choices[0])
	ui.set(cursor_index, 0)
	ui.set(palette_scroll, f32(0))
	ui.set(active_result, "result-0")
	ui.set(palette_open, true)
}
run_command :: proc(c: ^Command) {
	ui.set(palette_open, false)
	switch c.kind {
	case .Destination:
		go(&pages[Page(c.index)])
	case .Harness:
		select_harness(&k.harnesses[c.index])
	case .Appearance:
		theme()
	case .Density:
		density()
	case .Rail:
		ui.toggle(rail_open)
	case .App_Shell:
		open_v4()
	}
}
accept_command :: proc(_: string) {
	n := ui.get(cursor_index)
	if n >= 0 && n < matches_count {run_command(results[n])}
}
command_keys :: proc(e: ui.Event) -> bool {
	if !ui.get(palette_open) {return false}
	if .Cmd in e.held && e.key == "k" {ui.set(palette_open, false); return true}
	if e.key != "ArrowUp" && e.key != "ArrowDown" {return false}
	if matches_count > 0 {
		step := 1 if e.key == "ArrowDown" else -1
		n := (ui.get(cursor_index) + matches_count + step) % matches_count
		ui.set(cursor_index, n)
		ui.set(active_result, fmt.tprintf("result-%d", n))
		reveal_command(n)
	}
	return true
}

reveal_command :: proc(n: int) {
	if matches_count == 0 {return}
	// Modal content is in a separate overlay tree. Scroll its own offset,
	// accounting for the edge masks so the selected text is always readable.
	y := f32(Command_Inset + n * Command_Row)
	previous := ui.get(palette_scroll)
	above := y - Command_Fade
	below := y + Command_Row + Command_Fade - palette_view
	maximum := max(0, f32(2 * Command_Inset + matches_count * Command_Row) - palette_view)
	ui.set(palette_scroll, clamp(clamp(previous, below, above), 0, maximum))
}

measure_results :: proc(e: ui.Event) -> bool {
	palette_view = max(80, e.height)
	reveal_command(ui.get(cursor_index))
	return false
}

point_result :: proc(_: ui.Event, p: rawptr) -> bool {
	i := (^int)(p)^
	if i >= matches_count || ui.peek(cursor_index) == i {return false}
	ui.set(cursor_index, i)
	ui.set(active_result, fmt.tprintf("result-%d", i))
	return false
}

command_row :: proc(c: ^Command, i: int) -> ui.Node {
	return ui.button(
		{
			ui.aria_label(c.title),
			ui.aria_role("option"),
			ui.focusable(false),
			ui.on_pointer_move(point_result, &positions[i]),
			ui.id(fmt.tprintf("result-%d", i)),
			ui.focus_on_press(false),
			ui.selected(matched[i]),
			ui.h(Command_Row),
			ui.shrink(0),
			ui.w_full(),
			ui.px(11),
			ui.rounded(8),
			ui.border(0),
			ui.animated(
				.Bg,
				ui.tween(matched[i], k.duration(70), k.Ease, k.wash(.Ink, 0), k.wash(.Ink, 23)),
			),
			ui.on_click(run_command, c),
			ui.row(
				{
					ui.w_full(),
					ui.items(.Center),
					ui.gap(11),
					k.mark(k.harnesses[c.index].id, 20) if c.kind == .Harness else k.icon(c.icon, .Secondary_Text, 18),
					ui.column({ui.grow(1), ui.min_w(0), k.txt(c.title, .Body, wrap = false)}),
					ui.row({k.hide_below(360), k.caption(c.detail)}),
					ui.row(
						{
							ui.w(15),
							ui.animated(
								.Opacity,
								ui.tween(matched[i], k.duration(70), k.Ease, f32(0), f32(1)),
							),
							k.symbol("return", .Secondary_Text, 15, true),
						},
					),
				},
			),
		},
	)
}
fold_search :: proc(s: string) -> string {
	normalized := make([dynamic]u8, context.temp_allocator)
	for ch in strings.to_lower(strings.trim_space(s), context.temp_allocator) {
		letter := ch
		switch ch {
		case 'é', 'è', 'ê', 'ë':
			letter = 'e'
		case 'à', 'â':
			letter = 'a'
		case 'ô', 'ö':
			letter = 'o'
		case 'ù', 'û':
			letter = 'u'
		case 'ç':
			letter = 'c'
		case 'î', 'ï':
			letter = 'i'
		}
		if letter < 128 {append(&normalized, u8(letter))} else {append(&normalized, 0x3f)}
	}
	return string(normalized[:])
}
command_results :: proc(key: int) -> ui.Node {
	// Only the rail command changes when the sidebar stops fitting. Preserve
	// the highlighted destination even if its index moves past that command.
	previous: ^Command
	if (key ~ last_search_key) == 1 && ui.get(cursor_index) < matches_count {
		previous = results[ui.get(cursor_index)]
	}
	last_search_key = key
	term := fold_search(ui.get(query))
	group := ui.get(command_scopes.value)
	matches_count = 0
	scores: [Max_Commands]int
	for &c in commands {
		if c.kind == .Rail && ui.get(narrow) {continue}
		category := 1 if c.kind == .Destination else (2 if c.kind == .Harness else 3)
		if group != 0 && group != category {continue}
		score := 0
		if term != "" {
			title := fold_search(c.title)
			s, ok := ui.fuzzy_score(term, title)
			if ok {score = s + 50; if strings.has_prefix(title, term) {score += 200}} else if strings.contains(fold_search(c.alias), term) || strings.contains(fold_search(c.detail), term) {score = 1} else {continue}
		}
		at := matches_count
		for at > 0 &&
		    scores[at - 1] <
			    score {scores[at] = scores[at - 1]; results[at] = results[at - 1]; at -= 1}
		scores[at] = score; results[at] = &c; matches_count += 1
	}
	selected := 0
	if previous != nil {
		for c, i in results[:matches_count] {if c == previous {selected = i; break}}
	}
	ui.set(cursor_index, selected)
	ui.set(active_result, fmt.tprintf("result-%d", selected) if matches_count > 0 else "")
	if selected == 0 {ui.set(palette_scroll, f32(0))} else {reveal_command(selected)}
	if matches_count == 0 {
		return ui.column(
			{
				ui.w_full(),
				ui.items(.Center),
				ui.py(k.gap.lg),
				ui.gap(k.gap.sm),
				ui.live(.Polite),
				k.txt("No results", .Title),
				k.txt("Try another name or change the filter.", .Detail, .Muted),
				k.btn(
					"Clear search",
					ui.on_click(proc() {ui.set(query, ""); ui.focus(finder)}),
					.Secondary,
				),
			},
		)
	}
	rows := make([dynamic]ui.Arg, context.temp_allocator)
	append(&rows, ui.w_full(), ui.p(Command_Inset))
	for i in 0 ..< matches_count {append(&rows, command_row(results[i], i))}
	return ui.column(rows[:])
}
// zgx reports the usable size in logical points, including live zoom.
palette_width :: proc(_: rawptr) -> ui.Prop {
	w, _ := ui.window_size()
	return ui.w(f32(min(640, ui.get(w) - 32)))
}

palette_height :: proc(_: rawptr) -> ui.Prop {
	_, h := ui.window_size()
	// Reserve the search, scopes, shortcuts and clearance for the titlebar.
	return ui.max_h(f32(clamp(ui.get(h) - 200, 80, 312)))
}

command_dialog :: proc() -> ui.Node {
	return ui.modal(
		palette_open,
		{
			ui.label("Command palette"),
			ui.reactive_style(palette_width),
			ui.p(0),
			ui.rounded(k.radius.large),
			ui.bg(ui.rgba(0)),
			ui.dismiss_on_backdrop(),
			ui.autofocus(),
			ui.modal_placement(.Center, .Center, 16),
			ui.column(
				{
					ui.reactive_style(palette_width),
					ui.container(),
					ui.dir("rtl" if k.rtl else "ltr"),
					ui.bg(k.popup_fill()),
					ui.border(0.5),
					ui.border_color(k.surface_edge()),
					k.frost(),
					ui.rounded(k.radius.large),
					k.popup_shadow(),
					ui.row(
						{
							ui.w_full(),
							ui.h(54),
							ui.px(16),
							ui.gap(8),
							ui.items(.Center),
							k.icon(.Search, .Secondary_Text, 20),
							k.editor_input(
								{
									query,
									ui.active_descendant(active_result),
									ui.ref(finder),
									ui.label("Search commands"),
									ui.placeholder("Search commands…"),
									ui.placeholder_color(k.color(.Muted)),
									ui.color(k.color(.Ink)),
									ui.grow(1),
									ui.min_w(0),
									ui.h(32),
									ui.bg(ui.rgba(0)),
									ui.border(0),
									ui.on_submit(accept_command),
									ui.capture_keys(),
									ui.on_key(command_keys),
									k.ring(),
									ui.rounded(6),
									ui.px(7),
								},
								typ = .Reading,
							),
							k.action(
								.Close,
								"Close command palette",
								ui.on_click(toggle_commands),
							),
						},
					),
					ui.row({ui.px(14), ui.pb(11), k.segments(&command_scopes, "Filter results")}),
					k.line(),
					k.scroll(
						{
							ui.w_full(),
							ui.aria_role("listbox"),
							ui.aria_label("Results"),
							ui.reactive_style(palette_height),
							ui.overscroll_contain(),
							ui.switch_view(search_key, command_results),
						},
						Command_Fade,
						palette_scroll,
						measure_results,
					),
					k.line(),
					ui.row(
						{
							ui.h(42),
							k.hide_below(360),
							ui.px(15),
							ui.items(.Center),
							ui.gap(7),
							k.symbol("zeron-logo", .Muted, 18),
							k.space(),
							k.kbd("up"),
							k.kbd("down"),
							k.caption("Navigate"),
							ui.row({ui.w(6)}),
							k.kbd("return"),
							k.caption("Select"),
							ui.row({ui.w(6)}),
							k.kbd("escape"),
							k.caption("Close"),
						},
					),
				},
			),
		},
	)
}
