package studio
import k "../kit"
import ui "../zgx"
import "base:runtime"

resume: ^ui.Live_State

@(export)
studio_render :: proc "c" (rt: rawptr, state: ^ui.Live_State, out: ^ui.Raw_Tree) {
	context = runtime.default_context()
	resume = state
	ui.live_render(rt, out, live_app)
}
live_app :: proc() -> ui.Node {
	s := resume
	parse_args(s.args)
	if s.slug != "" {
		for item, id in pages {if item.slug == s.slug {initial = id}}
		start_in_v4 = s.shell
		scope.material = k.Material(s.material)
	}
	root := app()
	if s.slug != "" {
		k.configure(k.Mode(s.mode), k.Accent(s.accent), s.compact, &scope)
		ui.set(rail_open, s.rail)
		ui.set(list_mode, s.list)
		ui.set(only_saved, s.favorites)
		for p, id in pages {for slug in s.stars {if slug == p.slug {ui.set(saved[id], true); break}}}
		restore_y = s.offset
		ui.set(detail_offset, s.detail)
		for group, i in nav_sections {ui.set(group.open, s.groups[i])}
		k.choose(&categories[s.category])
		k.choose(&guide_items[s.guide])
		k.choose(&model_items[s.harness])
		k.choose(&looks.items[s.face])
		k.choose(&hues.items[s.hue])
		k.choose(&finishes.items[s.finish])
		ui.set(conversation, s.conversation)
		ui.set(reply_id, s.reply)
		ui.set(draft, ui.get(s.draft))
		ui.set(message, ui.get(s.message))
		ui.set(notes, ui.get(s.notes))
		ui.set(name, ui.get(s.name))
	}
	return root
}

@(export)
studio_save :: proc "c" (s: ^ui.Live_State) {
	context = runtime.default_context()
	s.slug = pages[Page(ui.get(page))].slug
	s.shell, s.compact, s.rail = v4, k.t.compact, ui.get(rail_open)
	s.mode, s.material, s.accent = int(k.t.mode), int(scope.material), int(k.t.accent)
	s.guide, s.category, s.harness =
		ui.get(guide.value), ui.get(collection.value), ui.get(models.value)
	s.conversation, s.reply = ui.get(conversation), ui.get(reply_id)
	s.face, s.hue, s.finish = ui.get(looks.value), ui.get(hues.value), ui.get(finishes.value)
	s.draft, s.notes, s.message, s.name = draft, notes, message, name
	s.list, s.favorites = ui.get(list_mode), ui.get(only_saved)
	s.offset = ui.get(library_offset) if ui.get(page) == 0 else restore_y
	s.detail = ui.get(detail_offset)
	for group, i in nav_sections {s.groups[i] = ui.get(group.open)}
	s.stars = {}
	for flag, id in saved {if ui.get(flag) {s.stars[int(id)] = pages[id].slug}}
	ui.release_effect(transparency_effect)
}
@(export)
studio_retire :: proc "c" () {
	context = runtime.default_context()
	if night != nil {ui.release_bitmap(night); night = nil}
	k.shutdown()
	ui.live_release()
}
