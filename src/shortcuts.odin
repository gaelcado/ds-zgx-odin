package studio
import k "../kit"
import ui "libs:zgx"

shortcuts :: proc() -> ui.Node {
	return k.stack(
		{
			k.section(
				"In the app",
				k.stack(
					{
						k.setting(
							"Search",
							"Find a page, action or harness.",
							k.kbd("cmd+k", .Quiet),
						),
						k.setting("Back to Library", "", k.kbd("cmd+[")),
						k.setting(
							"Send message",
							"Available with a nonempty draft.",
							k.kbd("cmd+return", .Disabled if ui.get(empty_draft) else .Normal),
						),
						k.setting("Close dialog", "", k.kbd("escape")),
					},
					k.gap.md,
				),
			),
			k.section(
				"Key combinations",
				k.flow(
					{
						k.kbd("cmd+shift+n"),
						k.kbd("control+option+delete"),
						k.kbd("cmd+space"),
						k.kbd("shift+tab"),
					},
					24,
				),
			),
			k.section(
				"Tones",
				k.stack(
					{
						k.setting("Quiet", "Beside a label", k.kbd("cmd+k", .Quiet)),
						k.setting("Normal", "In a keyboard legend", k.kbd("cmd+k")),
						k.setting("Disabled", "Unavailable command", k.kbd("cmd+k", .Disabled)),
					},
					k.gap.md,
				),
			),
		},
	)
}
