package kit

import "core:strings"
import ui "libs:zgx"

// DS2 ds/kbd.luau. Shortcuts have a single accessible name. The caps
// keep physical keyboard order even when their parent layout is mirrored.
Key_Tone :: enum {
	Normal,
	Quiet,
	Disabled,
}
Key :: struct {
	glyph, spoken: string,
}
shortcut_keys :: proc(spec: string) -> []Key {
	mods: [4]bool
	key: Key
	for token in strings.split(strings.to_lower(spec, context.temp_allocator), "+", context.temp_allocator) {
		part := strings.trim_space(token)
		switch part {
		case "ctrl", "control":
			mods[0] = true
		case "option", "alt":
			mods[1] = true
		case "shift":
			mods[2] = true
		case "cmd", "command":
			mods[3] = true
		case "return", "enter":
			key = {"↵", "Return"}
		case "backspace":
			key = {"⌫", "Delete"}
		case "delete":
			key = {"⌦", "Forward delete"}
		case "escape", "esc":
			key = {"⎋", "Escape"}
		case "tab":
			key = {"⇥", "Tab"}
		case "space":
			key = {"Space", "Space"}
		case "up", "arrowup":
			key = {"↑", "Up"}
		case "down", "arrowdown":
			key = {"↓", "Down"}
		case "left", "arrowleft":
			key = {"←", "Left"}
		case "right", "arrowright":
			key = {"→", "Right"}
		case:
			s := strings.to_upper(part, context.temp_allocator)
			key = {s, s}
		}
	}
	keys := make([dynamic]Key, context.temp_allocator)
	for m, i in ([4]Key{{"⌃", "Control"}, {"⌥", "Option"}, {"⇧", "Shift"}, {"⌘", "Command"}}) {
		if mods[i] {append(&keys, m)}
	}
	if key.glyph != "" {append(&keys, key)}
	return keys[:]
}

kbd :: proc(spec: string, tone := Key_Tone.Normal) -> ui.Node {
	keys := shortcut_keys(spec)
	words := make([]string, len(keys), context.temp_allocator)
	args := make([dynamic]ui.Arg, context.temp_allocator)
	for key, i in keys {words[i] = key.spoken}
	append(
		&args,
		ui.dir("ltr"),
		ui.gap(2),
		ui.items(.Center),
		ui.shrink(0),
		ui.aria_role("img"),
		ui.aria_label(strings.join(words, " ", context.temp_allocator)),
	)
	ink := Role.Secondary_Text
	if tone == .Quiet {ink = .Muted}
	if tone == .Disabled {ink = .Disabled}
	for key in keys {
		append(
			&args,
			ui.row(
				{
					ui.aria_hidden(),
					ui.items(.Center),
					ui.justify(.Center),
					ui.shrink(0),
					ui.h(18),
					ui.min_w(18),
					ui.px(gap.xs),
					ui.rounded(radius.small),
					ui.bg(color(.Keycap)),
					ui.text(face_args(keycap_face, {ui.color(color(ink)), key.glyph})),
				},
			),
		)
	}
	return ui.row(args[:])
}
