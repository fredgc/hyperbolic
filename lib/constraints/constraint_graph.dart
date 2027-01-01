import 'dart:math' as math;
import '../geometry.dart';
import '../geometry_engine.dart';
import '../objects/objects.dart';
import '../printer.dart';
import '../transform.dart';
import 'circle_constraints.dart';
import 'constraint.dart';
import 'free_constraints.dart';
import 'intersection_constraints.dart';
import 'line_constraints.dart';
import 'measurement_constraints.dart';

/// Bipartite constraint graph managing geometric objects, numeric parameters,
/// topological forward evaluation, and the numerical inverse solver.
class ConstraintGraph implements ConstraintLookup {
  final Map<String, SceneObject> _objects = {};
  final Map<String, Constraint> _constraints = {};

  @override
  GeometryKind geometry = GeometryKind.hyperbolic;

  // Cached topological order of constraints
  List<Constraint>? _cachedTopologicalOrder;

  ConstraintGraph();

  List<SceneObject> get objects => _objects.values.toList();
  List<Constraint> get constraints => _constraints.values.toList();

  @override
  SceneObject? getObject(String id) => _objects[id];

  @override
  PointObject? getPoint(String id) => _objects[id] as PointObject?;

  @override
  LineObject? getLine(String id) => _objects[id] as LineObject?;

  @override
  CircleObject? getCircle(String id) => _objects[id] as CircleObject?;

  @override
  NumberObject? getNumber(String id) => _objects[id] as NumberObject?;

  void addObject(SceneObject obj) {
    _objects[obj.id] = obj;
    _invalidateTopology();
  }

  void removeObject(String id) {
    _objects.remove(id);
    // Remove any constraints that have this object as input or output
    final toRemove = _constraints.values
        .where((c) => c.inputIds.contains(id) || c.outputIds.contains(id))
        .map((c) => c.id)
        .toList();
    for (final cid in toRemove) {
      removeConstraint(cid);
    }
    _invalidateTopology();
  }

  /// Reorders the [NumberObject] entries in [_objects] according to
  /// [orderedIds], preserving the positions of all non-number objects.
  void setNumberOrder(List<String> orderedIds) {
    final numberById = <String, NumberObject>{};
    for (final obj in _objects.values) {
      if (obj is NumberObject) {
        numberById[obj.id] = obj;
      }
    }
    if (numberById.length < 2) return;
    final orderedNumbers = <NumberObject>[
      for (final id in orderedIds)
        if (numberById.containsKey(id)) numberById.remove(id)!,
      ...numberById.values,
    ];
    int numIdx = 0;
    final rebuilt = <String, SceneObject>{};
    for (final entry in _objects.entries) {
      if (entry.value is NumberObject) {
        final nextNum = orderedNumbers[numIdx++];
        rebuilt[nextNum.id] = nextNum;
      } else {
        rebuilt[entry.key] = entry.value;
      }
    }
    _objects
      ..clear()
      ..addAll(rebuilt);
  }

  void addConstraint(Constraint constraint) {
    _constraints[constraint.id] = constraint;
    for (final outId in constraint.outputIds) {
      final obj = _objects[outId];
      if (obj != null) {
        obj.constraintId = constraint.id;
      }
    }
    _invalidateTopology();
  }

  void removeConstraint(String id) {
    final constraint = _constraints.remove(id);
    if (constraint != null) {
      for (final outId in constraint.outputIds) {
        final obj = _objects[outId];
        if (obj != null && obj.constraintId == id) {
          obj.constraintId = null;
        }
      }
    }
    _invalidateTopology();
  }

  void clear() {
    _objects.clear();
    _constraints.clear();
    _invalidateTopology();
  }

  void _invalidateTopology() {
    _cachedTopologicalOrder = null;
  }

  /// Computes a topological ordering of all constraints in the DAG.
  List<Constraint> getTopologicalOrder() {
    if (_cachedTopologicalOrder != null) {
      return _cachedTopologicalOrder!;
    }

    // In-degree for each constraint:
    // A constraint C depends on constraint C_dep if an input of C is an output of C_dep.
    final Map<String, int> inDegree = {};
    final Map<String, List<String>> dependents = {};

    for (final c in _constraints.values) {
      inDegree[c.id] = 0;
      dependents[c.id] = [];
    }

    for (final c in _constraints.values) {
      for (final inId in c.inputIds) {
        final parentObj = _objects[inId];
        if (parentObj != null && parentObj.constraintId != null) {
          final parentCid = parentObj.constraintId!;
          if (_constraints.containsKey(parentCid) && parentCid != c.id) {
            inDegree[c.id] = (inDegree[c.id] ?? 0) + 1;
            dependents[parentCid]?.add(c.id);
          }
        }
      }
    }

    final queue = <String>[];
    for (final entry in inDegree.entries) {
      if (entry.value == 0) {
        queue.add(entry.key);
      }
    }

    final result = <Constraint>[];
    while (queue.isNotEmpty) {
      final cid = queue.removeAt(0);
      final c = _constraints[cid];
      if (c != null) {
        result.add(c);
      }

      for (final depCid in dependents[cid] ?? []) {
        inDegree[depCid] = (inDegree[depCid] ?? 1) - 1;
        if (inDegree[depCid] == 0) {
          queue.add(depCid);
        }
      }
    }

    // Fallback if cycles exist: append any missing constraints
    if (result.length < _constraints.length) {
      for (final c in _constraints.values) {
        if (!result.contains(c)) {
          result.add(c);
        }
      }
    }

    _cachedTopologicalOrder = result;
    return result;
  }

  /// Forward-evaluates all constraints in topological order.
  void evaluateAll() {
    final order = getTopologicalOrder();
    for (final c in order) {
      c.evaluate(this);
    }
  }

  /// Identifies all unlocked ancestor parameter objects that can be adjusted
  /// to move [targetObjectId].
  List<SceneObject> getUnlockedAncestorParams(String targetObjectId) {
    return getUnlockedAncestorParamsForObjects([targetObjectId]);
  }

  /// Identifies all unlocked ancestor parameter objects for [targetObjectIds],
  /// excluding any object IDs in [excludedIds].
  ///
  /// Seed objects in [targetObjectIds] are traversed into their generating
  /// constraints even if the seed object itself is marked `locked`, so callers
  /// can find unlocked ancestors capable of restoring a locked descendant.
  List<SceneObject> getUnlockedAncestorParamsForObjects(
    Iterable<String> targetObjectIds, {
    Set<String> excludedIds = const {},
  }) {
    final ancestors = <String>{};
    final visited = <String>{};
    final seedIds = targetObjectIds.toSet();

    void visit(String objId) {
      if (visited.contains(objId)) return;
      visited.add(objId);

      if (excludedIds.contains(objId)) return;

      final obj = _objects[objId];
      if (obj == null) return;

      if (obj.locked && !seedIds.contains(objId)) return;

      final cid = obj.constraintId;
      if (cid == null) {
        if (!obj.locked) {
          ancestors.add(objId);
        }
        return;
      }

      final c = _constraints[cid];
      if (c == null || c is FreePointConstraint) {
        if (!obj.locked) {
          ancestors.add(objId);
        }
        return;
      }

      for (final inId in c.inputIds) {
        visit(inId);
      }
    }

    for (final id in seedIds) {
      visit(id);
    }
    return ancestors.map((id) => _objects[id]!).toList();
  }

  List<_ResidualTarget> _captureLockedTargets() {
    final targets = <_ResidualTarget>[];
    for (final obj in _objects.values) {
      if (!obj.locked) continue;
      final cid = obj.constraintId;
      if (cid == null) continue;
      final c = _constraints[cid];
      if (c == null || c is FreePointConstraint) continue;

      if (obj is PointObject) {
        targets.add(_PointResidualTarget(obj, obj.point));
      } else if (obj is NumberObject) {
        targets.add(_NumberResidualTarget(obj, obj.value));
      } else if (obj is CircleObject && obj.circle != null) {
        targets.add(
          _CircleResidualTarget(
            obj,
            obj.circle!.hyperbolicCenter,
            obj.circle!.hyperbolicRadius,
          ),
        );
      } else if (obj is LineObject && obj.p1 != null && obj.p2 != null) {
        targets.add(_LineResidualTarget(obj, obj.p1!, obj.p2!));
      }
    }
    return targets;
  }

  List<IntersectionConstraint> _captureValidIntersections() {
    return _constraints.values
        .whereType<IntersectionConstraint>()
        .where((c) => c.computeIntersections(this).isNotEmpty)
        .toList();
  }

  bool _allIntersectionsValid(List<IntersectionConstraint> intersections) {
    for (final c in intersections) {
      if (c.computeIntersections(this).isEmpty) {
        return false;
      }
    }
    return true;
  }

  double _maxTargetError(List<_ResidualTarget> targets) {
    double maxErr = 0.0;
    for (final t in targets) {
      final err = t.maxAbsError();
      if (err > maxErr) maxErr = err;
    }
    return maxErr;
  }

  /// Numerical inverse solver: smoothly drags [pointObjectId] toward [targetPos]
  /// by taking damped least-squares (Jacobian) steps on unlocked ancestor
  /// parameters, while keeping locked descendants fixed and preserving active
  /// intersections.
  bool dragPoint(
    String pointObjectId,
    HyperbolicPoint targetPos, {
    SpherePoint? sphereTarget,
    int maxIterations = 12,
    double tolerance = 1e-4,
    double damping = 1e-3,
  }) {
    final targetPtObj = getPoint(pointObjectId);
    if (targetPtObj == null || targetPtObj.locked) return false;

    final sw = Stopwatch()..start();
    evaluateAll();
    final snapshot = _GraphSnapshot.capture(this);
    final initialPos = targetPtObj.point;
    final lockedTargets = _captureLockedTargets();
    final validIntersections = _captureValidIntersections();
    final double lockTol = tolerance;

    final safeTarget =
        (geometry != GeometryKind.hyperbolic || targetPos.isInsideDisk)
        ? targetPos
        : HyperbolicPoint.nearBoundary(
            targetPos.normalized().x,
            targetPos.normalized().y,
            1e-12,
          );

    final cid = targetPtObj.constraintId;
    final c = cid != null ? _constraints[cid] : null;
    final bool isFreePoint = cid == null || c is FreePointConstraint;

    Log.solver.log(
      () =>
          'dragPoint($pointObjectId) ${zzz(initialPos)} -> ${zzz(safeTarget)}, '
          'free=$isFreePoint, locks=${lockedTargets.length}, '
          'intersections=${validIntersections.length}',
    );

    if (isFreePoint) {
      bool tryMoveFreePoint(HyperbolicPoint candidate) {
        snapshot.restore(this);
        final clampedCandidate =
            (geometry != GeometryKind.hyperbolic || candidate.isInsideDisk)
            ? candidate
            : HyperbolicPoint.nearBoundary(
                candidate.normalized().x,
                candidate.normalized().y,
                1e-12,
              );
        if (geometry == GeometryKind.spherical && sphereTarget != null) {
          targetPtObj.setSpherePoint(sphereTarget);
        } else {
          targetPtObj.point = clampedCandidate;
          if (geometry == GeometryKind.spherical) {
            targetPtObj.setSpherePoint(
              SphericalGeometry.fromDiskCoords(
                clampedCandidate.x,
                clampedCandidate.y,
              ),
            );
          }
        }
        evaluateAll();

        final driftedLocks = lockedTargets
            .where((t) => t.maxAbsError() > lockTol)
            .toList();
        if (driftedLocks.isNotEmpty) {
          // Exact closed-form preservation for a single locked spherical
          // distance between the dragged point and another free point.
          if (geometry == GeometryKind.spherical && driftedLocks.length == 1) {
            final lockTarget = driftedLocks.first;
            final lockObj = getObject(lockTarget.objectId);
            if (lockObj is NumberObject && lockObj.constraintId != null) {
              final lc = _constraints[lockObj.constraintId!];
              if (lc is DistanceMeasurementConstraint &&
                  (lc.p1Id == pointObjectId || lc.p2Id == pointObjectId)) {
                final otherId = lc.p1Id == pointObjectId ? lc.p2Id : lc.p1Id;
                final otherPt = getPoint(otherId);
                final otherFree =
                    otherPt != null &&
                    !otherPt.locked &&
                    (otherPt.constraintId == null ||
                        _constraints[otherPt.constraintId!]
                            is FreePointConstraint);
                if (otherFree) {
                  final sA = targetPtObj.effectiveSpherePoint;
                  final sB = otherPt.effectiveSpherePoint;
                  final normal =
                      sA.greatCircleNormal(sB) ??
                      sA.greatCircleNormal(
                        sA.x.abs() < 0.9
                            ? const SpherePoint(1, 0, 0)
                            : const SpherePoint(0, 1, 0),
                      )!;
                  final tangent = SpherePoint.normalized(
                    normal.cross(sA).x,
                    normal.cross(sA).y,
                    normal.cross(sA).z,
                  );
                  final dist = (lockTarget as _NumberResidualTarget).target
                      .clamp(0.0, math.pi);
                  final c = math.cos(dist);
                  final s = math.sin(dist);
                  otherPt.setSpherePoint(
                    SpherePoint.normalized(
                      sA.x * c + tangent.x * s,
                      sA.y * c + tangent.y * s,
                      sA.z * c + tangent.z * s,
                    ),
                  );
                  evaluateAll();
                  return _maxTargetError(lockedTargets) <= lockTol &&
                      _allIntersectionsValid(validIntersections);
                }
              }
            }
          }
          final otherParams = getUnlockedAncestorParamsForObjects(
            driftedLocks.map((t) => t.objectId),
            excludedIds: {pointObjectId},
          );
          if (otherParams.isEmpty) {
            return false;
          }
          _solveResiduals(
            targets: lockedTargets,
            params: otherParams,
            maxIterations: maxIterations,
            tolerance: tolerance * 0.25,
            damping: damping,
          );
        }

        return _maxTargetError(lockedTargets) <= lockTol &&
            _allIntersectionsValid(validIntersections);
      }

      if (tryMoveFreePoint(safeTarget)) {
        Log.solver.log(
          () =>
              'dragPoint($pointObjectId) free direct ok in ${sw.elapsedMilliseconds}ms',
        );
        return true;
      }

      // If no other unlocked ancestors could absorb the lock, try projecting
      // the dragged point itself onto the lock manifold (e.g. moving p1 along
      // a circle of locked distance around a locked p2).
      if (lockedTargets.isNotEmpty) {
        Log.solver.log(
          'dragPoint($pointObjectId) trying lock-manifold projection',
        );
        snapshot.restore(this);
        targetPtObj.point = safeTarget;
        evaluateAll();
        final driftedLocks = lockedTargets
            .where((t) => t.maxAbsError() > lockTol)
            .toList();
        final allParams = getUnlockedAncestorParamsForObjects(
          driftedLocks.map((t) => t.objectId),
        );
        if (allParams.isNotEmpty) {
          _solveResiduals(
            targets: lockedTargets,
            params: allParams,
            maxIterations: maxIterations,
            tolerance: tolerance * 0.25,
            damping: damping,
          );
          if (_maxTargetError(lockedTargets) <= lockTol &&
              _allIntersectionsValid(validIntersections)) {
            final movedDist = (targetPtObj.point - initialPos).magnitude;
            if (movedDist > lockTol * 5.0) {
              Log.solver.log(
                () =>
                    'dragPoint($pointObjectId) manifold projection ok in '
                    '${sw.elapsedMilliseconds}ms -> ${zzz(targetPtObj.point)}',
              );
              return true;
            }
          }
        }
      }

      // Binary-search along the segment from initialPos toward safeTarget so
      // the point moves toward what the user requested up to the lock/tangency
      // boundary.
      Log.solver.log(
        'dragPoint($pointObjectId) free starting 12-step binary search',
      );
      double low = 0.0;
      double high = 1.0;
      double bestAlpha = 0.0;
      for (int step = 0; step < 12; step++) {
        final mid = 0.5 * (low + high);
        final candidate = initialPos + (safeTarget - initialPos).scale(mid);
        if (tryMoveFreePoint(candidate)) {
          bestAlpha = mid;
          low = mid;
        } else {
          high = mid;
        }
      }

      if (bestAlpha > 1e-3) {
        final bestCandidate =
            initialPos + (safeTarget - initialPos).scale(bestAlpha);
        if (tryMoveFreePoint(bestCandidate) &&
            (targetPtObj.point - initialPos).magnitude > lockTol * 5.0) {
          Log.solver.log(
            () =>
                'dragPoint($pointObjectId) free binary search ok '
                'alpha=${zzz(bestAlpha)} in ${sw.elapsedMilliseconds}ms',
          );
          return true;
        }
      }

      snapshot.restore(this);
      evaluateAll();
      Log.solver.log(
        () =>
            'dragPoint($pointObjectId) free FAILED (restored) '
            'bestAlpha=${zzz(bestAlpha)} in ${sw.elapsedMilliseconds}ms',
      );
      return false;
    }

    // Point constrained onto a circle: slide directly along the circle by
    // updating its angle parameter without moving the circle's center/radius.
    if (c is PointOnCircleConstraint) {
      final circleObj = getCircle(c.circleId);
      final angleNum = getNumber(c.angleNumberId);
      if (circleObj != null &&
          circleObj.circle != null &&
          angleNum != null &&
          !angleNum.locked) {
        final center = circleObj.circle!.hyperbolicCenter;
        double? rawAngle;
        if (geometry == GeometryKind.euclidean) {
          final dx = safeTarget.x - center.x;
          final dy = safeTarget.y - center.y;
          if (dx * dx + dy * dy > 1e-18) {
            rawAngle = math.atan2(dy, dx);
          }
        } else if (geometry == GeometryKind.spherical) {
          final sc = SphericalGeometry.fromDiskCoords(center.x, center.y);
          final sp =
              sphereTarget ??
              SphericalGeometry.fromDiskCoords(safeTarget.x, safeTarget.y);
          final ref = sc.z.abs() < 0.9
              ? const SpherePoint(0, 0, 1)
              : const SpherePoint(1, 0, 0);
          final d = ref.dot(sc);
          final e1 = SpherePoint.normalized(
            ref.x - d * sc.x,
            ref.y - d * sc.y,
            ref.z - d * sc.z,
          );
          final e2 = sc.cross(e1);
          final pd = sp.dot(sc);
          final tan = SpherePoint(
            sp.x - pd * sc.x,
            sp.y - pd * sc.y,
            sp.z - pd * sc.z,
          );
          if (tan.norm > 1e-12) {
            rawAngle = math.atan2(tan.dot(e2), tan.dot(e1));
          }
        } else {
          final mobius = MobiusTransform.translationOnly(center);
          final w = mobius.apply(safeTarget);
          if (w.magnitudeSquared > 1e-18) {
            rawAngle = math.atan2(w.y, w.x);
          }
        }
        if (rawAngle != null) {
          final targetAngle = rawAngle.clamp(angleNum.min, angleNum.max);
          angleNum.value = targetAngle;
          evaluateAll();
          if (_maxTargetError(lockedTargets) <= lockTol &&
              _allIntersectionsValid(validIntersections)) {
            Log.solver.log(
              () =>
                  'dragPoint($pointObjectId) pointOnCircle direct ok in '
                  '${sw.elapsedMilliseconds}ms',
            );
            return true;
          }
          snapshot.restore(this);
          evaluateAll();
        }
      }
    }

    // Constrained point: for PointOnLineConstraint, prefer sliding along the
    // line using only its own parameter before moving parent endpoints.
    List<SceneObject> params;
    if (c is PointOnLineConstraint) {
      final paramNum = getNumber(c.paramNumberId);
      params = (paramNum != null && !paramNum.locked)
          ? <SceneObject>[paramNum]
          : getUnlockedAncestorParamsForObjects([pointObjectId]);
    } else {
      params = getUnlockedAncestorParamsForObjects([pointObjectId]);
    }
    if (params.isEmpty) {
      Log.solver.log(
        'dragPoint($pointObjectId) constrained: no unlocked ancestor params',
      );
      return false;
    }

    bool tryMoveConstrainedPoint(HyperbolicPoint candidate) {
      snapshot.restore(this);
      final clampedCandidate =
          (geometry != GeometryKind.hyperbolic || candidate.isInsideDisk)
          ? candidate
          : HyperbolicPoint.nearBoundary(
              candidate.normalized().x,
              candidate.normalized().y,
              1e-12,
            );

      final solveTargets = <_ResidualTarget>[
        _PointResidualTarget(targetPtObj, clampedCandidate),
        ...lockedTargets.map((t) => t.withWeight(4.0)),
      ];
      final solveParams = <SceneObject>{
        ...params,
        ...getUnlockedAncestorParamsForObjects(
          lockedTargets.map((t) => t.objectId),
        ),
      }.toList();

      _solveResiduals(
        targets: solveTargets,
        params: solveParams,
        maxIterations: maxIterations,
        tolerance: tolerance,
        damping: damping,
      );

      // If any locked target still exceeds tolerance, polish locked targets.
      if (_maxTargetError(lockedTargets) > lockTol) {
        _solveResiduals(
          targets: lockedTargets,
          params: solveParams,
          maxIterations: maxIterations,
          tolerance: tolerance,
          damping: damping,
        );
      }

      return _maxTargetError(lockedTargets) <= lockTol &&
          _allIntersectionsValid(validIntersections);
    }

    if (tryMoveConstrainedPoint(safeTarget)) {
      final moved =
          (targetPtObj.point - initialPos).magnitude > 1e-5 ||
          (safeTarget - initialPos).magnitude <= 1e-5;
      Log.solver.log(
        () =>
            'dragPoint($pointObjectId) constrained direct ok=$moved in '
            '${sw.elapsedMilliseconds}ms -> ${zzz(targetPtObj.point)}',
      );
      return moved;
    }

    Log.solver.log(
      'dragPoint($pointObjectId) constrained starting 12-step binary search',
    );
    double low = 0.0;
    double high = 1.0;
    double bestAlpha = 0.0;
    for (int step = 0; step < 12; step++) {
      final mid = 0.5 * (low + high);
      final candidate = initialPos + (safeTarget - initialPos).scale(mid);
      if (tryMoveConstrainedPoint(candidate)) {
        bestAlpha = mid;
        low = mid;
      } else {
        high = mid;
      }
    }

    if (bestAlpha > 1e-4) {
      final bestCandidate =
          initialPos + (safeTarget - initialPos).scale(bestAlpha);
      tryMoveConstrainedPoint(bestCandidate);
      Log.solver.log(
        () =>
            'dragPoint($pointObjectId) constrained binary search ok '
            'alpha=${zzz(bestAlpha)} in ${sw.elapsedMilliseconds}ms',
      );
      return true;
    }

    snapshot.restore(this);
    evaluateAll();
    Log.solver.log(
      () =>
          'dragPoint($pointObjectId) constrained FAILED (restored) '
          'bestAlpha=${zzz(bestAlpha)} in ${sw.elapsedMilliseconds}ms',
    );
    return false;
  }

  /// Tracks the most recent number object explicitly edited via
  /// [setNumberValue] so macro recording can record constrained-number slider
  /// edits without emitting spurious edits for passive measurement updates.
  String? lastEditedNumberId;

  /// Sets or solves [numberObjectId] toward [targetValue] while respecting
  /// locked descendants and active intersections.
  bool setNumberValue(
    String numberObjectId,
    double targetValue, {
    int maxIterations = 12,
    double tolerance = 1e-4,
    double damping = 1e-3,
  }) {
    final numObj = getNumber(numberObjectId);
    if (numObj == null || numObj.locked) return false;

    final sw = Stopwatch()..start();
    evaluateAll();
    final snapshot = _GraphSnapshot.capture(this);
    final double initialVal = numObj.value;
    final double safeTarget = targetValue.clamp(numObj.min, numObj.max);
    final lockedTargets = _captureLockedTargets();
    final validIntersections = _captureValidIntersections();
    final double lockTol = tolerance;

    final cid = numObj.constraintId;
    final c = cid != null ? _constraints[cid] : null;
    final bool isFreeNumber = cid == null || c == null;

    Log.solver.log(
      () =>
          'setNumberValue($numberObjectId) ${zzz(initialVal)} -> '
          '${zzz(safeTarget)}, free=$isFreeNumber, locks=${lockedTargets.length}',
    );

    if (isFreeNumber) {
      bool trySetFreeNumber(double candidate) {
        snapshot.restore(this);
        numObj.value = candidate.clamp(numObj.min, numObj.max);
        evaluateAll();

        final driftedLocks = lockedTargets
            .where((t) => t.maxAbsError() > lockTol)
            .toList();
        if (driftedLocks.isNotEmpty) {
          final otherParams = getUnlockedAncestorParamsForObjects(
            driftedLocks.map((t) => t.objectId),
            excludedIds: {numberObjectId},
          );
          if (otherParams.isEmpty) {
            return false;
          }
          _solveResiduals(
            targets: lockedTargets,
            params: otherParams,
            maxIterations: maxIterations,
            tolerance: tolerance * 0.25,
            damping: damping,
          );
        }

        return _maxTargetError(lockedTargets) <= lockTol &&
            _allIntersectionsValid(validIntersections);
      }

      if (trySetFreeNumber(safeTarget)) {
        lastEditedNumberId = numberObjectId;
        return true;
      }

      double low = 0.0;
      double high = 1.0;
      double bestAlpha = 0.0;
      for (int step = 0; step < 12; step++) {
        final mid = 0.5 * (low + high);
        final candidate = initialVal + (safeTarget - initialVal) * mid;
        if (trySetFreeNumber(candidate)) {
          bestAlpha = mid;
          low = mid;
        } else {
          high = mid;
        }
      }

      if (bestAlpha > 1e-3) {
        final bestCandidate =
            initialVal + (safeTarget - initialVal) * bestAlpha;
        if (trySetFreeNumber(bestCandidate) &&
            (numObj.value - initialVal).abs() > lockTol * 5.0) {
          return true;
        }
      }

      snapshot.restore(this);
      evaluateAll();
      Log.solver.log(
        () =>
            'setNumberValue($numberObjectId) free FAILED (restored) '
            'bestAlpha=${zzz(bestAlpha)} in ${sw.elapsedMilliseconds}ms',
      );
      return false;
    }

    // Closed-form spherical distance solve: avoids stereographic step bias
    // and antipodal overshoot near d = pi (where gradient vanishes).
    if (geometry == GeometryKind.spherical &&
        c is DistanceMeasurementConstraint &&
        lockedTargets.isEmpty) {
      final p1Obj = getPoint(c.p1Id);
      final p2Obj = getPoint(c.p2Id);
      final p1Free =
          p1Obj != null &&
          !p1Obj.locked &&
          (p1Obj.constraintId == null ||
              _constraints[p1Obj.constraintId!] is FreePointConstraint);
      final p2Free =
          p2Obj != null &&
          !p2Obj.locked &&
          (p2Obj.constraintId == null ||
              _constraints[p2Obj.constraintId!] is FreePointConstraint);
      if (p1Obj != null && p2Obj != null && (p1Free || p2Free)) {
        final targetDist = safeTarget.clamp(0.0, math.pi);
        var s1 = p1Obj.effectiveSpherePoint;
        var s2 = p2Obj.effectiveSpherePoint;

        // Pick great-circle tangent direction from s1 toward s2.
        final normal =
            s1.greatCircleNormal(s2) ??
            s1.greatCircleNormal(
              s1.x.abs() < 0.9
                  ? const SpherePoint(1, 0, 0)
                  : const SpherePoint(0, 1, 0),
            )!;
        final t1 = SpherePoint.normalized(
          normal.cross(s1).x,
          normal.cross(s1).y,
          normal.cross(s1).z,
        );

        SpherePoint moveAlong(SpherePoint origin, SpherePoint dir, double d) {
          final cosD = math.cos(d);
          final sinD = math.sin(d);
          return SpherePoint.normalized(
            origin.x * cosD + dir.x * sinD,
            origin.y * cosD + dir.y * sinD,
            origin.z * cosD + dir.z * sinD,
          );
        }

        final curDist = s1.arcLength(s2);
        if (p1Free && p2Free) {
          final mid = moveAlong(s1, t1, curDist / 2.0);
          final tMid = SpherePoint.normalized(
            normal.cross(mid).x,
            normal.cross(mid).y,
            normal.cross(mid).z,
          );
          final newS1 = moveAlong(mid, tMid, -targetDist / 2.0);
          final newS2 = moveAlong(mid, tMid, targetDist / 2.0);
          p1Obj.setSpherePoint(newS1);
          p2Obj.setSpherePoint(newS2);
        } else if (p2Free) {
          final newS2 = moveAlong(s1, t1, targetDist);
          p2Obj.setSpherePoint(newS2);
        } else {
          final newS1 = moveAlong(s2, t1, -targetDist);
          p1Obj.setSpherePoint(newS1);
        }
        evaluateAll();
        if (_allIntersectionsValid(validIntersections)) {
          lastEditedNumberId = numberObjectId;
          return true;
        }
        snapshot.restore(this);
        evaluateAll();
      }
    }

    // Constrained number (measurement): solve via unlocked ancestors
    final params = getUnlockedAncestorParamsForObjects([numberObjectId]);
    if (params.isEmpty) return false;

    bool trySolveConstrainedNumber(double candidate) {
      snapshot.restore(this);
      final solveTargets = <_ResidualTarget>[
        _NumberResidualTarget(numObj, candidate),
        ...lockedTargets.map((t) => t.withWeight(4.0)),
      ];
      final solveParams = <SceneObject>{
        ...params,
        ...getUnlockedAncestorParamsForObjects(
          lockedTargets.map((t) => t.objectId),
        ),
      }.toList();

      _solveResiduals(
        targets: solveTargets,
        params: solveParams,
        maxIterations: maxIterations,
        tolerance: tolerance,
        damping: damping,
      );

      if (_maxTargetError(lockedTargets) > lockTol) {
        _solveResiduals(
          targets: lockedTargets,
          params: solveParams,
          maxIterations: maxIterations,
          tolerance: tolerance,
          damping: damping,
        );
      }

      return _maxTargetError(lockedTargets) <= lockTol &&
          _allIntersectionsValid(validIntersections);
    }

    if (trySolveConstrainedNumber(safeTarget)) {
      lastEditedNumberId = numberObjectId;
      return (numObj.value - initialVal).abs() > 1e-5 ||
          (safeTarget - initialVal).abs() <= 1e-5;
    }

    double low = 0.0;
    double high = 1.0;
    double bestAlpha = 0.0;
    for (int step = 0; step < 12; step++) {
      final mid = 0.5 * (low + high);
      final candidate = initialVal + (safeTarget - initialVal) * mid;
      if (trySolveConstrainedNumber(candidate)) {
        bestAlpha = mid;
        low = mid;
      } else {
        high = mid;
      }
    }

    if (bestAlpha > 1e-4) {
      final bestCandidate = initialVal + (safeTarget - initialVal) * bestAlpha;
      trySolveConstrainedNumber(bestCandidate);
      lastEditedNumberId = numberObjectId;
      return true;
    }

    snapshot.restore(this);
    evaluateAll();
    Log.solver.log(
      () =>
          'setNumberValue($numberObjectId) constrained FAILED (restored) '
          'bestAlpha=${zzz(bestAlpha)} in ${sw.elapsedMilliseconds}ms',
    );
    return false;
  }

  /// General M x N Levenberg-Marquardt solver over [params] to drive [targets]
  /// residuals to zero.
  void _solveResiduals({
    required List<_ResidualTarget> targets,
    required List<SceneObject> params,
    required int maxIterations,
    required double tolerance,
    required double damping,
  }) {
    if (targets.isEmpty || params.isEmpty) return;

    final paramDescriptors = <_ParamRef>[];
    for (final p in params) {
      if (p is PointObject) {
        if (geometry == GeometryKind.hyperbolic &&
            (p.point.isNearBoundary || p.point.magnitude > 0.5)) {
          paramDescriptors.add(_ParamRef(p, _ParamType.pointAngle));
          paramDescriptors.add(_ParamRef(p, _ParamType.pointLogDeficit));
        } else {
          paramDescriptors.add(_ParamRef(p, _ParamType.pointX));
          paramDescriptors.add(_ParamRef(p, _ParamType.pointY));
        }
      } else if (p is NumberObject) {
        paramDescriptors.add(_ParamRef(p, _ParamType.numberValue));
      }
    }
    if (paramDescriptors.isEmpty) return;

    const double delta = 1e-5;
    final int n = paramDescriptors.length;
    int finalIter = 0;
    double finalErrorSq = 0.0;
    bool converged = false;

    for (int iter = 0; iter < maxIterations; iter++) {
      finalIter = iter;
      evaluateAll();

      // Upgrade any point that has moved near the boundary from Cartesian
      // (x, y) to (theta, ln d) so Jacobian steps stay well-conditioned.
      for (int j = 0; j + 1 < n; j++) {
        final ref = paramDescriptors[j];
        if (ref.type == _ParamType.pointX &&
            paramDescriptors[j + 1].type == _ParamType.pointY &&
            identical(ref.object, paramDescriptors[j + 1].object)) {
          final ptObj = ref.object as PointObject;
          if (geometry == GeometryKind.hyperbolic &&
              (ptObj.point.isNearBoundary || ptObj.point.magnitude > 0.5)) {
            paramDescriptors[j] = _ParamRef(ptObj, _ParamType.pointAngle);
            paramDescriptors[j + 1] = _ParamRef(
              ptObj,
              _ParamType.pointLogDeficit,
            );
          }
        }
      }

      final residuals = <double>[];
      for (final t in targets) {
        t.appendResiduals(residuals);
      }
      final int m = residuals.length;
      if (m == 0) {
        converged = true;
        break;
      }

      double errorSq = 0.0;
      for (int i = 0; i < m; i++) {
        errorSq += residuals[i] * residuals[i];
      }
      finalErrorSq = errorSq;
      if (errorSq.isNaN || errorSq.isInfinite) {
        Log.errors.log(
          'RED: _solveResiduals non-finite errorSq=$errorSq at iter=$iter',
        );
        break;
      }
      if (errorSq < tolerance * tolerance) {
        converged = true;
        break;
      }

      // Compute M x N Jacobian matrix J (stored column-major: jCols[j][i])
      final jCols = List<List<double>>.generate(
        n,
        (_) => List<double>.filled(m, 0.0),
      );

      for (int j = 0; j < n; j++) {
        final ref = paramDescriptors[j];
        final double refDelta = ref.type == _ParamType.pointAngle
            ? delta *
                  (ref.object as PointObject).point.effectiveDeficit.clamp(
                    1e-6,
                    1.0,
                  )
            : delta;
        final originalVal = ref.get();
        ref.set(originalVal + refDelta);
        evaluateAll();

        final pertResiduals = <double>[];
        for (final t in targets) {
          t.appendResiduals(pertResiduals);
        }

        for (int i = 0; i < m; i++) {
          jCols[j][i] = (residuals[i] - pertResiduals[i]) / refDelta;
        }

        ref.set(originalVal);
      }

      evaluateAll();

      // Form N x N damped normal equations: (J^T J + lambda I_N) step = J^T e
      final aMat = List<List<double>>.generate(
        n,
        (r) => List<double>.filled(n, 0.0),
      );
      final rhs = List<double>.filled(n, 0.0);

      for (int r = 0; r < n; r++) {
        aMat[r][r] = damping;
        final colR = jCols[r];
        double bVal = 0.0;
        for (int i = 0; i < m; i++) {
          bVal += colR[i] * residuals[i];
        }
        rhs[r] = bVal;

        for (int c = r; c < n; c++) {
          final colC = jCols[c];
          double sum = 0.0;
          for (int i = 0; i < m; i++) {
            sum += colR[i] * colC[i];
          }
          aMat[r][c] += sum;
          if (c != r) {
            aMat[c][r] += sum;
          }
        }
      }

      final step = _solveLinearSystem(aMat, rhs);
      if (step == null) {
        Log.solver.log(
          () => '_solveResiduals singular system at iter=$iter (n=$n)',
        );
        break;
      }

      double scale = 1.0;
      for (int j = 0; j < n; j++) {
        final double limit =
            paramDescriptors[j].type == _ParamType.pointLogDeficit ? 4.0 : 0.25;
        final double absStep = step[j].abs();
        if (absStep * scale > limit) {
          scale = limit / absStep;
        }
      }

      for (int j = 0; j < n; j++) {
        final ref = paramDescriptors[j];
        ref.set(ref.get() + step[j] * scale);
      }

      for (final p in params) {
        if (p is PointObject) {
          if (geometry == GeometryKind.hyperbolic && !p.point.isInsideDisk) {
            final unit = p.point.normalized();
            p.point = HyperbolicPoint.nearBoundary(unit.x, unit.y, 1e-12);
          }
        } else if (p is NumberObject) {
          p.value = p.value.clamp(p.min, p.max);
        }
      }
    }

    evaluateAll();
    Log.solver.log(
      () =>
          '_solveResiduals done: converged=$converged, iter=$finalIter/$maxIterations, '
          'errSq=${zzz(finalErrorSq)}, targets=${targets.length}, params=$n',
    );
  }

  List<double>? _solveLinearSystem(List<List<double>> a, List<double> b) {
    final int n = b.length;
    for (int k = 0; k < n; k++) {
      int pivot = k;
      double maxVal = a[k][k].abs();
      for (int i = k + 1; i < n; i++) {
        final v = a[i][k].abs();
        if (v > maxVal) {
          maxVal = v;
          pivot = i;
        }
      }
      if (maxVal.isNaN || maxVal < 1e-15) return null;

      if (pivot != k) {
        final tmpRow = a[k];
        a[k] = a[pivot];
        a[pivot] = tmpRow;
        final tmpB = b[k];
        b[k] = b[pivot];
        b[pivot] = tmpB;
      }

      final pivotVal = a[k][k];
      for (int i = k + 1; i < n; i++) {
        final factor = a[i][k] / pivotVal;
        b[i] -= factor * b[k];
        for (int j = k; j < n; j++) {
          a[i][j] -= factor * a[k][j];
        }
      }
    }

    final x = List<double>.filled(n, 0.0);
    for (int i = n - 1; i >= 0; i--) {
      double sum = b[i];
      for (int j = i + 1; j < n; j++) {
        sum -= a[i][j] * x[j];
      }
      x[i] = sum / a[i][i];
    }
    return x;
  }

  Map<String, dynamic> toJson() => {
    'objects': _objects.values.map((o) => o.toJson()).toList(),
    'constraints': _constraints.values.map((c) => c.toJson()).toList(),
  };

  factory ConstraintGraph.fromJson(Map<String, dynamic> json) {
    final graph = ConstraintGraph();

    if (json.containsKey('objects')) {
      final list = json['objects'] as List<dynamic>;
      for (final item in list) {
        final obj = parseSceneObject(item as Map<String, dynamic>);
        graph.addObject(obj);
      }
    }

    if (json.containsKey('constraints')) {
      final list = json['constraints'] as List<dynamic>;
      for (final item in list) {
        final cMap = item as Map<String, dynamic>;
        final c = parseConstraint(cMap);
        if (c != null) {
          graph.addConstraint(c);
        }
      }
    }

    graph.evaluateAll();
    return graph;
  }
}

enum _ParamType { pointX, pointY, pointAngle, pointLogDeficit, numberValue }

class _ParamRef {
  final SceneObject object;
  final _ParamType type;

  _ParamRef(this.object, this.type);

  double get() {
    switch (type) {
      case _ParamType.pointX:
        return (object as PointObject).point.x;
      case _ParamType.pointY:
        return (object as PointObject).point.y;
      case _ParamType.pointAngle:
        final (ux, uy) = (object as PointObject).point.unitDirection;
        return math.atan2(uy, ux);
      case _ParamType.pointLogDeficit:
        final d = (object as PointObject).point.effectiveDeficit;
        return math.log(d.clamp(1e-300, 1.0));
      case _ParamType.numberValue:
        return (object as NumberObject).value;
    }
  }

  void set(double val) {
    switch (type) {
      case _ParamType.pointX:
        final ptObj = object as PointObject;
        ptObj.point = HyperbolicPoint(val, ptObj.point.y);
        ptObj.spherePoint = null;
        break;
      case _ParamType.pointY:
        final ptObj = object as PointObject;
        ptObj.point = HyperbolicPoint(ptObj.point.x, val);
        ptObj.spherePoint = null;
        break;
      case _ParamType.pointAngle:
        final ptObj = object as PointObject;
        final d = ptObj.point.effectiveDeficit;
        ptObj.point = HyperbolicPoint.nearBoundary(
          math.cos(val),
          math.sin(val),
          d,
        );
        ptObj.spherePoint = null;
        break;
      case _ParamType.pointLogDeficit:
        final ptObj = object as PointObject;
        final (ux, uy) = ptObj.point.unitDirection;
        final d = math.exp(val.clamp(-690.0, -1e-6));
        ptObj.point = HyperbolicPoint.nearBoundary(ux, uy, d);
        ptObj.spherePoint = null;
        break;
      case _ParamType.numberValue:
        (object as NumberObject).value = val;
        break;
    }
  }
}

class _GraphSnapshot {
  final Map<String, HyperbolicPoint> _points = {};
  final Map<String, SpherePoint?> _spherePoints = {};
  final Map<String, bool> _visibilities = {};
  final Map<String, double> _numbers = {};

  _GraphSnapshot._();

  factory _GraphSnapshot.capture(ConstraintGraph graph) {
    final snap = _GraphSnapshot._();
    for (final obj in graph._objects.values) {
      snap._visibilities[obj.id] = obj.visible;
      if (obj is PointObject) {
        snap._points[obj.id] = obj.point;
        snap._spherePoints[obj.id] = obj.spherePoint;
      } else if (obj is NumberObject) {
        snap._numbers[obj.id] = obj.value;
      }
    }
    return snap;
  }

  void restore(ConstraintGraph graph) {
    for (final obj in graph._objects.values) {
      final vis = _visibilities[obj.id];
      if (vis != null) obj.visible = vis;
      if (obj is PointObject) {
        final pt = _points[obj.id];
        if (pt != null) obj.point = pt;
        obj.spherePoint = _spherePoints[obj.id];
      } else if (obj is NumberObject) {
        final val = _numbers[obj.id];
        if (val != null) obj.value = val;
      }
    }
  }
}

abstract class _ResidualTarget {
  String get objectId;
  double get weight;
  void appendResiduals(List<double> out);
  double maxAbsError();
  _ResidualTarget withWeight(double newWeight);
}

class _PointResidualTarget extends _ResidualTarget {
  final PointObject object;
  final HyperbolicPoint target;
  @override
  final double weight;

  _PointResidualTarget(this.object, this.target, {this.weight = 1.0});

  @override
  String get objectId => object.id;

  @override
  void appendResiduals(List<double> out) {
    out.add(weight * (target.x - object.point.x));
    out.add(weight * (target.y - object.point.y));
  }

  @override
  double maxAbsError() {
    return (target - object.point).magnitude;
  }

  @override
  _ResidualTarget withWeight(double newWeight) =>
      _PointResidualTarget(object, target, weight: newWeight);
}

class _NumberResidualTarget extends _ResidualTarget {
  final NumberObject object;
  final double target;
  @override
  final double weight;

  _NumberResidualTarget(this.object, this.target, {this.weight = 1.0});

  @override
  String get objectId => object.id;

  @override
  void appendResiduals(List<double> out) {
    out.add(weight * (target - object.value));
  }

  @override
  double maxAbsError() {
    return (target - object.value).abs();
  }

  @override
  _ResidualTarget withWeight(double newWeight) =>
      _NumberResidualTarget(object, target, weight: newWeight);
}

class _CircleResidualTarget extends _ResidualTarget {
  final CircleObject object;
  final HyperbolicPoint targetCenter;
  final double targetRadius;
  @override
  final double weight;

  _CircleResidualTarget(
    this.object,
    this.targetCenter,
    this.targetRadius, {
    this.weight = 1.0,
  });

  @override
  String get objectId => object.id;

  @override
  void appendResiduals(List<double> out) {
    final circ = object.circle;
    if (circ == null) {
      out.add(0.0);
      out.add(0.0);
      out.add(0.0);
      return;
    }
    out.add(weight * (targetCenter.x - circ.hyperbolicCenter.x));
    out.add(weight * (targetCenter.y - circ.hyperbolicCenter.y));
    out.add(weight * (targetRadius - circ.hyperbolicRadius));
  }

  @override
  double maxAbsError() {
    final circ = object.circle;
    if (circ == null) return 0.0;
    return math.max(
      (targetCenter - circ.hyperbolicCenter).magnitude,
      (targetRadius - circ.hyperbolicRadius).abs(),
    );
  }

  @override
  _ResidualTarget withWeight(double newWeight) => _CircleResidualTarget(
    object,
    targetCenter,
    targetRadius,
    weight: newWeight,
  );
}

class _LineResidualTarget extends _ResidualTarget {
  final LineObject object;
  final HyperbolicPoint targetP1;
  final HyperbolicPoint targetP2;
  @override
  final double weight;

  _LineResidualTarget(
    this.object,
    this.targetP1,
    this.targetP2, {
    this.weight = 1.0,
  });

  @override
  String get objectId => object.id;

  @override
  void appendResiduals(List<double> out) {
    final p1 = object.p1;
    final p2 = object.p2;
    if (p1 == null || p2 == null) {
      out.add(0.0);
      out.add(0.0);
      out.add(0.0);
      out.add(0.0);
      return;
    }
    out.add(weight * (targetP1.x - p1.x));
    out.add(weight * (targetP1.y - p1.y));
    out.add(weight * (targetP2.x - p2.x));
    out.add(weight * (targetP2.y - p2.y));
  }

  @override
  double maxAbsError() {
    final p1 = object.p1;
    final p2 = object.p2;
    if (p1 == null || p2 == null) return 0.0;
    return math.max((targetP1 - p1).magnitude, (targetP2 - p2).magnitude);
  }

  @override
  _ResidualTarget withWeight(double newWeight) =>
      _LineResidualTarget(object, targetP1, targetP2, weight: newWeight);
}

/// Parses a [Constraint] from JSON.
Constraint? parseConstraint(Map<String, dynamic> json) {
  final type = json['type'] as String?;
  switch (type) {
    case 'freePoint':
      return FreePointConstraint.fromJson(json);
    case 'pointOnLine':
      return PointOnLineConstraint.fromJson(json);
    case 'pointOnCircle':
      return PointOnCircleConstraint.fromJson(json);
    case 'midpoint':
      return MidpointConstraint.fromJson(json);
    case 'equilateralPoint':
      return EquilateralPointConstraint.fromJson(json);
    case 'saccheriSummit':
      return SaccheriSummitConstraint.fromJson(json);
    case 'lineThroughPoints':
      return LineThroughPointsConstraint.fromJson(json);
    case 'angleLine':
      return AngleLineConstraint.fromJson(json);
    case 'perpendicularLine':
      return PerpendicularLineConstraint.fromJson(json);
    case 'perpendicularBisector':
      return PerpendicularBisectorConstraint.fromJson(json);
    case 'angleBisector':
      return AngleBisectorConstraint.fromJson(json);
    case 'limitingParallel':
      return LimitingParallelConstraint.fromJson(json);
    case 'commonPerpendicular':
      return CommonPerpendicularConstraint.fromJson(json);
    case 'circleCenterPoint':
      return CircleCenterPointConstraint.fromJson(json);
    case 'circleCenterRadius':
      return CircleCenterRadiusConstraint.fromJson(json);
    case 'compassCircle':
      return CompassCircleConstraint.fromJson(json);
    case 'intersection':
      return IntersectionConstraint.fromJson(json);
    case 'distanceMeasurement':
      return DistanceMeasurementConstraint.fromJson(json);
    case 'angleMeasurement':
      return AngleMeasurementConstraint.fromJson(json);
    case 'coordinateMeasurement':
      return CoordinateMeasurementConstraint.fromJson(json);
    case 'sum':
      return SumConstraint.fromJson(json);
    default:
      return null;
  }
}
