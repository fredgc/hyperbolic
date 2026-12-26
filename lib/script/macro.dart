import '../constraints/constraints.dart';
import '../edit.dart';
import '../name.dart';
import '../objects/objects.dart';
import '../scene/scene_view.dart';
import '../transform.dart';

/// Input object types accepted by a user-authored macro.
enum MacroInputKind {
  point('point'),
  line('line'),
  circle('circle'),
  number('number');

  final String label;
  const MacroInputKind(this.label);

  bool matches(SceneObject obj) {
    switch (this) {
      case MacroInputKind.point:
        return obj is PointObject;
      case MacroInputKind.line:
        return obj is LineObject;
      case MacroInputKind.circle:
        return obj is CircleObject;
      case MacroInputKind.number:
        return obj is NumberObject;
    }
  }

  static MacroInputKind? tryParse(String raw) {
    switch (raw.trim().toLowerCase()) {
      case 'point':
      case 'pt':
        return MacroInputKind.point;
      case 'line':
      case 'segment':
      case 'ray':
        return MacroInputKind.line;
      case 'circle':
        return MacroInputKind.circle;
      case 'number':
      case 'num':
        return MacroInputKind.number;
      default:
        return null;
    }
  }
}

/// A declared input parameter for a macro (e.g. `> input $A: point`).
class MacroInput {
  final String varName;
  final MacroInputKind kind;
  final String? label;

  const MacroInput({required this.varName, required this.kind, this.label});
}

/// A single construction step inside a macro (e.g. `> $c1 = circle(center=$A, point=$B)`).
///
/// When [findOrCreate] is true (written with `?=`, `find_or_create cmd(...)`,
/// or `find_or_create(cmd(...))`), [MacroRunner] reuses an existing matching
/// object in the scene graph if one is found and otherwise creates it.
class MacroStep {
  final List<String> outputs;
  final String command;
  final Map<String, String> args;
  final List<String> positionalArgs;
  final bool findOrCreate;

  const MacroStep({
    required this.outputs,
    required this.command,
    required this.args,
    required this.positionalArgs,
    this.findOrCreate = false,
  });
}

/// A parsed user-authored or built-in macro/construction script.
class MacroDefinition {
  final String id;
  final String name;
  final String description;
  final String source;
  final List<MacroInput> inputs;
  final List<MacroStep> steps;
  final Set<String> outputs;
  final List<String> requiredMacros;
  final String? driveFileId;
  final String? localFileId;
  final bool isBuiltIn;

  const MacroDefinition({
    required this.id,
    required this.name,
    required this.description,
    required this.source,
    required this.inputs,
    required this.steps,
    required this.outputs,
    this.requiredMacros = const [],
    this.driveFileId,
    this.localFileId,
    this.isBuiltIn = false,
  });

  static final List<MacroDefinition> builtInMacros = [
    MacroDefinition.fromMarkdown(
      '''# Perpendicular Bisector

Constructs the hyperbolic perpendicular bisector of two points.

## 1. Pick Inputs

Select two points A and B.

> input \$A: point
> input \$B: point

## 2. Construct Perpendicular Bisector

> \$c1 = circle(center=\$A, point=\$B)
> \$c2 = circle(center=\$B, point=\$A)
> \$x1, \$x2 = intersection(\$c1, \$c2)
> \$bisector = line(p1=\$x1, p2=\$x2)
> output \$bisector
''',
      id: 'builtin_perp_bisector',
      isBuiltIn: true,
    ),
    MacroDefinition.fromMarkdown(
      '''# Midpoint

Constructs the hyperbolic midpoint between two points.

## 1. Pick Inputs

Select two points A and B.

> input \$A: point
> input \$B: point

## 2. Construct Midpoint

> \$ab ?= line(p1=\$A, p2=\$B, style=any)
> \$c1 = circle(center=\$A, point=\$B)
> \$c2 = circle(center=\$B, point=\$A)
> \$x1, \$x2 = intersection(\$c1, \$c2)
> \$bisector = line(p1=\$x1, p2=\$x2)
> \$mid = intersection(\$ab, \$bisector)
> output \$mid
''',
      id: 'builtin_midpoint',
      isBuiltIn: true,
    ),
    MacroDefinition.fromMarkdown(
      '''# Angle Bisector

Bisects the hyperbolic angle formed by three points P, A, Q (vertex A).

## 1. Pick Inputs

Select three points P, vertex A, and Q.

> input \$P: point
> input \$A: point
> input \$Q: point

## 2. Construct Angle Bisector

> \$bisector = angle_bisector(p1=\$P, vertex=\$A, p2=\$Q)
> output \$bisector
''',
      id: 'builtin_angle_bisector',
      isBuiltIn: true,
    ),
    MacroDefinition.fromMarkdown(
      '''# Equilateral Triangle

Constructs an equilateral triangle on base points A and B.

## 1. Pick Inputs

Select two base points A and B.

> input \$A: point
> input \$B: point

## 2. Construct Equilateral Triangle

> \$c1 = circle(center=\$A, point=\$B)
> \$c2 = circle(center=\$B, point=\$A)
> \$x1, \$x2 = intersection(\$c1, \$c2)
> \$s1 = segment(p1=\$A, p2=\$x1)
> \$s2 = segment(p1=\$B, p2=\$x1)
> output \$x1, \$s1, \$s2
''',
      id: 'builtin_equilateral_triangle',
      isBuiltIn: true,
    ),
    MacroDefinition.fromMarkdown(
      '''# Circumcircle

Constructs the circumcenter and circumcircle of triangle ABC.

## 1. Pick Inputs

Select three vertices A, B, and C.

> input \$A: point
> input \$B: point
> input \$C: point

## 2. Construct Circumcircle

> \$b1 = perpendicular_bisector(p1=\$A, p2=\$B)
> \$b2 = perpendicular_bisector(p1=\$B, p2=\$C)
> \$center = intersection(\$b1, \$b2)
> \$circ = circle(center=\$center, point=\$A)
> output \$center, \$circ
''',
      id: 'builtin_circumcircle',
      isBuiltIn: true,
    ),
    MacroDefinition.fromMarkdown(
      '''# Incircle

Constructs the incenter and incircle of triangle ABC.

## 1. Pick Inputs

Select three vertices A, B, and C.

> input \$A: point
> input \$B: point
> input \$C: point

## 2. Construct Incircle

> \$b1 = angle_bisector(p1=\$B, vertex=\$A, p2=\$C)
> \$b2 = angle_bisector(p1=\$A, vertex=\$B, p2=\$C)
> \$incenter = intersection(\$b1, \$b2)
> \$ab ?= line(p1=\$A, p2=\$B, style=any)
> \$perp = perpendicular(line=\$ab, point=\$incenter)
> \$touch = intersection(\$ab, \$perp)
> \$incircle = circle(center=\$incenter, point=\$touch)
> output \$incenter, \$incircle
''',
      id: 'builtin_incircle',
      isBuiltIn: true,
    ),
    MacroDefinition.fromMarkdown(
      '''# Limiting Parallel

Constructs both limiting parallels to a line through a given point.

## 1. Pick Inputs

Select a line L and a point P.

> input \$L: line
> input \$P: point

## 2. Construct Limiting Parallels

> \$par1, \$par2 = limiting_parallel(line=\$L, point=\$P)
> output \$par1, \$par2
''',
      id: 'builtin_limiting_parallel',
      isBuiltIn: true,
    ),
    MacroDefinition.fromMarkdown(
      '''# Common Perpendicular

Constructs the unique common perpendicular of two ultraparallel lines.

## 1. Pick Inputs

Select two ultraparallel lines L1 and L2.

> input \$L1: line
> input \$L2: line

## 2. Construct Common Perpendicular

> \$perp = common_perpendicular(line1=\$L1, line2=\$L2)
> output \$perp
''',
      id: 'builtin_common_perpendicular',
      isBuiltIn: true,
    ),
    MacroDefinition.fromMarkdown(
      '''# Saccheri Quadrilateral

Constructs a Saccheri quadrilateral on base AB with leg length d(A, H).

## 1. Pick Inputs

Select base points A and B, and a third point H defining leg length and side.

> input \$A: point
> input \$B: point
> input \$H: point

## 2. Construct Saccheri Quadrilateral

> \$D, \$C = saccheri_summit(p1=\$A, p2=\$B, height=\$H)
> \$base ?= segment(p1=\$A, p2=\$B)
> \$leg1 = segment(p1=\$A, p2=\$D)
> \$leg2 = segment(p1=\$B, p2=\$C)
> \$summit = segment(p1=\$D, p2=\$C)
> output \$D, \$C, \$base, \$leg1, \$leg2, \$summit
''',
      id: 'builtin_saccheri_quadrilateral',
      isBuiltIn: true,
    ),
  ];

  static const String defaultTemplate = '''# Custom Perp. Bisector

Constructs the perpendicular bisector of two points.

## 1. Pick Inputs

Select two points A and B.

> input \$A: point
> input \$B: point

## 2. Draw Equal Circles

Draw circles centered at A through B and at B through A.

> \$c1 = circle(center=\$A, point=\$B)
> \$c2 = circle(center=\$B, point=\$A)

## 3. Intersect Circles

Find the two intersection points of the circles.

> \$x1, \$x2 = intersection(\$c1, \$c2)

## 4. Draw Bisector

Draw the hyperbolic line through the two intersection points.

> \$bisector = line(p1=\$x1, p2=\$x2)
> output \$bisector
''';

  static String _slugify(String title) {
    final cleaned = title
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    return cleaned.isEmpty ? 'custom_macro' : cleaned;
  }

  /// Parses a markdown macro/tutorial script into a [MacroDefinition].
  factory MacroDefinition.fromMarkdown(
    String markdown, {
    String? id,
    String? driveFileId,
    String? localFileId,
    bool isBuiltIn = false,
  }) {
    final lines = markdown.split('\n');
    String name = 'Custom Macro';
    final descLines = <String>[];
    bool seenHeader = false;
    bool seenSubheader = false;

    final inputs = <MacroInput>[];
    final steps = <MacroStep>[];
    final outputs = <String>{};
    final requiredMacros = <String>[];

    for (final rawLine in lines) {
      final line = rawLine.trim();
      if (line.startsWith('# ') && !seenHeader) {
        name = line.substring(2).trim();
        seenHeader = true;
        continue;
      }
      if (line.startsWith('## ')) {
        seenSubheader = true;
        continue;
      }
      if (line.startsWith('>')) {
        final directive = line.substring(1).trim();
        _parseDirectiveLine(directive, inputs, steps, outputs, requiredMacros);
        continue;
      }
      if (!seenSubheader && line.isNotEmpty) {
        descLines.add(line);
      }
    }

    // Also include any macros invoked via `macro("Name", ...)` steps.
    for (final step in steps) {
      if (step.command == 'macro') {
        final ref = _extractMacroRefName(step);
        if (ref != null && ref.isNotEmpty && !requiredMacros.contains(ref)) {
          requiredMacros.add(ref);
        }
      }
    }

    return MacroDefinition(
      id: id ?? _slugify(name),
      name: name,
      description: descLines.join(' ').trim(),
      source: markdown,
      inputs: inputs,
      steps: steps,
      outputs: outputs,
      requiredMacros: requiredMacros,
      driveFileId: driveFileId,
      localFileId: localFileId,
      isBuiltIn: isBuiltIn,
    );
  }

  static String? _extractMacroRefName(MacroStep step) {
    final raw =
        step.args['name'] ??
        step.args['macro'] ??
        (step.positionalArgs.isNotEmpty ? step.positionalArgs.first : null);
    if (raw == null) return null;
    var clean = raw.trim();
    if ((clean.startsWith('"') && clean.endsWith('"')) ||
        (clean.startsWith("'") && clean.endsWith("'"))) {
      clean = clean.substring(1, clean.length - 1).trim();
    }
    return clean.isEmpty ? null : clean;
  }

  /// Looks up a macro by [ref] (matching `id` or case-insensitive `name`).
  static MacroDefinition? findByNameOrId(
    String ref,
    Iterable<MacroDefinition> available,
  ) {
    final clean = ref.trim();
    if (clean.isEmpty) return null;
    final lower = clean.toLowerCase();
    for (final m in available) {
      if (m.id == clean || m.name.trim().toLowerCase() == lower) {
        return m;
      }
    }
    return null;
  }

  /// Returns required macro names/IDs that are not present in [available].
  List<String> missingMacros(Iterable<MacroDefinition> available) {
    final missing = <String>[];
    for (final ref in requiredMacros) {
      if (findByNameOrId(ref, available) == null) {
        missing.add(ref);
      }
    }
    return missing;
  }

  static void _parseDirectiveLine(
    String line,
    List<MacroInput> inputs,
    List<MacroStep> steps,
    Set<String> outputs,
    List<String> requiredMacros,
  ) {
    if (line.isEmpty) return;

    // Required macro declaration: requires "Macro A", "Macro B"
    final reqMatch = RegExp(
      r'^requires?\s*:?\s+(.+)$',
      caseSensitive: false,
    ).firstMatch(line);
    if (reqMatch != null) {
      final rawList = reqMatch.group(1)!;
      final (_, items) = _parseArgs(rawList);
      for (var item in items) {
        item = item.trim();
        if ((item.startsWith('"') && item.endsWith('"')) ||
            (item.startsWith("'") && item.endsWith("'"))) {
          item = item.substring(1, item.length - 1).trim();
        }
        if (item.isNotEmpty && !requiredMacros.contains(item)) {
          requiredMacros.add(item);
        }
      }
      return;
    }

    // Input declaration: input $A: point ["Optional label"]
    final inputMatch = RegExp(
      r'^input\s+\$?([A-Za-z_][A-Za-z0-9_]*)\s*:\s*([A-Za-z_]+)(?:\s+"([^"]+)")?$',
      caseSensitive: false,
    ).firstMatch(line);
    if (inputMatch != null) {
      final varName = inputMatch.group(1)!;
      final kind = MacroInputKind.tryParse(inputMatch.group(2)!);
      if (kind != null) {
        inputs.add(
          MacroInput(varName: varName, kind: kind, label: inputMatch.group(3)),
        );
      }
      return;
    }

    // Output declaration: output $v1, $v2
    final outputMatch = RegExp(
      r'^output\s+(.+)$',
      caseSensitive: false,
    ).firstMatch(line);
    if (outputMatch != null) {
      for (final token in outputMatch.group(1)!.split(',')) {
        final clean = token.trim().replaceFirst(RegExp(r'^\$'), '');
        if (clean.isNotEmpty) outputs.add(clean);
      }
      return;
    }

    // Step assignment:
    //   $v1 [, $v2] = command(arg1, key=val, ...)
    //   $v1 [, $v2] ?= command(arg1, key=val, ...)
    //   $v1 [, $v2] = find_or_create command(arg1, key=val, ...)
    //   $v1 [, $v2] = find_or_create(command(arg1, key=val, ...))
    final assignMatch = RegExp(
      r'^(\$[A-Za-z_][A-Za-z0-9_]*(?:\s*,\s*\$[A-Za-z_][A-Za-z0-9_]*)*)\s*(\?=|=)\s*(.+)$',
    ).firstMatch(line);
    if (assignMatch != null) {
      final outVars = assignMatch
          .group(1)!
          .split(',')
          .map((s) => s.trim().replaceFirst(RegExp(r'^\$'), ''))
          .where((s) => s.isNotEmpty)
          .toList();
      bool findOrCreate = assignMatch.group(2) == '?=';
      var rhs = assignMatch.group(3)!.trim();

      final focPrefix = RegExp(
        r'^find_or_create\s+(.+)$',
        caseSensitive: false,
      ).firstMatch(rhs);
      if (focPrefix != null) {
        findOrCreate = true;
        rhs = focPrefix.group(1)!.trim();
      } else {
        final focWrap = RegExp(
          r'^find_or_create\s*\((.+)\)\s*$',
          caseSensitive: false,
        ).firstMatch(rhs);
        if (focWrap != null) {
          findOrCreate = true;
          rhs = focWrap.group(1)!.trim();
        }
      }

      final cmdMatch = RegExp(
        r'^([A-Za-z_][A-Za-z0-9_]*)\s*\((.*)\)\s*$',
      ).firstMatch(rhs);
      if (cmdMatch != null) {
        final command = cmdMatch.group(1)!.toLowerCase();
        final rawArgs = cmdMatch.group(2)!;
        final (named, positional) = _parseArgs(rawArgs);
        steps.add(
          MacroStep(
            outputs: outVars,
            command: command,
            args: named,
            positionalArgs: positional,
            findOrCreate: findOrCreate,
          ),
        );
      }
      return;
    }
  }

  static (Map<String, String>, List<String>) _parseArgs(String raw) {
    final named = <String, String>{};
    final positional = <String>[];
    if (raw.trim().isEmpty) return (named, positional);

    final parts = <String>[];
    final buf = StringBuffer();
    bool inQuote = false;
    String quoteChar = '';
    for (int i = 0; i < raw.length; i++) {
      final ch = raw[i];
      if (inQuote) {
        if (ch == quoteChar) {
          inQuote = false;
        } else {
          buf.write(ch);
        }
      } else if (ch == '"' || ch == "'") {
        inQuote = true;
        quoteChar = ch;
      } else if (ch == ',') {
        parts.add(buf.toString().trim());
        buf.clear();
      } else {
        buf.write(ch);
      }
    }
    if (buf.isNotEmpty) parts.add(buf.toString().trim());

    for (final part in parts) {
      if (part.isEmpty) continue;
      final eqIdx = part.indexOf('=');
      if (eqIdx > 0) {
        final key = part.substring(0, eqIdx).trim().toLowerCase();
        var val = part.substring(eqIdx + 1).trim();
        if ((val.startsWith('"') && val.endsWith('"')) ||
            (val.startsWith("'") && val.endsWith("'"))) {
          val = val.substring(1, val.length - 1);
        }
        named[key] = val;
      } else {
        positional.add(part);
      }
    }
    return (named, positional);
  }

  static const Set<String> supportedCommands = {
    'line',
    'segment',
    'ray',
    'circle',
    'circle_radius',
    'compass',
    'intersection',
    'midpoint',
    'perpendicular',
    'perpendicular_bisector',
    'angle_bisector',
    'equilateral_triangle',
    'limiting_parallel',
    'common_perpendicular',
    'saccheri_summit',
    'distance',
    'angle',
    'sum',
    'point',
    'number',
    'macro',
  };

  /// Validates the macro definition and returns a list of error messages.
  List<String> validate() {
    final errors = <String>[];
    if (name.trim().isEmpty) {
      errors.add('Macro must have a title (# Title).');
    }
    if (steps.isEmpty) {
      errors.add(
        'Macro must contain at least one construction step (e.g. > \$c1 = circle(center=\$A, point=\$B)).',
      );
    }

    final defined = <String>{for (final inp in inputs) inp.varName};
    for (int i = 0; i < steps.length; i++) {
      final step = steps[i];
      if (!supportedCommands.contains(step.command)) {
        errors.add('Step ${i + 1}: unknown command "${step.command}".');
      }
      if (step.command == 'macro' && _extractMacroRefName(step) == null) {
        errors.add(
          'Step ${i + 1}: macro(...) requires a macro name as its first argument.',
        );
      }
      for (final val in [...step.args.values, ...step.positionalArgs]) {
        if (val.startsWith('\$')) {
          final ref = val.substring(1);
          if (!defined.contains(ref)) {
            errors.add('Step ${i + 1}: undefined variable "\$$ref".');
          }
        }
      }
      defined.addAll(step.outputs);
    }

    for (final out in outputs) {
      if (!defined.contains(out)) {
        errors.add('Output "\$$out" is not defined by any step.');
      }
    }
    return errors;
  }

  MacroDefinition copyWith({
    String? id,
    String? driveFileId,
    String? localFileId,
    bool? isBuiltIn,
  }) {
    return MacroDefinition(
      id: id ?? this.id,
      name: name,
      description: description,
      source: source,
      inputs: inputs,
      steps: steps,
      outputs: outputs,
      requiredMacros: requiredMacros,
      driveFileId: driveFileId ?? this.driveFileId,
      localFileId: localFileId ?? this.localFileId,
      isBuiltIn: isBuiltIn ?? this.isBuiltIn,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'source': source,
    if (driveFileId != null) 'driveFileId': driveFileId,
    if (localFileId != null) 'localFileId': localFileId,
  };

  factory MacroDefinition.fromJson(Map<String, dynamic> json) {
    return MacroDefinition.fromMarkdown(
      json['source'] as String? ?? '',
      id: json['id'] as String?,
      driveFileId: json['driveFileId'] as String?,
      localFileId: json['localFileId'] as String?,
    );
  }
}

/// Record of a completed top-level macro invocation on [SceneView].
class MacroInvocationRecord {
  final MacroDefinition macro;
  final List<String> inputObjectIds;
  final List<String> createdObjectIds;
  final List<String> outputObjectIds;

  const MacroInvocationRecord({
    required this.macro,
    required this.inputObjectIds,
    required this.createdObjectIds,
    required this.outputObjectIds,
  });
}

/// Result of executing a [MacroDefinition] via [MacroRunner].
class MacroExecutionResult {
  final List<String> createdObjectIds;
  final List<String> reusedObjectIds;
  final List<String> outputObjectIds;
  final String? error;

  const MacroExecutionResult({
    this.createdObjectIds = const [],
    this.reusedObjectIds = const [],
    this.outputObjectIds = const [],
    this.error,
  });

  bool get ok => error == null;
}

/// Executes a [MacroDefinition] in a single undoable transaction, hiding
/// intermediate objects while keeping output objects reactive.
class MacroRunner {
  static T? _preferVisible<T extends SceneObject>(Iterable<T> candidates) {
    T? fallback;
    for (final c in candidates) {
      if (c.visible) return c;
      fallback ??= c;
    }
    return fallback;
  }

  static T? _findByConstraint<T extends SceneObject, C extends Constraint>(
    ConstraintGraph graph,
    bool Function(C) predicate,
  ) {
    final matches = <T>[];
    for (final c in graph.constraints) {
      if (c is C && predicate(c)) {
        for (final outId in c.outputIds) {
          final obj = graph.getObject(outId);
          if (obj is T) matches.add(obj);
        }
      }
    }
    return _preferVisible(matches);
  }

  static bool _isPointStructurallyOnFullLine(
    ConstraintGraph graph,
    Map<String, Constraint> constraintsById,
    String ptId,
    LineObject lineObj,
  ) {
    if (lineObj.lineStyle != LineStyle.fullLine) return false;
    final lc = lineObj.constraintId != null
        ? constraintsById[lineObj.constraintId!]
        : null;
    if (lc is LineThroughPointsConstraint &&
        (lc.p1Id == ptId || lc.p2Id == ptId)) {
      return true;
    }
    if (lc is PerpendicularLineConstraint && lc.pointId == ptId) return true;
    if (lc is AngleLineConstraint && lc.pointId == ptId) return true;
    if (lc is AngleBisectorConstraint && lc.vertexId == ptId) return true;

    final ptObj = graph.getPoint(ptId);
    final pc = ptObj?.constraintId != null
        ? constraintsById[ptObj!.constraintId!]
        : null;
    if (pc is PointOnLineConstraint && pc.lineId == lineObj.id) return true;
    if (pc is IntersectionConstraint &&
        (pc.obj1Id == lineObj.id || pc.obj2Id == lineObj.id)) {
      return true;
    }
    return false;
  }

  static LineObject? _findExistingLine(
    ConstraintGraph graph,
    String p1Id,
    String p2Id, {
    required LineStyle targetStyle,
    bool anyStyle = false,
  }) {
    final constraintsById = <String, Constraint>{
      for (final c in graph.constraints) c.id: c,
    };
    final lines = graph.objects.whereType<LineObject>().toList();

    bool matchesPair(LineThroughPointsConstraint c, {required bool ordered}) {
      if (ordered) return c.p1Id == p1Id && c.p2Id == p2Id;
      return (c.p1Id == p1Id && c.p2Id == p2Id) ||
          (c.p1Id == p2Id && c.p2Id == p1Id);
    }

    LineObject? findFull() {
      final matches = lines.where(
        (l) =>
            l.lineStyle == LineStyle.fullLine &&
            _isPointStructurallyOnFullLine(graph, constraintsById, p1Id, l) &&
            _isPointStructurallyOnFullLine(graph, constraintsById, p2Id, l),
      );
      return _preferVisible(matches);
    }

    LineObject? findSegment() {
      final matches = lines.where((l) {
        if (l.lineStyle != LineStyle.segment) return false;
        final lc = l.constraintId != null
            ? constraintsById[l.constraintId!]
            : null;
        return lc is LineThroughPointsConstraint &&
            matchesPair(lc, ordered: false);
      });
      return _preferVisible(matches);
    }

    LineObject? findRay({required bool ordered}) {
      final matches = lines.where((l) {
        if (l.lineStyle != LineStyle.ray) return false;
        final lc = l.constraintId != null
            ? constraintsById[l.constraintId!]
            : null;
        return lc is LineThroughPointsConstraint &&
            matchesPair(lc, ordered: ordered);
      });
      return _preferVisible(matches);
    }

    if (!anyStyle) {
      switch (targetStyle) {
        case LineStyle.fullLine:
          return findFull();
        case LineStyle.segment:
          return findSegment();
        case LineStyle.ray:
          return findRay(ordered: true);
      }
    }

    switch (targetStyle) {
      case LineStyle.fullLine:
        return findFull() ?? findSegment() ?? findRay(ordered: false);
      case LineStyle.segment:
        return findSegment() ?? findFull() ?? findRay(ordered: false);
      case LineStyle.ray:
        return findRay(ordered: true) ?? findFull() ?? findSegment();
    }
  }

  static bool _sameUnorderedIds(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    final sa = List<String>.from(a)..sort();
    final sb = List<String>.from(b)..sort();
    for (int i = 0; i < sa.length; i++) {
      if (sa[i] != sb[i]) return false;
    }
    return true;
  }

  static MacroExecutionResult execute(
    SceneView scene,
    MacroDefinition macro,
    List<String> inputObjectIds, {
    Set<String>? callStack,
    int depth = 0,
  }) {
    final availableMacros = [
      ...scene.settings.builtInMacros,
      ...scene.settings.userMacros,
    ];
    final missing = macro.missingMacros(availableMacros);
    if (missing.isNotEmpty) {
      final err =
          'Cannot run "${macro.name}": required macro(s) not loaded: '
          '${missing.join(', ')}.';
      if (depth == 0) {
        scene.lastMacroError.value = err;
      }
      return MacroExecutionResult(error: err);
    }

    final stack = <String>{...?callStack};
    if (!stack.add(macro.id)) {
      final err = 'Cyclic macro invocation detected for "${macro.name}".';
      if (depth == 0) {
        scene.lastMacroError.value = err;
      }
      return MacroExecutionResult(error: err);
    }

    if (inputObjectIds.length != macro.inputs.length) {
      return MacroExecutionResult(
        error:
            'Expected ${macro.inputs.length} inputs, got ${inputObjectIds.length}.',
      );
    }

    final env = <String, String>{};
    for (int i = 0; i < macro.inputs.length; i++) {
      final inp = macro.inputs[i];
      final objId = inputObjectIds[i];
      final obj = scene.data.graph.getObject(objId);
      if (obj == null || !inp.kind.matches(obj)) {
        return MacroExecutionResult(
          error: 'Input \$${inp.varName} must be a ${inp.kind.label}.',
        );
      }
      env[inp.varName] = objId;
    }

    final addedObjects = <SceneObject>[];
    final addedConstraints = <Constraint>[];
    final reusedObjectIds = <String>[];
    final varToObjectId = <String, String>{};
    final existingNames = scene.data.objects.map((o) => o.name).toList();

    String nextName(String base) {
      final name = NameGuess.nextAvailableName(base, existingNames);
      existingNames.add(name);
      return name;
    }

    String? resolveId(
      MacroStep step,
      List<String> keys, {
      int? positionalIndex,
    }) {
      String? raw;
      for (final k in keys) {
        if (step.args.containsKey(k)) {
          raw = step.args[k];
          break;
        }
      }
      if (raw == null &&
          positionalIndex != null &&
          positionalIndex < step.positionalArgs.length) {
        raw = step.positionalArgs[positionalIndex];
      }
      if (raw == null) return null;
      if (raw.startsWith('\$')) {
        return env[raw.substring(1)];
      }
      // Fallback: look up by name in scene
      for (final o in scene.data.objects) {
        if (o.name == raw || o.id == raw) return o.id;
      }
      return null;
    }

    void addObjAndConstraint(
      SceneObject obj,
      Constraint constraint, {
      String? bindVar,
    }) {
      scene.data.graph.addObject(obj);
      scene.data.graph.addConstraint(constraint);
      addedObjects.add(obj);
      addedConstraints.add(constraint);
      if (bindVar != null && bindVar.isNotEmpty) {
        env[bindVar] = obj.id;
        varToObjectId[bindVar] = obj.id;
      }
    }

    void reuseObj(SceneObject obj, {String? bindVar}) {
      if (!reusedObjectIds.contains(obj.id)) {
        reusedObjectIds.add(obj.id);
      }
      if (bindVar != null && bindVar.isNotEmpty) {
        env[bindVar] = obj.id;
        varToObjectId[bindVar] = obj.id;
      }
    }

    void rollback() {
      for (final o in addedObjects.reversed) {
        scene.data.graph.removeObject(o.id);
      }
    }

    final color = scene.currentColorIndex.value;
    List<String> lastStepVars = const [];

    if (depth == 0) {
      scene.isExecutingMacro = true;
    }

    try {
      for (final step in macro.steps) {
        lastStepVars = step.outputs;
        final out0 = step.outputs.isNotEmpty ? step.outputs[0] : null;
        final out1 = step.outputs.length > 1 ? step.outputs[1] : null;

        switch (step.command) {
          case 'line':
          case 'segment':
          case 'ray':
            final p1Id = resolveId(step, ['p1', 'from'], positionalIndex: 0);
            final p2Id = resolveId(step, ['p2', 'to'], positionalIndex: 1);
            if (p1Id == null || p2Id == null) {
              rollback();
              return MacroExecutionResult(
                error: '${step.command} requires two point arguments.',
              );
            }
            final style = step.command == 'segment'
                ? LineStyle.segment
                : (step.command == 'ray' ? LineStyle.ray : LineStyle.fullLine);
            if (step.findOrCreate) {
              final anyStyle =
                  (step.args['style'] ?? '').toLowerCase() == 'any';
              final existing = _findExistingLine(
                scene.data.graph,
                p1Id,
                p2Id,
                targetStyle: style,
                anyStyle: anyStyle,
              );
              if (existing != null) {
                reuseObj(existing, bindVar: out0);
                break;
              }
            }
            final prefix = style == LineStyle.segment
                ? 's1'
                : (style == LineStyle.ray ? 'r1' : 'l1');
            final id = SceneView.nextObjectId('line');
            final obj = LineObject(
              id: id,
              name: nextName(out0 ?? prefix),
              lineStyle: style,
              color: color,
            );
            final c = LineThroughPointsConstraint(
              id: 'c_$id',
              p1Id: p1Id,
              p2Id: p2Id,
              lineId: id,
            );
            addObjAndConstraint(obj, c, bindVar: out0);
            break;

          case 'circle':
            final centerId = resolveId(step, [
              'center',
              'c',
            ], positionalIndex: 0);
            final ptId = resolveId(step, [
              'point',
              'p',
              'rim',
            ], positionalIndex: 1);
            if (centerId == null || ptId == null) {
              rollback();
              return const MacroExecutionResult(
                error: 'circle requires center and point arguments.',
              );
            }
            if (step.findOrCreate) {
              final existing =
                  _findByConstraint<CircleObject, CircleCenterPointConstraint>(
                    scene.data.graph,
                    (c) => c.centerId == centerId && c.pointOnCircleId == ptId,
                  );
              if (existing != null) {
                reuseObj(existing, bindVar: out0);
                break;
              }
            }
            final id = SceneView.nextObjectId('circ');
            final obj = CircleObject(
              id: id,
              name: nextName(out0 ?? 'c1'),
              color: color,
            );
            final c = CircleCenterPointConstraint(
              id: 'c_$id',
              centerId: centerId,
              pointOnCircleId: ptId,
              circleId: id,
            );
            addObjAndConstraint(obj, c, bindVar: out0);
            break;

          case 'circle_radius':
            final centerId = resolveId(step, [
              'center',
              'c',
            ], positionalIndex: 0);
            final radiusId = resolveId(step, [
              'radius',
              'r',
            ], positionalIndex: 1);
            if (centerId == null || radiusId == null) {
              rollback();
              return const MacroExecutionResult(
                error: 'circle_radius requires center and radius arguments.',
              );
            }
            if (step.findOrCreate) {
              final existing =
                  _findByConstraint<CircleObject, CircleCenterRadiusConstraint>(
                    scene.data.graph,
                    (c) =>
                        c.centerId == centerId && c.radiusNumberId == radiusId,
                  );
              if (existing != null) {
                reuseObj(existing, bindVar: out0);
                break;
              }
            }
            final id = SceneView.nextObjectId('circ');
            final obj = CircleObject(
              id: id,
              name: nextName(out0 ?? 'c1'),
              color: color,
            );
            final c = CircleCenterRadiusConstraint(
              id: 'c_$id',
              centerId: centerId,
              radiusNumberId: radiusId,
              circleId: id,
            );
            addObjAndConstraint(obj, c, bindVar: out0);
            break;

          case 'compass':
            final centerId = resolveId(step, [
              'center',
              'c',
            ], positionalIndex: 0);
            final p1Id = resolveId(step, ['p1'], positionalIndex: 1);
            final p2Id = resolveId(step, ['p2'], positionalIndex: 2);
            if (centerId == null || p1Id == null || p2Id == null) {
              rollback();
              return const MacroExecutionResult(
                error: 'compass requires center, p1, and p2 arguments.',
              );
            }
            if (step.findOrCreate) {
              final existing =
                  _findByConstraint<CircleObject, CompassCircleConstraint>(
                    scene.data.graph,
                    (c) =>
                        c.centerId == centerId &&
                        ((c.p1Id == p1Id && c.p2Id == p2Id) ||
                            (c.p1Id == p2Id && c.p2Id == p1Id)),
                  );
              if (existing != null) {
                reuseObj(existing, bindVar: out0);
                break;
              }
            }
            final id = SceneView.nextObjectId('circ');
            final obj = CircleObject(
              id: id,
              name: nextName(out0 ?? 'c1'),
              color: color,
            );
            final c = CompassCircleConstraint(
              id: 'c_$id',
              centerId: centerId,
              p1Id: p1Id,
              p2Id: p2Id,
              circleId: id,
            );
            addObjAndConstraint(obj, c, bindVar: out0);
            break;

          case 'intersection':
            final o1Id = resolveId(step, [
              'obj1',
              'curve1',
              'c1',
            ], positionalIndex: 0);
            final o2Id = resolveId(step, [
              'obj2',
              'curve2',
              'c2',
            ], positionalIndex: 1);
            if (o1Id == null || o2Id == null) {
              rollback();
              return const MacroExecutionResult(
                error: 'intersection requires two curve arguments.',
              );
            }
            final existing0 = step.findOrCreate
                ? _findByConstraint<PointObject, IntersectionConstraint>(
                    scene.data.graph,
                    (c) =>
                        c.index == 0 &&
                        ((c.obj1Id == o1Id && c.obj2Id == o2Id) ||
                            (c.obj1Id == o2Id && c.obj2Id == o1Id)),
                  )
                : null;
            if (existing0 != null) {
              reuseObj(existing0, bindVar: out0);
            } else {
              final id1 = SceneView.nextObjectId('inter');
              final pt1 = PointObject(
                id: id1,
                name: nextName(out0 ?? 'x1'),
                color: color,
              );
              final c1 = IntersectionConstraint(
                id: 'c_$id1',
                obj1Id: o1Id,
                obj2Id: o2Id,
                pointId: id1,
                index: 0,
              );
              addObjAndConstraint(pt1, c1, bindVar: out0);
            }
            if (out1 != null) {
              final existing1 = step.findOrCreate
                  ? _findByConstraint<PointObject, IntersectionConstraint>(
                      scene.data.graph,
                      (c) =>
                          c.index == 1 &&
                          ((c.obj1Id == o1Id && c.obj2Id == o2Id) ||
                              (c.obj1Id == o2Id && c.obj2Id == o1Id)),
                    )
                  : null;
              if (existing1 != null) {
                reuseObj(existing1, bindVar: out1);
              } else {
                final id2 = SceneView.nextObjectId('inter');
                final pt2 = PointObject(
                  id: id2,
                  name: nextName(out1),
                  color: color,
                );
                final c2 = IntersectionConstraint(
                  id: 'c_$id2',
                  obj1Id: o1Id,
                  obj2Id: o2Id,
                  pointId: id2,
                  index: 1,
                );
                addObjAndConstraint(pt2, c2, bindVar: out1);
              }
            }
            break;

          case 'midpoint':
            final p1Id = resolveId(step, ['p1'], positionalIndex: 0);
            final p2Id = resolveId(step, ['p2'], positionalIndex: 1);
            if (p1Id == null || p2Id == null) {
              rollback();
              return const MacroExecutionResult(
                error: 'midpoint requires two point arguments.',
              );
            }
            if (step.findOrCreate) {
              final existing =
                  _findByConstraint<PointObject, MidpointConstraint>(
                    scene.data.graph,
                    (c) =>
                        (c.p1Id == p1Id && c.p2Id == p2Id) ||
                        (c.p1Id == p2Id && c.p2Id == p1Id),
                  );
              if (existing != null) {
                reuseObj(existing, bindVar: out0);
                break;
              }
            }
            final id = SceneView.nextObjectId('mid');
            final pt = PointObject(
              id: id,
              name: nextName(out0 ?? 'm1'),
              color: color,
            );
            final c = MidpointConstraint(
              id: 'c_$id',
              p1Id: p1Id,
              p2Id: p2Id,
              pointId: id,
            );
            addObjAndConstraint(pt, c, bindVar: out0);
            break;

          case 'perpendicular':
            final lineId = resolveId(step, [
              'line',
              'base',
            ], positionalIndex: 0);
            final ptId = resolveId(step, [
              'point',
              'p1',
              'p',
            ], positionalIndex: 1);
            if (lineId == null || ptId == null) {
              rollback();
              return const MacroExecutionResult(
                error: 'perpendicular requires line and point arguments.',
              );
            }
            if (step.findOrCreate) {
              final existing =
                  _findByConstraint<LineObject, PerpendicularLineConstraint>(
                    scene.data.graph,
                    (c) => c.baseLineId == lineId && c.pointId == ptId,
                  );
              if (existing != null) {
                reuseObj(existing, bindVar: out0);
                break;
              }
            }
            final id = SceneView.nextObjectId('perp');
            final ln = LineObject(
              id: id,
              name: nextName(out0 ?? 'l1'),
              lineStyle: LineStyle.fullLine,
              color: color,
            );
            final c = PerpendicularLineConstraint(
              id: 'c_$id',
              baseLineId: lineId,
              pointId: ptId,
              lineId: id,
            );
            addObjAndConstraint(ln, c, bindVar: out0);
            break;

          case 'perpendicular_bisector':
            final p1Id = resolveId(step, ['p1'], positionalIndex: 0);
            final p2Id = resolveId(step, ['p2'], positionalIndex: 1);
            if (p1Id == null || p2Id == null) {
              rollback();
              return const MacroExecutionResult(
                error: 'perpendicular_bisector requires two point arguments.',
              );
            }
            if (step.findOrCreate) {
              final existing =
                  _findByConstraint<
                    LineObject,
                    PerpendicularBisectorConstraint
                  >(
                    scene.data.graph,
                    (c) =>
                        (c.p1Id == p1Id && c.p2Id == p2Id) ||
                        (c.p1Id == p2Id && c.p2Id == p1Id),
                  );
              if (existing != null) {
                reuseObj(existing, bindVar: out0);
                break;
              }
            }
            final id = SceneView.nextObjectId('pbis');
            final ln = LineObject(
              id: id,
              name: nextName(out0 ?? 'l1'),
              lineStyle: LineStyle.fullLine,
              color: color,
            );
            final c = PerpendicularBisectorConstraint(
              id: 'c_$id',
              p1Id: p1Id,
              p2Id: p2Id,
              lineId: id,
            );
            addObjAndConstraint(ln, c, bindVar: out0);
            break;

          case 'angle_bisector':
            final p1Id = resolveId(step, ['p1'], positionalIndex: 0);
            final vId = resolveId(step, ['vertex', 'v'], positionalIndex: 1);
            final p2Id = resolveId(step, ['p2'], positionalIndex: 2);
            if (p1Id == null || vId == null || p2Id == null) {
              rollback();
              return const MacroExecutionResult(
                error: 'angle_bisector requires p1, vertex, and p2 arguments.',
              );
            }
            if (step.findOrCreate) {
              final existing =
                  _findByConstraint<LineObject, AngleBisectorConstraint>(
                    scene.data.graph,
                    (c) =>
                        c.vertexId == vId &&
                        ((c.p1Id == p1Id && c.p2Id == p2Id) ||
                            (c.p1Id == p2Id && c.p2Id == p1Id)),
                  );
              if (existing != null) {
                reuseObj(existing, bindVar: out0);
                break;
              }
            }
            final id = SceneView.nextObjectId('abis');
            final ln = LineObject(
              id: id,
              name: nextName(out0 ?? 'r1'),
              lineStyle: LineStyle.ray,
              color: color,
            );
            final c = AngleBisectorConstraint(
              id: 'c_$id',
              p1Id: p1Id,
              vertexId: vId,
              p2Id: p2Id,
              lineId: id,
            );
            addObjAndConstraint(ln, c, bindVar: out0);
            break;

          case 'equilateral_triangle':
            final p1Id = resolveId(step, ['p1'], positionalIndex: 0);
            final p2Id = resolveId(step, ['p2'], positionalIndex: 1);
            if (p1Id == null || p2Id == null) {
              rollback();
              return const MacroExecutionResult(
                error: 'equilateral_triangle requires two point arguments.',
              );
            }
            if (step.findOrCreate) {
              final existing =
                  _findByConstraint<PointObject, EquilateralPointConstraint>(
                    scene.data.graph,
                    (c) => c.p1Id == p1Id && c.p2Id == p2Id,
                  );
              if (existing != null) {
                reuseObj(existing, bindVar: out0);
                break;
              }
            }
            final id = SceneView.nextObjectId('eq');
            final pt = PointObject(
              id: id,
              name: nextName(out0 ?? 'p1'),
              color: color,
            );
            final c = EquilateralPointConstraint(
              id: 'c_$id',
              p1Id: p1Id,
              p2Id: p2Id,
              pointId: id,
            );
            addObjAndConstraint(pt, c, bindVar: out0);
            break;

          case 'limiting_parallel':
            final lineId = resolveId(step, [
              'line',
              'base',
            ], positionalIndex: 0);
            final ptId = resolveId(step, ['point', 'p'], positionalIndex: 1);
            if (lineId == null || ptId == null) {
              rollback();
              return const MacroExecutionResult(
                error: 'limiting_parallel requires line and point arguments.',
              );
            }
            final existingLp0 = step.findOrCreate
                ? _findByConstraint<LineObject, LimitingParallelConstraint>(
                    scene.data.graph,
                    (c) =>
                        c.index == 0 &&
                        c.baseLineId == lineId &&
                        c.pointId == ptId,
                  )
                : null;
            if (existingLp0 != null) {
              reuseObj(existingLp0, bindVar: out0);
            } else {
              final id1 = SceneView.nextObjectId('lpar');
              final ln1 = LineObject(
                id: id1,
                name: nextName(out0 ?? 'l1'),
                lineStyle: LineStyle.fullLine,
                color: color,
              );
              final c1 = LimitingParallelConstraint(
                id: 'c_$id1',
                baseLineId: lineId,
                pointId: ptId,
                lineId: id1,
                index: 0,
              );
              addObjAndConstraint(ln1, c1, bindVar: out0);
            }
            if (out1 != null) {
              final existingLp1 = step.findOrCreate
                  ? _findByConstraint<LineObject, LimitingParallelConstraint>(
                      scene.data.graph,
                      (c) =>
                          c.index == 1 &&
                          c.baseLineId == lineId &&
                          c.pointId == ptId,
                    )
                  : null;
              if (existingLp1 != null) {
                reuseObj(existingLp1, bindVar: out1);
              } else {
                final id2 = SceneView.nextObjectId('lpar');
                final ln2 = LineObject(
                  id: id2,
                  name: nextName(out1),
                  lineStyle: LineStyle.fullLine,
                  color: color,
                );
                final c2 = LimitingParallelConstraint(
                  id: 'c_$id2',
                  baseLineId: lineId,
                  pointId: ptId,
                  lineId: id2,
                  index: 1,
                );
                addObjAndConstraint(ln2, c2, bindVar: out1);
              }
            }
            break;

          case 'common_perpendicular':
            final l1Id = resolveId(step, ['line1', 'l1'], positionalIndex: 0);
            final l2Id = resolveId(step, ['line2', 'l2'], positionalIndex: 1);
            if (l1Id == null || l2Id == null) {
              rollback();
              return const MacroExecutionResult(
                error:
                    'common_perpendicular requires line1 and line2 arguments.',
              );
            }
            if (step.findOrCreate) {
              final existing =
                  _findByConstraint<LineObject, CommonPerpendicularConstraint>(
                    scene.data.graph,
                    (c) =>
                        (c.line1Id == l1Id && c.line2Id == l2Id) ||
                        (c.line1Id == l2Id && c.line2Id == l1Id),
                  );
              if (existing != null) {
                reuseObj(existing, bindVar: out0);
                break;
              }
            }
            final id = SceneView.nextObjectId('cperp');
            final ln = LineObject(
              id: id,
              name: nextName(out0 ?? 'l1'),
              lineStyle: LineStyle.fullLine,
              color: color,
            );
            final c = CommonPerpendicularConstraint(
              id: 'c_$id',
              line1Id: l1Id,
              line2Id: l2Id,
              lineId: id,
            );
            addObjAndConstraint(ln, c, bindVar: out0);
            break;

          case 'saccheri_summit':
            final p1Id = resolveId(step, ['p1', 'a'], positionalIndex: 0);
            final p2Id = resolveId(step, ['p2', 'b'], positionalIndex: 1);
            final hId = resolveId(step, ['height', 'h'], positionalIndex: 2);
            if (p1Id == null || p2Id == null || hId == null) {
              rollback();
              return const MacroExecutionResult(
                error: 'saccheri_summit requires p1, p2, and height arguments.',
              );
            }
            final existingS0 = step.findOrCreate
                ? _findByConstraint<PointObject, SaccheriSummitConstraint>(
                    scene.data.graph,
                    (c) =>
                        c.index == 0 &&
                        c.p1Id == p1Id &&
                        c.p2Id == p2Id &&
                        c.heightPointId == hId,
                  )
                : null;
            if (existingS0 != null) {
              reuseObj(existingS0, bindVar: out0);
            } else {
              final id1 = SceneView.nextObjectId('sac');
              final pt1 = PointObject(
                id: id1,
                name: nextName(out0 ?? 'D'),
                color: color,
              );
              final c1 = SaccheriSummitConstraint(
                id: 'c_$id1',
                p1Id: p1Id,
                p2Id: p2Id,
                heightPointId: hId,
                pointId: id1,
                index: 0,
              );
              addObjAndConstraint(pt1, c1, bindVar: out0);
            }
            if (out1 != null) {
              final existingS1 = step.findOrCreate
                  ? _findByConstraint<PointObject, SaccheriSummitConstraint>(
                      scene.data.graph,
                      (c) =>
                          c.index == 1 &&
                          c.p1Id == p1Id &&
                          c.p2Id == p2Id &&
                          c.heightPointId == hId,
                    )
                  : null;
              if (existingS1 != null) {
                reuseObj(existingS1, bindVar: out1);
              } else {
                final id2 = SceneView.nextObjectId('sac');
                final pt2 = PointObject(
                  id: id2,
                  name: nextName(out1),
                  color: color,
                );
                final c2 = SaccheriSummitConstraint(
                  id: 'c_$id2',
                  p1Id: p1Id,
                  p2Id: p2Id,
                  heightPointId: hId,
                  pointId: id2,
                  index: 1,
                );
                addObjAndConstraint(pt2, c2, bindVar: out1);
              }
            }
            break;

          case 'distance':
            final p1Id = resolveId(step, ['p1'], positionalIndex: 0);
            final p2Id = resolveId(step, ['p2'], positionalIndex: 1);
            if (p1Id == null || p2Id == null) {
              rollback();
              return const MacroExecutionResult(
                error: 'distance requires two point arguments.',
              );
            }
            if (step.findOrCreate) {
              final existing =
                  _findByConstraint<
                    NumberObject,
                    DistanceMeasurementConstraint
                  >(
                    scene.data.graph,
                    (c) =>
                        (c.p1Id == p1Id && c.p2Id == p2Id) ||
                        (c.p1Id == p2Id && c.p2Id == p1Id),
                  );
              if (existing != null) {
                reuseObj(existing, bindVar: out0);
                break;
              }
            }
            final id = SceneView.nextObjectId('dist');
            final numObj = NumberObject(
              id: id,
              name: nextName(out0 ?? 'd1'),
              value: 0.0,
              unit: NumberUnit.distance,
            );
            final c = DistanceMeasurementConstraint(
              id: 'c_$id',
              p1Id: p1Id,
              p2Id: p2Id,
              numberId: id,
            );
            addObjAndConstraint(numObj, c, bindVar: out0);
            break;

          case 'angle':
            final p1Id = resolveId(step, ['p1'], positionalIndex: 0);
            final vId = resolveId(step, ['vertex', 'v'], positionalIndex: 1);
            final p2Id = resolveId(step, ['p2'], positionalIndex: 2);
            if (p1Id == null || vId == null || p2Id == null) {
              rollback();
              return const MacroExecutionResult(
                error: 'angle requires p1, vertex, and p2 arguments.',
              );
            }
            if (step.findOrCreate) {
              final existing =
                  _findByConstraint<NumberObject, AngleMeasurementConstraint>(
                    scene.data.graph,
                    (c) =>
                        c.vertexId == vId &&
                        ((c.p1Id == p1Id && c.p2Id == p2Id) ||
                            (c.p1Id == p2Id && c.p2Id == p1Id)),
                  );
              if (existing != null) {
                reuseObj(existing, bindVar: out0);
                break;
              }
            }
            final id = SceneView.nextObjectId('ang');
            final numObj = NumberObject(
              id: id,
              name: nextName(out0 ?? 'a1'),
              value: 0.0,
              unit: NumberUnit.angleDegrees,
            );
            final c = AngleMeasurementConstraint(
              id: 'c_$id',
              p1Id: p1Id,
              vertexId: vId,
              p2Id: p2Id,
              numberId: id,
            );
            addObjAndConstraint(numObj, c, bindVar: out0);
            break;

          case 'sum':
            final numIds = <String>[];
            for (int i = 0; i < step.positionalArgs.length; i++) {
              final nid = resolveId(step, const [], positionalIndex: i);
              if (nid != null) numIds.add(nid);
            }
            if (numIds.length < 2) {
              rollback();
              return const MacroExecutionResult(
                error: 'sum requires at least two number arguments.',
              );
            }
            if (step.findOrCreate) {
              final existing = _findByConstraint<NumberObject, SumConstraint>(
                scene.data.graph,
                (c) => _sameUnorderedIds(c.numberIds, numIds),
              );
              if (existing != null) {
                reuseObj(existing, bindVar: out0);
                break;
              }
            }
            final id = SceneView.nextObjectId('sum');
            final numObj = NumberObject(
              id: id,
              name: nextName(out0 ?? 'sum1'),
              value: 0.0,
              unit: NumberUnit.scalar,
            );
            final c = SumConstraint(
              id: 'c_$id',
              numberIds: numIds,
              numberId: id,
            );
            addObjAndConstraint(numObj, c, bindVar: out0);
            break;

          case 'point':
            final onRaw = step.args['on'];
            if (onRaw != null && onRaw.isNotEmpty) {
              final hostId = resolveId(step, ['on']);
              final hostObj = hostId != null
                  ? scene.data.graph.getObject(hostId)
                  : null;
              if (hostObj == null ||
                  (hostObj is! LineObject && hostObj is! CircleObject)) {
                rollback();
                return const MacroExecutionResult(
                  error: 'point(on=...) requires a line or circle argument.',
                );
              }
              final targetName = step.args['name'];
              final tVal = double.tryParse(step.args['t'] ?? '');
              final id = SceneView.nextObjectId('pt');
              final numId = SceneView.nextObjectId('num');
              final ptName = nextName(targetName ?? out0 ?? 'p1');
              final pt = PointObject(id: id, name: ptName, color: color);
              if (hostObj is LineObject) {
                final paramNum = NumberObject(
                  id: numId,
                  name: nextName('${ptName}_t'),
                  value: tVal ?? 0.0,
                  min: -10.0,
                  max: 10.0,
                  unit: NumberUnit.distance,
                  visible: false,
                );
                final c = PointOnLineConstraint(
                  id: 'c_$id',
                  lineId: hostObj.id,
                  paramNumberId: numId,
                  pointId: id,
                );
                scene.data.graph.addObject(paramNum);
                addedObjects.add(paramNum);
                addObjAndConstraint(pt, c, bindVar: out0);
              } else {
                final angleNum = NumberObject(
                  id: numId,
                  name: nextName('${ptName}_ang'),
                  value: tVal ?? 0.0,
                  min: 0.0,
                  max: 6.283185307179586,
                  unit: NumberUnit.angleRadians,
                  visible: false,
                );
                final c = PointOnCircleConstraint(
                  id: 'c_$id',
                  circleId: hostObj.id,
                  angleNumberId: numId,
                  pointId: id,
                );
                scene.data.graph.addObject(angleNum);
                addedObjects.add(angleNum);
                addObjAndConstraint(pt, c, bindVar: out0);
              }
              break;
            }
            final x = double.tryParse(step.args['x'] ?? '') ?? 0.0;
            final y = double.tryParse(step.args['y'] ?? '') ?? 0.0;
            final targetName = step.args['name'];
            if (step.findOrCreate) {
              PointObject? existing;
              if (targetName != null && targetName.isNotEmpty) {
                existing = _preferVisible(
                  scene.data.objects.whereType<PointObject>().where(
                    (p) => p.name == targetName,
                  ),
                );
              } else {
                existing = _preferVisible(
                  scene.data.objects.whereType<PointObject>().where(
                    (p) =>
                        (p.point.x - x).abs() < 1e-6 &&
                        (p.point.y - y).abs() < 1e-6,
                  ),
                );
              }
              if (existing != null) {
                reuseObj(existing, bindVar: out0);
                break;
              }
            }
            final id = SceneView.nextObjectId('pt');
            final pt = PointObject(
              id: id,
              name: nextName(targetName ?? out0 ?? 'p1'),
              point: HyperbolicPoint(x, y),
              color: color,
            );
            final c = FreePointConstraint(id: 'c_$id', pointId: id);
            addObjAndConstraint(pt, c, bindVar: out0);
            break;

          case 'number':
            final val = double.tryParse(step.args['value'] ?? '') ?? 1.0;
            final targetName = step.args['name'];
            if (step.findOrCreate &&
                targetName != null &&
                targetName.isNotEmpty) {
              final existing = _preferVisible(
                scene.data.objects.whereType<NumberObject>().where(
                  (n) => n.name == targetName,
                ),
              );
              if (existing != null) {
                reuseObj(existing, bindVar: out0);
                break;
              }
            }
            final id = SceneView.nextObjectId('num');
            final numObj = NumberObject(
              id: id,
              name: nextName(targetName ?? out0 ?? 'r1'),
              value: val,
            );
            scene.data.graph.addObject(numObj);
            addedObjects.add(numObj);
            if (out0 != null) {
              env[out0] = id;
              varToObjectId[out0] = id;
            }
            break;

          case 'macro':
            final targetRef = MacroDefinition._extractMacroRefName(step);
            if (targetRef == null) {
              rollback();
              return const MacroExecutionResult(
                error: 'macro(...) requires a macro name.',
              );
            }
            final targetMacro = MacroDefinition.findByNameOrId(
              targetRef,
              availableMacros,
            );
            if (targetMacro == null) {
              rollback();
              final err =
                  'Cannot run "${macro.name}": required macro "$targetRef" is not loaded.';
              if (depth == 0) {
                scene.lastMacroError.value = err;
              }
              return MacroExecutionResult(error: err);
            }

            // Remaining positional args (after macro name if positional) are inputs.
            final hasNamedMacro =
                step.args.containsKey('name') || step.args.containsKey('macro');
            final rawInputTokens = hasNamedMacro
                ? step.positionalArgs
                : (step.positionalArgs.length > 1
                      ? step.positionalArgs.sublist(1)
                      : const <String>[]);
            final subInputIds = <String>[];
            for (final tok in rawInputTokens) {
              final cleanTok = tok.trim();
              String? resolved;
              if (cleanTok.startsWith('\$')) {
                resolved = env[cleanTok.substring(1)];
              } else {
                for (final o in scene.data.objects) {
                  if (o.name == cleanTok || o.id == cleanTok) {
                    resolved = o.id;
                    break;
                  }
                }
              }
              if (resolved == null) {
                rollback();
                return MacroExecutionResult(
                  error:
                      'macro("$targetRef") could not resolve input "$cleanTok".',
                );
              }
              subInputIds.add(resolved);
            }

            final preObjIds = {for (final o in scene.data.objects) o.id};
            final preConIds = {for (final c in scene.data.constraints) c.id};
            final subRes = execute(
              scene,
              targetMacro,
              subInputIds,
              callStack: stack,
              depth: depth + 1,
            );
            if (!subRes.ok) {
              rollback();
              return subRes;
            }

            for (final o in scene.data.objects) {
              if (!preObjIds.contains(o.id)) {
                addedObjects.add(o);
              }
            }
            for (final c in scene.data.constraints) {
              if (!preConIds.contains(c.id)) {
                addedConstraints.add(c);
              }
            }
            for (final rid in subRes.reusedObjectIds) {
              if (!reusedObjectIds.contains(rid)) {
                reusedObjectIds.add(rid);
              }
            }
            for (int k = 0; k < step.outputs.length; k++) {
              if (k < subRes.outputObjectIds.length) {
                final outVar = step.outputs[k];
                final outObjId = subRes.outputObjectIds[k];
                env[outVar] = outObjId;
                varToObjectId[outVar] = outObjId;
              }
            }
            break;

          default:
            rollback();
            return MacroExecutionResult(
              error: 'Unsupported macro command "${step.command}".',
            );
        }

        scene.data.graph.evaluateAll();
      }

      // Determine which created objects should remain visible as outputs.
      final effectiveOutputVars = macro.outputs.isNotEmpty
          ? macro.outputs.toList()
          : lastStepVars;
      final outputIds = <String>[
        for (final v in effectiveOutputVars)
          if (varToObjectId.containsKey(v)) varToObjectId[v]!,
      ];
      final outputIdSet = outputIds.toSet();

      for (final obj in addedObjects) {
        if (!outputIdSet.contains(obj.id)) {
          obj.visible = false;
        }
      }

      // If a reused object was previously hidden and is explicitly an output,
      // make it visible and record it so undo/redo restores its visibility.
      final unhiddenObjects = <SceneObject>[];
      final addedIds = {for (final o in addedObjects) o.id};
      for (final id in outputIds) {
        if (!addedIds.contains(id)) {
          final obj = scene.data.graph.getObject(id);
          if (obj != null && !obj.visible) {
            obj.visible = true;
            unhiddenObjects.add(obj);
          }
        }
      }

      scene.data.graph.evaluateAll();

      if (depth == 0) {
        scene.updateDefaultNameForCurrentTool();
        scene.lastMacroError.value = null;

        if (addedObjects.isNotEmpty || unhiddenObjects.isNotEmpty) {
          final objectsCopy = List<SceneObject>.from(addedObjects);
          final constraintsCopy = List<Constraint>.from(addedConstraints);
          final unhiddenCopy = List<SceneObject>.from(unhiddenObjects);
          scene.undoManager.add(
            UndoCallback(
              'Macro: ${macro.name}',
              undoCallback: () {
                for (final obj in objectsCopy.reversed) {
                  scene.data.graph.removeObject(obj.id);
                }
                for (final obj in unhiddenCopy) {
                  obj.visible = false;
                }
                scene.updateDefaultNameForCurrentTool();
                scene.requestRepaintScene();
              },
              redoCallback: () {
                for (final obj in objectsCopy) {
                  scene.data.graph.addObject(obj);
                }
                for (final c in constraintsCopy) {
                  scene.data.graph.addConstraint(c);
                }
                for (final obj in unhiddenCopy) {
                  obj.visible = true;
                }
                scene.data.graph.evaluateAll();
                scene.updateDefaultNameForCurrentTool();
                scene.requestRepaintScene();
              },
            ),
          );
          scene.fileManager.maybeChange();
        }

        scene.isExecutingMacro = false;
        scene.lastMacroInvocation.value = MacroInvocationRecord(
          macro: macro,
          inputObjectIds: List<String>.from(inputObjectIds),
          createdObjectIds: addedObjects.map((o) => o.id).toList(),
          outputObjectIds: List<String>.from(outputIds),
        );
        scene.requestRepaintScene();
      }

      return MacroExecutionResult(
        createdObjectIds: addedObjects.map((o) => o.id).toList(),
        reusedObjectIds: reusedObjectIds,
        outputObjectIds: outputIds,
      );
    } finally {
      if (depth == 0) {
        scene.isExecutingMacro = false;
      }
    }
  }
}
