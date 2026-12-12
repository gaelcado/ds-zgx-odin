package kit

import "core:fmt"
import ui "libs:zgx"

Run_State :: enum {
	Queued,
	Running,
	Blocked,
	Failed,
	Complete,
	Stopped,
}
run_status :: proc(state: Run_State) -> ui.Node {
	switch state {
	case .Queued:
		return badge("Queued")
	case .Running:
		return ui.row({ui.items(.Center), ui.gap(7), loader(), txt("Running", .Label, .Info)})
	case .Blocked:
		return badge("Needs approval", .Caution)
	case .Failed:
		return badge("Failed", .Danger)
	case .Complete:
		return badge("Complete", .Success)
	case .Stopped:
		return badge("Stopped")
	}
	unreachable()
}

tool_call :: proc(
	title: string,
	glyph: Glyph,
	status: Run_State,
	open: ui.Bool,
	output: proc() -> ui.Node,
	action_button: ui.Node = 0,
) -> ui.Node {
	return stack(
		{
			ui.row(
				{
					ui.w_full(),
					ui.items(.Center),
					ui.gap(10),
					ui.column({ui.min_w(0), ui.grow(1), disclosure(title, glyph, open)}),
					run_status(status),
				},
			),
			fold(open, output),
			flow({action_button}) if action_button != 0 else nil,
		},
		gap.sm,
	)
}
code_block :: proc(
	name, language: string,
	open: ui.Bool,
	body: proc() -> ui.Node,
	copy: ui.Arg,
) -> ui.Node {
	return stack(
		{
			ui.row(
				{
					ui.dir("ltr"),
					ui.w_full(),
					ui.items(.Center),
					ui.gap(8),
					ui.column({ui.grow(1), ui.min_w(0), disclosure(name, .Code, open)}),
					caption(language),
					action(.Copy, "Copy code", copy),
				},
			),
			fold(open, body),
		},
		gap.sm,
	)
}
code_text :: proc(s: string, copy: ui.Arg = nil) -> ui.Node {
	return ui.row(
		{
			ui.dir("ltr"),
			ui.w_full(),
			ui.px(gap.md),
			ui.py(gap.sm if copy != nil else gap.md),
			ui.gap(gap.sm),
			ui.items(.Center),
			ui.bg(surface(.Inset)),
			ui.rounded(radius.control),
			ui.column({ui.grow(1), ui.min_w(0), txt(s, .Code, .Ink, true, true)}),
			action(.Copy, "Copy code", copy) if copy != nil else nil,
		},
	)
}
citation :: proc(label: string, open: ui.Bool, source: proc() -> ui.Node) -> ui.Node {
	return stack({disclosure(label, .Book, open), fold(open, source)}, gap.xs)
}
response_actions :: proc(
	copy: ui.Arg,
	feedback: ^Choice,
	retry: ui.Arg = nil,
	retry_target: ui.Ref = nil,
) -> ui.Node {
	return flow(
		{
			action(.Copy, "Copy answer", copy),
			action(.Refresh, "Regenerate answer", retry, target = retry_target) if retry != nil else nil,
			dropdown(feedback, "Rate answer", .Chat),
		},
		gap.sm,
	)
}
stream_output :: proc(text: ui.Str, state: Run_State, control: ui.Node) -> ui.Node {
	return stack(
		{
			flow({run_status(state), control}),
			reading_column(styled_text(
				.Reading,
				{ui.wrap(), ui.selectable(), ui.color(color(.Ink)), text},
			)),
		},
		gap.md,
	)
}

// A step may be retried or paused by the host. Include a text status even
// when a glyph also communicates it visually.
plan_step :: proc(title, hint: string, status: Run_State) -> ui.Node {
	return setting(title, hint, run_status(status))
}

task_plan :: proc(
	name: string,
	open: ui.Bool,
	done: ui.Int,
	total: int,
	steps: proc() -> ui.Node,
) -> ui.Node {
	return stack(
		{
			ui.row(
				{
					ui.w_full(),
					ui.items(.Center),
					ui.gap(8),
					ui.column({ui.min_w(0), ui.grow(1), disclosure(name, .Table, open)}),
					number_flip(done),
					caption(fmt.tprintf("of %d", total)),
				},
			),
			fold(open, steps),
		},
		gap.md,
	)
}
// Once a boundary button disables itself, the next keyboard action
// belongs on the remaining direction. Let the enabled state settle first.
focus_other_version :: proc(c: ^Counter) {
	if ui.peek(c.at_high) {ui.focus(c.previous)} else if ui.peek(c.at_low) {ui.focus(c.next)}
}

answer_versions :: proc(c: ^Counter) -> ui.Node {
	return flow(
		{step_action(.Arrow if rtl else .Back, "Previous answer", ui.on_click(proc(s: ^Counter) {
						ui.add(s.value, -1)
						if ui.peek(s.value) == s.low {ui.after(0, focus_other_version, s)}
					}, c), c.at_low, c.previous), number_flip(c.value), caption(fmt.tprintf("of %d", c.high)), step_action(.Back if rtl else .Arrow, "Next answer", ui.on_click(proc(s: ^Counter) {
						ui.add(s.value, 1)
						if ui.peek(s.value) == s.high {ui.after(0, focus_other_version, s)}
					}, c), c.at_high, c.next)},
		gap.sm,
	)
}

// Keep highlights in the selectable paragraph. Weight distinguishes
// references even when the accent is close to the surrounding ink.
transcript_line :: proc(before, reference, after: string) -> ui.Node {
	return rich_line(before, ui.span({ui.color(color(.Link)), ui.weight(600), reference}), after)
}

rich_line :: proc(before: string, span: ui.Node, after: string) -> ui.Node {
	paragraph := ui.rich(face_args(
		type_scale[.Reading],
		{
			ui.w_full(),
			ui.wrap(),
			ui.selectable(),
			ui.color(color(.Ink)),
			before,
			span,
			after,
		},
	))
	return reading_column(paragraph)
}
