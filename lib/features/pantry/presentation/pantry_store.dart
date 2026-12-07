import 'package:flutter/foundation.dart';

import '../domain/models.dart';
import '../domain/repository.dart';

class PantryStore extends ChangeNotifier {
  PantryStore(this._repository);
  final PantryRepository _repository;

  List<FoodItem> items = [];
  List<UsePlan> plans = [];
  bool loading = false;
  String? error;

  List<FoodItem> get pending => items
      .where((item) => item.status == FoodStatus.available)
      .toList(growable: false);
  List<UsePlan> get openPlans => plans
      .where((item) => item.status != PlanStatus.completed)
      .toList(growable: false);
  int get completedFoodItems =>
      items.where((item) => item.status == FoodStatus.used).length;
  int get plannedFoods => plans
      .where((item) => item.status == PlanStatus.completed)
      .fold(0, (total, plan) => total + plan.foodIds.length);
  int get completedPlans =>
      plans.where((item) => item.status == PlanStatus.completed).length;

  FoodItem? itemById(String id) {
    for (final item in items) {
      if (item.id == id) {
        return item;
      }
    }
    return null;
  }

  UsePlan? planById(String id) {
    for (final item in plans) {
      if (item.id == id) {
        return item;
      }
    }
    return null;
  }

  List<FoodItem> itemsFor(UsePlan plan) =>
      plan.foodIds.map(itemById).whereType<FoodItem>().toList(growable: false);

  Future<void> refresh() async {
    await _run(() async {
      final snapshot = await _repository.load();
      items = snapshot.items;
      plans = snapshot.plans;
    });
  }

  Future<bool> saveFoodItem(FoodItem value) async {
    var success = false;
    await _run(() async {
      final saved = await _repository.saveFoodItem(value);
      items = [...items.where((item) => item.id != saved.id), saved];
      success = true;
    });
    return success;
  }

  Future<bool> createPlan(UsePlan plan) async {
    var success = false;
    await _run(() async {
      final savedPlan = await _repository.savePlan(plan);
      final changed = <FoodItem>[];
      for (final item in items) {
        if (plan.foodIds.contains(item.id)) {
          changed.add(await _repository.saveFoodItem(
            item.copyWith(status: FoodStatus.planned, planId: plan.id),
          ));
        }
      }
      items = [
        ...items.where((item) => !plan.foodIds.contains(item.id)),
        ...changed,
      ];
      plans = [...plans.where((item) => item.id != plan.id), savedPlan];
      success = true;
    });
    return success;
  }

  Future<bool> savePlan(UsePlan value) async {
    var success = false;
    await _run(() async {
      final saved = await _repository.savePlan(value);
      plans = [...plans.where((item) => item.id != saved.id), saved];
      success = true;
    });
    return success;
  }

  Future<bool> toggleUsed(FoodItem value) {
    final next = value.status == FoodStatus.used
        ? value.copyWith(status: FoodStatus.planned)
        : value.copyWith(status: FoodStatus.used);
    return saveFoodItem(next);
  }

  Future<bool> deleteFoodItem(String id) async {
    var success = false;
    await _run(() async {
      await _repository.deleteFoodItem(id);
      items = items.where((item) => item.id != id).toList();
      success = true;
    });
    return success;
  }

  Future<void> _run(Future<void> Function() operation) async {
    if (loading) {
      return;
    }
    loading = true;
    error = null;
    notifyListeners();
    try {
      await operation();
    } catch (caught) {
      error = caught.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
