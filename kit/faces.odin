package kit

import "core:fmt"
import "core:math"
import ui "libs:zgx"

// The order is part of the uniform encoding in orch_face_fluid.luau.
Look :: enum {
	Plain,
	Quiet,
	Round,
	Solo,
	Sly,
	Wide,
	Bold,
	Smile,
	Kawaii,
}
Hue :: enum {
	Cherry,
	Sand,
	Citron,
	Lime,
	Sage,
	Mint,
	Lagoon,
	Sky,
	Cobalt,
	Iris,
	Orchid,
	Rose,
	Graphite,
	Ember,
	Amber,
}
Activity :: enum {
	Idle,
	Thinking,
	Working,
	Waiting,
	Stuck,
	Done,
	Offline,
	Reading,
	Writing,
	Searching,
	Running,
	Browsing,
	Delegating,
}
Finish :: enum {
	Pixel,
	Glass,
	Solid,
}
Call :: enum {
	Connecting,
	Listening,
	User,
	Thinking,
	Speaking,
	Interrupted,
	Muted,
	Ended,
}
call_labels := [?]string {
	"Connecting",
	"Listening",
	"You speak",
	"Thinking",
	"Assistant speaks",
	"Interrupted",
	"Muted",
	"Ended",
}
face_shader: ui.Shader

face_params :: proc(
	look: Look,
	hue: Hue,
	status: Activity,
	live: bool,
	call: Maybe(Call),
) -> [4]f32 {
	angles := [?]int{20, 75, 95, 122, 145, 165, 185, 219, 255, 285, 320, 345, -1, 42, 65}
	seed := 7 if hue == .Graphite else (angles[int(hue)] * 7919 + 101) % 1048576
	// Current and previous states match for a settled face. The low fractional bits hold phase.
	codes := int(status) * 17 + int(live) * 32768
	genes := 8 * 63 + 512 * 63 + 32768 * 511
	if c, ok := call.?; ok {
		codes += 16384 + 256 * int(c)
		genes = 256 * 153 + 153 // nominal voice levels
	} else {
		codes += 262144 + 256 * (int(look) + 1)
	}
	return {f32(seed + 1048576 * (int(hue) + 1)), f32(codes) + 0.375, f32(genes), 1}
}

bot_face :: proc(
	look: Look,
	size: f32 = 36,
	hue := Hue.Iris,
	status := Activity.Idle,
	finish := Finish.Pixel,
	animate := false,
	call: Maybe(Call) = nil,
) -> ui.Node {
	if face_shader == nil {return icon(.Bot, .Muted, size)}
	live := animate && .Reduced_Motion not_in ui.prefers()
	w, h := size + 2 * math.ceil(size * 0.17), size / 0.9 * 1.30
	label := fmt.tprintf("%v bot, %v", look, status)
	if c, ok := call.?; ok {label = call_labels[int(c)]}
	return ui.row(
		{
			ui.w(size),
			ui.h(size),
			ui.shrink(0),
			ui.aria_role("img"),
			ui.aria_label(label),
			ui.row(
				{
					ui.absolute(),
					ui.aria_hidden(),
					ui.pointer_events(false),
					ui.left((size - w) / 2),
					ui.top((size - h) / 2 - size * 0.08),
					ui.w(w),
					ui.h(h),
					ui.bg_shader(face_shader),
					ui.shader_param(0, color(.Caution)),
					ui.shader_param(
						1,
						[4]f32 {
							0.25 if finish == .Pixel else 1,
							0,
							0,
							1 if finish == .Solid else 0.5,
						},
					),
					ui.shader_param(2, color(.Ink)),
					ui.shader_param(3, face_params(look, hue, status, live, call)),
					ui.shader_clock(live),
				},
			),
		},
	)
}
