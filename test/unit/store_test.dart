import 'package:flutter_test/flutter_test.dart';
import 'package:primero_se_usa/features/pantry/domain/models.dart';
import 'package:primero_se_usa/features/pantry/presentation/pantry_store.dart';

import '../support/fixtures.dart';

void main() {
  test('carga, guarda, planifica y actualiza alimentos', () async {
    final repository = MemoryRepository(
        items: [fixtureFoodItem(), fixtureFoodItem(id: 'item-2')]);
    final store = PantryStore(repository);
    await store.refresh();
    expect(store.pending, hasLength(2));
    final plan = createPlan(
        id: 'plan-1',
        title: 'Centro',
        date: DateTime.now(),
        moment: MealMoment.breakfast,
        items: store.pending,
        now: DateTime.now());
    expect(await store.createPlan(plan), isTrue);
    expect(store.openPlans, hasLength(1));
    expect(store.pending, isEmpty);
    expect(await store.toggleUsed(store.itemById('item-1')!), isTrue);
    expect(store.itemById('item-1')!.status, FoodStatus.used);
  });

  test('mantiene datos previos y expone error', () async {
    final repository = MemoryRepository(items: [fixtureFoodItem()]);
    final store = PantryStore(repository);
    await store.refresh();
    repository.failure = StateError('Servicio detenido');
    await store.refresh();
    expect(store.items, hasLength(1));
    expect(store.error, contains('Servicio detenido'));
    expect(store.loading, isFalse);
  });

  test('calcula resultados sin atribuir ahorros', () async {
    final repository = MemoryRepository(
      items: [
        fixtureFoodItem(status: FoodStatus.used),
        fixtureFoodItem(id: 'item-2', status: FoodStatus.used),
      ],
      plans: [fixturePlan(status: PlanStatus.completed)],
    );
    final store = PantryStore(repository);
    await store.refresh();
    expect(store.plannedFoods - store.completedPlans, 1);
  });
}
