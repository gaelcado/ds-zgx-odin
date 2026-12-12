package kit


import ui "libs:zgx"

Glyph :: enum {
	Home,
	Palette,
	Type,
	Grid,
	Feather,
	Motion,
	Pointer,
	Input,
	Choice,
	Tabs,
	Menu,
	Badge,
	Bell,
	Layers,
	Table,
	Bot,
	Chat,
	Code,
	Shield,
	Gear,
	Search,
	Sun,
	Moon,
	Density,
	Copy,
	Right,
	Down,
	Check,
	Plus,
	Play,
	Pause,
	Stop,
	Send,
	Folder,
	Branch,
	Close,
	Clock,
	Alert,
	More,
	Arrow,
	Book,
	Refresh,
	Command,
	Terminal,
	Box,
	Spark,
	Dot,
	Back,
	Minus,
	Diagonal,
}
names := [Glyph]string {
	.Home     = "widget",
	.Palette  = "palette",
	.Type     = "keyboard",
	.Grid     = "grip",
	.Feather  = "gallery",
	.Motion   = "refresh",
	.Pointer  = "cursor",
	.Input    = "pen-new-square",
	.Choice   = "tuning",
	.Tabs     = "split-columns",
	.Menu     = "list",
	.Badge    = "tag",
	.Bell     = "bell",
	.Layers   = "folder-with-files",
	.Table    = "checklist",
	.Bot      = "bot",
	.Chat     = "chat-round-line",
	.Code     = "file-code",
	.Shield   = "shield-check",
	.Gear     = "settings",
	.Search   = "search",
	.Sun      = "sun",
	.Moon     = "moon",
	.Density  = "action-configure",
	.Copy     = "copy",
	.Right    = "alt-arrow-right",
	.Down     = "alt-arrow-down",
	.Check    = "check",
	.Plus     = "plus",
	.Play     = "action-play",
	.Pause    = "pause",
	.Stop     = "stop",
	.Send     = "arrow-up",
	.Folder   = "folder",
	.Branch   = "git-branch",
	.Close    = "close",
	.Clock    = "clock-circle",
	.Alert    = "danger-triangle",
	.More     = "more-horizontal",
	.Arrow    = "arrow-right",
	.Book     = "document",
	.Refresh  = "restart",
	.Command  = "command",
	.Terminal = "terminal",
	.Box      = "project-default",
	.Spark    = "magic-stick",
	.Dot      = "info-circle",
	.Back     = "arrow-left",
	.Minus    = "minus",
	.Diagonal = "arrow-up-right",
}

Symbol :: struct {
	name, code, small: string,
}
Harness :: struct {
	id, label, code: string,
	registry, mono:  bool,
}
antigravity: ui.Bitmap

find_symbol :: proc(name: string, study := false) -> ^Symbol {
	if !study {for &g in library {if g.name == name {return &g}}}
	for &g in atelier {if g.name == name {return &g}}
	return nil
}
vector :: proc(code: string, size: f32, tint: Maybe(Color) = nil) -> ui.Node {
	if c, ok := tint.?; ok {
		return ui.svg(
			{
				ui.svg_code(code),
				ui.w(size),
				ui.h(size),
				ui.shrink(0),
				ui.tint(c),
				ui.aria_hidden(),
			},
		)
	}
	return ui.svg({ui.svg_code(code), ui.w(size), ui.h(size), ui.shrink(0), ui.aria_hidden()})
}
symbol :: proc(name: string, role := Role.Muted, size: f32 = 16, study := false) -> ui.Node {
	if g := find_symbol(name, study); g != nil {
		return vector(g.small if size <= 16 && g.small != "" else g.code, size, color(role))
	}
	return vector(registry_fallback, size, color(role))
}
icon :: proc(id: Glyph, role := Role.Muted, size: f32 = 16) -> ui.Node {
	glyph := symbol(names[id], role, size)
	if rtl && (id in bit_set[Glyph]{.Arrow, .Back, .Diagonal}) {
		return ui.row({ui.scale_x(-1), glyph})
	}
	return glyph
}
harness :: proc(id: string) -> ^Harness {
	for &h in harnesses {if h.id == id {return &h}}
	return nil
}
mark :: proc(id: string, size: f32 = 32, bare := false) -> ui.Node {
	h := harness(id)
	registry := h == nil || h.registry
	side := size if bare else size * (0.6 if registry else 0.56)
	glyph: ui.Node
	if id == "antigravity" && antigravity != nil {
		glyph = ui.image(
			{ui.src(antigravity), ui.w(side), ui.h(side), ui.fit("contain"), ui.aria_hidden()},
		)
	} else if registry {
		glyph = vector(h.code if h != nil else registry_fallback, side, color(.Ink))
	} else if h.mono {
		glyph = vector(h.code, side, color(.Ink) if bare else ui.rgb(0x151518))
	} else {glyph = vector(h.code, side)}
	if bare {return glyph}
	return ui.row(
		{
			ui.w(size),
			ui.h(size),
			ui.shrink(0),
			ui.rounded(size / 4),
			ui.bg(color(.Hover) if registry else light(255)),
			ui.border(1),
			ui.border_color(color(.Edge) if registry else ui.rgba(0x0000001c)),
			ui.items(.Center),
			ui.justify(.Center),
			glyph,
		},
	)
}
