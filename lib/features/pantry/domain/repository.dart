import 'models.dart';

class PantrySnapshot {
  const PantrySnapshot({required this.items, required this.plans});
  final List<FoodItem> items;
  final List<UsePlan> plans;
}

abstract interface class PantryRepository {
  Future<PantrySnapshot> load();
  Future<FoodItem> saveFoodItem(FoodItem value);
  Future<UsePlan> savePlan(UsePlan value);
  Future<void> deleteFoodItem(String id);
}
