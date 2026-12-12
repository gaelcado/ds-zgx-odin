package studio

import "core:strings"
import "core:unicode/utf8"
import ui "libs:zgx"

// Form state lives above the page switch. Changing appearance or opening
// Usage must not reset a field, abandon its validation or resubmit it.
Name_Field :: enum {
	Name,
}
project_form, agent_form: ^ui.Form
save_timer: ui.Timer
save_ticket: ui.Form_Ticket
save_status: ui.Str
clear_status: ui.Effect

init_forms :: proc() {
	save_timer = nil
	save_status = ui.state("")
	project_form = ui.form([Name_Field]ui.Form_Value{.Name = "Zeron"}, [Name_Field]ui.Form_Check {
		.Name = proc(f: ^ui.Form) -> string {
			value := strings.trim_space(ui.get(ui.form_str(f, Name_Field.Name)))
			return "Enter at least three characters." if utf8.rune_count(value) < 3 else ""
		},
	}, {
		on_success = proc(_: ^ui.Form) {notify("Valid project name")},
	})
	name = ui.form_str(project_form, Name_Field.Name)
	agent_form = ui.form([Name_Field]ui.Form_Value{.Name = "Zeron"}, [Name_Field]ui.Form_Check {
		.Name = proc(f: ^ui.Form) -> string {
			return(
				"Enter an agent name." if strings.trim_space(ui.get(ui.form_str(f, Name_Field.Name))) == "" else "" \
			)
		},
	}, {submit = save_agent})
	clear_status = ui.effect(proc() {
		_ = ui.get(ui.form_str(agent_form, Name_Field.Name))
		ui.set(save_status, "")
	})
}

save_agent :: proc(_: ^ui.Form, ticket: ui.Form_Ticket) {
	save_ticket = ticket
	ui.set(save_status, "Saving…")
	save_timer = ui.after(1100, proc() {
		save_timer = nil
		if ui.form_done(agent_form, save_ticket) {ui.set(save_status, "Saved locally")}
	})
}
cancel_save :: proc() {
	if save_timer != nil {ui.stop(save_timer); save_timer = nil}
	ui.form_cancel(agent_form)
	ui.set(save_status, "Save canceled")
}
release_forms :: proc(_: rawptr) {
	if save_timer != nil {ui.stop(save_timer); save_timer = nil}
	ui.release_effect(clear_status)
	ui.release_form(project_form)
	ui.release_form(agent_form)
}
clear_project :: proc() {
	ui.form_reset(project_form)
	ui.set(name, "")
	ui.set(notes, "")
	ui.focus(ui.form_field(project_form, Name_Field.Name).ref)
}
