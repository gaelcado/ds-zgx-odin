package studio
import k "../kit"
import "core:reflect"
import "core:slice"
import ui "libs:zgx"

looks, hues, finishes, activities, calls: k.Choice
look_options: [k.Look]k.Option
hue_options: [k.Hue]k.Option
finish_options: [k.Finish]k.Option
activity_options: [k.Activity]k.Option
call_options: [k.Call]k.Option
swatch_key, face_key, identity_key, voice_key: ui.Int

init_faces :: proc() {
	for &item, id in look_options {item.name = reflect.enum_string(id)}
	for &item, id in hue_options {item.name = reflect.enum_string(id)}
	for &item, id in finish_options {item.name = reflect.enum_string(id)}
	for &item, id in activity_options {item.name = reflect.enum_string(id)}
	for &item, id in call_options {item.name = k.call_labels[int(id)]}
	k.init_choice(&looks, slice.enumerated_array(&look_options), int(k.Look.Round))
	k.init_choice(&hues, slice.enumerated_array(&hue_options), int(k.Hue.Iris))
	k.init_choice(&finishes, slice.enumerated_array(&finish_options))
	k.init_choice(&activities, slice.enumerated_array(&activity_options), int(k.Activity.Thinking))
	k.init_choice(&calls, slice.enumerated_array(&call_options), int(k.Call.Listening))
	swatch_key = ui.computed(
		proc() -> int {return ui.get(hues.value) + len(hue_options) * ui.get(finishes.value)},
	)
	identity_key = ui.computed(
		proc() -> int {return ui.get(looks.value) + len(look_options) * ui.get(swatch_key)},
	)
	face_key = ui.computed(
		proc() -> int {return(
				ui.get(activities.value) +
				len(activity_options) * ui.get(identity_key) \
			)},
	)
	voice_key = ui.computed(
		proc() -> int {return ui.get(calls.value) + len(call_options) * ui.get(identity_key)},
	)
}

selected_face :: proc(
	size: f32,
	status: k.Activity,
	live: bool,
	call: Maybe(k.Call) = nil,
) -> ui.Node {
	return k.bot_face(
		k.Look(ui.get(looks.value)),
		size,
		k.Hue(ui.get(hues.value)),
		status,
		k.Finish(ui.get(finishes.value)),
		live,
		call,
	)
}
face_picker :: proc(_: int) -> ui.Node {
	args := make([dynamic]ui.Arg, context.temp_allocator)
	for &item, id in look_options {
		append(
			&args,
			k.motion_button(
				{
					ui.ref(item.target),
					ui.on_key(k.move_choice, &item),
					ui.on_click(k.choose, &item),
					ui.aria_label(item.name),
					ui.aria_role("radio"),
					ui.checked(item.selected),
					ui.p(6),
					ui.border(0),
					ui.bg(ui.rgba(0)),
					k.ring(),
					ui.column(
						{
							ui.items(.Center),
							ui.gap(8),
							ui.w(62),
							k.bot_face(
								id,
								44,
								k.Hue(ui.get(hues.value)),
								.Idle,
								k.Finish(ui.get(finishes.value)),
							),
							k.txt(item.name, .Label, .Secondary_Text),
							ui.row(
								{
									ui.w(18),
									ui.h(2),
									ui.animated(
										.Bg,
										ui.tween(
											item.selected,
											k.duration(k.Fast),
											k.Ease,
											k.wash(.Ink, 0),
											k.color(.Ink),
										),
									),
								},
							),
						},
					),
				},
			),
		)
	}
	return ui.row(
		{ui.w_full(), ui.aria_role("radiogroup"), ui.focus_group(.Both), ui.aria_label("Face"), k.flow(args[:], 8)},
	)
}
faces :: proc() -> ui.Node {
	return k.stack(
		{
			ui.switch_view(
				face_key,
				proc(_: int) -> ui.Node {return k.flow(
						{
							selected_face(100, k.Activity(ui.get(activities.value)), true),
							k.txt(ui.get(looks.label), .Title),
							k.badge(ui.get(activities.label), .Info),
						},
						20,
					)},
			),
			k.section("Face", ui.switch_view(swatch_key, face_picker)),
			k.setting("Finish", "Applies only to the bot.", k.segments(&finishes, "Finish")),
			k.setting(
				"Hue",
				"Independent of the app accent.",
				k.dropdown(&hues, "Bot hue", .Palette),
			),
			k.setting(
				"Activity",
				"The active preview moves unless Reduce Motion is on.",
				k.dropdown(&activities, "Bot activity", .Motion),
			),
		},
	)
}
voice :: proc() -> ui.Node {
	return k.stack(
		{
			ui.switch_view(
				voice_key,
				proc(_: int) -> ui.Node {return k.flow(
						{
							selected_face(112, .Idle, true, k.Call(ui.get(calls.value))),
							k.txt(ui.get(calls.label), .Title),
						},
						24,
					)},
			),
			k.section("Call state", k.segments(&calls, "Call state")),
			k.prose("Simulated audio levels. The microphone stays off.", .Detail, .Muted),
		},
	)
}
