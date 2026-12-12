package kit

import "core:fmt"
import ui "libs:zgx"

// The host owns the states. No task execution or transport in this package.
agent_row :: proc(name, task: string, id: string, running: ui.Bool, player: ^Player) -> ui.Node {
	return ui.row(
		{
			ui.w_full(),
			ui.items(.Center),
			ui.gap(10),
			mark(id, 34),
			ui.column(
				{
					ui.grow(1),
					ui.min_w(0),
					ui.gap(2),
					txt(name, .Label),
					txt(task, .Detail, .Muted, true),
				},
			),
			ui.show(
				running,
				proc() -> ui.Node {return ui.row(
						{ui.items(.Center), ui.gap(6), loader(18), caption("Running")},
					)},
				proc() -> ui.Node {return caption("Paused")},
			),
			motion_button(
				{
					ui.on_click(toggle_agent, player),
					ui.aria_label(fmt.tprintf("Pause or resume %s", name)),
					ui.tooltip("Pause or resume"),
					ui.p(0),
					ui.w(30),
					ui.h(30),
					ui.items(.Center),
					ui.justify(.Center),
					ui.bg(wash(.Ink, 12)),
					ui.border(0),
					ui.rounded(15),
					ring(),
					ui.hover({ui.bg(color(.Hover))}),
					ui.switch_view(player.frame, frame_icon),
				},
			),
		},
	)
}

// Keep the focus cue on the combined surface. The text editor receives
// input directly, without remounting its selection as focus changes.
edit_focus :: proc(_: ui.Event, p: rawptr) -> bool {ui.set(ui.Bool(p), true); return false}
edit_blur :: proc(_: ui.Event, p: rawptr) -> bool {ui.set(ui.Bool(p), false); return false}
focus_editor :: proc(data: rawptr) {ui.focus(ui.Ref(data))}

composer :: proc(
	draft: ui.Str,
	picker: ui.Node,
	submit: proc(text: string),
	send: ui.Arg,
	send_label := "Send",
	context_button: ui.Node = 0,
	attachment: ui.Node = 0,
	empty_draft: ui.Bool = nil,
	editor: ui.Ref = nil,
) -> ui.Node {
	active := ui.state(false)
	target := editor if editor != nil else ui.ref()
	return ui.column(
		{
			ui.p(12),
			ui.w_full(),
			editor_backing(radius.control + 12, .Composer),
			ui.rounded(radius.control + 12),
			ui.gap(10),
			elevation(),
			ui.outline(t.focus_width),
			ui.outline_offset(Focus_Gap),
			animated_ring_color(active),
			attachment if attachment != 0 else nil,
			editor_input(
				{
					draft,
					ui.ref(target),
					ui.on_focus(edit_focus, rawptr(active)),
					ui.on_blur(edit_blur, rawptr(active)),
					ui.w_full(),
					ui.h(66),
					ui.px(5),
					ui.py(3),
					ui.label("Message"),
					ui.placeholder("Ask an agent…"),
					ui.placeholder_color(color(.Muted)),
					ui.bg(ui.rgba(0)),
					ui.border(0),
					ui.color(color(.Ink)),
					ui.rounded(7),
					ui.on_submit(submit),
					ui.focus_style({ui.outline(0), ui.border(0)}),
				},
				multiline = true,
				typ = .Reading,
			),
			ui.row(
				{
					ui.w_full(),
					ui.gap(9),
					ui.items(.Center),
					context_button if context_button != 0 else nil,
					ui.row({ui.grow(1), ui.h(32), ui.on_click(focus_editor, rawptr(target))}),
					picker,
					motion_button(
						{
							ui.aria_label(send_label),
							ui.tooltip(send_label),
							ui.w(32),
							ui.h(32),
							ui.p(0),
							ui.rounded(16),
							ui.border(0),
							ui.bg(color(.Primary)),
							ui.items(.Center),
							ui.justify(.Center),
							ui.disabled(empty_draft) if empty_draft != nil else nil,
							ui.animated(.Opacity, ui.tween(empty_draft, duration(Fast), Ease, f32(1), f32(0.35))) if empty_draft != nil else nil,
							ui.hover({ui.bg(wash(.Primary, 219))}),
							ring(),
							send,
							icon(.Send, .On_Primary, 18),
						},
					),
				},
			),
		},
	)
}

// Keep destructive effects with the host. A confirmation may be cancelled
// without executing or clearing the pending action.
confirm :: proc(open: ui.Bool, title, detail, accept: string, action: ui.Arg) -> ui.Node {
	return ui.modal(
		open,
		{
			ui.label(title),
			ui.autofocus(),
			ui.reactive_style(confirm_width),
			ui.p(0),
			ui.rounded(radius.large),
			ui.bg(ui.rgba(0)),
			ui.column(
				{
					ui.w_full(),
					ui.rounded(radius.large),
					popup_shadow(),
					frost(),
					ui.column(
						{
							ui.w_full(),
							ui.p(gap.lg),
							ui.dir("rtl" if rtl else "ltr"),
							ui.gap(gap.lg),
							ui.rounded(radius.large),
							ui.bg(popup_fill()),
							ui.border(0.5),
							ui.border_color(surface_edge()),
							ui.row(
								{
									ui.items(.Center),
									ui.gap(12),
									icon(.Alert, .Danger, 24),
									txt(title, .Title, .Ink, true),
								},
							),
							txt(detail, .Body, .Secondary_Text, true),
							ui.row(
								{
									ui.w_full(),
									ui.flex_wrap(),
									ui.justify(.End),
									ui.gap(gap.sm),
									btn("Cancel", flip(open), .Secondary),
									btn(accept, action, .Destructive),
								},
							),
						},
					),
				},
			),
		},
	)
}

confirm_width :: proc(_: rawptr) -> ui.Prop {
	w, _ := ui.window_size()
	return ui.w(f32(min(400, ui.get(w) - 2*f64(gap.lg))))
}

empty :: proc(symbol: Glyph, title, detail: string, action: ui.Node) -> ui.Node {
	return ui.column(
		{
			ui.w_full(),
			ui.items(.Center),
			ui.gap(gap.sm),
			ui.py(20),
			ui.row(
				{
					ui.w(48),
					ui.h(48),
					ui.rounded(17),
					ui.items(.Center),
					ui.justify(.Center),
					ui.bg(surface(.Inset)),
					ui.border(1),
					ui.border_color(surface_edge()),
					icon(symbol, .Secondary_Text, 23),
				},
			),
			txt(title, .Title, .Ink, true),
			txt(detail, .Detail, .Muted, true),
			ui.row({ui.pt(6), action}),
		},
	)
}

diff_row :: proc(line_number: int, removed: bool, code: string, compact := false) -> ui.Node {
	tone := Role.Danger if removed else Role.Success
	face := compact_code if compact else type_scale[.Code]
	return ui.row(
		{
			ui.w_full(),
			ui.dir("ltr"),
			ui.py(f32(3.5) if compact else 5),
			ui.px(f32(12) if compact else 16),
			ui.gap(10),
			ui.items(.Start),
			ui.bg(wash(tone, 25)),
			ui.text(face_args(face, {ui.shrink(0), ui.color(color(.Secondary_Text)), fmt.tprintf("%d", line_number)})),
			ui.text(face_args(face, {ui.shrink(0), ui.color(color(tone)), "−" if removed else "+"})),
			ui.text(face_args(face, {ui.min_w(0), ui.wrap(), ui.color(color(.Ink)), code})),
		},
	)
}
