// Dev-only extension compiled with a local copy of the pinned ZGX bindings.
// A reload is one focus-preserving switch on the original window's runtime.
// Each Odin image has its own thread-local builder, so pass the raw tree.
package zgx

Live_State :: struct {
	args:                                                                                     []string,
	slug:                                                                                     string,
	shell,
	compact,
	rail,
	list,
	favorites:                                                    bool,
	material,
	mode,
	accent,
	category,
	guide,
	harness,
	conversation,
	reply,
	face,
	hue,
	finish: int,
	offset,
	detail:                                                                           f32,
	groups:                                                                                   [3]bool,
	draft,
	notes,
	message,
	name:                                                              Str,
	stars:                                                                                    [128]string,
}
Live_Render :: #type proc "c" (rt: rawptr, state: ^Live_State, out: ^Raw_Tree)
Live_Save :: #type proc "c" (state: ^Live_State)
Live_Retire :: #type proc "c" ()
Live_Slot :: struct {
	state:  Live_State,
	render: Live_Render,
	save:   Live_Save,
	retire: Live_Retire,
}

live_case :: proc "c" (data, user: rawptr, _: u64, out: ^Raw_Tree) {
	context = handler_context
	slot := (^Live_Slot)(data)
	slot.render(rawptr(current_runtime), &slot.state, out)
}

live_switch :: proc(version: Int, slot: ^Live_Slot) -> Node {
	props := [3]Raw_Prop {
		{prop = in_containers(EXTRA_SWITCH_VALUE), tag = TAG_STATE_INT, a = u64(uintptr(version))},
		{
			prop = in_containers(EXTRA_SWITCH_CASE),
			tag = TAG_FN,
			a = u64(uintptr(rawptr(live_case))),
			b = u64(uintptr(slot)),
		},
		Raw_Prop(area_flag(in_containers(EXTRA_SWITCH_KEEP_FOCUS), true)),
	}
	return node(in_containers(KIND_SWITCH), nil, props[:])
}

live_render :: proc(rt: rawptr, out: ^Raw_Tree, build: proc() -> Node) {
	current_runtime = Raw_Runtime(rt)
	handler_context = context
	row_tree(
		proc(r: Row) -> Node {return (cast(proc() -> Node)r.data)()},
		{data = rawptr(build)},
		out,
	)
}
live_release :: proc() {release_builder()}
