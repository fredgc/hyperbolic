# Constraint Solver and Animation Steps

This document describes the bipartite constraint graph, forward evaluation,
numerical inverse solver (`ConstraintGraph` in
`lib/constraints/constraint_graph.dart`), failure handling, and UI/animation
update steps.

## 1. Bipartite Constraint Graph and Forward Evaluation

The scene state is modeled as a directed acyclic graph (DAG) of `SceneObject`
nodes (`PointObject`, `LineObject`, `CircleObject`, `NumberObject`) and
`Constraint` nodes.

1.  **Topological Ordering (`getTopologicalOrder`)**: Computes Kahn’s
    topological sort over all constraints using `inputIds` and `outputIds`.
    Results are cached in `_cachedTopologicalOrder` until objects or
    constraints are added or removed.

2.  **Forward Evaluation (`evaluateAll`)**: Iterates through the topological
    order and calls `c.evaluate(this)` on each constraint to recompute all
    derived objects from free parameters.

## 2. Numerical Inverse Solver (`dragPoint` and `setNumberValue`)

When the user drags a point or changes a number, the solver updates unlocked
parameters while keeping locked descendants fixed and preserving any
`IntersectionConstraint` that is currently non-empty.

### Setup Steps

1.  Run `evaluateAll()` to ensure the graph is consistent.

2.  Capture `_GraphSnapshot` (all point positions, numbers, visibilities).

3.  Capture `lockedTargets` (all locked, non-free derived objects) and
    `validIntersections` (all intersections that currently have \>= 1 point).

4.  Clamp the requested target (`magnitudeSquared < 1.0` via `0.9999` scaling
    for points, `[min, max]` for numbers).

### Free Point / Free Number Path

1.  **Direct Move (`tryMoveFreePoint` / `trySetFreeNumber`)**: Restore
    snapshot, set the dragged object to the target, and call `evaluateAll()`.

2.  **Compensate Drifted Locks**: If any `lockedTargets` exceed `lockTol`
    (`1e-4`), find unlocked ancestor parameters of the drifted locks
    *excluding* the dragged object. If any exist, run `_solveResiduals` on
    `lockedTargets` (`tolerance * 0.25`).

3.  **Lock-Manifold Projection (Free Point Only)**: If step 2 fails and
    `lockedTargets` is non-empty, retry `_solveResiduals` *including* the
    dragged point in the parameter list so it projects onto the lock manifold
    (e.g., sliding along a locked-distance circle). Succeeds only if locks
    hold, intersections stay valid, and the point moved more than
    `lockTol * 5.0`.

4.  **Binary Search Fallback**: If direct moves fail, run a 12-step binary
    search for `alpha` in `[0.0, 1.0]` along the segment from `initialPos` to
    `safeTarget`. If `bestAlpha > 1e-3` (and moved \> `lockTol * 5.0`), accept
    the boundary position.

5.  **Restore on Failure**: If no valid move is found, restore
    `_GraphSnapshot`, call `evaluateAll()`, and return `false`.

### Constrained Point / Constrained Number Path

1.  **Ancestor Lookup**: Call `getUnlockedAncestorParamsForObjects` on the
    dragged object. If empty, return `false`.

2.  **Weighted Solve (`tryMoveConstrainedPoint` /
    `trySolveConstrainedNumber`)**: Restore snapshot, then run
    `_solveResiduals` (`maxIterations = 12`, `tolerance = 1e-4`,
    `damping = 1e-3`) with:

    -   Target residual on the dragged object (weight `1.0`)

    -   `lockedTargets` residuals (weight `4.0`)

    -   Parameters = union of unlocked ancestors of the dragged object and
        unlocked ancestors of `lockedTargets`

3.  **Lock Polish Pass**: If `_maxTargetError(lockedTargets) > lockTol`, run a
    second `_solveResiduals` pass targeting only `lockedTargets`.

4.  **Binary Search Fallback**: If locks or `validIntersections` still fail,
    run a 12-step binary search for `alpha` in `[0.0, 1.0]` along
    `initialPos -> safeTarget`. If `bestAlpha > 1e-4`, apply `bestCandidate`
    and return `true`. Otherwise, restore `_GraphSnapshot`, call
    `evaluateAll()`, and return `false`.

## 3. Levenberg-Marquardt Core (`_solveResiduals`)

For `iter = 0 .. maxIterations - 1` (default `12`):

1.  Call `evaluateAll()` and collect residual vector `e` of length `M` from all
    targets.

2.  Compute `errorSq = sum(e[i]^2)`. Stop if `errorSq < tolerance^2` or if
    `errorSq` is non-finite (`NaN`/`Infinity`).

3.  Compute the `M x N` Jacobian `J` by finite differences (`delta = 1e-5`)
    over each scalar parameter (`PointObject.x`, `PointObject.y`,
    `NumberObject.value`), calling `evaluateAll()` for each column.

4.  Form the `N x N` damped normal equations:
    `(J^T J + damping * I) * step = J^T * e`.

5.  Solve via Gaussian elimination with partial pivoting
    (`_solveLinearSystem`). If the pivot is `NaN` or `< 1e-15`, abort the loop.

6.  Scale `step` so `max(|step[j]|) <= 0.25`, apply updates, clamp points
    inside the unit disk (`0.9999`), and clamp numbers to `[min, max]`.

## 4. What Happens When No Solution Exists (and Lockup Causes)

When a target is unreachable (past a lock limit, tangency, or disk boundary):

-   `_solveResiduals` stops at `maxIterations` (12) or on a singular matrix
    (`_solveLinearSystem == null`), without adapting `damping`.

-   `dragPoint` / `setNumberValue` falls back to the 12-step binary search to
    stop at the closest valid boundary.

-   If even small steps fail, `_GraphSnapshot.restore(this)` reverts the scene
    to its pre-drag state and returns `false`.

**Why UI lockups can occur when dragging past limits:**

-   **Synchronous UI-thread cost**: Every `PointerMoveEvent` calls `dragPoint`
    synchronously. When a target fails, the 12-step binary search runs up to
    `14` solve attempts (each up to `24` LM iterations, each calling
    `evaluateAll()` `N + 2` times). On complex graphs, queued pointer events
    can stall the main thread.

-   **Non-finite propagation**: Prior to the `NaN` guard in
    `_solveLinearSystem` and `_solveResiduals`, `NaN < 1e-15` evaluated to
    `false`, allowing `NaN` to propagate into points and stall
    rendering/evaluation.

## 5. Animation and Pointer Update Steps

### Pointer Drag (`SceneView.onPointerMove` in `lib/scene/scene_view.dart`)

1.  Convert pointer `localPosition` to disk coordinates
    (`transform.screenToDisk`).

2.  If dragging a `PointObject` with `diskPt.magnitudeSquared < 1.0`, call
    `data.graph.dragPoint(ptObj.id, diskPt)` synchronously.

3.  Call `requestRepaintScene()`, which increments `repaintCounter.value++` to
    trigger a `CustomPaint` redraw.

4.  On `onPointerUp`, compare `_dragStartDiskPos` with `ptObj.point` and record
    an `UndoCallback` if the point moved.

### Slider Drag and Animation (`MySlider` and `AppWidget._onSliderChanged`)

1.  **Slider Step (`MySlider.updateTime(dt)` in `lib/slider.dart`)**:

    -   If `speed == 0`, returns `false`.

    -   If dwelling on a sticky point (`currentSticky >= 0`), accumulates `dt`
        until `stickyDelay.value` elapses.

    -   Advances `_value += speed * dt`, snapping to `nextSticky` if crossed,
        and either wraps (`loop`) or clamps and zeroes `speed` at `[min, max]`.

    -   Calls `notifyListeners()`.

2.  **Solver Sync (`AppWidget._onSliderChanged` and `Ticker` loop in
    `lib/widgets/app_widget.dart`)**:

    -   `AppWidgetState` mixes in `SingleTickerProviderStateMixin` and drives
        `_numberSlider.updateTime(dt)` via `_ticker` when `speed != 0.0` (from
        flinging the slider or clicking the speed buttons).

    -   `_onSliderChanged` is guarded by `_updatingSlider` to prevent
        re-entrant recursion when writing `_boundNumber!.value` back to
        `_numberSlider.value` (for example, when `MySlider.stickAtZero` snaps a
        clamped small positive value back to `0.0`, which previously caused a
        synchronous stack overflow / `"Aw snap!"` crash).

    -   Reads `_numberSlider.value`.

    -   If bound to a `CoordinateMeasurementConstraint`, calls
        `graph.dragPoint` on the measured point; otherwise calls
        `graph.setNumberValue`.

    -   If animating (`_numberSlider.speed != 0.0`) and the solver blocks or
        clamps the change (`(_boundNumber!.value - newVal).abs() > 1e-4` or
        `(_boundNumber!.value - prevVal).abs() < 1e-9`), stops animation via
        `_numberSlider.setSpeed(0.0)` and `_stopAnimation()`. Animation also
        stops when `_numberSlider.updateTime(dt)` hits `min`/`max` or when the
        selected number changes or becomes locked.

    -   If the solver clamped or rejected the move, writes `_boundNumber.value`
        back to `_numberSlider.value` (safely ignored by `_updatingSlider`).

    -   Calls `widget.fileManager.maybeChange()` and
        `widget.sceneViewer.requestRepaintScene()`.
