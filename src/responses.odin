package studio
import k "../kit"
import "core:strings"
import ui "libs:zgx"

code_open, source_a, source_b, reads_open, build_open, write_open, approved: ui.Bool
build_state, stream_state, version: ui.Int
variants_counter: k.Counter
regenerate_target: ui.Ref
build_timer: ui.Timer
stream_text: ui.Str
stream_index: int
stream_timer: ui.Timer
ratings: [len(chats) + 1 + len(alternative_answers)]k.Choice
rating_items: [len(ratings)][3]k.Option
init_responses :: proc() {
	code_open, source_a, source_b = ui.state(true), ui.state(true), ui.state(false)
	reads_open, build_open, write_open, approved =
		ui.state(false), ui.state(true), ui.state(false), ui.state(false)
	build_state = ui.state(int(k.Run_State.Failed))
	stream_state = ui.state(int(k.Run_State.Queued))
	stream_text = ui.state("")
	stream_index, stream_timer, build_timer = 0, nil, nil
	regenerate_target = ui.ref()
	k.init_counter(&variants_counter, 1, len(alternative_answers), 1)
	version = ui.computed(proc() -> int {return ui.get(variants_counter.value) - 1})
	for &r, i in ratings {
		rating_items[i] = {{name = "Rate answer"}, {name = "Helpful"}, {name = "Not helpful"}}
		k.init_choice(&r, rating_items[i][:])
	}
}

Code_Sample :: "row :: proc() -> ui.Node {\n    return ui.row({\n        ui.gap(k.gap.md),\n        k.icon(.Check),\n        k.txt(\"Ready\"),\n    })\n}"
code_blocks :: proc() -> ui.Node {
	return k.stack(
		{
			k.code_block(
				"layout.odin",
				"Odin",
				code_open,
				proc() -> ui.Node {return k.code_text(Code_Sample)},
				ui.on_click(proc() {copy(Code_Sample)}),
			),
			k.section(
				"Inline code",
				k.rich_line(
					"Use ",
					ui.span(k.face_args(k.type_scale[.Code], {"k.gap.md"})),
					" for the row gap.",
				),
			),
		},
	)
}
sources :: proc() -> ui.Node {
	return k.stack(
		{
			k.prose(
				"The composer uses the medium spacing token [1]. In the current theme that adds twelve points between controls [2].",
			),
			k.section(
				"Sources",
				k.stack(
					{
						k.citation(
							"[1]  layout.odin",
							source_a,
							proc() -> ui.Node {return k.stack(
									{
										k.caption("Line 10 · Working tree"),
										k.code_text("ui.gap(k.gap.md),"),
										k.flow({k.btn("View change", link(.Changes), .Secondary)}),
									},
									8,
								)},
						),
						k.line(),
						k.citation(
							"[2]  Spacing",
							source_b,
							proc() -> ui.Node {return k.stack(
									{
										k.prose("Medium · 12 pt", .Body),
										k.flow({k.btn("See spacing", link(.Space), .Secondary)}),
									},
									8,
								)},
						),
					},
					8,
				),
			),
		},
	)
}

retry_build :: proc() {
	if k.Run_State(ui.get(build_state)) == .Running {return}
	ui.set(build_state, int(k.Run_State.Running))
	build_timer = ui.after(
		1000,
		proc() {build_timer = nil; ui.set(build_state, int(k.Run_State.Complete))},
	)
}
build_call :: proc(id: int) -> ui.Node {
	state := k.Run_State(id)
	button: ui.Node
	if state ==
	   .Failed {button = k.btn("Retry", ui.on_click(retry_build), .Secondary, leading = .Refresh)}
	return k.tool_call("Run tests", .Terminal, state, build_open, proc() -> ui.Node {
			status := k.Run_State(ui.get(build_state))
			if status == .Failed {return k.code_text("./dev test\nThe runner timed out.")}
			if status == .Running {return k.code_text("./dev test\nChecking layout…")}
			return k.code_text("./dev test\nAll checks passed.")
		}, button)
}
tool_activity :: proc() -> ui.Node {
	return k.stack(
		{
			k.tool_call(
				"Read file",
				.Book,
				.Complete,
				reads_open,
				proc() -> ui.Node {return k.code_text("layout.odin\nui.gap(k.gap.md),")},
			),
			k.line(),
			report_call(),
			k.line(),
			ui.switch_view(build_state, build_call),
			k.flow(
				{
					k.btn(
						"Reset run",
						ui.on_click(
							proc() {if build_timer != nil {ui.stop(build_timer); build_timer = nil}
								ui.set(approved, false)
								ui.set(build_state, int(k.Run_State.Failed))},
						),
						.Quiet,
					),
				},
			),
			k.prose("Simulated run. No files are read or written.", .Body, .Muted),
		},
	)
}
report_call :: proc() -> ui.Node {
	return ui.show(
		approved,
		proc() -> ui.Node {return k.tool_call(
				"Save report",
				.Folder,
				.Complete,
				write_open,
				proc() -> ui.Node {return k.code_text("Report saved in memory.")},
			)},
		proc() -> ui.Node {return k.tool_call(
				"Save report",
				.Folder,
				.Blocked,
				write_open,
				proc() -> ui.Node {return k.code_text("Write review.md to the project folder.")},
				k.btn("Allow once", k.flip(approved), .Secondary),
			)},
	)
}

Stream_Chunks := [?]string {
	"The composer ",
	"now uses ",
	"the medium ",
	"spacing token. ",
	"That keeps ",
	"the gap ",
	"consistent ",
	"with the toolbar. ",
	"You can ",
	"review ",
	"the change ",
	"in layout.odin.",
}
stop_stream :: proc() {
	if stream_timer != nil {ui.stop(stream_timer); stream_timer = nil}
	ui.set(stream_state, int(k.Run_State.Stopped))
}
start_stream :: proc() {
	if stream_timer != nil {return}
	if stream_index == len(Stream_Chunks) {stream_index = 0; ui.set(stream_text, "")}
	ui.set(stream_state, int(k.Run_State.Running))
	stream_timer = ui.every(200, proc() -> bool {
		stream_index += 1
		ui.set(
			stream_text,
			strings.concatenate(Stream_Chunks[:stream_index], context.temp_allocator),
		)
		if stream_index == len(Stream_Chunks) {
			ui.set(stream_state, int(k.Run_State.Complete)); stream_timer = nil; return false
		}
		return true
	})
}
streaming :: proc() -> ui.Node {
	return k.stack({ui.switch_view(stream_state, proc(id: int) -> ui.Node {
			status := k.Run_State(id)
			label := "Start reply"
			if status == .Stopped {label = "Resume"}
			if status == .Complete {label = "Replay"}
			control: ui.Node
			if status ==
			   .Running {control = k.btn("Stop reply", ui.on_click(stop_stream), .Secondary, leading = .Stop)} else {control = k.btn(label, ui.on_click(start_stream), .Secondary, leading = .Play)}
			return k.stream_output(stream_text, status, control)
		}), k.caption("Local playback · No model connection")})
}

reply_actions :: proc(id: int) -> ui.Node {
	return k.response_actions(
		ui.on_click(proc() {copy(chats[max(ui.get(conversation), 0)].answer)}),
		&ratings[id + 1],
	)
}
alternative_answers := [?]string {
	"The medium gap keeps the composer aligned with the toolbar.",
	"Use k.gap.md to match the toolbar’s twelve-point spacing.",
}
regenerate :: proc() {
	next := (ui.get(version) + 1) % len(alternative_answers)
	k.choose(&rating_items[len(chats) + 1 + next][0])
	ui.set(variants_counter.value, next + 1)
}
message_actions :: proc() -> ui.Node {
	return k.stack(
		{
			k.answer_versions(&variants_counter),
			ui.switch_view(
				version,
				proc(v: int) -> ui.Node {return k.stack(
						{
							k.prose(alternative_answers[v]),
							k.response_actions(
								ui.on_click(proc() {copy(alternative_answers[ui.get(version)])}),
								&ratings[len(chats) + 1 + v],
								ui.on_click(regenerate),
								regenerate_target,
							),
						},
						12,
					)},
				keep_focus = true,
			),
			k.prose(
				"Browse two local replies. Each keeps its own rating until you regenerate it.",
				.Detail,
				.Muted,
			),
		},
		12,
	)
}

answer_text :: proc(id: int) -> ui.Node {
	text := chats[id].answer
	for ref in ([?]string{"k.gap.md", "layout.odin"}) {
		if i := strings.index(text, ref);
		   i >= 0 {return k.transcript_line(text[:i], ref, text[i + len(ref):])}
	}
	return k.prose(text)
}

transcript_page :: proc() -> ui.Node {
	return k.stack(
		{
			accent_picker(),
			k.section("File reference", answer_text(2)),
			k.section("Code reference", answer_text(0)),
			k.section("Mention", k.transcript_line("Ask ", "@Design", " to review the change.")),
			k.line(),
			k.flow({k.btn("Open conversation", link(.Thread), .Secondary)}),
		},
	)
}
