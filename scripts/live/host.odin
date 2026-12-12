package host

import ui "../zgx"
import "core:dynlib"
import "core:fmt"
import "core:os"

slot: ui.Live_Slot
version: ui.Int
sequence: int

load :: proc() -> bool {
	path := fmt.tprintf("%s/%d.dylib", os.args[1], sequence)
	if !os.exists(path) {return false}
	sequence += 1
	lib, ok := dynlib.load_library(path)
	if !ok {fmt.eprintln(dynlib.last_error()); return false}
	render, r := dynlib.symbol_address(lib, "studio_render")
	save, s := dynlib.symbol_address(lib, "studio_save")
	retire, t := dynlib.symbol_address(lib, "studio_retire")
	if !(r && s && t) {fmt.eprintln("Invalid UI module", path); return false}
	// ZGX may still own closures from a retired tree. Keep its code mapped
	// until the host exits. Retire shaders, images and builders after detach.
	if slot.save != nil {slot.save(&slot.state)}
	slot.render = cast(ui.Live_Render)render
	slot.save = cast(ui.Live_Save)save
	slot.retire = cast(ui.Live_Retire)retire
	return true
}
previous: ui.Live_Retire
poll :: proc() {
	if previous != nil {previous(); previous = nil}
	retire := slot.retire
	if load() {
		previous = retire
		ui.set(version, sequence)
		fmt.printf("Loaded UI %d in place · %s\n", sequence, slot.state.slug)
	}
}
host :: proc() -> ui.Node {
	version = ui.state(sequence)
	ui.every(120, poll)
	return ui.live_switch(version, &slot)
}
main :: proc() {
	slot.state.args = os.args[2:]
	if !load() {os.exit(1)}
	code := ui.run(
		{
			title = "Zeron · Design System",
			width = 1250,
			height = 884,
			min_width = 930,
			min_height = 660,
			titlebar = .Inset,
			transparent = true,
		},
		host,
	)
	if code != 0 {os.exit(1)}
}
