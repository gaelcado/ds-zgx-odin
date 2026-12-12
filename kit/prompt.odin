package kit

import "core:fmt"
import ui "libs:zgx"

// The host owns the prompt and dispatches a model only after submission.
model_picker :: proc(model, effort: ^Choice, capability: ui.Node) -> ui.Node {
	return stack(
		{
			setting("Model", "", dropdown(model, "Model", .Spark)),
			capability,
			setting("Reasoning effort", "", segments(effort, "Reasoning effort")),
		},
		gap.md,
	)
}

context_chip :: proc(
	name: string,
	kind: Glyph,
	remove: ui.Arg = nil,
	target: ui.Ref = nil,
) -> ui.Node {
	return ui.row(
		{
			ui.items(.Center),
			ui.px(8),
			ui.gap(7),
			ui.bg(wash(.Ink, 12)),
			ui.rounded(9),
			icon(kind, .Secondary_Text, 16),
			txt(name, .Label),
			action(.Close, fmt.tprintf("Remove %s", name), remove, target = target) if remove != nil else nil,
		},
	)
}

Budget :: struct {
	used, capacity: ui.Int,
	ratio:          ui.F32,
	overflow:       ui.Bool,
}
init_budget :: proc(b: ^Budget, used, capacity: ui.Int) {
	b.used, b.capacity = used, capacity
	b.ratio = ui.state_f32(0)
	_ = ui.effect(
		proc(p: ^Budget) {ui.set(
				p.ratio,
				clamp(f32(ui.get(p.used)) / f32(max(ui.get(p.capacity), 1)), 0, 1),
			)},
		b,
	)
	b.overflow = ui.computed(
		proc(p: ^Budget) -> bool {return ui.get(p.used) > ui.get(p.capacity)},
		b,
	)
}
token_meter :: proc(b: Budget) -> ui.Node {
	return stack(
		{
			flow(
				{
					number_flip(b.used, 7),
					caption("of"),
					number_flip(b.capacity, 7),
					caption("tokens"),
				},
				6,
			),
			meter(b.ratio, "Context used"),
			ui.show(
				b.overflow,
				proc() -> ui.Node {return txt(
						"Context limit exceeded. Remove an item or switch models.",
						.Body,
						.Danger,
						true,
					)},
			),
		},
		gap.sm,
	)
}

// A suggested prompt edits the draft. The user still controls sending.
suggestion :: proc(title: string, glyph: Glyph, click: ui.Arg) -> ui.Node {
	return motion_button(
		{
			ui.aria_label(title),
			ui.min_h(34),
			ui.ps(10),
			ui.pe(12),
			ui.rounded(9),
			ui.bg(surface(.Panel)),
			ui.border(Hairline),
			ui.border_color(surface_edge()),
			ui.hover({ui.bg(color(.Hover))}),
			ring(),
			click,
			ui.row(
				{
					ui.items(.Center),
					ui.gap(7),
					icon(glyph, .Muted, 15),
					txt(title, .Label, .Secondary_Text),
				},
			),
		},
	)
}

prompt_choice :: proc(
	question: string,
	answers: ^Choice,
	custom: ui.Str,
	submit: ui.Arg,
) -> ui.Node {
	return stack(
		{
			txt(question, .Title, .Ink, true),
			segments(answers, "Suggested answers"),
			field(custom, "Custom answer", "Or write your own answer…"),
			flow({btn("Use answer", submit)}),
		},
		gap.md,
	)
}
