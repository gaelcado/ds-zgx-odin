package kit

import "core:fmt"
import ui "libs:zgx"

loaders: [2]ui.Shader
init_assets :: proc() {
	if face_shader ==
	   nil {shader, why := ui.shader(#load("../assets/zeron/bot-face.wgsl", string), 30); if shader == nil {fmt.eprintln(why)}; face_shader = shader}
	if antigravity ==
	   nil {antigravity, _ = ui.decode_image(#load("../assets/zeron/antigravity.png"))}
	for source, i in loader_sources {
		if loaders[i] != nil {continue}
		shader, why := ui.shader(source, 30)
		if shader == nil {fmt.eprintln(why)}
		loaders[i] = shader
	}
}
release_assets :: proc() {
	if face_shader != nil {ui.release_shader(face_shader); face_shader = nil}
	for &s in loaders {if s != nil {ui.release_shader(s); s = nil}}
	if antigravity != nil {ui.release_bitmap(antigravity); antigravity = nil}
}
loader :: proc(size: f32 = 18, subagent := false) -> ui.Node {
	shader := loaders[int(subagent)]
	if shader == nil {return symbol("status-working", .Muted, size)}
	still := .Reduced_Motion in ui.prefers()
	return ui.row(
		{
			ui.w(size),
			ui.h(size),
			ui.aria_label("Running"),
			ui.bg_shader(shader),
			ui.shader_param(0, color(.Link)),
			ui.shader_param(1, [4]f32{1 if still else 0, 0, 0, 0}),
			ui.shader_clock(!still),
		},
	)
}
Transition :: struct {
	from, to:         string,
	ms, start, steps: int,
}
// One playhead per control. Elapsed time keeps the original duration even
// when a frame is skipped. A second click reverses the current pose.
Player :: struct {
	active: ui.Bool,
	frame:  ui.Int,
	clip:   ^Transition,
	target: int,
	began:  f64,
	origin: int,
	timer:  ui.Timer,
}
reset :: proc(p: ^Player, clip: ^Transition, end := false) {
	if p.timer != nil {ui.stop(p.timer); p.timer = nil}
	if p.frame == nil {p.frame = ui.state(0)}
	p.clip = clip
	p.target = clip.start + (clip.steps if end else 0)
	ui.set(p.frame, p.target)
}
tick :: proc(p: ^Player) {
	delta := int((ui.now() - p.began) * f64(p.clip.steps) / f64(p.clip.ms) + 0.5)
	at :=
		min(p.target, p.origin + delta) if p.target >= p.origin else max(p.target, p.origin - delta)
	ui.set(p.frame, at)
	if at == p.target && p.timer != nil {ui.stop(p.timer); p.timer = nil}
}
play :: proc(p: ^Player, end: bool) {
	target := p.clip.start + (p.clip.steps if end else 0)
	if target == p.target {return}
	p.target = target
	if .Reduced_Motion in ui.prefers() {reset(p, p.clip, end); return}
	p.began = ui.now()
	p.origin = ui.get(p.frame)
	if p.timer == nil {p.timer = ui.every(1000.0 / 60, tick, p)}
}
reverse :: proc(p: ^Player) {play(p, p.target == p.clip.start)}
frame_icon :: proc(index: int) -> ui.Node {return vector(poses[index], 16, color(.Muted))}
frame_preview :: proc(index: int) -> ui.Node {return vector(poses[index], 52, color(.Ink))}
init_agent :: proc(p: ^Player, active: ui.Bool) {
	p.active = active
	for &a in animations {if a.from == "pause" && a.to == "play" {reset(p, &a, !ui.get(active)); return}}
}
set_agent :: proc(p: ^Player, active: bool) {
	ui.set(p.active, active)
	play(p, !active)
}
toggle_agent :: proc(p: ^Player) {set_agent(p, !ui.get(p.active))}

// Zeron 0.3.30 ds/sidebar_icon.luau. The divider expands in the same 24-unit frame.
sidebar_icon :: proc(open: ui.Bool, size: f32 = 17) -> ui.Node {
	s := size / 24
	stroke: f32 = 1.75
	return ui.row(
		{
			ui.w(size),
			ui.h(size),
			ui.shrink(0),
			ui.row(
				{
					ui.absolute(),
					ui.left((3 - stroke / 2) * s),
					ui.top((4 - stroke / 2) * s),
					ui.w((18 + stroke) * s),
					ui.h((16 + stroke) * s),
					ui.rounded((4 + stroke / 2) * s),
					ui.border(stroke * s),
					ui.border_color(color(.Muted)),
				},
			),
			ui.row(
				{
					ui.absolute(),
					ui.left(6.5 * s),
					ui.top(7.5 * s),
					ui.h(9 * s),
					ui.rounded(0.875 * s),
					ui.bg(color(.Muted)),
					ui.animated(.W, ui.tween(open, duration(200), Ease, stroke * s, 5.5 * s)),
				},
			),
		},
	)
}

// Both poses stay mounted. Reversing the flag retargets the current tween.
icon_pose :: proc(flag: ui.Bool, entering: bool, glyph: ui.Node) -> ui.Node {
	ms := duration(Slow)
	return ui.row(
		{
			ui.animated(
				.Opacity,
				ui.tween(flag, ms, Ease, f32(0 if entering else 1), f32(1 if entering else 0)),
			),
			ui.animated(
				.Scale,
				ui.tween(
					flag,
					ms,
					Ease,
					f32(0.25 if entering else 1),
					f32(1 if entering else 0.25),
				),
			),
			ui.animated(
				.Blur,
				ui.tween(flag, ms, Ease, f32(4 if entering else 0), f32(0 if entering else 4)),
			),
			glyph,
		},
	)
}

swap_icon :: proc(flag: ui.Bool, off, on: ui.Node) -> ui.Node {
	return ui.row(
		{
			ui.shrink(0),
			ui.pointer_events(false),
			icon_pose(flag, false, off),
			ui.row({ui.absolute(), ui.top(0), ui.inset_start(0), icon_pose(flag, true, on)}),
		},
	)
}
