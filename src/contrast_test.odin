package studio
import k "../kit"
import "core:fmt"
import "core:testing"
import ui "libs:zgx"

// Resolve each foreground against the adjacent composited layer. Black and
// white bound every channel of an arbitrary desktop behind the window.
check_materials :: proc(t: ^testing.T) {
	local := new(k.Scope)
	defer {k.t.scope = nil; free(local)}
	for mode in k.Mode {
		for material in k.Material {
			local.material = material
			track_min, text_min, badge_min, field_min, label_min := 21.0, 21.0, 21.0, 21.0, 21.0
			focus_min, focus_max, field_max, thumb_min := 21.0, 0.0, 0.0, 21.0
			for accent in k.Accent {
				k.configure(mode, accent, false, local)
				for desktop in ([2]k.Color{ui.rgb(0), ui.rgb(0xffffff)}) {
					rail := k.over(k.surface(.Rail), desktop)
					canvas := k.over(k.surface(.Canvas), rail)
					paper := k.over(k.surface(.Paper), canvas)
					overlay := k.over(k.surface(.Overlay), canvas)
					inset := k.over(k.surface(.Inset), canvas)
					for base in ([3]k.Color{canvas, rail, overlay}) {
						cap := k.over(k.color(.Keycap), base)
						for fg in ([2]k.Role{.Muted, .Secondary_Text}) {
							testing.expect(
								t,
								k.contrast(k.color(fg), cap) >= 4.5,
								fmt.tprintf(
									"%v %v %v keycap %.3f",
									mode,
									material,
									fg,
									k.contrast(k.color(fg), cap),
								),
							)
						}
					}
					testing.expect(t, k.contrast(k.color(.Control), k.color(.On_Control)) >= 4.5)
					track := k.over(k.segment_track(), canvas)
					thumb := k.over(k.segment_fill(), track)
					hover_track := k.over(k.color(.Tint), track)
					thumb_min = min(thumb_min, k.contrast(thumb, track))
					for bg in ([4]k.Color{track, thumb, hover_track, k.over(k.segment_fill(), hover_track)}) {
						track_min = min(track_min, k.contrast(k.over(k.segment_mark(), bg), bg))
						label_min = min(label_min, k.contrast(k.color(.Muted), bg), k.contrast(k.color(.Ink), bg))
					}
					for fill in ([2]k.Color{k.secondary_fill(), k.secondary_hover()}) {
						for bg in ([3]k.Color{canvas, paper, k.over(k.surface(.Composer), canvas)}) {
							label_min = min(label_min, k.contrast(k.color(.Ink), k.over(fill, bg)))
						}
					}
					selected := k.color(.Selection)
					track_min = min(track_min, k.contrast(selected, track))
					label_min = min(
						label_min,
						k.contrast(k.color(.On_Selection), selected),
						k.contrast(k.color(.Muted), track),
					)
					well := k.over(k.control_well(), canvas)
					edge := k.contrast(k.over(k.input_edge(), inset), inset)
					hover := k.contrast(k.over(k.color(.Field_Hover), inset), inset)
					field_min = min(field_min, edge)
					field_max = max(field_max, edge)
					focus := k.contrast(k.over(k.color(.Focus_Ring), inset), inset)
					testing.expect(
						t,
						edge < hover && hover < focus &&
						(k.contrast(k.over(k.color(.Control_Edge), well), well) >= 3 if k.t.more_contrast else well == inset),
						fmt.tprintf("%v/%v edge %.2f, hover %.2f, focus %.2f", mode, material, edge, hover, focus),
					)
					// Include the inset menu ring, the rail with a hovered row
					// and both sides of the moving segment.
					menu := k.over(k.popup_fill(), desktop)
					for bg in ([?]k.Color{
						canvas, paper, overlay, inset, track, thumb,
						k.over(k.color(.Tint), menu),
						k.over(k.surface(.Composer), canvas), k.over(k.surface(.Tile), canvas),
					}) {
						ratio := k.contrast(k.over(k.color(.Focus_Ring), bg), bg)
						focus_min = min(focus_min, ratio)
						focus_max = max(focus_max, ratio)
					}
					for bg in ([3]k.Color{rail, k.over(k.color(.Tint), rail), k.over(k.wash(.Ink, 21), rail)}) {
						ratio := k.contrast(k.over(k.color(.Rail_Focus), bg), bg)
						focus_min = min(focus_min, ratio)
						focus_max = max(focus_max, ratio)
					}
					for bg in ([8]k.Color{rail, canvas, paper, overlay, inset, k.over(k.surface(.Composer), canvas), k.over(k.surface(.Tile), canvas), k.over(k.color(.Tint), rail)}) {
						for role in ([8]k.Role{.Ink, .Secondary_Text, .Muted, .Link, .Info, .Danger, .Success, .Caution}) {
							ink := k.color(role)
							text_min = min(text_min, k.contrast(ink, bg))
						}
					}
					for role in ([6]k.Role{.Muted, .Link, .Info, .Danger, .Success, .Caution}) {
						ink := k.color(role)
						badge_min = min(
							badge_min,
							k.contrast(ink, k.over(k.wash(role, 24), canvas)),
						)
					}
				}
			}
			// Standard fields have a label or placeholder and a quiet frame.
			// Increase Contrast restores the stronger control contour.
			strong := k.t.more_contrast
			if !strong {
				testing.expect(t, k.input_edge() == k.surface_edge())
				for role in ([4]k.Role{.Control_Edge, .Control_Hover, .Focus_Ring, .Rail_Focus}) {
					testing.expect(t, k.color(role) == k.color(.Stroke), fmt.tprintf("%v left the shared stroke scale", role))
				}
			}
			if material != .Solid {
				// Glass must pass through both layers of the selector.
				for tint in ([3]k.Color{k.surface(.Inset), k.segment_track(), k.segment_fill()}) {
					testing.expect(t, tint.rgba & 255 < 180)
				}
			}
			testing.expect(t, k.field_edge(false, false, false) == k.input_edge())
			testing.expect(t, k.field_edge(false, true, false) == k.color(.Field_Hover))
			testing.expect(t, k.field_edge(true, true, false).rgba & 255 == 0)
			testing.expect(t, k.field_edge(true, true, true) == k.color(.Danger))
			testing.expect(t, k.field_edge(false, true, true) == k.color(.Danger))
			testing.expect(
				t,
				focus_min >= (3.0 if strong else 1.2) && focus_max < (8.0 if strong else 2.0) &&
				field_max < (3.5 if strong else 1.55) && thumb_min >= 1.15,
				fmt.tprintf(
					"%v/%v focus %.2f–%.2f, field %.2f, thumb %.2f",
					mode, material, focus_min, focus_max, field_max, thumb_min,
				),
			)
			testing.expect(
				t,
				track_min >= 3 && field_min >= (3.0 if strong else 1.10),
				fmt.tprintf("%v/%v track %.3f, field %.3f", mode, material, track_min, field_min),
			)
			testing.expect(
				t,
				label_min >= 4.5 && text_min >= 4.5 && badge_min >= 4.5,
				fmt.tprintf(
					"%v/%v control label %.3f, text %.3f, badge %.3f",
					mode,
					material,
					label_min,
					text_min,
					badge_min,
				),
			)
		}
	}
}

@(test)
focus_perimeter :: proc(t: ^testing.T) {
	for scale in ([?]f64{1, 1.25, 1.5, 2, 3}) {
		width := k.focus_width(scale, false)
		testing.expect(t, f64(width) * scale >= 2 && width >= 1)
		testing.expect(t, k.focus_width(scale, true) == 2)
	}
	testing.expect(t, k.focus_width(2, false) == 1)
	testing.expect(t, k.focus_width(0, false) == 2)
}

@(test)
reference_contrast :: proc(t: ^testing.T) {
	black, white := ui.rgb(0), ui.rgb(0xffffff)
	testing.expect(t, k.contrast(black, white) == 21)
	testing.expect(t, k.contrast(white, white) == 1)
	testing.expect(t, k.contrast(ui.rgb(0x767676), white) > 4.5)
	testing.expect(t, k.contrast(ui.rgb(0x777777), white) < 4.5)
	testing.expect(t, ratio_text(403) == "4.03")
	testing.expect(t, ratio_text(1320) == "13.20")
}

@(test)
neutral_chrome :: proc(t: ^testing.T) {
	for mode in k.Mode {
		for material in k.Material {
			base := k.palette(mode, .Default, material)
			for accent in k.Accent {
				p := k.palette(mode, accent, material)
				for role in k.Role {
					if role == .Accent || role == .On_Accent || role == .Link {continue}
					testing.expect(
						t,
						p[role] == base[role],
						fmt.tprintf("%v changed with %v", role, accent),
					)
				}
			}
		}
	}
}
