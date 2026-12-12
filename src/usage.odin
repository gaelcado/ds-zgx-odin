package studio
import k "../kit"
import ui "libs:zgx"

guide: k.Choice
guide_items := [?]k.Option{{name = "Example"}, {name = "Usage"}}

Guidance :: struct {
	intent, rule, check, code: string,
	related:                   Page,
}
usage := [Page]Guidance {
	.Home        = {},
	.Type        = {
		"Use Reading for longer passages such as agent replies, Body for explanations and Label for controls.",
		"Use Display once per screen, Heading for the page and Title for each section. Set paths and commands in Geist Mono.",
		"Check accented letters, numbers and line breaks at the narrowest window size. Readers should be able to select useful text.",
		`k.prose("The change is ready for review.")`,
		.Thread,
	},
	.Space       = {
		"Keep each label close to its value. Leave more space between groups that answer different questions.",
		"Start with 4 points between a title and its description, 8 between an icon and its label, and 24 between sections.",
		"To align nested corners, add the inset to the inner radius to get the outer radius.",
		`ui.column({ui.gap(k.gap.sm), title, detail})`,
		.Fields,
	},
	.Palette     = {
		"Choose colors by purpose. Ink carries the main message, Muted adds context and Link identifies a destination.",
		"Reserve Danger for errors and destructive actions. Pair every status color with a label or icon.",
		"Compare both themes against the actual row background, including the hover and selected states.",
		`k.badge("Completed", .Success)`,
		.Feedback,
	},
	.Materials   = {
		"Regular and Clear share the window blur. Fields use a tinted backing, while overlapping surfaces use local backdrop blur.",
		"Place glass behind the controls. Keep the buttons clickable and maintain readable text in both themes.",
		"Move the window over a contrasting background. Turn on Reduce Transparency and check that all controls remain easy to find and use.",
		`k.sheet(.Regular, 24)`,
		.Overlays,
	},
	.Icons       = {
		"Use a v3 symbol for familiar actions. Pair each harness name with its own brand mark.",
		"Match the visual size of icons in a row. Give icon-only buttons an accessible name and a tooltip.",
		"Inspect each icon at its final size. The studio’s small variants take over at 16 points and below.",
		`k.action(.Copy, "Copy", ui.on_click(copy_text))`,
		.Harnesses,
	},
	.Motion      = {
		"Use Number Flip for changing values. Edge Fade shows which edges have more content to scroll.",
		"Keep unchanged digits still and expose the whole value to assistive technology. Use k.scroll for scrolling regions.",
		"Step across 99, reverse quickly, then try Reduce Motion. Scroll to each end and check that the last line stays sharp.",
		`k.number_flip(counter.value, 3, .Label)`,
		.Agents,
	},
	.Harnesses   = {
		"A brand mark identifies the engine that will handle a request. Include its full name in the picker.",
		"Store the selected harness ID with each sent message. Changing the harness affects the next request.",
		"Check monochrome logos on both backgrounds and provide a fallback mark for unknown ACP entries.",
		`k.mark("codex", 24)`,
		.Composer,
	},
	.Buttons     = {
		"Name a confirmation button after its action. For example, use “Delete” to confirm deleting a draft.",
		"Use Primary for the next step, Secondary for an alternative and Quiet for a local action. Reserve red for destructive actions.",
		"Explain why a button is disabled. Guard against duplicate submissions while an action is running.",
		`k.btn("Create", ui.on_click(create), leading = .Plus)`,
		.Overlays,
	},
	.Fields      = {
		"Use one line for a name. Give descriptions and agent prompts a taller editor that preserves line breaks.",
		"Place the label above the field and the correction below it. Keep the glass behind the text and caret.",
		"Preserve the text and caret position after an error or cancellation.",
		`k.textarea(notes, "Description", "Describe the project…", editor)`,
		.Composer,
	},
	.Controls    = {
		"Use switches for immediate changes, checkboxes for independent options and menus for long lists.",
		"Use a segmented control to show a few short, mutually exclusive choices together.",
		"Navigate with the arrow keys. The selected value should remain visible when focus moves away.",
		`k.segments(&sections, "Views")`,
		.Settings,
	},
	.Tabs        = {
		"Use tabs for views of the same task and the sidebar for changing context.",
		"Press ⌘K from a page or a text field. Use the arrow keys to select a result and Return to open it.",
		"Esc closes the palette and returns focus to the previous control. Returning to the library should restore its scroll position.",
		`k.tabs(&sections, "Task views")`,
		.Trees,
	},
	.Trees       = {
		"Group conversations under their project and output under its command. End the vertical line at the last branch.",
		"Keep the summary and result count visible when collapsed. Expand details directly below their parent row.",
		"Tree lines are decorative. Each group button should expose its expanded state to assistive technology and work from the keyboard.",
		`k.tree_row(true, content, 36)`,
		.Thread,
	},
	.Overlays    = {
		"Menus offer actions for the current context. Use a confirmation dialog when a decision deserves a pause.",
		"Name the affected resource and explain the consequences in the dialog. Include a clear way to cancel.",
		"Check that Esc dismisses the dialog, focus returns to the trigger and cancelling preserves the draft.",
		`k.action(.Gear, "Settings", ui.on_click(open_settings))`,
		.Permission,
	},
	.Feedback    = {
		"Keep a task’s status beside its name. Reserve notifications for individual events.",
		"Show progress when you can measure the work. For a task of unknown duration, use an activity indicator and a pause button.",
		"Explain how to recover from an error. Give an empty state a useful first action.",
		`k.meter(level.value, "Progress")`,
		.Agents,
	},
	.Table       = {
		"Use a table to compare file properties and a tree to show how files are organized.",
		"Align filenames along one edge and reserve consistent widths for numbers and actions.",
		"Filter the list, then sort it. Check that each status and action still belongs to the correct file.",
		`k.txt("layout.odin", .Code)`,
		.Changes,
	},
	.Agents      = {
		"Each row shows the harness name, its current task, activity and a pause button. The logo helps readers spot a familiar engine.",
		"Give each agent its own control. Make the scope of any bulk action explicit.",
		"After pausing, the status and resume button should remain clear once the animation stops.",
		`k.agent_row("Codex", "Code review", "codex", active, &player)`,
		.Trees,
	},
	.Composer    = {
		"Keep the prompt, attachments and harness picker together. Place suggestions outside the text field.",
		"Return adds a line. ⌘Return sends the request. Show focus around the entire composer while typing.",
		"Try an empty message, remove an attachment and dismiss a ⌘K search with the caret in the middle of a sentence.",
		`k.composer(draft, picker(), submit, ui.on_click(send))`,
		.Thread,
	},
	.Thread      = {
		"Use alignment to distinguish requests from replies. Limit the reading width of a reply to 660 points.",
		"Show useful results in the conversation. Group technical commands under an expandable summary.",
		"Leave the composer ready for another request after sending. Check that readers can select the response text.",
		`k.disclosure("Ran 2 commands", .Check, expanded)`,
		.Changes,
	},
	.Changes     = {
		"Show the filename and summarize the proposed change before asking for a decision.",
		"Keep line numbers and addition and deletion markers visible. Use color as a secondary cue.",
		"Show the outcome after the decision. In this demo you can review the change again without editing any files.",
		`k.diff_row(10, true, "ui.gap(10),")`,
		.Permission,
	},
	.Permission  = {
		"Before requesting access, identify the harness, the operation and the path.",
		"Offer the narrowest permission first. Distinguish one-time access from access for the entire session.",
		"Keep the option to deny access reachable by keyboard. A simulated decision grants no actual permissions.",
		`k.btn("Deny", ui.on_click(deny), .Secondary)`,
		.Overlays,
	},
	.Keys        = {
		"Show a shortcut beside its command or in a keyboard legend.",
		"Use one cap per key. Keep modifiers in platform order and give the group a single spoken name.",
		"Use Tab to reach a command. Its shortcut should not add another focus stop.",
		`k.kbd("cmd+shift+n", .Quiet)`,
		.Tabs,
	},
	.Faces       = {
		"Distinguish a bot from its model or harness.",
		"Use a still face in lists and reserve motion for the active agent.",
		"Select a face and open Conversation to see the same identity.",
		`k.bot_face(.Round, 40, .Iris, .Thinking, .Pixel, true)`,
		.Thread,
	},
	.Voice       = {
		"Pair the live presence with a readable call state.",
		"Identify the speaker and distinguish mute from disconnect.",
		"Compare speaking, interrupted and ended with reduced motion.",
		`k.bot_face(.Plain, 96, .Sky, animate=true, call=.Listening)`,
		.Faces,
	},
	.Models      = {
		"Separate the model from the harness running it.",
		"Show capabilities before the user commits a draft.",
		"Switch to Swift, then add a build log in Context.",
		`k.model_picker(&model, &effort, capabilities)`,
		.Context,
	},
	.Context     = {
		"Make everything sent with the next message visible.",
		"Allow removal without touching the draft. Keep overage visible when the bar fills.",
		"Include the build log on Swift, then remove it or choose a larger model.",
		`k.token_meter(budget)`,
		.Models,
	},
	.Questions   = {
		"Ask a focused question before starting work.",
		"Offer an editable answer and preserve the original choices.",
		"Submit a written response and reopen it. Check that the draft survived.",
		`k.prompt_choice(question, &answers, draft, submit)`,
		.Composer,
	},
	.Slash       = {
		"Expose frequent actions at the point of writing.",
		"Separate choosing a command from executing it.",
		"Write a task, pick two different commands and verify the text appears once.",
		`k.suggestion("/review", .Code, insert)`,
		.Composer,
	},
	.Stream      = {
		"Make generation status and cancellation visible.",
		"Keep partial text when the user stops the stream.",
		"Stop halfway through, resume, then replay. Check for duplicate text.",
		`k.stream_output(text, .Running, stop)`,
		.Actions,
	},
	.Tools       = {
		"Summarize what the agent has done and what requires attention.",
		"Keep each result attached to its action. Do not retry a write without permission.",
		"Retry the tests, then reset during playback. Check the original failure returns.",
		`k.tool_call("Run tests", .Terminal, .Failed, open, output, retry)`,
		.Permission,
	},
	.Code        = {
		"Keep language, file and copy action together.",
		"Copy the entire source, preserving indentation even when folded.",
		"Fold the block and copy. Compare whitespace with the expanded code.",
		`k.code_block(file, "Odin", open, body, copy)`,
		.Changes,
	},
	.Sources     = {
		"Attach evidence to the statement it supports.",
		"Keep reference numbers stable when expanded and distinguish the excerpt from the answer.",
		"Open both sources and follow each link to the relevant page.",
		`k.citation("[1]  layout.odin", open, excerpt)`,
		.Code,
	},
	.Actions     = {
		"Keep answer actions next to the response they affect.",
		"Reset feedback for new content. Keep feedback local to its conversation.",
		"Rate a reply, regenerate it, then check the new version is unrated.",
		`k.response_actions(copy, &rating, retry)`,
		.Thread,
	},
	.Surfaces    = {
		"Choose a layer by its purpose.",
		"Apply the window tint once. Keep the editor transparent over its backing.",
		"Switch materials and copy the inset tint. Opaque colors have no alpha suffix.",
		`ui.bg(k.surface(.Inset))`,
		.Materials,
	},
	.Contrast    = {
		"Check the weakest text role before choosing a tint.",
		"Use the composited surface behind each label. Raw tokens omit the window and desktop.",
		"Compare black and white desktops on Clear. Repeat with Reduce Transparency enabled.",
		`k.contrast(k.color(.Muted), k.resolved_surface(.Inset, desktop))`,
		.Palette,
	},
	.Interaction = {
		"Keep keyboard focus distinct from persistent selection.",
		"Pair a color change with a shape, status label or recovery instruction.",
		"Clear the name and choose Save. Correct the name, then save again and try Cancel.",
		`k.form_input(form, Field.Name, "Agent name", "Atlas", "Required")`,
		.Fields,
	},
	.Plan        = {
		"Expose progress in terms of visible work.",
		"Keep the completed count visible while the details are collapsed.",
		"Pause in the middle, collapse the plan and resume. Check that completed steps remain complete.",
		`k.task_plan(title, open, done, total, steps)`,
		.Tools,
	},
	.Transcript  = {
		"Emphasize a file, token or mention within an answer.",
		"Use the accent for the reference alone. Keep the surrounding text and controls neutral.",
		"Change the accent and select the whole line across the highlight.",
		`k.transcript_line("Review ", "layout.odin", ".")`,
		.Thread,
	},
	.Settings    = {
		"Group preferences by scope. Label session-only options before the user changes them.",
		"Show the effect of changes to theme, density or accent color immediately.",
		"Change the theme while composing a message. The selected harness and draft should stay intact.",
		`k.toggle("Notifications", alerts)`,
		.Controls,
	},
}

copy_usage :: proc(g: ^Guidance) {copy(g.code)}
guide_page :: proc(view: int) -> ui.Node {
	id := Page(ui.get(page))
	if view == 0 {return pages[id].draw()}
	g := &usage[id]
	related := pages[g.related]
	return k.stack(
		{
			k.annotated("When to use it", k.prose(g.intent)),
			k.annotated("Behavior", k.prose(g.rule, .Reading, .Secondary_Text)),
			k.annotated("Odin", k.code_text(g.code, ui.on_click(copy_usage, g))),
			k.annotated("What to check", k.prose(g.check, .Reading, .Secondary_Text)),
			k.line(),
			k.annotated(
				"See also",
				k.flow(
					{k.btn(related.title, link(g.related), .Secondary, leading = related.icon)},
				),
			),
		},
	)
}
