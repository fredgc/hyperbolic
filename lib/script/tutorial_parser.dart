import 'package:flutter/foundation.dart';

import '../geometry.dart';
import '../objects/objects.dart';
import '../scene/scene_view.dart';
import '../transform.dart';
import 'macro.dart';
import 'tutorial_step.dart';

/// A parsed tutorial lesson.
class Tutorial {
  final String title;
  final String description;
  final List<TutorialStep> steps;
  final bool allowDoItForMe;
  final List<String> requiredMacros;

  Tutorial({
    required this.title,
    this.description = '',
    required this.steps,
    this.allowDoItForMe = true,
    this.requiredMacros = const [],
  });

  /// Returns required macro names/IDs that are not present in [available].
  List<String> missingMacros(Iterable<MacroDefinition> available) {
    final missing = <String>[];
    for (final ref in requiredMacros) {
      if (MacroDefinition.findByNameOrId(ref, available) == null) {
        missing.add(ref);
      }
    }
    return missing;
  }

  /// Filters `:::hyperbolic` / `:::euclidean` / `:::spherical` fenced blocks
  /// to keep only content matching [geometry] (untagged lines stay shared).
  static String _filterGeometryBlocks(String markdown, GeometryKind geometry) {
    final out = <String>[];
    GeometryKind? activeBlock;
    final openRe = RegExp(
      r'^:::\s*(hyperbolic|euclidean|euclid|spherical|sphere)\s*$',
      caseSensitive: false,
    );
    for (final line in markdown.split('\n')) {
      final trimmed = line.trim();
      if (activeBlock != null) {
        if (trimmed == ':::') {
          activeBlock = null;
        } else if (activeBlock == geometry) {
          out.add(line);
        }
        continue;
      }
      final m = openRe.firstMatch(trimmed);
      if (m != null) {
        activeBlock = GeometryKind.fromString(m.group(1));
        continue;
      }
      out.add(line);
    }
    return out.join('\n');
  }

  factory Tutorial.fromMarkdown(String markdown, {GeometryKind? geometry}) {
    final activeGeometry = geometry ?? GeometryKind.hyperbolic;
    final lines = _filterGeometryBlocks(markdown, activeGeometry).split('\n');
    String title = 'Hyperbolic Tutorial';
    final descLines = <String>[];
    final steps = <TutorialStep>[];
    final requiredMacros = <String>[];
    final tutorialVarRenames = <String, String>{};
    bool allowDoItForMe = true;

    String? currentStepTitle;
    final currentStepBody = <String>[];
    final currentStepDirectives = <TutorialDirective>[];
    final pendingDirectiveLines = <String>[];
    int stepCount = 0;

    void flushPendingDirectives() {
      if (pendingDirectiveLines.isEmpty) return;
      final normalized = <String>[];
      final hasSetup = pendingDirectiveLines.any(
        (l) => RegExp(r'^setup\s*:', caseSensitive: false).hasMatch(l.trim()),
      );
      int inputPointIdx = 0;
      for (final raw in pendingDirectiveLines) {
        final trimmed = raw.trim();
        // Required macro declaration: requires "Macro A", "Macro B"
        final reqMatch = RegExp(
          r'^requires?\s*:?\s+(.+)$',
          caseSensitive: false,
        ).firstMatch(trimmed);
        if (reqMatch != null) {
          for (final tok in _splitTopLevelComma(reqMatch.group(1)!)) {
            final clean = _stripQuotes(tok);
            if (clean.isNotEmpty && !requiredMacros.contains(clean)) {
              requiredMacros.add(clean);
            }
          }
          continue;
        }
        // Macro input declaration: input $A: point
        final inpMatch = RegExp(
          r'^input\s+\$?([A-Za-z_][A-Za-z0-9_]*)\s*:\s*([A-Za-z_]+)',
          caseSensitive: false,
        ).firstMatch(trimmed);
        if (inpMatch != null) {
          // When setup: is already present in this step, setup: creates the
          // exact tutorial inputs and > input is only used when run as a macro.
          if (!hasSetup) {
            final varName = inpMatch.group(1)!;
            final kind = inpMatch.group(2)!.toLowerCase();
            if (kind == 'point' || kind == 'pt') {
              final x = (-0.3 + 0.6 * (inputPointIdx % 2)).toStringAsFixed(2);
              final y = (0.2 * (inputPointIdx ~/ 2)).toStringAsFixed(2);
              inputPointIdx++;
              normalized.add('add = point(name="$varName", x=$x, y=$y)');
            }
          }
          continue;
        }
        // Macro output declaration: output $v1, $v2
        if (RegExp(r'^output\s+', caseSensitive: false).hasMatch(trimmed)) {
          continue;
        }
        // Macro step assignment:
        //   $v1 [, $v2] = cmd(args)
        //   $v1 [, $v2] ?= cmd(args)
        //   $v1 [, $v2] = find_or_create cmd(args)
        //   $v1 [, $v2] = find_or_create(cmd(args))
        final assignMatch = RegExp(
          r'^(\$[A-Za-z_][A-Za-z0-9_]*(?:\s*,\s*\$[A-Za-z_][A-Za-z0-9_]*)*)\s*(?:\?=|=)\s*(.+)$',
        ).firstMatch(trimmed);
        if (assignMatch != null) {
          final lhsVars = assignMatch
              .group(1)!
              .split(',')
              .map((s) => s.trim().replaceFirst(RegExp(r'^\$'), ''))
              .where((s) => s.isNotEmpty)
              .toList();
          var rhs = assignMatch.group(2)!.trim();
          final focPrefix = RegExp(
            r'^find_or_create\s+(.+)$',
            caseSensitive: false,
          ).firstMatch(rhs);
          if (focPrefix != null) {
            rhs = focPrefix.group(1)!.trim();
          } else {
            final focWrap = RegExp(
              r'^find_or_create\s*\((.+)\)\s*$',
              caseSensitive: false,
            ).firstMatch(rhs);
            if (focWrap != null) {
              rhs = focWrap.group(1)!.trim();
            }
          }
          final cmdMatch = RegExp(
            r'^([A-Za-z_][A-Za-z0-9_]*)\s*\((.*)\)\s*$',
          ).firstMatch(rhs);
          if (cmdMatch != null) {
            final cmd = cmdMatch.group(1)!.toLowerCase();
            final rawArgs = cmdMatch.group(2)!;
            if (cmd == 'macro') {
              final parts = _splitTopLevelComma(rawArgs);
              if (parts.isNotEmpty) {
                final mName = _stripQuotes(parts.first);
                if (mName.isNotEmpty) {
                  if (!requiredMacros.contains(mName)) {
                    requiredMacros.add(mName);
                  }
                  final inNames = [
                    for (final p in parts.skip(1))
                      (() {
                        final n = _stripQuotes(
                          p,
                        ).replaceFirst(RegExp(r'^\$'), '');
                        return tutorialVarRenames[n] ?? n;
                      })(),
                  ].where((s) => s.isNotEmpty).toList();
                  currentStepDirectives.add(
                    MacroCallDirective(
                      macroName: mName,
                      inputNames: inNames,
                      outputNames: lhsVars,
                    ),
                  );
                }
              }
              continue;
            }
            var argsClean = rawArgs.replaceAllMapped(
              RegExp(r'\$([A-Za-z_][A-Za-z0-9_]*)'),
              (m) {
                final v = m.group(1)!;
                return tutorialVarRenames[v] ?? v;
              },
            );
            if (cmd == 'distance' && lhsVars.length == 1) {
              final p1m = RegExp(
                r'\bp1\s*=\s*([A-Za-z0-9_]+)',
              ).firstMatch(argsClean);
              final p2m = RegExp(
                r'\bp2\s*=\s*([A-Za-z0-9_]+)',
              ).firstMatch(argsClean);
              if (p1m != null && p2m != null) {
                final p1n = p1m.group(1)!;
                final p2n = p2m.group(1)!;
                final lhs = lhsVars.first;
                if (lhs == '${p1n}_$p2n') {
                  tutorialVarRenames[lhs] = '$p1n-$p2n';
                }
              }
            }
            if (cmd == 'intersection' ||
                cmd == 'midpoint' ||
                cmd == 'perpendicular' ||
                cmd == 'perpendicular_bisector' ||
                cmd == 'angle_bisector' ||
                cmd == 'equilateral_triangle' ||
                cmd == 'limiting_parallel' ||
                cmd == 'common_perpendicular') {
              normalized.add('construct = $cmd($argsClean)');
            } else {
              normalized.add('add = $cmd($argsClean)');
            }
            continue;
          }
        }
        // Track renames so subsequent macro-style variable references resolve
        // to the object's updated tutorial name.
        final trackRename = RegExp(
          r'^rename\s*=\s*(?:"([^"]+)"|'
          r"'([^']+)'"
          r'|([a-zA-Z0-9_]+(?:-[a-zA-Z0-9_]+)*))\s*->\s*(?:"([^"]+)"|'
          r"'([^']+)'"
          r'|([a-zA-Z0-9_]+(?:-[a-zA-Z0-9_]+)*))',
          caseSensitive: false,
        ).firstMatch(trimmed);
        if (trackRename != null) {
          final from =
              (trackRename.group(1) ??
                      trackRename.group(2) ??
                      trackRename.group(3)!)
                  .trim();
          final to =
              (trackRename.group(4) ??
                      trackRename.group(5) ??
                      trackRename.group(6)!)
                  .trim();
          tutorialVarRenames[from] = to;
        }
        normalized.add(trimmed);
      }
      pendingDirectiveLines.clear();
      if (normalized.isEmpty) return;
      final combined = normalized.join(' ');
      final parsed = _parseDirectives(
        combined,
        onDisableAuto: () => allowDoItForMe = false,
      );
      currentStepDirectives.addAll(parsed);
    }

    void finalizeCurrentStep() {
      flushPendingDirectives();
      if (currentStepTitle != null) {
        final hasInteractive = currentStepDirectives.any(
          (d) => !d.isSetupAction,
        );
        if (!hasInteractive) {
          currentStepDirectives.add(AcknowledgeDirective());
        }

        final isMobiusOnlyStep =
            !activeGeometry.hasMobiusMove &&
            currentStepDirectives.any(
              (d) =>
                  d is MoveDiskDirective ||
                  (d is ToolDirective &&
                      d.targetTool == HyperbolicTool.moveDisk),
            ) &&
            !currentStepDirectives.any((d) => d.isSetupAction);

        if (!isMobiusOnlyStep) {
          steps.add(
            TutorialStep(
              stepNumber: steps.length + 1,
              title: currentStepTitle!,
              body: currentStepBody.join('\n').trim(),
              directives: List.from(currentStepDirectives),
            ),
          );
        }
      }
      currentStepBody.clear();
      currentStepDirectives.clear();
    }

    for (var rawLine in lines) {
      final line = rawLine.trim();

      if (line.startsWith('>')) {
        pendingDirectiveLines.add(line.substring(1).trim());
        continue;
      }

      flushPendingDirectives();

      if (line.startsWith('# ') && currentStepTitle == null) {
        title = line.substring(2).trim();
      } else if (line.startsWith('## ')) {
        finalizeCurrentStep();
        stepCount++;
        currentStepTitle = line.substring(3).trim();
        final match = RegExp(
          r'^(Step\s+\d+:?|\d+\.?)\s*(.*)',
          caseSensitive: false,
        ).firstMatch(currentStepTitle!);
        if (match != null && match.group(2)!.isNotEmpty) {
          currentStepTitle = match.group(2)!.trim();
        }
      } else {
        if (currentStepTitle == null) {
          if (line.isNotEmpty) descLines.add(line);
        } else {
          currentStepBody.add(rawLine);
        }
      }
    }
    finalizeCurrentStep();

    return Tutorial(
      title: title,
      description: descLines.join('\n').trim(),
      steps: steps,
      allowDoItForMe: allowDoItForMe,
      requiredMacros: requiredMacros,
    );
  }

  static List<String> _splitTopLevelComma(String s) {
    final parts = <String>[];
    final buf = StringBuffer();
    String? quote;
    for (int i = 0; i < s.length; i++) {
      final ch = s[i];
      if (quote != null) {
        buf.write(ch);
        if (ch == quote) quote = null;
      } else if (ch == '"' || ch == "'") {
        quote = ch;
        buf.write(ch);
      } else if (ch == ',') {
        parts.add(buf.toString().trim());
        buf.clear();
      } else {
        buf.write(ch);
      }
    }
    if (buf.isNotEmpty) parts.add(buf.toString().trim());
    return parts;
  }

  static String _stripQuotes(String s) {
    final t = s.trim();
    if (t.length >= 2 &&
        ((t.startsWith('"') && t.endsWith('"')) ||
            (t.startsWith("'") && t.endsWith("'")))) {
      return t.substring(1, t.length - 1).trim();
    }
    return t;
  }

  static List<TutorialDirective> _parseDirectives(
    String text, {
    required VoidCallback onDisableAuto,
  }) {
    final results = <TutorialDirective>[];
    int pos = 0;
    final int len = text.length;

    while (pos < len) {
      while (pos < len &&
          (text[pos] == ' ' ||
              text[pos] == '\t' ||
              text[pos] == ';' ||
              text[pos] == ',')) {
        pos++;
      }
      if (pos >= len) break;

      final rem = text.substring(pos);

      // Disable auto
      final noAutoMatch = RegExp(
        r'^(?:no_auto|disable_auto|allow_auto\s*=\s*false)\b',
        caseSensitive: false,
      ).firstMatch(rem);
      if (noAutoMatch != null) {
        onDisableAuto();
        pos += noAutoMatch.end;
        continue;
      }

      // Reset view directive: reset_view
      final resetViewMatch = RegExp(
        r'^reset_view\b',
        caseSensitive: false,
      ).firstMatch(rem);
      if (resetViewMatch != null) {
        results.add(ResetViewDirective());
        pos += resetViewMatch.end;
        continue;
      }

      // Hide intermediates directive: hide_intermediates or
      // hide_intermediates(p1, p2, l1)
      final hideInterMatch = RegExp(
        r'^hide_intermediates\b(?:\s*\(([^)]*)\))?',
        caseSensitive: false,
      ).firstMatch(rem);
      if (hideInterMatch != null) {
        final argStr = hideInterMatch.group(1);
        final names = argStr
            ?.split(',')
            .map((s) => s.trim().replaceAll(RegExp(r'''^["']|["']$'''), ''))
            .where((s) => s.isNotEmpty)
            .toList();
        results.add(
          HideIntermediatesDirective(
            targetNames: (names != null && names.isNotEmpty) ? names : null,
          ),
        );
        pos += hideInterMatch.end;
        continue;
      }

      // Optional hide named objects directive: optional_hide = C1, other_side(x3|x4, L2, B)
      const hideItem = r'(?:[A-Za-z_][A-Za-z0-9_]*\s*\([^)]*\)|[A-Za-z0-9_]+)';
      final optHideMatch = RegExp(
        '^optional_hide\\s*=\\s*($hideItem(?:\\s*,\\s*$hideItem)*)',
        caseSensitive: false,
      ).firstMatch(rem);
      if (optHideMatch != null) {
        final names = _splitTopLevelList(optHideMatch.group(1)!);
        if (names.isNotEmpty) {
          results.add(OptionalHideDirective(names));
        }
        pos += optHideMatch.end;
        continue;
      }

      // Hide named objects directive: hide = A or hide = A, B
      final hideObjMatch = RegExp(
        '^hide\\s*=\\s*($hideItem(?:\\s*,\\s*$hideItem)*)',
        caseSensitive: false,
      ).firstMatch(rem);
      if (hideObjMatch != null) {
        final names = _splitTopLevelList(hideObjMatch.group(1)!);
        if (names.isNotEmpty) {
          results.add(HideObjectDirective(names));
        }
        pos += hideObjMatch.end;
        continue;
      }

      // Reset
      final resetMatch = RegExp(
        r'^reset\b',
        caseSensitive: false,
      ).firstMatch(rem);
      if (resetMatch != null) {
        results.add(ResetDirective());
        pos += resetMatch.end;
        continue;
      }

      // Output marker (matches macro syntax: `> output` or `> output $a, $b`)
      final outputMatch = RegExp(
        r'^output\b(?:\s+([^;\n]+))?',
        caseSensitive: false,
      ).firstMatch(rem);
      if (outputMatch != null) {
        final rawNames = outputMatch.group(1)?.trim() ?? '';
        final names = rawNames.isEmpty
            ? const <String>[]
            : rawNames
                  .split(',')
                  .map((s) => s.trim().replaceFirst(RegExp(r'^\$'), ''))
                  .where((s) => s.isNotEmpty)
                  .toList();
        results.add(OutputDirective(targetNames: names));
        pos += outputMatch.end;
        continue;
      }

      // OK / Next / Continue
      final okMatch = RegExp(
        r'^(?:ok|next|continue)\b',
        caseSensitive: false,
      ).firstMatch(rem);
      if (okMatch != null) {
        results.add(AcknowledgeDirective());
        pos += okMatch.end;
        continue;
      }

      // Setup
      final setupMatch = RegExp(
        r'^setup\s*:\s*',
        caseSensitive: false,
      ).firstMatch(rem);
      if (setupMatch != null) {
        pos += setupMatch.end;
        pos = _consumeSetupDirective(text, pos, results);
        continue;
      }

      // Tool directive: tool = <name>
      final toolMatch = RegExp(
        r'^tool\s*=\s*([a-zA-Z_]+)\b',
        caseSensitive: false,
      ).firstMatch(rem);
      if (toolMatch != null) {
        final toolName = toolMatch.group(1)!;
        final tool = _parseTool(toolName);
        if (tool != null) {
          results.add(ToolDirective(tool));
        }
        pos += toolMatch.end;
        continue;
      }

      // Zoom directive: zoom, zoom(min=..., max=..., val=..., tol=...), zoom >= 2.0
      final zoomMatch = RegExp(
        r'^zoom(?:\s*(>=|<=|=)\s*([+-]?\d+(?:\.\d+)?))?\b',
        caseSensitive: false,
      ).firstMatch(rem);
      if (zoomMatch != null) {
        final op = zoomMatch.group(1);
        final numStr = zoomMatch.group(2);
        pos += zoomMatch.end;
        if (op != null && numStr != null) {
          final v = double.parse(numStr);
          results.add(
            ZoomDirective(
              minZoom: op == '>=' ? v : null,
              maxZoom: op == '<=' ? v : null,
              targetValue: op == '=' ? v : null,
            ),
          );
        } else {
          Map<String, String> args = {};
          pos = _consumeOptionalParenArgs(text, pos, (parsed) => args = parsed);
          results.add(
            ZoomDirective(
              minZoom: double.tryParse(args['min'] ?? ''),
              maxZoom: double.tryParse(args['max'] ?? ''),
              targetValue: double.tryParse(args['val'] ?? args['value'] ?? ''),
              tolerance:
                  double.tryParse(args['tol'] ?? args['tolerance'] ?? '0.25') ??
                  0.25,
            ),
          );
        }
        continue;
      }

      // Move disk directive: move_disk, move_disk(target="A", x=..., y=..., tol=...)
      final moveDiskMatch = RegExp(
        r'^(?:move_disk|movedisk)\b',
        caseSensitive: false,
      ).firstMatch(rem);
      if (moveDiskMatch != null) {
        pos += moveDiskMatch.end;
        Map<String, String> args = {};
        pos = _consumeOptionalParenArgs(text, pos, (parsed) => args = parsed);
        final target = args['target'] ?? args['point'] ?? args['name'];
        final x = double.tryParse(args['x'] ?? '');
        final y = double.tryParse(args['y'] ?? '');
        final tol =
            double.tryParse(args['tol'] ?? args['tolerance'] ?? '0.15') ?? 0.15;
        results.add(
          MoveDiskDirective(
            targetName: target,
            targetPoint: (x != null && y != null)
                ? HyperbolicPoint(x, y)
                : null,
            tolerance: tol,
          ),
        );
        continue;
      }

      // Pan directive: pan, pan(min=...)
      final panMatch = RegExp(r'^pan\b', caseSensitive: false).firstMatch(rem);
      if (panMatch != null) {
        pos += panMatch.end;
        Map<String, String> args = {};
        pos = _consumeOptionalParenArgs(text, pos, (parsed) => args = parsed);
        final minDist = double.tryParse(args['min'] ?? '10.0') ?? 10.0;
        results.add(PanDirective(minDistance: minDist));
        continue;
      }

      // Add directive: add = point(...) | line(...) | segment(...) | ray(...) | circle(...) | distance(...) | angle(...) | intersection(...) | midpoint(...)
      final addAnyMatch = RegExp(
        r'^(?:add|place)\s*=\s*([a-zA-Z_]+)\b',
        caseSensitive: false,
      ).firstMatch(rem);
      if (addAnyMatch != null) {
        final kind = addAnyMatch.group(1)!.toLowerCase();
        pos += addAnyMatch.end;
        Map<String, String> args = {};
        pos = _consumeOptionalParenArgs(text, pos, (parsed) => args = parsed);

        if (kind == 'point') {
          final x = double.tryParse(args['x'] ?? '0.0') ?? 0.0;
          final y = double.tryParse(args['y'] ?? '0.0') ?? 0.0;
          final tol =
              double.tryParse(args['tol'] ?? args['tolerance'] ?? '0.3') ?? 0.3;
          results.add(
            AddPointDirective(
              targetPoint: HyperbolicPoint(x, y),
              targetName: args['name'],
              onObjectName: args['on'] ?? args['circle'] ?? args['line'],
              tolerance: tol,
            ),
          );
        } else if (kind == 'line' || kind == 'segment' || kind == 'ray') {
          final rawStyle = args['style']?.toLowerCase();
          final LineStyle? style = kind == 'segment' || rawStyle == 'segment'
              ? LineStyle.segment
              : (kind == 'ray' || rawStyle == 'ray'
                    ? LineStyle.ray
                    : (rawStyle == 'any' ? null : LineStyle.fullLine));
          results.add(
            AddLineDirective(
              style: style,
              p1Name: args['p1'],
              p2Name: args['p2'],
              minCount: int.tryParse(args['count'] ?? args['min'] ?? '1') ?? 1,
            ),
          );
        } else if (kind == 'circle' || kind == 'circle_radius') {
          results.add(
            AddCircleDirective(
              centerName: args['center'],
              pointName: args['point'],
              radiusName: args['radius'],
              intersectsName: args['intersects'],
              minCount: int.tryParse(args['count'] ?? args['min'] ?? '1') ?? 1,
            ),
          );
        } else if (kind == 'distance' ||
            kind == 'angle' ||
            kind == 'coord_x' ||
            kind == 'coord_y' ||
            kind == 'sum') {
          final mKind = kind == 'distance'
              ? MeasurementKind.distance
              : (kind == 'angle'
                    ? MeasurementKind.angle
                    : (kind == 'coord_x'
                          ? MeasurementKind.coordX
                          : (kind == 'coord_y'
                                ? MeasurementKind.coordY
                                : MeasurementKind.sum)));
          List<String>? numberNames;
          final rawNumbers = args['numbers'] ?? args['inputs'];
          if (rawNumbers != null && rawNumbers.trim().isNotEmpty) {
            numberNames = rawNumbers
                .split(',')
                .map((s) => s.trim())
                .where((s) => s.isNotEmpty)
                .toList();
          }
          results.add(
            AddMeasurementDirective(
              kind: mKind,
              p1Name: args['p1'] ?? args['point'],
              p2Name: args['p2'],
              vertexName: args['vertex'] ?? args['v'],
              numberNames: numberNames,
            ),
          );
        } else if (kind == 'intersection' || kind == 'midpoint') {
          results.add(
            ConstructDirective(
              kind: kind == 'intersection'
                  ? ConstructKind.intersection
                  : ConstructKind.midpoint,
              p1Name: args['p1'],
              p2Name: args['p2'],
              obj1Name: args['obj1'] ?? args['curve1'] ?? args['c1'],
              obj2Name: args['obj2'] ?? args['curve2'] ?? args['c2'],
            ),
          );
        }
        continue;
      }

      // Construct directive: construct = <kind>(...)
      final constructMatch = RegExp(
        r'^(?:construct|verify)\s*=\s*([a-zA-Z_]+)\b',
        caseSensitive: false,
      ).firstMatch(rem);
      if (constructMatch != null) {
        final rawKind = constructMatch
            .group(1)!
            .toLowerCase()
            .replaceAll('_', '');
        pos += constructMatch.end;
        Map<String, String> args = {};
        pos = _consumeOptionalParenArgs(text, pos, (parsed) => args = parsed);

        ConstructKind? kind;
        if (rawKind == 'intersection') {
          kind = ConstructKind.intersection;
        } else if (rawKind == 'midpoint') {
          kind = ConstructKind.midpoint;
        } else if (rawKind == 'perpendicularbisector') {
          kind = ConstructKind.perpendicularBisector;
        } else if (rawKind == 'perpendicular') {
          kind = ConstructKind.perpendicular;
        } else if (rawKind == 'anglebisector') {
          kind = ConstructKind.angleBisector;
        } else if (rawKind == 'equilateraltriangle') {
          kind = ConstructKind.equilateralTriangle;
        } else if (rawKind == 'limitingparallel') {
          kind = ConstructKind.limitingParallel;
        } else if (rawKind == 'commonperpendicular') {
          kind = ConstructKind.commonPerpendicular;
        }
        if (kind != null) {
          results.add(
            ConstructDirective(
              kind: kind,
              p1Name: args['p1'] ?? args['point'],
              p2Name: args['p2'],
              vertexName: args['vertex'] ?? args['v'],
              lineName: args['line'] ?? args['line1'],
              line2Name: args['line2'],
              obj1Name:
                  args['obj1'] ??
                  args['curve1'] ??
                  args['c1'] ??
                  (kind == ConstructKind.intersection ? args['x'] : null),
              obj2Name:
                  args['obj2'] ??
                  args['curve2'] ??
                  args['c2'] ??
                  (kind == ConstructKind.intersection ? args['y'] : null),
              minCount: int.tryParse(args['count'] ?? args['min'] ?? '1') ?? 1,
              customStatusText: args['text'] ?? args['label'],
            ),
          );
        }
        continue;
      }

      // Unit directive: unit = "α 1" -> deg (or rad)
      final unitMatch = RegExp(
        r'^unit\s*=\s*(?:"([^"]+)"|'
        r"'([^']+)'"
        r'|([^\s,;()]+))\s*(?:->|to)\s*(deg|degrees|rad|radians)\b',
        caseSensitive: false,
      ).firstMatch(rem);
      if (unitMatch != null) {
        final target =
            (unitMatch.group(1) ?? unitMatch.group(2) ?? unitMatch.group(3)!)
                .trim();
        final rawUnit = unitMatch.group(4)!.toLowerCase();
        final unit = rawUnit.startsWith('deg')
            ? NumberUnit.angleDegrees
            : NumberUnit.angleRadians;
        results.add(UnitDirective(targetName: target, targetUnit: unit));
        pos += unitMatch.end;
        continue;
      }

      // Select directive: select = <name>
      final selectMatch = RegExp(
        r'^select\s*=\s*(?:"([^"]+)"|'
        r"'([^']+)'"
        r'|([^\s,;()]+))',
        caseSensitive: false,
      ).firstMatch(rem);
      if (selectMatch != null) {
        final target =
            (selectMatch.group(1) ??
                    selectMatch.group(2) ??
                    selectMatch.group(3)!)
                .trim();
        results.add(SelectDirective(target));
        pos += selectMatch.end;
        continue;
      }

      // Rename directive: rename = <from> -> <to> (supports quoted names)
      final renameMatch = RegExp(
        r'^rename\s*=\s*(?:"([^"]+)"|'
        r"'([^']+)'"
        r'|([a-zA-Z0-9_]+(?:-[a-zA-Z0-9_]+)*))\s*->\s*(?:"([^"]+)"|'
        r"'([^']+)'"
        r'|([a-zA-Z0-9_]+(?:-[a-zA-Z0-9_]+)*))',
        caseSensitive: false,
      ).firstMatch(rem);
      if (renameMatch != null) {
        final fromName =
            (renameMatch.group(1) ??
                    renameMatch.group(2) ??
                    renameMatch.group(3)!)
                .trim();
        final toName =
            (renameMatch.group(4) ??
                    renameMatch.group(5) ??
                    renameMatch.group(6)!)
                .trim();
        results.add(RenameDirective(fromName: fromName, toName: toName));
        pos += renameMatch.end;
        continue;
      }

      // Color directive: color = <name> -> <colorNameOrIndex>
      final colorMatch = RegExp(
        r'^color\s*=\s*(?:"([^"]+)"|'
        r"'([^']+)'"
        r'|([^\s,;()]+))\s*(?:->|to)\s*(?:"([^"]+)"|'
        r"'([^']+)'"
        r'|([a-zA-Z0-9_]+))',
        caseSensitive: false,
      ).firstMatch(rem);
      if (colorMatch != null) {
        final target =
            (colorMatch.group(1) ?? colorMatch.group(2) ?? colorMatch.group(3)!)
                .trim();
        final rawColor =
            (colorMatch.group(4) ?? colorMatch.group(5) ?? colorMatch.group(6)!)
                .trim();
        final colorIdx = _parseColorIndex(rawColor);
        if (colorIdx != null) {
          results.add(
            ColorDirective(
              targetName: target,
              colorIndex: colorIdx,
              colorLabel: colorNameForIndex(colorIdx),
            ),
          );
        }
        pos += colorMatch.end;
        continue;
      }

      // Limit directive: limit = <name>(max >= <val>) (supports quoted names)
      final limitMatch = RegExp(
        r'^limit\s*=\s*(?:"([^"]+)"|'
        r"'([^']+)'"
        r'|([a-zA-Z0-9_]+))\s*\(\s*max\s*(?:>=|=)\s*([+-]?\d+(?:\.\d+)?)\s*\)',
        caseSensitive: false,
      ).firstMatch(rem);
      if (limitMatch != null) {
        final target =
            (limitMatch.group(1) ?? limitMatch.group(2) ?? limitMatch.group(3)!)
                .trim();
        results.add(
          LimitDirective(
            targetName: target,
            minMax: double.parse(limitMatch.group(4)!),
          ),
        );
        pos += limitMatch.end;
        continue;
      }

      // Drag directive: drag = <name>(x=..., y=..., tol=...)
      final dragMatch = RegExp(
        r'^drag\s*=\s*(?:"([^"]+)"|'
        r"'([^']+)'"
        r'|([^\s,;()]+))',
        caseSensitive: false,
      ).firstMatch(rem);
      if (dragMatch != null) {
        final target =
            (dragMatch.group(1) ?? dragMatch.group(2) ?? dragMatch.group(3)!)
                .trim();
        pos += dragMatch.end;
        Map<String, String> args = {};
        pos = _consumeOptionalParenArgs(text, pos, (parsed) => args = parsed);

        final x = double.tryParse(args['x'] ?? '0.0') ?? 0.0;
        final y = double.tryParse(args['y'] ?? '0.0') ?? 0.0;
        final tol =
            double.tryParse(args['tol'] ?? args['tolerance'] ?? '0.25') ?? 0.25;

        results.add(
          DragDirective(
            targetName: target,
            targetPoint: HyperbolicPoint(x, y),
            tolerance: tol,
          ),
        );
        continue;
      }

      // Slider directive: slider = <name>(val=..., tol=...) or <name> = <value>
      final sliderMatch = RegExp(
        r'^(?:slider\s*=\s*)?(?:"([^"]+)"|'
        r"'([^']+)'"
        r'|([a-zA-Z0-9_]+))\s*(?:=|\()\s*',
        caseSensitive: false,
      ).firstMatch(rem);
      if (sliderMatch != null) {
        final target =
            (sliderMatch.group(1) ??
                    sliderMatch.group(2) ??
                    sliderMatch.group(3)!)
                .trim();
        pos += sliderMatch.end;
        if (rem[sliderMatch.end - 1] == '(') {
          Map<String, String> args = {};
          pos = _consumeParenBody(text, pos, (parsed) => args = parsed);
          final val =
              double.tryParse(args['val'] ?? args['value'] ?? '1.0') ?? 1.0;
          final tol =
              double.tryParse(args['tol'] ?? args['tolerance'] ?? '0.15') ??
              0.15;
          results.add(
            SliderDirective(
              targetName: target,
              targetValue: val,
              tolerance: tol,
            ),
          );
        } else {
          // simple value: e.g. = 2.5
          final valMatch = RegExp(
            r'^([+-]?\d+(?:\.\d+)?)\b',
          ).firstMatch(text.substring(pos));
          if (valMatch != null) {
            final val = double.parse(valMatch.group(1)!);
            pos += valMatch.end;
            results.add(SliderDirective(targetName: target, targetValue: val));
          }
        }
        continue;
      }

      // Unrecognized token, advance 1 character to avoid infinite loops
      pos++;
    }

    return results;
  }

  /// Canonical color name for a palette [index] (0..8).
  static String colorNameForIndex(int index) {
    const names = <String>[
      'default',
      'purple',
      'blue',
      'teal',
      'cyan',
      'green',
      'orange',
      'red',
      'brown',
    ];
    if (index >= 0 && index < names.length) return names[index];
    return index.toString();
  }

  static int? _parseColorIndex(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final clean = raw.trim().toLowerCase();
    final parsedInt = int.tryParse(clean);
    if (parsedInt != null && parsedInt >= 0) {
      return parsedInt.clamp(0, SceneView.colorList.value.length - 1);
    }
    const colorNames = <String, int>{
      'default': 0,
      'black': 0,
      'white': 0,
      'purple': 1,
      'blue': 2,
      'teal': 3,
      'cyan': 4,
      'green': 5,
      'orange': 6,
      'yellow': 6,
      'red': 7,
      'brown': 8,
    };
    return colorNames[clean];
  }

  static HyperbolicTool? _parseTool(String raw) {
    final lower = raw.toLowerCase().replaceAll('_', '');
    for (final tool in HyperbolicTool.values) {
      if (tool.name.toLowerCase() == lower) return tool;
      if (tool.name.toLowerCase().replaceAll('_', '') == lower) return tool;
    }
    if (lower == 'movedisk' || lower == 'move' || lower == 'translate') {
      return HyperbolicTool.moveDisk;
    }
    if (lower == 'pan' || lower == 'panzoom' || lower == 'zoom') {
      return HyperbolicTool.panZoom;
    }
    if (lower == 'dist' || lower == 'distance') {
      return HyperbolicTool.measureDistance;
    }
    if (lower == 'angle') {
      return HyperbolicTool.measureAngle;
    }
    if (lower == 'sum' || lower == 'sumnumbers') {
      return HyperbolicTool.sumNumbers;
    }
    if (lower == 'freenumber' || lower == 'number') {
      return HyperbolicTool.freeNumber;
    }
    if (lower == 'reorder' || lower == 'reordernumbers') {
      return HyperbolicTool.reorderNumbers;
    }
    if (lower == 'pointonobject' || lower == 'pointoncircle') {
      return HyperbolicTool.pointOnLine;
    }
    return null;
  }

  static int _consumeSetupDirective(
    String text,
    int startPos,
    List<TutorialDirective> out,
  ) {
    final items = <SetupItem>[];
    int pos = startPos;
    final int len = text.length;

    while (pos < len) {
      while (pos < len &&
          (text[pos] == ' ' ||
              text[pos] == '\t' ||
              text[pos] == ',' ||
              text[pos] == ';')) {
        pos++;
      }
      if (pos >= len) break;

      final rem = text.substring(pos);

      // point(name="A", x=0.0, y=0.0, locked=true)
      final ptMatch = RegExp(
        r'^point\s*\(',
        caseSensitive: false,
      ).firstMatch(rem);
      if (ptMatch != null) {
        pos += ptMatch.end;
        Map<String, String> args = {};
        pos = _consumeParenBody(text, pos, (parsed) => args = parsed);
        final name = args['name'] ?? 'P';
        final x = double.tryParse(args['x'] ?? '0.0') ?? 0.0;
        final y = double.tryParse(args['y'] ?? '0.0') ?? 0.0;
        final locked = (args['locked'] ?? 'false').toLowerCase() == 'true';
        final hidden = (args['hidden'] ?? 'false').toLowerCase() == 'true';
        final visible =
            !hidden && (args['visible'] ?? 'true').toLowerCase() != 'false';
        final color = _parseColorIndex(args['color']);
        items.add(
          SetupPointItem(
            name: name,
            x: x,
            y: y,
            locked: locked,
            visible: visible,
            color: color,
          ),
        );
        continue;
      }

      // line(name="AB", p1="A", p2="B", style="segment")
      final lnMatch = RegExp(
        r'^line\s*\(',
        caseSensitive: false,
      ).firstMatch(rem);
      if (lnMatch != null) {
        pos += lnMatch.end;
        Map<String, String> args = {};
        pos = _consumeParenBody(text, pos, (parsed) => args = parsed);
        final name = args['name'] ?? 'L';
        final p1 = args['p1'] ?? 'A';
        final p2 = args['p2'] ?? 'B';
        final rawStyle = (args['style'] ?? '').toLowerCase();
        final style = rawStyle == 'segment'
            ? LineStyle.segment
            : (rawStyle == 'ray' ? LineStyle.ray : LineStyle.fullLine);
        final hidden = (args['hidden'] ?? 'false').toLowerCase() == 'true';
        final visible =
            !hidden && (args['visible'] ?? 'true').toLowerCase() != 'false';
        final color = _parseColorIndex(args['color']);
        items.add(
          SetupLineItem(
            name: name,
            p1Name: p1,
            p2Name: p2,
            style: style,
            visible: visible,
            color: color,
          ),
        );
        continue;
      }

      // circle(name="C1", center="A", point="B")
      final circMatch = RegExp(
        r'^circle\s*\(',
        caseSensitive: false,
      ).firstMatch(rem);
      if (circMatch != null) {
        pos += circMatch.end;
        Map<String, String> args = {};
        pos = _consumeParenBody(text, pos, (parsed) => args = parsed);
        final name = args['name'] ?? 'C';
        final center = args['center'] ?? 'A';
        final pt = args['point'] ?? 'B';
        final hidden = (args['hidden'] ?? 'false').toLowerCase() == 'true';
        final visible =
            !hidden && (args['visible'] ?? 'true').toLowerCase() != 'false';
        final color = _parseColorIndex(args['color']);
        items.add(
          SetupCircleItem(
            name: name,
            centerName: center,
            pointName: pt,
            visible: visible,
            color: color,
          ),
        );
        continue;
      }

      // number(name="N1", value=1.5)
      final numMatch = RegExp(
        r'^number\s*\(',
        caseSensitive: false,
      ).firstMatch(rem);
      if (numMatch != null) {
        pos += numMatch.end;
        Map<String, String> args = {};
        pos = _consumeParenBody(text, pos, (parsed) => args = parsed);
        final name = args['name'] ?? 'N';
        final val =
            double.tryParse(args['val'] ?? args['value'] ?? '1.0') ?? 1.0;
        items.add(SetupNumberItem(name: name, value: val));
        continue;
      }

      // End of setup items
      break;
    }

    if (items.isNotEmpty) {
      out.add(SetupDirective(items));
    }
    return pos;
  }

  static int _consumeOptionalParenArgs(
    String text,
    int pos,
    void Function(Map<String, String>) onParsed,
  ) {
    int p = pos;
    final int len = text.length;
    while (p < len && (text[p] == ' ' || text[p] == '\t')) {
      p++;
    }
    if (p < len && text[p] == '(') {
      return _consumeParenBody(text, p + 1, onParsed);
    }
    onParsed({});
    return pos;
  }

  static int _consumeParenBody(
    String text,
    int startInsideParen,
    void Function(Map<String, String>) onParsed,
  ) {
    int pos = startInsideParen;
    final int len = text.length;
    int depth = 1;
    final buffer = StringBuffer();

    while (pos < len && depth > 0) {
      final ch = text[pos];
      if (ch == '(') {
        depth++;
        buffer.write(ch);
      } else if (ch == ')') {
        depth--;
        if (depth > 0) buffer.write(ch);
      } else {
        buffer.write(ch);
      }
      pos++;
    }

    final inside = buffer.toString().trim();
    final args = <String, String>{};
    if (inside.isNotEmpty) {
      final parts = <String>[];
      final current = StringBuffer();
      String? quoteChar;
      for (int i = 0; i < inside.length; i++) {
        final ch = inside[i];
        if (quoteChar != null) {
          current.write(ch);
          if (ch == quoteChar) quoteChar = null;
        } else if (ch == '"' || ch == "'") {
          quoteChar = ch;
          current.write(ch);
        } else if (ch == ',') {
          parts.add(current.toString().trim());
          current.clear();
        } else {
          current.write(ch);
        }
      }
      if (current.isNotEmpty) {
        parts.add(current.toString().trim());
      }
      for (final part in parts) {
        final eqIdx = part.indexOf('=');
        if (eqIdx != -1) {
          final k = part.substring(0, eqIdx).trim().toLowerCase();
          var v = part.substring(eqIdx + 1).trim();
          if ((v.startsWith('"') && v.endsWith('"')) ||
              (v.startsWith("'") && v.endsWith("'"))) {
            v = v.substring(1, v.length - 1);
          }
          args[k] = v;
        } else {
          // Positional argument fallback: e.g. point(0.2, 0.3)
          if (!args.containsKey('x')) {
            args['x'] = part.trim();
          } else if (!args.containsKey('y')) {
            args['y'] = part.trim();
          }
        }
      }
    }

    onParsed(args);
    return pos;
  }

  /// Splits [raw] on commas that are not nested inside parentheses.
  static List<String> _splitTopLevelList(String raw) {
    final results = <String>[];
    final buf = StringBuffer();
    int depth = 0;
    for (int i = 0; i < raw.length; i++) {
      final ch = raw[i];
      if (ch == '(') {
        depth++;
        buf.write(ch);
      } else if (ch == ')') {
        if (depth > 0) depth--;
        buf.write(ch);
      } else if (ch == ',' && depth == 0) {
        final item = buf.toString().trim();
        if (item.isNotEmpty) results.add(item);
        buf.clear();
      } else {
        buf.write(ch);
      }
    }
    final last = buf.toString().trim();
    if (last.isNotEmpty) results.add(last);
    return results;
  }
}
