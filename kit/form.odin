package kit

import ui "libs:zgx"

field_label :: proc(label: string, target: ui.Ref) -> ui.Node {
	return ui.row(
		{
			ui.w_full(),
			ui.min_h(24),
			ui.items(.Center),
			ui.on_click(focus_editor, rawptr(target)),
			txt(label, .Label, .Ink, true),
		},
	)
}

// Bind value, error, submit and focus to the same ZGX form field. Keep
// the input mounted while the helper changes, including during correction.
form_input :: proc(form: ^ui.Form, key: $F, label, example, help: string) -> ui.Node {
	binding := ui.form_field(form, key)
	invalid := ui.computed(proc(f: ^ui.Form_Field) -> bool {return ui.get(f.error) != ""}, binding)
	valid := ui.computed(proc(f: ^ui.Form_Field) -> bool {return ui.get(f.error) == ""}, binding)
	return stack(
		{
			ui.on_cleanup(
				proc(data: rawptr) {ui.release_computed(ui.Bool(data))},
				rawptr(invalid),
			),
			field_label(label, binding.ref),
			ui.row(
				{
					ui.w_full(),
					field(
						ui.form_str(form, key),
						label,
						example,
						invalid = invalid,
						binding = binding,
						help = help,
						pending = form.pending,
					),
				},
			),
			ui.column(
				{
					ui.w_full(),
					ui.live(.Polite),
					ui.on_cleanup(
						proc(data: rawptr) {ui.release_computed(ui.Bool(data))},
						rawptr(valid),
					),
					ui.row({ui.hidden(invalid), txt(help, .Detail, .Muted, true)}),
					styled_text(
						.Detail,
						{
							ui.hidden(valid),
							binding.error,
							ui.wrap(),
							ui.color(color(.Danger)),
						},
					),
				},
			),
		},
		gap.xs,
	)
}
