import '../constraints/constraints.dart';
import '../objects/objects.dart';
import 'macro.dart';

/// Result of extracting a reusable [MacroDefinition] from a [ConstraintGraph].
class MacroExtractionResult {
  final MacroDefinition? macro;
  final String markdown;
  final List<String> errors;
  final List<String> warnings;

  const MacroExtractionResult({
    this.macro,
    this.markdown = '',
    this.errors = const [],
    this.warnings = const [],
  });

  bool get ok => errors.isEmpty && macro != null;
}

/// Extracts a parameterized [MacroDefinition] markdown script from a live
/// [ConstraintGraph] given user-chosen input and output object IDs.
class MacroExtractor {
  static MacroInputKind? inputKindFor(SceneObject obj) {
    if (obj is PointObject) return MacroInputKind.point;
    if (obj is LineObject) return MacroInputKind.line;
    if (obj is CircleObject) return MacroInputKind.circle;
    if (obj is NumberObject) return MacroInputKind.number;
    return null;
  }

  static bool isDerivedObject(ConstraintGraph graph, SceneObject obj) {
    final cid = obj.constraintId;
    if (cid == null) return false;
    final c = _constraintById(graph, cid);
    if (c == null) return false;
    if (c is FreePointConstraint && c.inputIds.isEmpty) return false;
    return true;
  }

  static Constraint? _constraintById(ConstraintGraph graph, String id) {
    for (final c in graph.constraints) {
      if (c.id == id) return c;
    }
    return null;
  }

  /// Suggests default input and output object IDs for [graph].
  ///
  /// Suggested inputs are free/root objects referenced by at least one
  /// dependent constraint. Suggested outputs are visible derived objects.
  static ({List<String> inputIds, List<String> outputIds})
  suggestInputsAndOutputs(ConstraintGraph graph) {
    final constraintsById = {for (final c in graph.constraints) c.id: c};
    final referencedInputs = <String>{};
    for (final c in graph.constraints) {
      referencedInputs.addAll(c.inputIds);
    }

    final inputIds = <String>[];
    final outputIds = <String>[];

    for (final obj in graph.objects) {
      if (inputKindFor(obj) == null) continue;
      final cid = obj.constraintId;
      final c = cid != null ? constraintsById[cid] : null;
      final isRoot =
          c == null || (c is FreePointConstraint && c.inputIds.isEmpty);
      if (isRoot) {
        if (referencedInputs.contains(obj.id)) {
          inputIds.add(obj.id);
        }
      } else if (obj.visible) {
        outputIds.add(obj.id);
      }
    }

    return (inputIds: inputIds, outputIds: outputIds);
  }

  /// Extracts a [MacroDefinition] from [graph] for the subgraph between
  /// [inputIds] and [outputIds].
  static MacroExtractionResult extract({
    required ConstraintGraph graph,
    required String name,
    String description = '',
    required List<String> inputIds,
    required List<String> outputIds,
  }) {
    final errors = <String>[];
    final warnings = <String>[];
    final trimmedName = name.trim();

    if (trimmedName.isEmpty) {
      errors.add('Macro name cannot be empty.');
    }
    if (outputIds.isEmpty) {
      errors.add('Select at least one output object.');
    }
    if (errors.isNotEmpty) {
      return MacroExtractionResult(errors: errors);
    }

    final inputSet = inputIds.toSet();
    final outputSet = outputIds.toSet();
    final constraintsById = {for (final c in graph.constraints) c.id: c};

    for (final id in inputIds) {
      final obj = graph.getObject(id);
      if (obj == null) {
        errors.add('Input object "$id" no longer exists in the scene.');
      } else if (inputKindFor(obj) == null) {
        errors.add('Input "${obj.name}" is not a supported macro input type.');
      }
    }
    for (final id in outputIds) {
      if (graph.getObject(id) == null) {
        errors.add('Output object "$id" no longer exists in the scene.');
      }
    }
    if (errors.isNotEmpty) {
      return MacroExtractionResult(errors: errors);
    }

    // 1. Backward reachability from outputIds, stopping at inputSet.
    final neededObjectIds = <String>{};
    final neededConstraintIds = <String>{};
    final constantNumberIds = <String>[];
    final visited = <String>{};

    void visit(String objId) {
      if (!visited.add(objId)) return;
      neededObjectIds.add(objId);
      if (inputSet.contains(objId)) return;

      final obj = graph.getObject(objId);
      if (obj == null) {
        errors.add('Missing dependency object "$objId".');
        return;
      }

      final cid = obj.constraintId;
      final c = cid != null ? constraintsById[cid] : null;
      if (c == null || (c is FreePointConstraint && c.inputIds.isEmpty)) {
        if (obj is NumberObject) {
          constantNumberIds.add(obj.id);
          return;
        }
        errors.add(
          'Free object "${obj.name}" is required by the selected outputs. '
          'Add "${obj.name}" to Inputs.',
        );
        return;
      }

      neededConstraintIds.add(c.id);
      for (final inId in c.inputIds) {
        visit(inId);
      }
    }

    for (final outId in outputIds) {
      visit(outId);
    }

    if (errors.isNotEmpty) {
      return MacroExtractionResult(errors: errors, warnings: warnings);
    }

    if (neededConstraintIds.isEmpty) {
      return const MacroExtractionResult(
        errors: [
          'Selected outputs do not depend on any construction steps. '
              'Choose derived objects as outputs.',
        ],
      );
    }

    // Check for unused inputs (warning only; keep declared order).
    for (final inId in inputIds) {
      if (!neededObjectIds.contains(inId)) {
        final obj = graph.getObject(inId);
        warnings.add(
          'Input "${obj?.name ?? inId}" is not used by any selected output.',
        );
      }
    }

    // 2. Assign unique macro variable names to every object in the subgraph.
    final varNames = <String, String>{};
    final usedNames = <String>{};

    String allocVar(String objId, String fallbackBase) {
      if (varNames.containsKey(objId)) return varNames[objId]!;
      final obj = graph.getObject(objId);
      final raw = obj?.name ?? fallbackBase;
      var base = raw.replaceAll(RegExp(r'[^A-Za-z0-9_]'), '_');
      if (base.isEmpty || !RegExp(r'^[A-Za-z_]').hasMatch(base)) {
        base = '${fallbackBase}_$base';
      }
      var candidate = base;
      int suffix = 2;
      while (!usedNames.add(candidate)) {
        candidate = '${base}_$suffix';
        suffix++;
      }
      varNames[objId] = candidate;
      return candidate;
    }

    for (final id in inputIds) {
      allocVar(id, 'in');
    }
    for (final id in constantNumberIds) {
      allocVar(id, 'n');
    }

    // 3. Emit steps in topological order, merging paired intersections.
    final topoConstraints = graph
        .getTopologicalOrder()
        .where((c) => neededConstraintIds.contains(c.id))
        .toList();

    // Group IntersectionConstraints by unordered (obj1Id, obj2Id) pair.
    final Map<String, List<IntersectionConstraint>> interGroups = {};
    String interPairKey(IntersectionConstraint c) {
      final a = c.obj1Id;
      final b = c.obj2Id;
      return a.compareTo(b) <= 0 ? '$a|$b' : '$b|$a';
    }

    for (final c in topoConstraints) {
      if (c is IntersectionConstraint) {
        interGroups.putIfAbsent(interPairKey(c), () => []).add(c);
      }
    }

    final emittedStepLines = <String>[];

    // Emit any free numeric constants first.
    for (final numId in constantNumberIds) {
      final numObj = graph.getNumber(numId)!;
      final v = varNames[numId]!;
      emittedStepLines.add('> \$$v = number(value=${numObj.value})');
    }

    final handledConstraints = <String>{};

    for (final c in topoConstraints) {
      if (handledConstraints.contains(c.id)) continue;

      if (c is IntersectionConstraint) {
        final pairKey = interPairKey(c);
        final group = interGroups[pairKey] ?? [c];
        IntersectionConstraint? idx0;
        IntersectionConstraint? idx1;
        for (final ic in group) {
          if (ic.index == 0 && idx0 == null) {
            idx0 = ic;
          } else if (ic.index == 1 && idx1 == null) {
            idx1 = ic;
          }
        }
        final v1 = varNames[c.obj1Id];
        final v2 = varNames[c.obj2Id];
        if (v1 == null || v2 == null) {
          errors.add('Intersection inputs missing for "${c.id}".');
          continue;
        }
        if (idx0 != null && idx1 != null) {
          final out0 = allocVar(idx0.pointId, 'x1');
          final out1 = allocVar(idx1.pointId, 'x2');
          emittedStepLines.add(
            '> \$$out0, \$$out1 = intersection(\$$v1, \$$v2)',
          );
          handledConstraints.add(idx0.id);
          handledConstraints.add(idx1.id);
        } else if (idx0 != null) {
          final out0 = allocVar(idx0.pointId, 'x1');
          emittedStepLines.add('> \$$out0 = intersection(\$$v1, \$$v2)');
          handledConstraints.add(idx0.id);
        } else if (idx1 != null) {
          final dummy = allocVar('__skip_${idx1.id}', 'x0');
          final out1 = allocVar(idx1.pointId, 'x2');
          emittedStepLines.add(
            '> \$$dummy, \$$out1 = intersection(\$$v1, \$$v2)',
          );
          handledConstraints.add(idx1.id);
        } else {
          final outObj = graph.getObject(c.pointId);
          errors.add(
            'Unsupported intersection index ${c.index} for '
            '"${outObj?.name ?? c.pointId}".',
          );
        }
        continue;
      }

      handledConstraints.add(c.id);
      final stepLine = emitConstraintStep(graph, c, varNames, allocVar);
      if (stepLine == null) {
        final outObj = c.outputIds.isNotEmpty
            ? graph.getObject(c.outputIds.first)
            : null;
        errors.add(
          'Constraint "${c.type}" on "${outObj?.name ?? c.id}" is not '
          'supported in macro extraction. Mark "${outObj?.name ?? c.id}" '
          'as an input instead.',
        );
      } else {
        emittedStepLines.add(stepLine);
      }
    }

    if (errors.isNotEmpty) {
      return MacroExtractionResult(errors: errors, warnings: warnings);
    }

    // 4. Assemble markdown script.
    final buf = StringBuffer();
    buf.writeln('# $trimmedName');
    buf.writeln();
    final desc = description.trim();
    if (desc.isNotEmpty) {
      buf.writeln(desc);
      buf.writeln();
    }

    if (inputIds.isNotEmpty) {
      buf.writeln('## 1. Pick Inputs');
      buf.writeln();
      final inputSummary = inputIds
          .map((id) {
            final obj = graph.getObject(id)!;
            return obj.name;
          })
          .join(', ');
      buf.writeln('Select $inputSummary.');
      buf.writeln();
      for (final id in inputIds) {
        final obj = graph.getObject(id)!;
        final kind = inputKindFor(obj)!;
        final v = varNames[id]!;
        buf.writeln('> input \$$v: ${kind.label}');
      }
      buf.writeln();
    }

    final stepNum = inputIds.isNotEmpty ? 2 : 1;
    buf.writeln('## $stepNum. Construct $trimmedName');
    buf.writeln();
    for (final line in emittedStepLines) {
      buf.writeln(line);
    }

    final outVarList = [
      for (final id in outputIds)
        if (varNames.containsKey(id)) '\$${varNames[id]}',
    ];
    if (outVarList.isNotEmpty) {
      buf.writeln('> output ${outVarList.join(', ')}');
    }

    final markdown = buf.toString();
    final macro = MacroDefinition.fromMarkdown(markdown);
    final validationErrors = macro.validate();
    if (validationErrors.isNotEmpty) {
      return MacroExtractionResult(
        markdown: markdown,
        errors: validationErrors,
        warnings: warnings,
      );
    }

    return MacroExtractionResult(
      macro: macro,
      markdown: markdown,
      warnings: warnings,
    );
  }

  /// Emits a single macro step line (e.g. `> $c1 = circle(center=$A, point=$B)`)
  /// for [c] in [graph], or returns `null` if [c] is not supported.
  static String? emitConstraintStep(
    ConstraintGraph graph,
    Constraint c,
    Map<String, String> varNames,
    String Function(String objId, String fallbackBase) allocVar,
  ) {
    if (c is LineThroughPointsConstraint) {
      final p1 = varNames[c.p1Id];
      final p2 = varNames[c.p2Id];
      if (p1 == null || p2 == null) return null;
      final lineObj = graph.getLine(c.lineId);
      final cmd = switch (lineObj?.lineStyle) {
        LineStyle.segment => 'segment',
        LineStyle.ray => 'ray',
        _ => 'line',
      };
      final out = allocVar(c.lineId, cmd == 'segment' ? 's1' : 'l1');
      return '> \$$out = $cmd(p1=\$$p1, p2=\$$p2)';
    }

    if (c is CircleCenterPointConstraint) {
      final center = varNames[c.centerId];
      final pt = varNames[c.pointOnCircleId];
      if (center == null || pt == null) return null;
      final out = allocVar(c.circleId, 'c1');
      return '> \$$out = circle(center=\$$center, point=\$$pt)';
    }

    if (c is CircleCenterRadiusConstraint) {
      final center = varNames[c.centerId];
      final r = varNames[c.radiusNumberId];
      if (center == null || r == null) return null;
      final out = allocVar(c.circleId, 'c1');
      return '> \$$out = circle_radius(center=\$$center, radius=\$$r)';
    }

    if (c is CompassCircleConstraint) {
      final center = varNames[c.centerId];
      final p1 = varNames[c.p1Id];
      final p2 = varNames[c.p2Id];
      if (center == null || p1 == null || p2 == null) return null;
      final out = allocVar(c.circleId, 'c1');
      return '> \$$out = compass(center=\$$center, p1=\$$p1, p2=\$$p2)';
    }

    if (c is MidpointConstraint) {
      final p1 = varNames[c.p1Id];
      final p2 = varNames[c.p2Id];
      if (p1 == null || p2 == null) return null;
      final out = allocVar(c.pointId, 'm1');
      return '> \$$out = midpoint(p1=\$$p1, p2=\$$p2)';
    }

    if (c is PerpendicularLineConstraint) {
      final line = varNames[c.baseLineId];
      final pt = varNames[c.pointId];
      if (line == null || pt == null) return null;
      final out = allocVar(c.lineId, 'l1');
      return '> \$$out = perpendicular(line=\$$line, point=\$$pt)';
    }

    if (c is PerpendicularBisectorConstraint) {
      final p1 = varNames[c.p1Id];
      final p2 = varNames[c.p2Id];
      if (p1 == null || p2 == null) return null;
      final out = allocVar(c.lineId, 'l1');
      return '> \$$out = perpendicular_bisector(p1=\$$p1, p2=\$$p2)';
    }

    if (c is AngleBisectorConstraint) {
      final p1 = varNames[c.p1Id];
      final v = varNames[c.vertexId];
      final p2 = varNames[c.p2Id];
      if (p1 == null || v == null || p2 == null) return null;
      final out = allocVar(c.lineId, 'r1');
      return '> \$$out = angle_bisector(p1=\$$p1, vertex=\$$v, p2=\$$p2)';
    }

    if (c is EquilateralPointConstraint) {
      final p1 = varNames[c.p1Id];
      final p2 = varNames[c.p2Id];
      if (p1 == null || p2 == null) return null;
      final out = allocVar(c.pointId, 'p1');
      return '> \$$out = equilateral_triangle(p1=\$$p1, p2=\$$p2)';
    }

    if (c is LimitingParallelConstraint) {
      final line = varNames[c.baseLineId];
      final pt = varNames[c.pointId];
      if (line == null || pt == null) return null;
      if (c.index == 0) {
        final out = allocVar(c.lineId, 'l1');
        return '> \$$out = limiting_parallel(line=\$$line, point=\$$pt)';
      } else {
        final dummy = allocVar('__skip_${c.id}', 'l0');
        final out = allocVar(c.lineId, 'l2');
        return '> \$$dummy, \$$out = limiting_parallel(line=\$$line, point=\$$pt)';
      }
    }

    if (c is CommonPerpendicularConstraint) {
      final l1 = varNames[c.line1Id];
      final l2 = varNames[c.line2Id];
      if (l1 == null || l2 == null) return null;
      final out = allocVar(c.lineId, 'l1');
      return '> \$$out = common_perpendicular(line1=\$$l1, line2=\$$l2)';
    }

    if (c is SaccheriSummitConstraint) {
      final p1 = varNames[c.p1Id];
      final p2 = varNames[c.p2Id];
      final h = varNames[c.heightPointId];
      if (p1 == null || p2 == null || h == null) return null;
      if (c.index == 0) {
        final out = allocVar(c.pointId, 'D');
        return '> \$$out = saccheri_summit(p1=\$$p1, p2=\$$p2, height=\$$h)';
      } else {
        final dummy = allocVar('__skip_${c.id}', 'D0');
        final out = allocVar(c.pointId, 'C');
        return '> \$$dummy, \$$out = saccheri_summit(p1=\$$p1, p2=\$$p2, height=\$$h)';
      }
    }

    if (c is DistanceMeasurementConstraint) {
      final p1 = varNames[c.p1Id];
      final p2 = varNames[c.p2Id];
      if (p1 == null || p2 == null) return null;
      final out = allocVar(c.numberId, 'd1');
      return '> \$$out = distance(p1=\$$p1, p2=\$$p2)';
    }

    if (c is AngleMeasurementConstraint) {
      final p1 = varNames[c.p1Id];
      final v = varNames[c.vertexId];
      final p2 = varNames[c.p2Id];
      if (p1 == null || v == null || p2 == null) return null;
      final out = allocVar(c.numberId, 'a1');
      return '> \$$out = angle(p1=\$$p1, vertex=\$$v, p2=\$$p2)';
    }

    if (c is PointOnLineConstraint) {
      final line = varNames[c.lineId];
      if (line == null) return null;
      final paramObj = graph.getNumber(c.paramNumberId);
      final tStr = (paramObj?.value ?? 0.5).toStringAsFixed(4);
      final out = allocVar(c.pointId, 'p1');
      return '> \$$out = point(on=\$$line, t=$tStr)';
    }

    if (c is PointOnCircleConstraint) {
      final circle = varNames[c.circleId];
      if (circle == null) return null;
      final angleObj = graph.getNumber(c.angleNumberId);
      final tStr = (angleObj?.value ?? 0.0).toStringAsFixed(4);
      final out = allocVar(c.pointId, 'p1');
      return '> \$$out = point(on=\$$circle, t=$tStr)';
    }

    if (c is SumConstraint) {
      final args = <String>[];
      for (final nid in c.numberIds) {
        final v = varNames[nid];
        if (v == null) return null;
        args.add('\$$v');
      }
      if (args.length < 2) return null;
      final out = allocVar(c.numberId, 'sum1');
      return '> \$$out = sum(${args.join(', ')})';
    }

    return null;
  }
}
