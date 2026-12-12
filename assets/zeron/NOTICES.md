# Zeron assets

This independent catalogue includes resources from Zeron Desktop 0.3.30, the [Zeron repository](https://github.com/zeronsh/zeron/tree/v0.3.30) and Study 02 from the local Zeron Icon Atelier. See [LICENSE](LICENSE) for the Zeron source license.

Solar Icons by 480 Design. Most interface icons come from the [Solar Icon Set](https://github.com/480-Design/Solar-Icon-Set), licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Zeron adapted some glyphs. The catalogue adjusts their size and tint to suit each control.

The harness and ACP registry names and logos belong to their respective owners. They identify the products shown here. Their inclusion does not imply affiliation or endorsement.

The studio symbols and 36 transitions come from the paths in Study 02. The import script samples transitions using the studio geometry engine. Both activity shaders come from `ds/agent_loader.luau`. The sidebar animation adapts `ds/sidebar_icon.luau`. Edge Fade follows the overflow calculation in `ds/sidebar.luau`. Number Flip adapts the timing and glyph transitions from `ds/roll_text.luau`. The accent order and values come from `ds/look.luau`, `ds/palette.luau` and the two Zeron theme files. Zeron supplied the macOS icon, Zeron symbol and night sky from the introduction.

Geist and Geist Mono © 2024 The Geist Project Authors. Zeron bundles these fonts under the SIL Open Font License 1.1. See [Geist-OFL.txt](Geist-OFL.txt).

The branch curves and intersection calculations in [kit/tree.odin](../../kit/tree.odin) adapt `ds/tree_line.luau` from Zeron Desktop 0.3.30. The glass implementation uses Zeron’s native window blur and draws on the bundled theme tints.

[Bot presence](bot-face.wgsl) is the embedded WGSL from `apps/zgx/ui/ds/orch_face_fluid.luau` on Zeron’s `gael/bots` branch at `a78635cdd5c54b1798eebfa9dcf5220de46672de`. The Odin adapter follows `orch_face.luau` for face selection, geometry and motion. Keyboard caps follow `apps/zgx/ui/ds/kbd.luau` in DS2 at `6a15193fe`.
