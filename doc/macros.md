---
title: Macros & Scripts
---

A **macro** is a reusable hyperbolic construction packaged as a single tool.
Instead of repeating a multi-step straightedge-and-compass sequence each time,
you select a macro, click its input objects on the canvas, and the tool builds
the entire construction at once.

Macros and interactive tutorials share the same Markdown script format
(`.hyperbolic.md`). You can run a script either as a **Macro** (instant
construction tool) or as a **Tutorial** (guided step-by-step lesson).

## 1. How Macros Work

When you run a macro from the **Construct** tool menu:

* **Input Prompts**: The tool prompts you in order for each declared input
  (points, lines, circles, or numbers).

* **Reactive Construction**: Every step adds real objects and constraints to
  the scene's constraint graph. Moving any input object later automatically
  updates the macro's outputs.

* **Hidden Intermediates**: Only the variables listed in `> output ...` (or
  the final step's variables if no `output` line is given) stay visible. All
  helper circles, lines, and points remain in the graph but are hidden to keep
  the diagram clean.

* **Single Undo Step**: Running a macro is recorded as one undoable action.
  Pressing **Undo** removes every object created by the macro in one step.

## 2. Managing Active Macros

Open **Manage Macros & Scripts** from the **Construct** tool menu to:

* **Enable or Disable Macros**: Toggle the checkbox next to any built-in or
  custom macro to show or hide it in the **Construct** toolbar submenu.

* **Create & Edit**: Click **+** for a starter template, select any macro to
  view or edit its script, or click **From Scene...** to extract a macro
  directly from existing objects in your current drawing.

* **Load, Save, and Share**: Use **Load...**, **Save**, **Save As...**, and
  **Share Link** to manage scripts using local storage, Google Drive, file
  upload/download, clipboard text, or shareable URLs.

* **Save Tool / Save & Run Tool**: Validates the script, adds it to your
  active macros list, and optionally selects it immediately as the active
  tool.

Editing a built-in macro never overwrites the original; saving creates a
custom copy in your **Loaded & Custom** list.

## 3. Running as a Macro vs. Running as a Tutorial

Because macros and tutorials use the same `.hyperbolic.md` format, the
**Manage Macros & Scripts** dialog lets you run the same script in two ways:

| Aspect           | Run as Macro                        | Run as Tutorial                        |
| ---------------- | ----------------------------------- | -------------------------------------- |
| Execution        | Runs all steps at once              | Advances one `##` section at a time    |
| Inputs           | You click existing scene objects    | Creates sample input points on canvas  |
| Intermediates    | Hidden automatically                | Shown step-by-step as you build        |
| Guidance         | Prompt bar for input selection only | Floating card, highlights, Do it for me|
| Undo history     | Single undoable transaction         | Each interactive action is separate    |

Use **Save & Run Tool** when you want a fast, reusable construction tool.
Use **Run as Tutorial** when you want to step through the construction
interactively or teach someone how the construction works.

## 4. Can One Macro Call Another Macro?

**No.** A macro script cannot directly invoke another user-defined macro by
name. Every construction step must call one of the built-in macro functions.

However, you can still build complex constructions cleanly in two ways:

* **Use Built-in Compound Functions**: Many classical constructions are
  available as single built-in functions—including `midpoint`,
  `perpendicular`, `perpendicular_bisector`, `angle_bisector`,
  `equilateral_triangle`, `limiting_parallel`, `common_perpendicular`, and
  `saccheri_summit`. For example, the built-in **Circumcircle** macro calls
  `perpendicular_bisector` twice and intersects the results.

* **Combine Steps**: Copy steps from another script into your macro and pass
  intermediate `$variables` between them. Use `?=` (`find_or_create`) to avoid
  creating duplicate helper objects.

## 5. Next Pages

* [Macro Language](macro_language.html) — Script syntax, inputs, variables,
  `find_or_create`, and outputs.

* [Macro Functions Reference](macro_functions.html) — Complete list of all 20
  built-in macro functions and their arguments.
