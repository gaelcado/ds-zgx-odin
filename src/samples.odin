package studio

import k "../kit"
import ui "libs:zgx"

// Non-interactive illustrations share the catalogue's tokens, marks and activity shaders.
// The enclosing button is the single keyboard target for each sample.
mini :: proc(s: string, role := k.Role.Ink, size: f32 = 12, weight: f32 = 500) -> ui.Node {
	face := k.Face{size, size * 4 / 3, weight, 0, .Sans}
	return ui.text(k.face_args(face, {ui.color(k.color(role)), ui.truncate(), s}))
}
paper :: proc(kids: []ui.Arg, w: f32 = 214, pad: f32 = 12, gap: f32 = 9, r: f32 = 12) -> ui.Node {
	return ui.column({ui.w(w), ui.max_w(ui.pct(100)), k.paper(kids, pad, gap, r)})
}
mini_agent :: proc(n: int) -> ui.Node {
	h := k.harnesses[n]
	return ui.row(
		{
			ui.w_full(),
			ui.gap(8),
			ui.items(.Center),
			k.mark(h.id, 20),
			mini(h.label),
			k.space(),
			k.loader(17) if n == 0 else k.icon(.Check, .Success, 15) if n == 1 else k.icon(.Pause, .Muted, 14),
		},
	)
}
mini_setting :: proc(s: string, on: bool) -> ui.Node {
	return ui.row(
		{
			ui.w_full(),
			ui.items(.Center),
			k.txt(s, .Label),
			k.space(),
			k.toggle_track(ui.state(on)),
		},
	)
}

swatches :: proc() -> ui.Node {
	a := make([dynamic]ui.Arg, context.temp_allocator)
	append(&a, ui.gap(5))
	for accent in k.Accent {
		append(
			&a,
			ui.row(
				{
					ui.w(21),
					ui.h(21),
					ui.rounded(11),
					ui.bg(k.accent_colors[k.t.mode][accent]),
					ui.border(1),
					ui.border_color(k.wash(.Ink, 25)),
				},
			),
		)
	}
	return ui.row(a[:])
}
sample :: proc(id: Page) -> ui.Node {
	switch id {
	case .Home:
		return brand()
	case .Composer:
		return paper(
			{
				ui.row({ui.px(4), ui.pt(3), mini("Ask an agent…", .Secondary_Text, 12, 400)}),
				ui.row(
					{
						ui.w_full(),
						ui.items(.Center),
						ui.gap(7),
						k.icon(.Plus, .Secondary_Text, 16),
						k.space(),
						k.mark("claude-code", 17),
						k.with_chevron(mini("Claude Code", .Ink, 11), size = 12),
						ui.row(
							{
								ui.w(24),
								ui.h(24),
								ui.rounded(12),
								ui.bg(k.color(.Primary)),
								ui.items(.Center),
								ui.justify(.Center),
								k.icon(.Send, .On_Primary, 15),
							},
						),
					},
				),
			},
			224,
			10,
			26,
			15,
		)
	case .Trees:
		return paper(
			{
				ui.row(
					{
						ui.items(.Center),
						ui.gap(7),
						k.icon(.Folder, .Secondary_Text, 17),
						mini("Zeron"),
					},
				),
				k.tree_row(
					false,
					ui.row(
						{
							ui.items(.Center),
							ui.gap(7),
							k.mark("claude-code", 17),
							mini("Composer"),
						},
					),
					29,
				),
				k.tree_row(
					true,
					ui.row(
						{ui.items(.Center), ui.gap(7), k.mark("codex", 17), mini("Code review")},
					),
					29,
				),
			},
			183,
			11,
			0,
		)
	case .Agents:
		return paper({mini_agent(0), mini_agent(1), mini_agent(2)}, 195, 12, 10)
	case .Changes:
		return paper(
			{
				ui.row(
					{
						ui.w_full(),
						ui.px(11),
						ui.py(10),
						ui.gap(7),
						ui.items(.Center),
						k.symbol("file-diff", .Muted, 15),
						mini("layout.odin"),
						k.space(),
						mini("+1", .Success, 11),
						mini("−1", .Danger, 11),
					},
				),
				change_lines(true),
				ui.row({ui.h(9)}),
			},
			213,
			0,
			0,
			11,
		)
	case .Buttons:
		return ui.row(
			{
				ui.gap(k.gap.sm),
				ui.items(.Center),
				k.button_face("Cancel", .Secondary),
				k.button_face("Create", leading = .Plus),
			},
		)
	case .Palette:
		return swatches()
	case .Controls:
		return paper(
			{mini_setting("Notifications", true), k.line(), mini_setting("Local mode", false)},
			186,
		)
	case .Thread:
		return ui.column(
			{
				ui.w(218),
				ui.gap(14),
				ui.row(
					{k.space(), paper({mini("Which files changed?", .Ink, 11)}, 165, 9, 0, 12)},
				),
				ui.row(
					{
						ui.gap(8),
						ui.items(.Center),
						k.mark("codex", 21),
						mini("One file changed.", .Secondary_Text),
					},
				),
			},
		)
	case .Permission:
		return paper(
			{
				ui.row(
					{
						ui.items(.Center),
						ui.gap(8),
						k.icon(.Shield, .Caution, 16),
						mini("Read folder?"),
					},
				),
				ui.row({ui.gap(6), k.button_face("Deny", .Secondary), k.button_face("Allow")}),
			},
			186,
			12,
			15,
		)
	case .Feedback:
		return ui.column(
			{
				ui.gap(10),
				ui.items(.Center),
				k.badge("Running", .Info),
				ui.row({ui.gap(8), k.badge("Completed", .Success), k.badge("Error", .Danger)}),
			},
		)
	case .Motion:
		return ui.row({ui.gap(14), ui.items(.Center), k.loader(44), k.loader(26, true)})
	case .Icons:
		return ui.row(
			{
				ui.gap(18),
				ui.items(.Center),
				k.icon(.Folder, .Ink, 24),
				k.icon(.Branch, .Ink, 24),
				k.icon(.Terminal, .Ink, 24),
				k.icon(.Spark, .Secondary_Text, 24),
			},
		)
	case .Harnesses:
		return ui.row(
			{
				ui.gap(8),
				k.mark("claude-code", 37),
				k.mark("codex", 37),
				k.mark("cursor", 37),
				k.mark("antigravity", 37),
			},
		)
	case .Fields:
		return ui.column(
			{
				ui.gap(7),
				k.txt("Project name", .Label),
				ui.row(
					{
						ui.w(186),
						ui.h(k.t.control),
						ui.px(10),
						ui.items(.Center),
						ui.rounded(k.radius.control),
						ui.border(k.Hairline),
						ui.border_color(k.input_edge()),
						ui.bg(k.surface(.Inset)),
						k.txt("Zeron", .Body),
						ui.row({ui.w(1), ui.h(14), ui.bg(k.color(.Secondary_Text))}),
					},
				),
			},
		)
	case .Tabs:
		return ui.column(
			{
				ui.w(184),
				k.tab_strip(
					ui.row(
						{
							ui.items(.Center),
							ui.gap(k.gap.xl),
							ui.row(
								{
									ui.h(k.t.control + k.gap.xs),
									ui.items(.Center),
									k.txt("Preview", .Label),
									ui.row(
										{
											ui.absolute(),
											ui.bottom(0),
											ui.h(2),
											ui.w_full(),
											ui.bg(k.color(.Ink)),
											ui.rounded(1),
										},
									),
								},
							),
							k.txt("Log", .Label, .Muted),
							k.txt("Files", .Label, .Muted),
						},
					),
				),
			},
		)
	case .Overlays:
		return paper(
			{
				ui.row({ui.gap(10), k.icon(.Copy, .Muted, 15), mini("Duplicate")}),
				k.line(),
				ui.row(
					{
						ui.gap(10),
						k.symbol("trash-bin-minimalistic", .Danger, 15),
						mini("Delete", .Danger),
					},
				),
			},
			148,
		)
	case .Type:
		return ui.row(
			{
				ui.items(.Center),
				ui.gap(14),
				mini("Aa", .Ink, 48, 600),
				mini("Aa", .Muted, 35, 400),
			},
		)
	case .Space:
		a := make([dynamic]ui.Arg, context.temp_allocator)
		append(&a, ui.gap(8), ui.items(.Center))
		for v in ([6]f32{4, 8, 12, 16, 24, 32}) {append(&a, ui.row({ui.w(v), ui.h(34), ui.rounded(3), ui.bg(k.wash(.Ink, 48)), ui.border(1), ui.border_color(k.color(.Stroke))}))}
		return ui.row(a[:])
	case .Materials:
		return ui.row(
			{
				ui.w_full(),
				ui.h_full(),
				ui.items(.Center),
				ui.justify(.Center),
				backdrop(),
				ui.row(
					{
						ui.w(102),
						ui.h(44),
						ui.rounded(22),
						k.sheet(.Regular, 22),
						ui.items(.Center),
						ui.justify(.Center),
						ui.border(1),
						ui.border_color(k.surface_edge()),
						k.txt("Zeron", .Label),
					},
				),
			},
		)
	case .Table:
		return paper(
			{
				ui.row(
					{
						ui.gap(9),
						k.icon(.Code, .Muted, 15),
						mini("layout.odin"),
						k.space(),
						mini("Modified", .Caution, 11),
					},
				),
				k.line(),
				ui.row(
					{
						ui.gap(9),
						k.icon(.Code, .Muted, 15),
						mini("main.odin"),
						k.space(),
						mini("Up to date", .Success, 11),
					},
				),
			},
			191,
		)
	case .Keys:
		return k.kbd("cmd+shift+n")
	case .Faces:
		return k.bot_face(.Kawaii, 60, .Mint)
	case .Voice:
		return k.bot_face(.Plain, 54, .Sky, call = .Listening)
	case .Models:
		return paper(
			{
				k.with_chevron(k.txt("Studio", .Label)),
				ui.row({ui.gap(k.gap.sm), k.badge("Text"), k.badge("Images"), k.badge("Tools")}),
			},
		)
	case .Context:
		return k.context_chip("layout.odin", .Code)
	case .Questions:
		return paper(
			{
				k.txt("What should I review?", .Label),
				ui.row(
					{
						ui.gap(k.gap.sm),
						k.button_face("This file"),
						k.button_face("Project", .Secondary),
					},
				),
			},
		)
	case .Slash:
		return paper(
			{
				k.txt("/review", .Code),
				k.txt("Review the current changes.", .Detail, .Secondary_Text),
			},
		)
	case .Stream:
		return paper({k.run_status(.Running), k.txt("The composer now uses…", .Body)})
	case .Tools:
		return paper(
			{
				k.with_chevron(k.txt("Read file", .Label, .Success)),
				k.with_chevron(k.txt("Run tests", .Label, .Danger)),
			},
		)
	case .Code:
		return paper(
			{
				k.with_chevron(k.txt("layout.odin", .Label)),
				k.txt("ui.gap(k.gap.md),", .Code, .Secondary_Text),
			},
		)
	case .Sources:
		return paper(
			{
				k.txt("Sources", .Label),
				k.with_chevron(k.txt("[1]  layout.odin", .Label, .Secondary_Text)),
			},
		)
	case .Actions:
		return paper(
			{
				ui.row(
					{
						ui.items(.Center),
						ui.gap(k.gap.md),
						k.icon(.Copy),
						k.icon(.Refresh),
						k.with_chevron(k.txt("Rate answer", .Label)),
					},
				),
			},
		)
	case .Surfaces:
		return paper(
			{
				k.txt("Window", .Label),
				ui.row(
					{
						ui.gap(k.gap.md),
						ui.row({ui.bg(k.surface(.Canvas)), ui.p(k.gap.sm), k.caption("Canvas")}),
						ui.row({ui.bg(k.surface(.Inset)), ui.p(k.gap.sm), k.caption("Inset")}),
					},
				),
			},
		)
	case .Contrast:
		return paper(
			{
				ui.row(
					{
						ui.items(.Center),
						ui.gap(k.gap.md),
						k.txt("Aa", .Heading),
						k.txt("Aa", .Heading, .Secondary_Text),
						k.txt("Aa", .Heading, .Muted),
					},
				),
			},
			160,
		)
	case .Interaction:
		return k.kbd("shift+tab")
	case .Plan:
		return paper(
			{
				k.with_chevron(k.txt("Update the composer", .Label)),
				ui.row(
					{
						ui.gap(k.gap.md),
						ui.items(.Center),
						k.caption("1 of 4"),
						k.run_status(.Running),
					},
				),
			},
		)
	case .Transcript:
		return paper({k.transcript_line("Review the change in ", "layout.odin", ".")})
	case .Settings:
		return paper(
			{
				ui.row(
					{
						ui.items(.Center),
						ui.gap(8),
						k.icon(.Sun),
						mini("Theme"),
						k.space(),
						k.with_chevron(mini("Auto", .Muted), size = 12),
					},
				),
				k.line(),
				mini_setting("Compact mode", true),
			},
			181,
		)
	}
	return ui.row(nil)
}
