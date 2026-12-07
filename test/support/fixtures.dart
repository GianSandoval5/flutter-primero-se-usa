import 'package:primero_se_usa/features/pantry/domain/models.dart';
import 'package:primero_se_usa/features/pantry/domain/repository.dart';

FoodItem fixtureFoodItem({
  String id = 'item-1',
  String title = 'Recoger un paquete',
  String storage = 'Centro',
  MealMoment moment = MealMoment.breakfast,
  FoodStatus status = FoodStatus.available,
  String? planId,
}) {
  return FoodItem(
    id: id,
    title: title,
    storage: storage,
    addedAt: DateTime.utc(2026, 12, 5, 9),
    useFirstBy: DateTime.utc(2026, 12, 5, 12),
    portions: 20,
    moment: moment,
    status: status,
    notes: 'Dato sintético',
    createdAt: DateTime.utc(2026, 12, 5, 8),
    planId: planId,
  );
}

UsePlan fixturePlan({
  PlanStatus status = PlanStatus.draft,
  List<String> ids = const ['item-1', 'item-2'],
}) {
  return UsePlan(
    id: 'plan-1',
    title: 'Plan del centro',
    date: DateTime.utc(2026, 12, 5),
    moment: MealMoment.breakfast,
    foodIds: ids,
    status: status,
    createdAt: DateTime.utc(2026, 12, 5, 8),
  );
}

class MemoryRepository implements PantryRepository {
  MemoryRepository({List<FoodItem>? items, List<UsePlan>? plans})
      : items = [...?items],
        plans = [...?plans];

  List<FoodItem> items;
  List<UsePlan> plans;
  Object? failure;

  @override
  Future<PantrySnapshot> load() async {
    if (failure case final error?) {
      throw error;
    }
    return PantrySnapshot(items: [...items], plans: [...plans]);
  }

  @override
  Future<FoodItem> saveFoodItem(FoodItem value) async {
    if (failure case final error?) {
      throw error;
    }
    items = [...items.where((item) => item.id != value.id), value];
    return value;
  }

  @override
  Future<UsePlan> savePlan(UsePlan value) async {
    if (failure case final error?) {
      throw error;
    }
    plans = [...plans.where((item) => item.id != value.id), value];
    return value;
  }

  @override
  Future<void> deleteFoodItem(String id) async {
    if (failure case final error?) {
      throw error;
    }
    items = items.where((item) => item.id != id).toList();
  }
}
