package kit
import "core:math"

// Relative luminance in linear sRGB. Supply opaque colors after compositing.
luma :: proc(c: Color) -> f64 {
	y: f64
	for factor, i in ([3]f64{0.2126, 0.7152, 0.0722}) {
		x := f64((c.rgba >> uint(24 - 8 * i)) & 255) / 255
		y += factor * (x / 12.92 if x <= 0.04045 else math.pow((x + 0.055) / 1.055, 2.4))
	}
	return y
}

contrast :: proc(a, b: Color) -> f64 {
	x, y := luma(a), luma(b)
	return (max(x, y) + 0.05) / (min(x, y) + 0.05)
}
over :: proc(fg, bg: Color) -> Color {
	return alpha(mix(bg, fg, f32(fg.rgba & 255) / 255), 255)
}

// The rail is the window tint. Detail surfaces sit above the canvas.
resolved_surface :: proc(layer: Surface, desktop: Color) -> Color {
	rail := over(surface(.Rail), desktop)
	if layer == .Rail {return rail}
	canvas := over(surface(.Canvas), rail)
	if layer == .Canvas {return canvas}
	return over(surface(layer), canvas)
}
