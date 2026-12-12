package studio

import k "../kit"
import "core:fmt"
import "core:testing"
import ui "libs:zgx"

// Use real text shaping and the native layout engine. A long label and
// a multiword action exercise the same setting in a pane and full page.
check_reflow :: proc(t: ^testing.T, width: f32, mirror: bool) {
	k.rtl = mirror
	defer {k.rtl = false}
	h := ui.headless(width, 600)
	defer k.shutdown()
	defer ui.destroy(h)
	k.configure(.Light, .Default, mirror)
	title :: "Project preferences"
	section :: "Appearance"
	label :: "Automatic updates for this workspace"
	action :: "Use comfortable layout"
	control := ui.ref()
	ui.mount(
		h,
		ui.column(
			{
				ui.theme(k.t.native),
				ui.dir("rtl" if mirror else "ltr"),
				ui.w_full(),
				ui.container(),
				k.page_frame(
					k.stack(
						{
							k.page_header(
								title,
								"Choose how the workspace looks.",
								k.btn("Reset", nil, .Secondary),
							),
							k.section(
								section,
								k.setting(
									label,
									"Check for updates when you open this workspace.",
									ui.row({ui.ref(control), k.btn(action, nil, .Secondary)}),
								),
							),
						},
					),
				),
			},
		),
	)
	ui.wait(h, 80)
	row, ok := ui.bounds(h, label)
	button, exists := ui.bounds(control)
	gutter := clamp((width - 576) / 2, 16, 32)
	testing.expect(t, ok && exists)
	for text in ([3]string{title, section, label}) {
		r, found := ui.bounds(h, text)
		start := width - r[0] - r[2] if mirror else r[0]
		testing.expect(
			t,
			found && abs(start - gutter) <= 1,
			fmt.tprintf("%s at %v (%.0f rtl %v)", text, r, width, mirror),
		)
	}
	testing.expect(
		t,
		button[0] >= gutter - 1 && button[0] + button[2] <= width - gutter + 1 && button[3] >= 24,
	)
	hint, has_hint := ui.bounds(h, "Check for updates when you open this workspace.")
	testing.expect(t, has_hint && hint[1] >= row[1] + row[3])
	stacked := button[1] >= hint[1] + hint[3] + k.gap.sm - 1
	testing.expect(
		t,
		stacked == (width <= 320),
		fmt.tprintf("setting at %.0f: %v %v", width, row, button),
	)
}

check_choice :: proc(t: ^testing.T, navigation, mirror: bool) {
	k.rtl = mirror
	defer {k.rtl = false}
	h := ui.headless(320, 320)
	defer k.shutdown()
	defer ui.destroy(h)
	if mirror {ui.report_system(h, {.Reduced_Motion})}
	k.configure(.Dark, .Default, mirror)
	options := [?]k.Option{{name = "Log"}, {name = "Working directory"}, {name = "All changes"}}
	c: k.Choice
	k.init_choice(&c, options[:], 1)
	before, after := ui.ref(), ui.ref()
	input, output := ui.state(""), ui.state("")
	group := k.tabs(&c, "Views") if navigation else k.segments(&c, "Scope")
	ui.mount(
		h,
		ui.column(
			{
				ui.w_full(),
				ui.dir("rtl" if mirror else "ltr"),
				ui.input({ui.ref(before), input}),
				group,
				ui.input({ui.ref(after), output}),
			},
		),
	)
	ui.wait(h, 64)
	testing.expect(t, ui.focus(before))
	testing.expect(t, ui.press_key(h, "Tab"))
	ui.wait(h, 32)
	testing.expect(t, ui.press_key(h, "ArrowLeft" if mirror else "ArrowRight"))
	ui.wait(h, 32)
	testing.expect(
		t,
		ui.get(c.value) == 2,
		fmt.tprintf("entry %v %v %d", navigation, mirror, ui.get(c.value)),
	)
	for key in ([3]string{"Home", "End", "Home"}) {
		testing.expect(t, ui.press_key(h, key))
		ui.wait(h, 32)
	}
	ui.wait(h, 300)
	b, ok := ui.bounds(options[0].target)
	r, mounted := ui.bounds(c.marker)
	testing.expect(
		t,
		ui.get(c.value) == 0 &&
		ok &&
		mounted &&
		abs(b[0] - r[0]) < 1 &&
		abs(b[2] - r[2]) < 1 &&
		abs((b[1] + b[3]) - (r[1] + r[3])) < 1 &&
		(r[3] == 2 if navigation else r[3] >= 24),
		fmt.tprintf("marker %v vs %v", r, b),
	)
	testing.expect(t, ui.press_key(h, "Tab"))
	testing.expect(t, ui.type_text(h, "next"))
	ui.wait(h, 32)
	testing.expect(t, ui.get(output) == "next")
}

check_narrow_path :: proc(t: ^testing.T, mirror: bool) {
	players, preview, appearance = {}, {}, {}
	k.rtl = mirror
	defer {k.rtl = false}
	h := ui.headless(320, 480)
	defer k.shutdown()
	defer {if night != nil {ui.release_bitmap(night); night = nil}}
	defer ui.destroy(h)
	ui.mount(h, app())
	ui.wait(h, 300)
	for item in categories {
		b, ok := ui.bounds(item.target)
		testing.expect(t, ok && b[0] >= 16 && b[0]+b[2] <= 304 && b[3] >= 24,
			fmt.tprintf("category %s %v", item.name, b))
	}
	for label in ([2]string{"Library", "Zeron v4"}) {
		b, ok := ui.bounds(h, label)
		testing.expect(
			t,
			ok &&
			b[0] >= 16 &&
			b[0] + b[2] <= 304 &&
			b[1] + b[3] < 480 &&
			(label != "Zeron v4" || b[3] <= 19),
			fmt.tprintf("%s %v", label, b),
		)
	}
	testing.expect(t, ui.press_key(h, "k", {.Cmd}))
	ui.wait(h, 300)
	for &item in scope_choices {
		b, ok := ui.bounds(item.target)
		testing.expect(
			t,
			ok && b[0] >= 16 && b[0] + b[2] <= 304,
			fmt.tprintf("%s %v", item.name, b),
		)
	}
	testing.expect(t, ui.type_text(h, "zzzzzz"))
	ui.wait(h, 48)
	testing.expect(t, ui.click(h, "Clear search"))
	ui.wait(h, 48)
	testing.expect(t, ui.type_text(h, "overlays"))
	ui.wait(h, 48)
	testing.expect(t, ui.press_key(h, "Enter"))
	ui.wait(h, 300)
	testing.expect(t, ui.get(page) == int(Page.Overlays))
	for control in ([2]ui.Ref{home_link, tool_row}) {
		b, ok := ui.bounds(control)
		testing.expect(
			t,
			ok && b[0] >= 86 && b[0] + b[2] <= 312 && b[2] >= 24,
			fmt.tprintf("toolbar %v rtl %v", b, mirror),
		)
	}
	for pos, i in ([2]^k.Menu_Position{&actions_popup, &details_position}) {
		label := "Open menu" if i == 0 else "Details"
		testing.expect(t, ui.click(h, label), label)
		ui.wait(h, 300)
		b, ok := ui.bounds(pos.popup)
		trigger, found := ui.bounds(pos.trigger)
		above := b[1] + b[3] <= trigger[1]
		below := b[1] >= trigger[1] + trigger[3]
		testing.expect(
			t,
			ok && found && ui.get(pos.open) && (above || below) &&
			ui.get(pos.above) == above && b[0] >= 0 && b[0]+b[2] <= 320 &&
			b[1] >= 0 && b[1]+b[3] <= 480,
			fmt.tprintf("%s rtl %v panel %v trigger %v", label, mirror, b, trigger),
		)
		testing.expect(t, ui.press_key(h, "Escape"))
		ui.wait(h, 250)
		testing.expect(t, !ui.get(pos.open))
	}
	ui.set(draft, "Keep this request")
	ui.set(show_modal, true)
	ui.wait(h, 300)
	for label in ([3]string{"Delete draft?", "Cancel", "Delete draft"}) {
		b, ok := ui.bounds(h, label)
		testing.expect(
			t,
			ok && b[0] >= 16 && b[0] + b[2] <= 304 && b[1] + b[3] < 480,
			fmt.tprintf("%s %v", label, b),
		)
	}
	testing.expect(t, ui.press_key(h, "Escape"))
	ui.wait(h, 300)
	testing.expect(t, !ui.get(show_modal) && ui.get(draft) == "Keep this request")
	ui.set(show_modal, true)
	ui.wait(h, 300)
	testing.expect(t, ui.press_key(h, "Enter"))
	ui.wait(h, 300)
	testing.expect(
		t,
		!ui.get(show_modal) && ui.get(draft) == "Keep this request",
		"Default action keeps the draft",
	)
	go(&pages[.Materials])
	ui.wait(h, 80)
	ui.set(position.value, f32(0))
	ui.wait(h, 64)
	first, has_first := ui.bounds(material_sample)
	ui.set(position.value, f32(1))
	ui.wait(h, 64)
	last, has_last := ui.bounds(material_sample)
	testing.expect(
		t,
		has_first &&
		has_last &&
		first[0] >= 16 &&
		last[0] > first[0] &&
		last[0] + last[2] <= 304 &&
		last[2] >= 220,
		fmt.tprintf("material travel %v %v", first, last),
	)
	go(&pages[.Space])
	ui.wait(h, 80)
	ui.set(sample_width.value, f32(0))
	ui.wait(h, 64)
	testing.expect(
		t,
		ui.get(sample_points) == 244,
		fmt.tprintf("measured %d", ui.get(sample_points)),
	)
	testing.expect(t, ui.focus(sample_width.target))
	testing.expect(t, ui.press_key(h, "ArrowLeft" if mirror else "ArrowRight"))
	ui.wait(h, 64)
	testing.expect(
		t,
		ui.get(sample_width.focused) && ui.get(sample_points) > 244,
		fmt.tprintf(
			"rtl %v value %v points %v focused %v",
			mirror,
			ui.get(sample_width.value),
			ui.get(sample_points),
			ui.get(sample_width.focused),
		),
	)

	go(&pages[.Interaction])
	ui.wait(h, 64)
	ui.form_submit(agent_form)
	first_save := save_ticket
	ui.wait(h, 100)
	for label in ([3]string{"Saving…", "Cancel", "Save"}) {
		b, ok := ui.bounds(h, label)
		testing.expect(
			t,
			ok && b[0] >= 16 && b[0] + b[2] <= 304,
			fmt.tprintf("pending %s %v", label, b),
		)
	}
	ui.form_submit(agent_form)
	testing.expect(
		t,
		ui.get(agent_form.pending) && save_ticket == first_save,
		"Save while pending must not submit twice",
	)
	cancel_save()
	go(&pages[.Settings])
	ui.wait(h, 80)
	for &item in densities {
		b, ok := ui.bounds(item.target)
		testing.expect(
			t,
			ok && b[0] >= 16 && b[0] + b[2] <= 304 && b[3] >= 24,
			fmt.tprintf("density %s %v", item.name, b),
		)
	}
	for &item in accents {
		b, ok := ui.bounds(item.target)
		testing.expect(
			t,
			ok && b[0] >= 16 && b[0] + b[2] <= 304 && b[2] >= 24,
			fmt.tprintf("accent %s %v", item.name, b),
		)
	}

}

// Exercise both mounts as a pane grows through the gutter transition.
// A larger canvas must never cause a narrower reading column.
check_frame_sweep :: proc(t: ^testing.T) {
	h := ui.headless(750, 420)
	defer k.shutdown()
	defer ui.destroy(h)
	k.configure(.Dark, .Default, false)
	width := ui.state(f64(600))
	content, dock := ui.ref(), ui.ref()
	ui.mount(
		h,
		ui.column(
			{
				ui.container(),
				ui.w(width),
				k.page_frame(ui.row({ui.ref(content), ui.w_full(), ui.h(20)})),
				k.page_frame(ui.row({ui.ref(dock), ui.w_full(), ui.h(20)}), dock = true),
			},
		),
	)
	previous := f32(0)
	for w in 600 ..= 670 {
		ui.set(width, f64(w))
		ui.wait(h, 32)
		a, ok := ui.bounds(content)
		b, found := ui.bounds(dock)
		gutter := clamp((f32(w) - 576) / 2, 16, 32)
		testing.expect(
			t,
			ok &&
			found &&
			a[2] >= previous &&
			abs(a[0] - gutter) < 1 &&
			abs(a[2] + 2 * gutter - f32(w)) < 1 &&
			a[0] == b[0] &&
			a[2] == b[2],
			fmt.tprintf("pane %d content %v dock %v", w, a, b),
		)
		previous = a[2]
	}
}

check_page_edges :: proc(t: ^testing.T, width: f32) {
	players, preview, appearance = {}, {}, {}
	h := ui.headless(width, 800)
	defer k.shutdown()
	defer {if night != nil {ui.release_bitmap(night); night = nil}}
	defer ui.destroy(h)
	ui.mount(h, app())
	ui.set(rail_open, false)
	ui.wait(h, 340)
	if width < 320 {
		b, ok := ui.bounds(tool_row)
		testing.expect(
			t,
			ok && b[0] >= 86 && b[0] + b[2] <= width - 7,
			fmt.tprintf("tools %.0f %v", width, b),
		)
		return
	}
	edges: [k.Page_Width]f32
	for m, id in pages {
		if id == .Home {continue}
		go(&pages[id])
		ui.wait(h, 48)
		heading, ok := ui.describe(h, m.title)
		testing.expect(t, ok && heading.level == 1, m.title)
		b, found := ui.bounds(h, m.title)
		first, first_ok := ui.bounds(guide_items[0].target)
		description, has_description := ui.bounds(h, m.hint)
		testing.expect(t, first_ok && has_description && abs(b[0] - first[0]) < 1 &&
			first[1] >= description[1] + description[3] + k.gap.sm,
			fmt.tprintf("%s title %v hint %v tabs %v", m.slug, b, description, first))
		group := column_width(m)
		if edges[group] == 0 {edges[group] = b[0]}
		testing.expect(t, found && abs(b[0] - edges[group]) < 1, m.title)
		if id == .Settings || id == .Controls || id == .Motion {
			row := "Theme" if id == .Settings else "Scope" if id == .Controls else "Number Flip"
			box, exists := ui.bounds(h, row)
			testing.expect(
				t,
				exists && abs(box[0] - b[0]) < 1,
				fmt.tprintf("%s: %v vs %v", row, box, b),
			)
		}
	}
}

// The presence of a highlight or a live binding must not change the
// available line length, even before the next chunk arrives.
check_reading :: proc(t: ^testing.T, width: f32, mirror: bool) {
	h := ui.headless(width, 900)
	defer k.shutdown()
	defer ui.destroy(h)
	k.configure(.Light, .Default, mirror)
	body :: "Choose a project and review all of the pending changes before you continue."
	plain :: "The workspace keeps the selected project open while you review the pending changes and prepare a reply."
	lead :: "Review the changes in "
	link :: "layout.odin"
	tail :: " before sending your reply to make sure the setting still fits in the available space."
	live :: "The agent is reviewing the files you selected and preparing a summary of the changes made to the workspace."
	output := ui.state("Starting")
	ui.mount(h, k.stack({
		ui.theme(k.t.native),
		ui.dir("rtl" if mirror else "ltr"),
		k.prose(plain),
		k.transcript_line(lead, link, tail),
		k.stream_output(output, .Complete, k.btn("Retry", nil)),
		k.txt(body, .Body),
		k.caption(body + " Metadata"),
		k.diff_row(42, false, "return value", true),
	}))
	ui.wait(h, 32)
	ui.set(output, live)
	ui.wait(h, 64)
	measure := min(width, f32(k.Measure))
	for sample in ([3]string{plain, lead + link + tail, live}) {
		b, ok := ui.bounds(h, sample, 1)
		start := width - b[0] - b[2] if mirror else b[0]
		testing.expect(t, ok && abs(start) < 1 && abs(b[2] - measure) < 1 && b[3] >= 2 * k.type_scale[.Reading].height - 1,
			fmt.tprintf("reading %.0f rtl %v %s %v", width, mirror, sample, b))
	}
	if width == 310 {
		b, found := ui.bounds(h, body)
		c, ok := ui.bounds(h, body + " Metadata")
		testing.expect(t, found && b[3] >= 2 * k.type_scale[.Body].height - 1)
		testing.expect(t, ok && c[3] <= k.type_scale[.Detail].height + 1 && c[2] <= width)
	}
	code, exists := ui.bounds(h, "return value")
	for token in ([2]string{"42", "+"}) {
		b, ok := ui.bounds(h, token)
		testing.expect(t, ok && exists && abs(b[1] - code[1]) < 1 && abs(b[3] - k.compact_code.height) < 1 && abs(code[3] - b[3]) < 1,
			fmt.tprintf("compact diff %v %v", b, code))
	}
}

check_help :: proc(t: ^testing.T, mirror: bool) {
	h := ui.headless(310, 480)
	defer k.shutdown()
	defer ui.destroy(h)
	k.configure(.Dark, .Default, mirror)
	help :: "Use a name that everyone on your team can recognize in their project list."
	correction :: "Choose a different project name. This name is already in use by another workspace."
	form := ui.form([Name_Field]ui.Form_Value{.Name = "Example"}, [Name_Field]ui.Form_Check{
		.Name = proc(_: ^ui.Form) -> string {return correction},
	})
	ui.mount(h, k.stack({
		ui.theme(k.t.native),
		ui.dir("rtl" if mirror else "ltr"),
		ui.on_cleanup(proc(data: rawptr) {ui.release_form((^ui.Form)(data))}, form),
		k.form_input(form, Name_Field.Name, "Project name", "Example", help),
		k.btn("Continue", nil),
	}))
	for message, i in ([2]string{help, correction}) {
		if i == 1 {ui.form_submit(form)}
		ui.wait(h, 64)
		b, ok := ui.bounds(h, message)
		action, found := ui.bounds(h, "Continue")
		testing.expect(t, ok && found && b[0] >= 0 && b[0]+b[2] <= 310 &&
			b[3] >= 2*k.type_scale[.Detail].height - 1 && action[1] >= b[1]+b[3],
			fmt.tprintf("%s %v action %v", message, b, action))
	}
}

check_long_choice :: proc(t: ^testing.T, mirror: bool) {
	k.rtl = mirror
	defer {k.rtl = false}
	h := ui.headless(310, 480)
	defer k.shutdown()
	defer ui.destroy(h)
	ui.report_system(h, {.Reduced_Motion})
	k.configure(.Dark, .Default, mirror)
	label :: "Ask for permission before changing files in this workspace"
	options := [?]k.Option{{name = "Always"}, {name = label}, {name = "Never"}}
	choice: k.Choice
	k.init_choice(&choice, options[:], 1)
	ui.mount(h, ui.column({
		ui.theme(k.t.native),
		ui.dir("rtl" if mirror else "ltr"),
		ui.w_full(),
		ui.p(16),
		k.setting("Workspace", "Choose how changes are applied.", k.dropdown(&choice, "Permissions")),
	}))
	ui.wait(h, 64)
	trigger, ok := ui.bounds(choice.anchor)
	text, visible := ui.bounds(h, label)
	sem, found := ui.describe(h, choice.anchor)
	testing.expect(t, found && sem.description == label)
	testing.expect(
		t,
		ok && visible && trigger[0] >= 16 && trigger[0]+trigger[2] <= 294 &&
		text[0] >= trigger[0] && text[0]+text[2] <= trigger[0]+trigger[2] &&
		abs(text[3] - k.type_scale[.Label].height) < 1,
		fmt.tprintf("trigger %v label %v", trigger, text),
	)
	testing.expect(t, ui.focus(choice.anchor))
	testing.expect(t, ui.press_key(h, "ArrowDown"))
	ui.wait(h, 250)
	panel, open := ui.bounds(choice.menu.popup)
	row, exists := ui.bounds(options[1].target)
	testing.expect(
		t,
		open && exists && panel[0] >= 0 && panel[0]+panel[2] <= 310 &&
		row[1] >= panel[1] && row[1]+row[3] <= panel[1]+panel[3] &&
		row[3] >= 2*k.type_scale[.Label].height,
		fmt.tprintf("panel %v selected row %v", panel, row),
	)
	testing.expect(t, ui.press_key(h, "Escape"))
	ui.wait(h, 250)
	testing.expect(t, !ui.get(choice.open))
	// Escape restores keyboard access to the trigger. Reopening starts
	// from the selected row, so one arrow reaches the last option.
	testing.expect(t, ui.press_key(h, "ArrowUp"))
	ui.wait(h, 250)
	testing.expect(t, ui.get(choice.open))
	testing.expect(t, ui.press_key(h, "ArrowDown"))
	testing.expect(t, ui.press_key(h, "Enter"))
	ui.wait(h, 250)
	testing.expect(t, !ui.get(choice.open) && ui.get(choice.value) == 2)
}

// During a shell rebuild even the first frame should use the current
// button's geometry. Settled bounds alone miss a flight from offscreen.
check_marker :: proc(t: ^testing.T, c: ^k.Choice, line: bool) {
	item := c.items[ui.get(c.value)]
	b, found := ui.bounds(item.target)
	m, mounted := ui.bounds(c.marker)
	testing.expect(
		t,
		found &&
		mounted &&
		abs(m[0] - b[0]) < 1 &&
		abs(m[2] - b[2]) < 1 &&
		abs((m[1] + m[3]) - (b[1] + b[3])) < 1 &&
		abs(m[3] - (2 if line else b[3])) < 1,
		fmt.tprintf("%s marker %v vs button %v", item.name, m, b),
	)
}

check_appearance_motion :: proc(t: ^testing.T, h: ui.Headless) {
	changes := [?]proc(){
		theme, theme, density, density,
		proc() {choose_window_material(&material_items[int(k.Material.Clear)])},
		proc() {choose_window_material(&material_items[int(k.Material.Solid)])},
	}
	for change in changes {
		change()
		for dt in ([4]f64{16, 16, 48, 144}) {
			ui.wait(h, dt)
			check_marker(t, &variants, false)
			check_marker(t, &guide, true)
		}
	}
	// A genuine choice still travels between its neighbours.
	for c in ([2]^k.Choice{&variants, &guide}) {
		before, _ := ui.bounds(c.marker)
		k.choose(&c.items[1])
		ui.wait(h, 48)
		mid, _ := ui.bounds(c.marker)
		end, _ := ui.bounds(c.items[1].target)
		testing.expect(
			t,
			before[0] < mid[0] && mid[0] < end[0],
			fmt.tprintf("expected travel: %v %v %v", before, mid, end),
		)
		ui.wait(h, 200)
		check_marker(t, c, c == &guide)
		k.choose(&c.items[0])
		ui.wait(h, 240)
	}
}

// Exercise the entire detail page at the two sides of the layout change.
// The form and the Usage text have the same leading edge. Code stays LTR.
check_presentation :: proc(t: ^testing.T, width: f32, mirror: bool) {
	players, preview, appearance = {}, {}, {}
	k.rtl = mirror
	defer {k.rtl = false}
	h := ui.headless(width, 980)
	defer k.shutdown()
	defer {if night != nil {ui.release_bitmap(night); night = nil}}
	defer ui.destroy(h)
	ui.mount(h, app())
	ui.set(rail_open, false)
	ui.wait(h, 300)
	go(&pages[.Fields])
	ui.wait(h, 96)
	title, has_title := ui.bounds(h, "Single line")
	field, ok := ui.bounds(ui.form_field(project_form, Name_Field.Name).ref)
	area, found := ui.bounds(notes_editor)
	code, has_code := ui.bounds(h, field_code)
	ui.set(notes, "Persistent note")
	k.choose(&guide_items[1])
	ui.wait(h, 64)
	heading, has_heading := ui.bounds(h, "When to use it")
	text, has_intent := ui.bounds(h, usage[.Fields].intent)
	stacked := text[1] >= heading[1] + heading[3] + k.gap.sm - 1
	testing.expect(
		t,
		has_title &&
		has_heading &&
		has_intent &&
		abs(title[0] - heading[0]) < 1 &&
		abs(field[0] - text[0]) < 1 &&
		abs(field[2] - text[2]) < 1 &&
		stacked == (width <= 600),
		fmt.tprintf(
			"width %.0f rtl %v heading %v input %v usage %v",
			width,
			mirror,
			heading,
			field,
			text,
		),
	)
	testing.expect(
		t,
		ok &&
		found &&
		has_code &&
		abs(field[0] - area[0]) < 1 &&
		abs(field[2] - area[2]) < 1 &&
		field[2] > 220,
	)
	testing.expect(t, code[0] >= field[0] && code[0] + code[2] <= field[0] + field[2] + 1)
	k.choose(&guide_items[0])
	ui.wait(h, 64)
	testing.expect(t, ui.get(notes) == "Persistent note" && ui.mounted(notes_editor))
	go(&pages[.Buttons])
	ui.wait(h, 64)
	for &item, index in variant_items {
		k.choose(&item)
		ui.wait(h, 48)
		b, visible := ui.bounds(h, button_examples[k.Variant(index)].label)
		snippet, copied := ui.bounds(h, button_code())
		testing.expect(
			t,
			visible &&
			copied &&
			b[0] >= field[0] - 1 &&
			b[0] + b[2] <= field[0] + field[2] + 1 &&
			b[1] + b[3] < snippet[1],
			fmt.tprintf("%s preview %v code %v", item.name, b, snippet),
		)
	}
}

// A Library preview is a drawing inside a single destination. None of its
// example controls should compete with the link or the next Tab stop.
check_gallery :: proc(t: ^testing.T) {
	h := ui.headless(600, 800)
	defer k.shutdown()
	defer ui.destroy(h)
	k.configure(.Dark, .Default, false)
	k.init_assets()
	before, after := ui.ref(), ui.ref()
	value := ui.state("")
	targets: [Page]ui.Ref
	children := make([dynamic]ui.Arg, context.temp_allocator)
	append(&children, ui.w(264), ui.container(), ui.input({ui.ref(before), ui.state("")}))
	for id in Page {
		if id == .Home {continue}
		targets[id] = ui.ref()
		append(
			&children,
			ui.column(
				{
					ui.aria_hidden(),
					ui.pointer_events(false),
					ui.ref(targets[id]),
					ui.w_full(),
					ui.shrink(0),
					ui.items(.Center),
					sample(id),
				},
			),
		)
	}
	append(&children, ui.input({ui.ref(after), value}))
	ui.mount(h, ui.column(children[:]))
	ui.wait(h, 120)
	for target, id in targets {
		if id == .Home {continue}
		b, ok := ui.bounds(target)
		testing.expect(t, ok && b[3] > 0 && b[3] <= 116, fmt.tprintf("%v preview %v", id, b))
	}
	testing.expect(t, ui.focus(before))
	testing.expect(t, ui.press_key(h, "Tab"))
	testing.expect(t, ui.type_text(h, "next"))
	testing.expect(t, ui.get(value) == "next")
}
