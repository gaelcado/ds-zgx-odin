package studio
import k "../kit"
import "core:fmt"
import "core:strings"
import ui "libs:zgx"

profiles, effort, answers: k.Choice
profile_options := [?]k.Option{{name = "Swift"}, {name = "Studio"}, {name = "Atlas"}}
capacities := [?]int{8192, 32768, 131072}
effort_options := [?]k.Option{{name = "Low"}, {name = "Medium"}, {name = "High"}}
answer_options := [?]k.Option{{name = "This file"}, {name = "Project"}, {name = "Workspace"}}
budget: k.Budget
custom_answer, submitted_answer, command_draft: ui.Str
answered: ui.Bool

Context_Item :: struct {
	name:     string,
	glyph:    k.Glyph,
	tokens:   int,
	selected: ui.Bool,
}
context_items := [?]Context_Item {
	{"layout.odin", .Code, 860, nil},
	{"@Design", .Bot, 420, nil},
	{"preview.png", .Grid, 1260, nil},
	{"Build log", .Terminal, 6740, nil},
}
chip_targets: [len(context_items)]ui.Ref
context_key: ui.Int
init_prompts :: proc() {
	k.init_choice(&profiles, profile_options[:], 1)
	k.init_choice(&effort, effort_options[:], 1)
	k.init_choice(&answers, answer_options[:])
	custom_answer, submitted_answer, command_draft = ui.state(""), ui.state(""), ui.state("")
	answered = ui.state(false)
	for &item, i in context_items {item.selected = ui.state(i < 2); chip_targets[i] = ui.ref()}
	context_key = ui.computed(proc() -> int {
		mask := 0
		for item, i in context_items {if ui.get(item.selected) {mask |= 1 << uint(i)}}
		return mask
	})
	used := ui.computed(proc() -> int {
		tokens := 2048
		for item in context_items {if ui.get(item.selected) {tokens += item.tokens}}
		return tokens
	})
	capacity := ui.computed(proc() -> int {return capacities[ui.get(profiles.value)]})
	k.init_budget(&budget, used, capacity)
}
capabilities :: proc(id: int) -> ui.Node {
	descriptions := [?]string {
		"Quick edits and short replies.",
		"File review and image analysis.",
		"Long documents and project-wide planning.",
	}
	return k.stack(
		{
			k.prose(descriptions[id]),
			k.flow(
				{
					k.badge("Text", .Info),
					k.badge("Images", .Info) if id != 0 else nil,
					k.badge("Tools", .Success),
				},
			),
		},
		8,
	)
}
model_picker :: proc() -> ui.Node {
	return k.stack(
		{
			k.model_picker(&profiles, &effort, ui.switch_view(profiles.value, capabilities)),
			k.section("Context window", k.token_meter(budget)),
			k.setting(
				"Simulated models",
				"Change the files included in this estimate.",
				k.btn("Edit context", link(.Context), .Secondary),
			),
		},
	)
}
chips :: proc(mask: int) -> ui.Node {
	if mask == 0 {return k.prose("Only conversation history is included.", .Body, .Muted)}
	args := make([dynamic]ui.Arg, context.temp_allocator)
	for item, i in context_items {
		if mask & (1 << uint(i)) !=
		   0 {append(&args, k.context_chip(item.name, item.glyph, k.flip(item.selected), chip_targets[i]))}
	}
	return k.flow(args[:], 8)
}
context_editor :: proc() -> ui.Node {
	options := make([dynamic]ui.Arg, context.temp_allocator)
	for item in context_items {
		append(
			&options,
			ui.row(
				{
					ui.items(.Center),
					ui.w_full(),
					k.check(item.name, item.selected),
					k.space(),
					k.caption(fmt.tprintf("%d tokens", item.tokens)),
				},
			),
		)
	}
	return k.stack(
		{
			k.setting("Model", "Simulated token estimates", k.dropdown(&profiles, "Model")),
			k.token_meter(budget),
			ui.switch_view(context_key, chips, keep_focus = true),
			k.section("Add context", k.stack(options[:], 12)),
			k.prose("Conversation history uses 2,048 tokens.", .Detail, .Muted),
		},
	)
}
use_answer :: proc() {
	s := strings.trim_space(ui.get(custom_answer))
	ui.set(submitted_answer, s if s != "" else ui.get(answers.label))
	ui.set(answered, true)
}
prompt_choices :: proc() -> ui.Node {
	return ui.show(answered, proc() -> ui.Node {
		return k.stack(
			{
				k.caption("Review scope"),
				k.prose(ui.get(submitted_answer)),
				k.flow({k.btn("Change answer", k.flip(answered), .Secondary)}),
			},
		)
	}, proc() -> ui.Node {return k.stack(
			{
				k.prompt_choice(
					"What should I review?",
					&answers,
					custom_answer,
					ui.on_click(use_answer),
				),
				k.prose(
					"A written answer takes precedence over the suggestion. Nothing is sent.",
					.Body,
					.Muted,
				),
			},
		)})
}

Slash_Command :: struct {
	name, hint: string,
	icon:       k.Glyph,
}
slash_commands := [?]Slash_Command {
	{"/review", "Review the current changes.", .Code},
	{"/plan", "Outline the next steps.", .Branch},
	{"/compact", "Summarize this conversation.", .Chat},
}
insert_command :: proc(c: ^Slash_Command) {
	s := strings.trim_space(ui.get(command_draft))
	for other in slash_commands {if s == other.name || strings.has_prefix(s, fmt.tprintf("%s ", other.name)) {s = strings.trim_space(s[len(other.name):]); break}}
	ui.set(command_draft, fmt.tprintf("%s %s", c.name, s))
}
commands_page :: proc() -> ui.Node {
	rows := make([dynamic]ui.Arg, context.temp_allocator)
	for &c in slash_commands {append(&rows, k.flow({k.suggestion(c.name, c.icon, ui.on_click(insert_command, &c)), k.txt(c.hint, .Body, .Secondary_Text, true)}))}
	return k.stack(
		{
			k.field(command_draft, "Command draft", "Describe the task…"),
			k.section("Insert a command", k.stack(rows[:], 10)),
			k.prose(
				"Switching commands keeps the rest of the draft. Commands here are local previews.",
				.Body,
				.Muted,
			),
		},
	)
}
