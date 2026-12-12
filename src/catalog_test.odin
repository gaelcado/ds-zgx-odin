package studio

import k "../kit"
import "core:fmt"


import "core:testing"
import ui "libs:zgx"

@(test)
edge_fade :: proc(t: ^testing.T) {
	for sample in ([?][3]f32{{-8,0,24}, {6,6,24}, {50,24,24}, {91,24,9}, {112,24,0}}) {
		top, bottom := k.fade_depths(sample[0], 200, 100, 24)
		testing.expect(t, top == sample[1] && bottom == sample[2])
	}
	top, bottom := k.fade_depths(10, 70, 100, 24)
	testing.expect(t, top == 0 && bottom == 0)
}

@(test)
palettes :: proc(t: ^testing.T) {
	for mode in k.Mode {for a in k.Accent {
			p := k.palette(mode, a)
			for fg in ([8]k.Role{.Ink, .Secondary_Text, .Muted, .Link, .Success, .Info, .Danger, .Caution}) {
				for bg in ([4]k.Role{.Panel, .Rail, .Canvas, .Recess}) {testing.expect(t, k.contrast(p[fg], p[bg]) >= 4.5)}
			}
			paper := k.mix(p[.Panel], p[.Ink], 0.05) if mode == .Dark else p[.Panel]
			for fg in ([7]k.Role{.Muted, .Info, .Danger, .Caution, .Success, .Link, .Secondary_Text}) {
				testing.expect(t, k.contrast(p[fg], paper) >= 4.5)
				testing.expect(t, k.contrast(p[fg], k.mix(paper, p[fg], 24.0 / 255)) >= 4.5)
			}
			testing.expect(t, k.contrast(p[.Link], paper) >= 3)
			testing.expect(t, k.contrast(p[.Primary], p[.On_Primary]) >= 4.5)
			testing.expect(t, k.contrast(p[.Accent], p[.On_Accent]) >= 4.5)
		}}
	for name in k.names {testing.expect(t, k.find_symbol(name) != nil, name)}
}

@(test)
typography_contract :: proc(t: ^testing.T) {
	scale := k.type_scale
	testing.expect(t, scale[.Label] == k.Face{13, 18, 500, 0, .Sans})
	testing.expect(t, scale[.Detail] == k.Face{12, 16, 400, 0.06, .Sans})
	testing.expect(t, scale[.Reading] == k.Face{15, 24, 400, 0, .Sans})
	testing.expect(t, scale[.Code] == k.Face{13, 20, 400, 0, .Mono})
	testing.expect(t, k.compact_code == k.Face{11, 16, 400, 0, .Mono})
	for f, id in scale {
		testing.expect(t, f.height > f.size && f.size >= 12)
		if id != .Code {
			testing.expect(t, f.family == .Sans)
			if id != .Display {
				larger := scale[k.Type(int(id) - 1)]
				testing.expect(t, larger.size > f.size)
			}
		}
		if id <= .Title {testing.expect(t, f.weight == 600 && f.tracking < 0)}
		if id == .Reading || id == .Body {
			testing.expect(t, f.weight == 400 && f.height >= 1.5 * f.size)
		}
		// Check what reaches a ZGX node, including the caller's own arguments.
		args := k.face_args(f, {ui.wrap(), "Example"})
		expected := [?]ui.Prop{
			ui.font(f.family), ui.text_size(f.size), ui.weight(f.weight),
			ui.line_height(f.height), ui.letter_spacing(f.tracking), ui.wrap(),
		}
		for prop in expected {
			found := false
			for arg in args {if value, ok := arg.(ui.Prop); ok && value == prop {found = true}}
			testing.expect(t, found, fmt.tprintf("%v missing %v", id, prop))
		}
		testing.expect(t, len(args) == 7 && args[6].(string) == "Example")
	}
}

check_glass_text :: proc(t: ^testing.T) {
	desktop := ui.rgb(0xffffff) if k.t.mode == .Dark else ui.rgb(0)
	rail := k.over(k.surface(.Rail), desktop)
	canvas := k.over(k.surface(.Canvas), rail)
	tile := k.over(k.surface(.Tile), canvas)
	for bg in ([7]k.Color{rail, canvas, tile, k.over(k.paper_fill(), tile), k.over(k.surface(.Composer), canvas), k.over(k.surface(.Inset), tile), k.over(k.surface(.Inset), k.over(k.paper_fill(), tile))}) {
		for role in ([3]k.Role{.Ink, .Secondary_Text, .Muted}) {
			testing.expect(
				t,
				k.contrast(k.color(role), bg) >= 4.5,
				fmt.tprintf(
					"%v %v %v %v %v",
					k.t.mode,
					k.current_material(),
					role,
					k.hex(bg),
					k.contrast(k.color(role), bg),
				),
			)
		}
	}
}

@(test)
catalog :: proc(t: ^testing.T) {
	check_flip(t)
	check_gallery(t)
	check_frame_sweep(t)
	for width in ([4]f32{233,310,930,1250}) {check_page_edges(t,width)}
	for mirror in ([2]bool{false, true}) {
		for nav in ([2]bool{true, false}) {check_choice(t, nav, mirror)}
		for width in ([4]f32{320, 600, 601, 960}) {check_presentation(t, width, mirror)}
		check_reading(t, 310, mirror)
		check_reading(t, 820, mirror)
		check_help(t, mirror)
		check_long_choice(t, mirror)
		for width in ([5]f32{310, 320, 465, 639, 640}) {check_reflow(t, width, mirror)}
	}
	check_catalog(t)
	check_narrow_path(t, false)
	check_narrow_path(t, true)
	check_layout(t, 465, 330, 1)
	check_layout(t, 465, 330, 1, true)
	check_layout(t, Rail_Width + Min_Canvas - 1, 520, 2)
	check_layout(t, Rail_Width + Min_Canvas, 520, 2)
	check_layout(t, 930, 660, 2)
	check_layout(t, 1860, 1320, 4)
}

check_flip :: proc(t: ^testing.T) {
	h := ui.headless(300, 100)
	defer k.shutdown()
	defer ui.destroy(h)
	check_materials(t)
	ui.report_system(h, {.More_Contrast})
	check_materials(t)
	ui.report_system(h)
	k.configure(.Dark, .Default, false)
	v, box := ui.state(99), ui.ref()
	// Use the same mount trigger as each new digit pair. A live tween
	// must progress through intermediate frames, not jump on mount.
	run,probe := ui.state(false),ui.ref()
	ui.mount(h, ui.row({ui.row({ui.ref(box), k.number_flip(v)}),
		ui.row({ui.ref(probe),ui.on_mount(k.begin_motion,rawptr(run)),
			ui.animated(.W,ui.tween(run,k.duration(k.Flip_Ms),"outQuint",f32(1),f32(100)))})}))
	ui.wait(h, 48)
	if .Reduced_Motion not_in ui.prefers(){
		b,found:=ui.bounds(probe)
		testing.expect(t,found && b[2]>1 && b[2]<100,fmt.tprintf("digit mount %v",b))
	}
	before, ok := ui.bounds(box)
	testing.expect(t, ok && before[2] > 12)
	ui.set(v, 100)
	ui.wait(h, 50)
	mid, _ := ui.bounds(box)
	ui.wait(h, 800)
	after, _ := ui.bounds(box)
	testing.expect(t, after[2] > before[2])
	if .Reduced_Motion not_in ui.prefers() {
		testing.expect(t, mid[2] > before[2] && mid[2] < after[2])
	}
	// Interrupt both staggered carries before the units column lands.
	ui.set(v, 99)
	ui.wait(h, 38)
	ui.set(v, 101)
	ui.wait(h, 27)
	ui.set(v, 98)
	ui.wait(h, 850)
	rest, found := ui.bounds(box)
	testing.expect(t,found && rest[2] == before[2] && ui.has_text(h,"98"))
	ui.set(v, 8888)
	ui.wait(h, 32)
	wide, _ := ui.bounds(box)
	testing.expect(t, wide[2] > after[2])
	ui.set(v, 111)
	ui.wait(h, 32)
}

check_catalog :: proc(t: ^testing.T) {
	h := ui.headless(1160, 820)
	defer k.shutdown()
	defer {if night != nil {ui.release_bitmap(night); night = nil}}
	defer ui.destroy(h)
	ui.mount(h, app())
	ui.wait(h, 32)
	testing.expect(t, ui.has_text(h, "Library"))
	testing.expect(t, k.face_shader != nil && k.t.native != nil)
	testing.expect(t, ui.get(library_offset) == 0)
	ui.wait(h, 300)
	ui.set(rail_offset, f32(240))
	ui.wait(h, 80)
	theme()
	ui.wait(h, 16)
	check_marker(t, &collection, true)
	ui.wait(h, 80)
	testing.expect(
		t,
		abs(ui.get(rail_offset) - 240) < 1,
		fmt.tprintf("theme rail %v", ui.get(rail_offset)),
	)
	theme()
	ui.wait(h, 96)
	ui.set(rail_open, false)
	ui.wait(h, 250)
	testing.expect(t, !ui.mounted(active_nav))
	testing.expect(t, ui.press_key(h, "k", {.Cmd}))
	ui.wait(h, 250)
	testing.expect(t, ui.get(palette_open) && matches_count == Max_Commands)
	testing.expect(t, ui.press_key(h, "ArrowUp"))
	ui.wait(h, 420)
	testing.expect(t, ui.get(cursor_index) == Max_Commands - 1 && ui.get(palette_scroll) > 0)
	testing.expect(t, ui.press_key(h, "ArrowDown"))
	ui.wait(h, 32)
	testing.expect(t, ui.get(cursor_index) == 0)
	testing.expect(t, ui.press_key(h, "ArrowDown"))
	ui.wait(h, 32)
	testing.expect(t, ui.get(active_result) == "result-1")
	testing.expect(t, ui.press_key(h, "Escape"))
	ui.wait(h, 250)
	testing.expect(t, ui.press_key(h, "k", {.Cmd}))
	ui.wait(h, 250)
	testing.expect(t, ui.get(cursor_index) == 0 && ui.get(active_result) == "result-0")
	k.choose(&scope_choices[3])
	ui.wait(h, 96)
	testing.expect(t, ui.hover_over(h, "Change density"))
	ui.wait(h, 48)
	testing.expect(
		t,
		ui.get(cursor_index) == 1,
		fmt.tprintf("pointer result %d", ui.get(cursor_index)),
	)
	testing.expect(t, ui.press_key(h, "ArrowDown"))
	ui.wait(h, 48)
	testing.expect(t, ui.get(cursor_index) == 2)
	testing.expect(t, ui.hover_over(h, "Change density"))
	ui.wait(h, 32)
	testing.expect(t, ui.press_key(h, "Enter"))
	ui.wait(h, 250)
	testing.expect(t, !ui.get(palette_open) && k.t.compact)
	density()
	ui.wait(h, 64)
	toggle_commands()
	ui.wait(h, 250)
	for _ in 0 ..< 3 {testing.expect(t, ui.press_key(h, "Tab")); ui.wait(h, 32)}
	testing.expect(t, ui.type_text(h, "zzzzzzzzzz"))
	ui.wait(h, 32)
	testing.expect(t, matches_count == 0 && ui.has_text(h, "No results"))
	testing.expect(t, ui.press_key(h, "Escape"))
	ui.wait(h, 240)
	testing.expect(t, !ui.get(palette_open) && !ui.get(rail_open))
	ui.set(rail_open, true)
	ui.wait(h, 240)
	testing.expect(
		t,
		abs(ui.get(rail_offset) - 240) < 1,
		fmt.tprintf("reopened rail %v", ui.get(rail_offset)),
	)
	ui.set(rail_offset, f32(0))
	ui.wait(h, 64)
	testing.expect(t, night != nil && k.fonts_loaded && k.t.native != nil)
	testing.expect(t, scope.material == .Solid && k.t.mode == .Dark)
	testing.expect(t, k.antigravity != nil && k.loaders[0] != nil && k.loaders[1] != nil)
	foundations, has_foundations := ui.bounds(h, "Foundations")
	components, has_components := ui.bounds(h, "Components")
	interfaces, has_interfaces := ui.bounds(h, "Interfaces")
	testing.expect(t, has_foundations && has_components && has_interfaces)
	testing.expect(t, foundations[1] < components[1] && components[1] < interfaces[1])
	testing.expect(t, ui.focus(categories[1].target))
	testing.expect(t, ui.press_key(h, "ArrowRight"))
	ui.wait(h, 32)
	testing.expect(t, ui.get(collection.value) == 2)
	ui.toggle(saved[.Buttons])
	ui.wait(h, 32)
	testing.expect(t, ui.get(saved[.Buttons]))
	ui.toggle(only_saved)
	ui.wait(h, 32)
	testing.expect(t, ui.get(only_saved) && ui.get(counts[0]) == 1 && ui.get(counts[1]) == 0)
	ui.toggle(list_mode)
	ui.wait(h, 32)
	testing.expect(t, ui.get(list_mode))
	ui.toggle(saved[.Buttons])
	ui.wait(h, 32)
	testing.expect(t, ui.has_text(h, "No favorites in this selection"))
	testing.expect(t, ui.click(h, "Show all"))
	ui.wait(h, 32)
	testing.expect(t, !ui.get(only_saved) && ui.get(collection.value) == 0)
	ui.toggle(list_mode)
	ui.wait(h, 32)
	// Keep the Interfaces header on screen, distinct from the Library filter.
	ui.set(nav_sections[1].open, false)
	ui.wait(h, 250)
	section := &nav_sections[2]
	testing.expect(t, ui.get(section.angle) == 90 && ui.get(section.visible) == section.index)
	testing.expect(t, ui.click(h, "Interfaces"))
	ui.wait(h, 64)
	testing.expect(t, !ui.get(section.open))
	if .Reduced_Motion not_in ui.prefers() {
		angle := ui.get(section.angle)
		testing.expect(t, angle > 0 && angle < 90)
		testing.expect(t, ui.click(h, "Interfaces"))
		ui.wait(h, 64)
		testing.expect(t, ui.get(section.angle) > angle && ui.get(section.angle) < 90)
		testing.expect(t, ui.click(h, "Interfaces"))
	}
	ui.wait(h, 240)
	testing.expect(t, ui.get(section.visible) == -1 && ui.get(section.angle) == 0)
	testing.expect(t, ui.get(nav_sections[0].angle) == 90)
	testing.expect(t, ui.click(h, "Interfaces"))
	ui.wait(h, 240)
	testing.expect(t, ui.get(section.visible) == section.index && ui.get(section.angle) == 90)
	ui.report_system(h, {.Reduced_Motion})
	ui.wait(h, 64)
	testing.expect(t, ui.click(h, "Interfaces"))
	ui.wait(h, 32)
	testing.expect(t, ui.get(section.visible) == -1 && ui.get(section.angle) == 0)
	ui.report_system(h)
	ui.wait(h, 64)
	ui.set(nav_sections[1].open, true)
	ui.wait(h, 250)
	// Opening the library card also reveals its destination in the rail.
	testing.expect(t, ui.focus(categories[3].target))
	testing.expect(t, ui.press_key(h, "Enter"))
	ui.wait(h, 240)
	testing.expect(t, ui.get(collection.value) == 3)
	testing.expect(t, ui.click(h, "Composer"))
	ui.wait(h, 240)
	testing.expect(t, ui.get(page) == int(Page.Composer))
	testing.expect(
		t,
		ui.get(section.open) && ui.get(section.visible) == section.index && ui.get(section.angle) == 90,
	)
	testing.expect(t, ui.click(h, "Claude Code"))
	ui.wait(h, 280)
	testing.expect(
		t,
		ui.get(models.open) && ui.get(models.menu.above) && k.menu_above(&models.menu),
	)
	testing.expect(t, ui.press_key(h, "Escape"))
	ui.wait(h, 280)
	testing.expect(t, !ui.get(models.open))
	testing.expect(t, ui.click(h, "Code review"))
	ui.wait(h, 32)
	testing.expect(t, ui.get(attached) && !ui.get(empty_draft))
	ui.toggle(attached)
	ui.wait(h, 32)
	testing.expect(t, !ui.get(attached))
	ui.toggle(attachment_menu)
	ui.wait(h, 240)
	testing.expect(t, ui.click(h, "Attach layout.odin"))
	ui.wait(h, 240)
	testing.expect(t, ui.get(attached))
	testing.expect(t, ui.focus(editor))
	ui.set(draft, "Write ✨ here")
	ui.set_selection_bytes(editor, len("Write ✨"))
	testing.expect(t, ui.press_key(h, "k", {.Cmd}))
	ui.wait(h, 250)
	testing.expect(t, ui.get(palette_open))
	testing.expect(t, ui.type_text(h, "settings"))
	ui.wait(h, 64)
	testing.expect(t, matches_count > 0 && results[0].title == "Settings")
	testing.expect(t, ui.press_key(h, "Escape"))
	ui.wait(h, 300)
	testing.expect(t, !ui.get(palette_open))
	testing.expect(t, ui.type_text(h, " again"))
	ui.wait(h, 32)
	testing.expect(t, ui.get(draft) == "Write ✨ again here", ui.get(draft))
	testing.expect(t, ui.focus(editor))
	testing.expect(t, ui.press_key(h, "Enter"))
	ui.wait(h, 32)
	testing.expect(t, ui.get(page) == int(Page.Composer))
	testing.expect(t, ui.press_key(h, "Enter", {.Cmd}))
	ui.wait(h, 32)
	testing.expect(
		t,
		ui.get(page) == int(Page.Thread) && ui.get(sent_attachment) && ui.get(empty_draft),
	)
	testing.expect(t, ui.type_text(h, "Follow-up"))
	ui.wait(h, 32)
	testing.expect(t, ui.get(draft) == "Follow-up")
	ui.wait(h, 220)
	closed, _ := ui.bounds(h, "View change")
	testing.expect(t, ui.click(h, "Ran 2 commands"))
	ui.wait(h, 72)
	partway, _ := ui.bounds(h, "View change")
	ui.wait(h, 260)
	opened, _ := ui.bounds(h, "View change")
	if .Reduced_Motion not_in ui.prefers() {
		testing.expect(t, closed[1]<partway[1] && partway[1]<opened[1], fmt.tprintf("disclosure %v %v %v",closed,partway,opened))
	}
	ui.set(expanded,false)
	ui.wait(h,72)
	ui.set(expanded,true)
	ui.wait(h,280)
	testing.expect(t, ui.has_text(h, "git diff -- layout.odin"))
	testing.expect(t, ui.click(h, "git status"))
	ui.wait(h, 260)
	testing.expect(t, ui.has_text(h, "On branch main"))
	testing.expect(t, ui.click(h, "git diff -- layout.odin"))
	ui.wait(h, 260)
	testing.expect(t, ui.get(diff_open) && ui.get(status_open))
	go(&pages[.Trees])
	ui.wait(h, 64)
	testing.expect(t, ui.click(h, "Layout review"))
	ui.wait(h, 64)
	testing.expect(t, ui.get(reply_id) == 1 && ui.has_text(h, chats[1].request))
	k.choose(&model_items[0])
	testing.expect(t, ui.click(h, "Library"))
	ui.wait(h, 32)
	// The six interfaces fit without scrolling. Restore the entire library.
	testing.expect(t, ui.get(collection.value) == 3)
	k.choose(&categories[0])
	ui.wait(h, 64)
	ui.set(library_offset, f32(210))
	ui.wait(h, 32)
	go(&pages[.Controls])
	ui.wait(h, 32)
	testing.expect(t, ui.press_key(h, "[", {.Cmd}))
	ui.wait(h, 32)
	testing.expect(t, ui.get(page) == 0 && ui.get(library_offset) > 200)
	ui.set(library_offset, f32(0))
	ui.wait(h, 32)
	testing.expect(t, ui.click(h, "Motion"))
	ui.wait(h, 32)
	testing.expect(t, ui.has_text(h, "Number Flip"))
	ui.set(flip_sample.value, 100)
	ui.wait(h, 42)
	ui.set(flip_sample.value, 99)
	ui.wait(h, 850)
	testing.expect(t, ui.has_text(h, "99"))
	ui.report_system(h, {.Reduced_Motion})
	ui.wait(h, 40)
	ui.set(flip_sample.value, 101)
	ui.wait(h, 16)
	testing.expect(t, ui.has_text(h, "101"))
	ui.report_system(h)
	ui.wait(h, 64)
	testing.expect(t, ui.has_text(h, "Edge Fade"))
	testing.expect(t, ui.wheel_over(h, k.harnesses[1].label, 0, 40))
	ui.wait(h, 150)
	testing.expect(t, ui.get(fade_sample_offset) > 0)
	testing.expect(t, ui.click(h, "Reverse"))
	ui.wait(h, 125)
	if .Reduced_Motion not_in ui.prefers() {
		testing.expect(t, ui.get(preview.frame) > 0 && ui.get(preview.frame) < preview.clip.steps)
	}
	ui.wait(h, 330)
	testing.expect(t, ui.get(preview.frame) == preview.clip.steps)
	testing.expect(t, ui.has_text(h, "sun"))
	select_clip(&k.animations[1])
	ui.wait(h, 32)
	testing.expect(t, ui.get(clip_selected[1]) && !ui.get(clip_selected[0]))
	k.reverse(&preview)
	ui.wait(h, 400)
	testing.expect(t, ui.get(preview.frame) == preview.clip.start)
	testing.expect(t, ui.click(h, "Actions"))
	ui.wait(h, 32)
	testing.expect(t, ui.has_text(h, "pause"))
	testing.expect(t, ui.click(h, "States and tools"))
	ui.wait(h, 32)
	testing.expect(t, ui.has_text(h, "pull-request-draft"))
	k.toggle_agent(&players[0])
	ui.wait(h, 320)
	testing.expect(
		t,
		!ui.get(running[0]) &&
		ui.get(players[0].frame) == players[0].clip.start + players[0].clip.steps,
	)
	testing.expect(t, ui.click(h, "Icons"))
	ui.wait(h, 32)
	testing.expect(t, ui.click(h, "Studio · 135"))
	ui.wait(h, 32)
	testing.expect(t, ui.has_text(h, "panel-left-open"))
	ui.set(icon_query, "WAVEFORM")
	ui.wait(h, 32)
	testing.expect(t, ui.has_text(h, "waveform") && !ui.has_text(h, "panel-left-open"))
	ui.set(icon_query, "")
	ui.wait(h, 32)
	testing.expect(t, ui.click(h, "Materials"))
	ui.wait(h, 32)
	testing.expect(t, ui.get(page) == int(Page.Materials))
	testing.expect(t, ui.click(h, "Regular"))
	ui.wait(h, 160)
	testing.expect(t, ui.has_text(h, "k.sheet(.Regular, 24)"))
	testing.expect(t, ui.focus(material_items[0].target))
	ui.wait(h, 16)
	testing.expect(t, ui.press_key(h, "ArrowRight"))
	ui.wait(h, 32)
	testing.expect(t, ui.get(materials_choice.value) == int(k.Material.Clear))
	testing.expect(t, ui.focus(position.target))
	ui.wait(h, 16)
	testing.expect(t, ui.press_key(h, "ArrowRight"))
	ui.wait(h, 32)
	testing.expect(t, ui.get(position.value) > 0.5)
	if .Reduced_Transparency not_in ui.prefers() {
		testing.expect(t, ui.click(h, "Apply"))
		ui.wait(h, 160)
		testing.expect(t, scope.material == .Clear)
		testing.expect(t, k.current_material() == .Clear)
		check_glass_text(t)
		theme()
		ui.wait(h, 160)
		check_glass_text(t)
		theme()
		ui.wait(h, 160)
		clear_inset := k.surface(.Inset)
		clear_alpha := k.surface(.Rail).rgba & 255
		testing.expect(t, clear_alpha < 255)
		for layer in k.Surface {
			testing.expect(t, k.surface(layer).rgba & 255 < 255)
		}
		testing.expect(t, ui.click(h, "Clear glass"))
		ui.wait(h, 250)
		testing.expect(
			t,
			ui.get(material_menu) && !ui.get(window_popup.above) && !k.menu_above(&window_popup),
		)
		testing.expect(t, ui.click(h, "Regular glass"))
		ui.wait(h, 250)
		testing.expect(t, ui.has_text(h, "Regular glass"))
		testing.expect(t, scope.material == .Regular && !ui.get(material_menu))
		testing.expect(t, k.surface(.Rail).rgba & 255 > clear_alpha)
		testing.expect(t, k.surface(.Inset) != clear_inset)
		testing.expect(t, ui.get(materials_choice.value) == int(k.Material.Regular))
		check_glass_text(t)
		blur, ok := k.window_glass(k.current_material()).?
		testing.expect(t, ok && blur.plain && blur.material == .Under_Window_Background)
		ui.report_system(h, {.Reduced_Transparency})
		ui.wait(h, 160)
		testing.expect(t, k.current_material() == .Solid && ui.has_text(h, "Opaque background"))
		testing.expect(t, k.window_glass(k.current_material()) == nil)
		for layer in k.Surface {testing.expect(t, k.surface(layer).rgba & 255 == 255)}
		ui.report_system(h)
		ui.wait(h, 160)
		testing.expect(t, k.current_material() == .Regular && ui.has_text(h, "Regular glass"))
		testing.expect(t, ui.click(h, "Opaque"))
		ui.wait(h, 32)
		testing.expect(t, ui.click(h, "Apply"))
		ui.wait(h, 32)
		testing.expect(t, scope.material == .Solid)
	}
	for m, id in pages {
		if id == .Home {continue}
		testing.expect(t, ui.focus(nav_targets[id]), m.title)
		testing.expect(t, ui.press_key(h, "Enter"), m.title)
		ui.wait(h, 80)
		testing.expect(t, ui.get(page) == int(id), m.slug)
		testing.expect(t, ui.has_text(h, m.hint), m.hint)
		if id == .Buttons {
			check_appearance_motion(t, h)
			testing.expect(t, ui.focus(guide_items[0].target))
			testing.expect(t, ui.press_key(h, "Tab", {.Shift}))
			testing.expect(t, ui.press_key(h, "Enter"))
			testing.expect(t, ui.get(saved[id]))
			testing.expect(t, ui.press_key(h, "Enter"))
			testing.expect(t, !ui.get(saved[id]))
		}
		if id == .Space {
			ui.set(sample_width.value, f32(0))
			ui.wait(h, 48)
			small, narrow_ok := ui.bounds(h, "Parallel tasks")
			ui.set(sample_width.value, f32(1))
			ui.wait(h, 48)
			large, wide_ok := ui.bounds(h, "Parallel tasks")
			testing.expect(t, narrow_ok && wide_ok && small[2] >= k.Min_Copy &&
				large[2] > small[2] && ui.get(sample_points) == min(ui.get(sample_room), int(k.page_width[.Wide])))
		}
		if id == .Contrast {
			choose_window_material(&material_items[1])
			ui.wait(h, 48)
			for &bg in desktop_options {
				k.choose(&bg)
				k.choose(&text_options[3])
				ui.wait(h, 64)
				for layer in layers {
					expected := k.contrast(k.color(.Link),k.resolved_surface(layer.role,underlay()))
					testing.expect(t, ui.get(layer.ratio) == int(100 * expected) && expected >= 4.5)
				}
				canvas := k.resolved_surface(.Canvas, underlay())
				ring := k.over(k.color(.Focus_Ring), canvas)
				testing.expect(t, ui.get(probe_ratios[.Focus_Canvas]) == int(k.contrast(ring, canvas) * 100))
				testing.expect(t, ui.get(probe_ratios[.Field_Hover]) > ui.get(probe_ratios[.Field_Edge]))
				track := k.over(k.segment_track(), canvas)
				thumb := k.over(k.segment_fill(), track)
				testing.expect(t, ui.get(probe_ratios[.Selected_Tab]) ==
					int(k.contrast(k.over(k.segment_mark(), thumb), thumb) * 100))
				testing.expect(t, ui.get(probe_ratios[.Tab_Label]) ==
					int(k.contrast(k.color(.Ink), thumb) * 100))
			}
			choose_window_material(&material_items[2])
			ui.wait(h, 48)
		}
		if id == .Stream {
			testing.expect(t, ui.click(h, "Start reply"))
			ui.wait(h, 550)
			testing.expect(t, ui.click(h, "Stop reply"))
			paused := stream_index
			ui.wait(h, 450)
			testing.expect(t, paused > 0 && stream_index == paused)
			testing.expect(t, ui.click(h, "Resume"))
			ui.wait(h, 3000)
			testing.expect(t, stream_timer == nil && stream_index == len(Stream_Chunks))
			testing.expect(t, ui.get(stream_text) == "The composer now uses the medium spacing token. That keeps the gap consistent with the toolbar. You can review the change in layout.odin.")
		}
		if id == .Tools {
			testing.expect(t, ui.click(h, "Allow once"))
			ui.wait(h, 32)
			testing.expect(t, ui.get(approved))
			testing.expect(t, ui.click(h, "Retry"))
			ui.wait(h, 180)
			testing.expect(t, ui.click(h, "Reset run"))
			ui.wait(h, 1200)
			testing.expect(t, k.Run_State(ui.get(build_state)) == .Failed && !ui.get(approved))
			testing.expect(t, ui.click(h, "Retry"))
			ui.wait(h, 1200)
			testing.expect(t, k.Run_State(ui.get(build_state)) == .Complete)
		}
		if id == .Overlays {
			testing.expect(t, ui.click(h,"Details"))
			ui.wait(h,300)
			testing.expect(t,ui.get(details_open) && ui.has_text(h,"Context window"))
			testing.expect(t,ui.press_key(h,"Escape"))
			ui.wait(h,300)
			testing.expect(t,!ui.get(details_open))
			testing.expect(t,ui.click(h,"Open menu"))
			ui.wait(h,300)
			b, ok := ui.bounds(actions_popup.popup)
			testing.expect(
				t,
				ok && abs(b[2] - 194) < 1 && b[3] >= 3 * (k.t.control + 2),
				fmt.tprintf("menu bounds %v", b),
			)
			testing.expect(t,ui.press_key(h,"Escape"))
			ui.wait(h,250)
			testing.expect(t,!ui.get(show_menu))
		}
		if id == .Plan {
			testing.expect(t, ui.click(h,"Pause plan"))
			ui.wait(h,32)
			testing.expect(t, ui.has_text(h,"Stopped"))
			testing.expect(t, ui.click(h,"Resume plan"))
			ui.wait(h,32)
			for i in 1..<len(task_steps) {
				testing.expect(t, ui.click(h,"Finish step"))
				ui.wait(h,32)
			}
			testing.expect(t, ui.get(steps_done)==len(task_steps) && ui.has_text(h,"Restart plan"))
		}
		if id == .Controls {
			ui.set(limit.value, 7)
			ui.wait(h, 32)
			testing.expect(t, ui.focus(limit.target))
			for key, i in ([3]string{"ArrowUp", "ArrowUp", "ArrowDown"}) {
				testing.expect(t, ui.press_key(h, key), key)
				ui.wait(h, 32)
				if i < 2 {testing.expect(t, ui.get(limit.value) == 8)}
			}
			sem, ok := ui.describe(h, limit.target)
			testing.expect(
				t,
				ok && sem.role == "SpinButton" && sem.numeric == 7 && ui.get(limit.value) == 7,
				fmt.tprintf("stepper %v %v", sem.role, ui.get(limit.value)),
			)
			testing.expect(t, ui.press_key(h, "Home"))
			ui.wait(h, 32)
			testing.expect(t, ui.get(limit.value) == 1)
			ui.set(limit.value, 3)
		}
		if id == .Actions {
			k.choose(&rating_items[len(chats) + 1][1])
			testing.expect(t, ui.focus(regenerate_target))
			testing.expect(t, ui.press_key(h, "Enter"))
			ui.wait(h, 32)
			testing.expect(t, ui.get(version) == 1 && ui.get(ratings[len(chats) + 2].value) == 0)
			testing.expect(t, ui.press_key(h, "Enter"))
			ui.wait(h, 48)
			testing.expect(t, ui.get(version) == 0)
			testing.expect(t, ui.focus(variants_counter.next))
			for value in ([3]int{1, 0, 1}) {
				testing.expect(t, ui.press_key(h, "Enter"))
				ui.wait(h, 64)
				testing.expect(t, ui.get(version) == value, fmt.tprintf("version %d", value))
			}
		}
		if id == .Context {
			k.choose(&profile_options[0])
			ui.set(context_items[3].selected, true)
			ui.wait(h, 32)
			testing.expect(t, ui.get(budget.overflow) && ui.get(budget.ratio) == 1)
			testing.expect(t, ui.focus(chip_targets[1]))
			for i in 0 ..< 2 {
				testing.expect(t, ui.press_key(h, "Enter"))
				ui.wait(h, 48)
			}
			testing.expect(
				t,
				ui.get(context_key) == 1,
				fmt.tprintf("chip mask %v", ui.get(context_key)),
			)
			ui.set(context_items[1].selected, true)
			ui.wait(h, 32)
			testing.expect(t, !ui.get(budget.overflow) && ui.get(budget.used) == 3328)
		}
		if id == .Slash {
			ui.set(command_draft, "this file")
			testing.expect(t, ui.click(h, "/review"))
			testing.expect(t, ui.click(h, "/plan"))
			testing.expect(t, ui.get(command_draft) == "/plan this file")
		}
		if id == .Questions {
			ui.set(custom_answer,"  The tests  ")
			testing.expect(t, ui.click(h, "Use answer"))
			ui.wait(h, 32)
			testing.expect(t, ui.has_text(h, "The tests"))
			testing.expect(t, ui.click(h, "Change answer"))
		}
		if id == .Faces {
			testing.expect(t, ui.focus(look_options[.Round].target))
			testing.expect(t, ui.press_key(h, "ArrowRight"))
			ui.wait(h, 48)
			testing.expect(t, ui.get(looks.label) == "Solo")
			for &option in look_options {
				k.choose(&option)
				ui.wait(h, 20)
				testing.expect(t, ui.get(option.selected))
			}
		}
		if id == .Voice {
			for &option in call_options {
				k.choose(&option)
				ui.wait(h, 20)
				testing.expect(t, ui.get(option.selected))
			}
		}
		testing.expect(t, ui.click(h, "Usage"), m.title)
		ui.wait(h, 32)
		testing.expect(
			t,
			ui.has_text(h, usage[id].code) && ui.has_text(h, "What to check"),
			m.title,
		)
		testing.expect(t, ui.click(h, "Example"), m.title)
		ui.wait(h, 32)
	}
	ui.set(draft, "Draft")
	testing.expect(t, ui.click(h, "Light"))
	ui.wait(h, 32)
	testing.expect(t, k.t.mode == .Light)
	testing.expect(t, ui.click(h, "Compact"))
	ui.wait(h, 32)
	testing.expect(t, k.t.compact)
	testing.expect(t, ui.get(draft) == "Draft")
	testing.expect(t, ui.press_key(h, "k", {.Cmd}))
	testing.expect(t, ui.type_text(h, "buttons"))
	ui.wait(h, 32)
	testing.expect(t, ui.get(palette_open) && matches_count == 1 && results[0].title == "Buttons")
	ui.type_text(h, "\n")
	ui.wait(h, 32)
	testing.expect(t, ui.get(page) == int(Page.Buttons))
	testing.expect(t, ui.click(h, "Primary"))
	ui.wait(h, 32)
	testing.expect(t, ui.hover_over(h, "New task"))
	testing.expect(t, ui.click(h, "Glass"))
	ui.wait(h, 32)
	testing.expect(t, ui.has_text(h, `k.btn("View agents", ui.on_click(show_agents), .Glass, false)`))
	testing.expect(t, ui.click(h, "Quiet"))
	testing.expect(t, ui.click(h, "Disabled"))
	ui.wait(h, 32)
	testing.expect(t, ui.has_text(h, `k.btn("View changes", ui.on_click(view_changes), .Quiet, true)`))
	testing.expect(t, ui.click(h, "Delete"))
	ui.wait(h, 320)
	testing.expect(t, ui.has_text(h, "Delete draft?"))
	testing.expect(t, ui.click(h, "Delete draft"))
	ui.wait(h, 320)
	testing.expect(t, ui.get(draft) == "" && !ui.get(show_modal))
	go(&pages[.Controls])
	ui.wait(h, 32)
	testing.expect(t,ui.click(h,"Notify me when a task finishes.") && !ui.get(alerts))
	testing.expect(t,ui.click(h,"Notifications") && ui.get(alerts))
	testing.expect(t, ui.click(h, "Local only"))
	testing.expect(t, !ui.get(local_only))
	testing.expect(t, ui.click(h, "Claude Code"))
	ui.wait(h, 240)
	testing.expect(
		t,
		ui.get(models.open) && !ui.get(models.menu.above) && !k.menu_above(&models.menu),
	)
	testing.expect(t, ui.click(h, "Codex"))
	ui.wait(h, 240)
	testing.expect(t, ui.get(models.label) == "Codex")
	k.choose(&model_items[20])
	ui.wait(h, 64)
	sem, described := ui.describe(h, models.anchor)
	testing.expect(t, described && sem.description == model_items[20].name)
	testing.expect(t, ui.focus(models.anchor))
	testing.expect(t, ui.press_key(h, "ArrowDown"))
	ui.wait(h, 280)
	testing.expect(t, ui.get(models.open))
	row, has_row := ui.bounds(model_items[20].target)
	trigger, has_trigger := ui.bounds(models.anchor)
	panel, has_panel := ui.bounds(models.menu.popup)
	testing.expect(
		t,
		has_panel && row[1] >= panel[1] && row[1] + row[3] <= panel[1] + panel[3],
		fmt.tprintf("panel %v item %v", panel, row),
	)
	testing.expect(
		t,
		has_row &&
		has_trigger &&
		row[1] > trigger[1] &&
		row[1] + row[3] < trigger[1] + trigger[3] + 290 &&
		!ui.get(models.menu.above),
		fmt.tprintf("selected row %v anchor %v above %v", row, trigger, ui.get(models.menu.above)),
	)
	testing.expect(t, ui.press_key(h, "Enter"))
	ui.wait(h, 240)
	testing.expect(
		t,
		!ui.get(models.open) && ui.get(models.value) == 20,
		fmt.tprintf("reopened %d", ui.get(models.value)),
	)
	k.choose(&model_items[1])
	go(&pages[.Fields])
	ui.wait(h, 32)
	testing.expect(t, ui.focus(notes_editor))
	testing.expect(t, ui.type_text(h, "First line"))
	testing.expect(t, ui.press_key(h, "Enter"))
	testing.expect(t, ui.press_key(h, "k", {.Cmd}))
	ui.wait(h, 220)
	testing.expect(t, ui.get(palette_open))
	testing.expect(t, ui.press_key(h, "Escape"))
	ui.wait(h, 240)
	testing.expect(t, ui.type_text(h, "Second line"))
	ui.wait(h, 32)
	testing.expect(t, ui.get(notes) == "First line\nSecond line", ui.get(notes))
	regular_edge := k.input_edge()
	ui.report_system(h, {.More_Contrast})
	ui.wait(h, 96)
	testing.expect(t, k.t.more_contrast && k.input_edge() == k.color(.Control_Edge))
	testing.expect(t, ui.mounted(notes_editor) && ui.get(notes) == "First line\nSecond line")
	ui.report_system(h)
	ui.wait(h, 96)
	testing.expect(t, !k.t.more_contrast && k.input_edge() == regular_edge)
	if .Reduced_Transparency not_in ui.prefers() {
		choose_window_material(&material_items[int(k.Material.Clear)])
		ui.wait(h, 100)
		testing.expect(t, ui.mounted(notes_editor) && ui.get(notes) == "First line\nSecond line")
		ui.report_system(h, {.Reduced_Transparency})
		ui.wait(h, 100)
		testing.expect(
			t,
			k.surface(.Inset) == k.color(.Recess) && ui.get(notes) == "First line\nSecond line",
		)
		ui.report_system(h)
		choose_window_material(&material_items[int(k.Material.Solid)])
		ui.wait(h, 100)
	}
	testing.expect(t, ui.click(h, "Clear"))
	ui.wait(h, 32)
	testing.expect(t, !ui.get(project_form.attempted))
	b1, _ := ui.bounds(h, "Validate")
	testing.expect(t, ui.click(h, "Validate"))
	ui.wait(h, 32)
	b2, _ := ui.bounds(h, "Validate")
	testing.expect(t, b1 == b2, "Validation moved the action during a click")
	testing.expect(
		t,
		ui.get(project_form.attempted) && ui.has_text(h, "Enter at least three characters."),
	)
	testing.expect(t, ui.type_text(h, "Z"))
	ui.wait(h, 32)
	testing.expect(t, ui.get(name) == "Z")
	ui.set(name, "🌲🌲")
	ui.wait(h, 32)
	testing.expect(t, !ui.get(project_form.valid))
	ui.set(name, "A🌲B")
	ui.wait(h, 32)
	testing.expect(t, ui.get(project_form.valid))
	go(&pages[.Interaction])
	ui.wait(h, 48)
	agent_name := ui.form_str(agent_form, Name_Field.Name)
	ui.set(agent_name, "   ")
	ui.wait(h, 32)
	testing.expect(t, ui.click(h, "Save"))
	ui.wait(h, 32)
	testing.expect(t, ui.has_text(h, "Enter an agent name.") && !ui.get(agent_form.pending))
	testing.expect(t, ui.type_text(h, "Atlas"))
	ui.wait(h, 32)
	testing.expect(t, ui.press_key(h, "Enter"))
	ui.wait(h, 80)
	testing.expect(t, ui.get(agent_form.pending) && ui.has_text(h, "Saving…"))
	testing.expect(t, ui.click(h, "Cancel"))
	ui.wait(h, 1300)
	testing.expect(t, !ui.get(agent_form.pending) && ui.has_text(h, "Save canceled"))
	testing.expect(t, ui.click(h, "Save"))
	ui.wait(h, 1200)
	testing.expect(t, !ui.get(agent_form.pending) && ui.has_text(h, "Saved locally"))
	ui.set(agent_name, "Edited")
	ui.wait(h, 32)
	testing.expect(t, ui.get(save_status) == "")
	go(&pages[.Feedback])
	ui.wait(h, 32)
	testing.expect(t, ui.click(h, "Clear list"))
	ui.wait(h, 32)
	testing.expect(t, ui.has_text(h, "No tasks"))
	testing.expect(t, ui.click(h, "Add"))
	ui.wait(h, 32)
	testing.expect(t, ui.has_text(h, "One task"))
	go(&pages[.Agents])
	ui.wait(h, 32)
	testing.expect(t, ui.click(h, "Resume all"))
	for s in running {testing.expect(t, ui.get(s))}
	go(&pages[.Harnesses])
	ui.wait(h, 32)
	testing.expect(t, ui.click(h, "Cursor"))
	ui.wait(h, 32)
	testing.expect(t, ui.get(models.value) == 2 && ui.get(page) == int(Page.Composer))
	ui.set(draft, " Local message ")
	send()
	testing.expect(t, ui.get(reply_id) == 2)
	ui.wait(h, 32)
	testing.expect(t, ui.has_text(h, "Local message") && ui.get(draft) == "")
	testing.expect(t, ui.click(h, "View change"))
	ui.wait(h, 32)
	testing.expect(t, ui.click(h, "Accept"))
	ui.wait(h, 32)
	testing.expect(t, ui.has_text(h, "Accepted"))
	for dest in ([2]Page{.Palette, .Settings}) {
		go(&pages[dest])
		ui.wait(h, 48)
		testing.expect(t, ui.focus(accents[0].target))
		for a in ([2]k.Accent{.Zeron, .Orange}) {
			testing.expect(t, ui.press_key(h, "ArrowRight"))
			ui.wait(h, 64)
			testing.expect(
				t,
				k.t.accent == a,
				fmt.tprintf("after arrow %v wanted %v", k.t.accent, a),
			)
		}
		for a in k.Accent {
			testing.expect(t, ui.focus(accents[int(a)].target), k.accent_names[a])
			testing.expect(t, ui.press_key(h, "Enter"))
			ui.wait(h, 32)
			testing.expect(t, k.t.accent == a && k.color(.Accent) == k.accent_colors[k.t.mode][a])
		}
		theme()
		ui.wait(h, 48)
		testing.expect(t, k.t.accent == .Pink)
	}
	go(&pages[.Home])
	ui.wait(h, 80)
	testing.expect(t, ui.click(h, "Zeron v4"))
	ui.wait(h, 80)
	testing.expect(t, v4 && ui.mounted(editor) && ui.has_text(h, "Local message"))
	testing.expect(t, !ui.has_text(h, "Usage") && k.t.accent == .Pink)
	testing.expect(t, ui.click(h, "Zeron project"))
	ui.wait(h, 240)
	testing.expect(t, !ui.has_text(h, "Layout review"))
	testing.expect(t, ui.click(h, "Zeron project"))
	ui.wait(h, 240)
	testing.expect(t, ui.click(h, "Layout review"))
	ui.wait(h, 80)
	testing.expect(t, ui.has_text(h, chats[1].request))
	testing.expect(t, ui.click(h, "Latest message"))
	ui.wait(h, 80)
	testing.expect(t, ui.get(reply_id) == 2 && ui.has_text(h, "Local message"))
	testing.expect(t, ui.click(h, "Agents"))
	ui.wait(h, 48)
	testing.expect(t, ui.click(h, "Pause all"))
	ui.wait(h, 80)
	testing.expect(t, ui.get(active_agents) == 0)
	testing.expect(t, ui.click(h, "New task"))
	ui.wait(h, 64)
	testing.expect(t, ui.focus(editor) && ui.type_text(h, "Run the suite"))
	testing.expect(t, ui.press_key(h, "Enter", {.Cmd}))
	ui.wait(h, 72)
	testing.expect(t, v4 && ui.get(page) == int(Page.Thread) && ui.has_text(h, "Run the suite"))
	testing.expect(t, ui.click(h, "View change"))
	ui.wait(h, 64)
	testing.expect(t, v4 && ui.get(page) == int(Page.Changes))
	testing.expect(t, ui.click(h, "Library"))
	ui.wait(h, 80)
	testing.expect(t, !v4 && ui.get(page) == 0)
	testing.expect(t, ui.press_key(h, "k", {.Cmd}))
	ui.wait(h, 280)
	testing.expect(t, ui.type_text(h, "Zeron v4"))
	ui.wait(h, 80)
	testing.expect(t, matches_count > 0 && results[0].kind == .App_Shell)
	testing.expect(t, ui.press_key(h, "Enter"))
	ui.wait(h, 280)
	testing.expect(t, v4 && ui.get(page) == int(Page.Thread))
	go(&pages[.Motion])
	ui.wait(h, 64)
	testing.expect(t, !v4 && ui.has_text(h, "Number Flip"))
}

// zgx shares the builder and kit between headless mounts. Run sequentially
// and discard the playheads owned by the previous runtime.
check_layout :: proc(t: ^testing.T, width, height: f32, columns: int, mirror := false) {
	players, preview, appearance = {}, {}, {}
	k.rtl = mirror
	defer {k.rtl = false}
	h := ui.headless(width, height)
	defer k.shutdown()
	defer {if night != nil {ui.release_bitmap(night); night = nil}}
	defer ui.destroy(h)
	ui.mount(h, app())
	ui.wait(h, 320)
	testing.expect(t, ui.get(cols) == columns, fmt.tprintf("gallery at %.0f", width))
	testing.expect(t, ui.get(rail_visible) == (width >= Rail_Width + Min_Canvas))
	launch, can_launch := ui.bounds(h, "Zeron v4")
	testing.expect(t, can_launch && launch[0] > 0 && launch[0]+launch[2] <= width)
	open_v4()
	ui.wait(h, 96)
	dock, found := ui.bounds(editor)
	testing.expect(t, found && dock[0] >= 0 && dock[0]+dock[2] < width && dock[1]+dock[3] < height)
	testing.expect(t, ui.press_key(h, "[", {.Cmd}))
	ui.wait(h, 128)
	testing.expect(t, !v4 && ui.get(page) == 0 && ui.has_text(h, "Library"))
	if width > 465 {return}

	testing.expect(t, ui.get(rail_open) && !ui.mounted(active_nav))
	testing.expect(t, ui.focus(categories[0].target))
	testing.expect(t, ui.press_key(h, "ArrowLeft" if mirror else "ArrowRight"))
	ui.wait(h, 100)
	testing.expect(t, ui.get(collection.value) == 1)
	ui.report_system(h, {.Reduced_Motion})
	ui.wait(h, 80)
	testing.expect(t, k.duration(k.Slow) == 0)
	k.toggle_agent(&players[0])
	testing.expect(t, ui.get(players[0].frame) == players[0].clip.start + players[0].clip.steps)
	ui.report_system(h)
	ui.wait(h, 80)
	for m, id in pages {
		if id == .Home {continue}
		go(&pages[id])
		ui.wait(h, 64)
		for label in ([3]string{m.title, "Example", "Usage"}) {
			box, ok := ui.bounds(h, label)
			testing.expect(
				t,
				ok && box[0] >= 0 && box[0] + box[2] <= width && box[1] + box[3] < height,
				m.slug,
			)
		}
		if id == .Code {
			testing.expect(t, ui.has_text(h, "Use k.gap.md for the row gap."))
		}
		if id == .Palette {
			for group in ([?]string{"Accent colors", "Surfaces and borders", "Text and actions", "Controls and selection", "States"}) {
				heading, found := ui.describe(h, group)
				testing.expect(t, found && heading.level == 2, group)
			}
		}
		if id == .Type {
			for sample in type_examples {
				b, found := ui.bounds(h, sample)
				testing.expect(t, found && b[0] >= 16 && b[2] > 220 && b[0]+b[2] <= width-16, fmt.tprintf("%s: %v",sample,b))
			}
		}
		if id == .Buttons {
			end, found := ui.bounds(h, "Glass")
			check, visible := ui.bounds(h, "Disabled")
			testing.expect(t, found && visible && check[1] > end[1] + end[3])
			testing.expect(t, ui.click(h, "Disabled") && ui.get(disabled))
		}
		if id == .Icons || id == .Palette || id == .Harnesses {
			testing.expect(t, ui.get(asset_columns) == 2, m.slug)
		}
		testing.expect(t, ui.click(h, "Usage"), m.slug)
		ui.wait(h, 32)
		testing.expect(t, ui.has_text(h, usage[id].code), m.slug)
	}
	testing.expect(t, ui.press_key(h, "k", {.Cmd}))
	ui.wait(h, 320)
	input, ok := ui.bounds(finder)
	testing.expect(t, ok && input[0] > 0 && input[0] + input[2] < width)
	testing.expect(t, palette_view >= 2 * Command_Row && palette_view < height - 140)
	testing.expect(t, matches_count == Max_Commands - 1)
	testing.expect(t, ui.press_key(h, "ArrowUp"))
	ui.wait(h, 320)
	last := matches_count - 1
	testing.expect(t, ui.get(cursor_index) == last)
	testing.expect(
		t,
		f32(Command_Inset + (last + 1) * Command_Row) <= ui.get(palette_scroll) + palette_view + 1,
	)
	testing.expect(t, ui.press_key(h, "Escape"))
	ui.wait(h, 300)
	testing.expect(t, !ui.get(palette_open))
}

@(test)
column_thresholds :: proc(t: ^testing.T) {
	for n in 2 ..= 4 {
		threshold := f32(n * Sample_Width + (n - 1) * 16)
		testing.expect(t, k.fitting_columns(threshold - 1, Sample_Width, 16, 4) == n - 1)
		testing.expect(t, k.fitting_columns(threshold, Sample_Width, 16, 4) == n)
	}
}

@(test)
inventory :: proc(t: ^testing.T) {
	for m, id in pages {
		if id == .Home {continue}
		matches := 0
		for category in categories[1:] {if m.group == category.name {matches += 1}}
		testing.expect(t, matches == 1, m.title)
	}
	testing.expect(t, len(k.library) == 131 && len(k.atelier) == 135)
	testing.expect(t, len(k.animations) == 36 && len(k.harnesses) == 24)
	for h, i in k.harnesses {
		testing.expect(
			t,
			h.registry == (i >= 11) && h.code != "" && k.harness(h.id) == &k.harnesses[i],
			h.id,
		)
	}
	for &clip in k.animations {
		testing.expect(t, clip.start + clip.steps < len(k.poses) && clip.ms > 0)
		testing.expect(
			t,
			k.find_symbol(clip.from, true) != nil && k.find_symbol(clip.to, true) != nil,
		)
		testing.expect(t, k.poses[clip.start] != k.poses[clip.start + clip.steps])
	}
}


@(test)
keyboard_shortcuts :: proc(t: ^testing.T) {
	keys := k.shortcut_keys("cmd+option+control+shift+return")
	testing.expect(t, len(keys)==5)
	expected := [5]string{"⌃","⌥","⇧","⌘","↵"}
	for key,i in keys {testing.expect(t, key.glyph == expected[i])}
	testing.expect(t, keys[4].spoken == "Return")
	testing.expect(t, k.shortcut_keys("cmd+k")[1].glyph=="K")
}
