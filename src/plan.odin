package studio
import k "../kit"
import ui "libs:zgx"

task_steps := [?]struct {
	title, hint: string,
} {
	{"Read the project", "Find the composer and its spacing tokens."},
	{"Update layout.odin", "Use the medium gap between controls."},
	{"Check both themes", "Verify text and tab contrast on glass."},
	{"Summarize changes", "List affected files and remaining checks."},
}
plan_open, plan_paused: ui.Bool
steps_done, plan_key: ui.Int
init_plan :: proc() {
	plan_open, plan_paused = ui.state(true), ui.state(false)
	steps_done = ui.state(1)
	plan_key = ui.computed(
		proc() -> int {return 2 * ui.get(steps_done) + int(ui.get(plan_paused))},
	)
}
plan_details :: proc() -> ui.Node {
	return ui.switch_view(plan_key, proc(key: int) -> ui.Node {
		done, paused := key / 2, key % 2 == 1
		rows := make([dynamic]ui.Arg, context.temp_allocator)
		for step, i in task_steps {
			status := k.Run_State.Queued
			if i <
			   done {status = .Complete} else if i == done {status = .Stopped if paused else .Running}
			append(&rows, k.plan_step(step.title, step.hint, status))
		}
		return k.stack(rows[:], 16)
	})
}
plan_controls :: proc(key: int) -> ui.Node {
	if key / 2 ==
	   len(
		   task_steps,
	   ) {return k.flow({k.btn("Restart plan", ui.on_click(proc() {ui.set(steps_done, 0)}), .Secondary, leading = .Refresh)})}
	if key % 2 ==
	   1 {return k.flow({k.btn("Resume plan", k.flip(plan_paused), .Secondary, leading = .Play)})}
	return k.flow(
		{
			k.btn(
				"Finish step",
				ui.on_click(
					proc() {ui.set(steps_done, min(len(task_steps), ui.get(steps_done) + 1))},
				),
			),
			k.btn("Pause plan", k.flip(plan_paused), .Secondary, leading = .Pause),
		},
	)
}
task_plan :: proc() -> ui.Node {
	return k.stack(
		{
			k.task_plan(
				"Update the composer",
				plan_open,
				steps_done,
				len(task_steps),
				plan_details,
			),
			k.line(),
			ui.switch_view(plan_key, plan_controls),
			k.prose(
				"Advance the simulated run one step at a time. Collapse the plan to keep only the progress count.",
				.Detail,
				.Muted,
			),
		},
	)
}
