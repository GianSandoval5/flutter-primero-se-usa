import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:primero_se_usa/features/pantry/data/mobilelab_repository.dart';
import 'package:primero_se_usa/features/pantry/domain/models.dart';

Future<void> main(List<String> arguments) async {
  if (arguments.length != 2) {
    stderr.writeln(
        'Uso: dart run mobilelab_adapter.dart <base-url> <write|restart>');
    exitCode = 64;
    return;
  }
  final repository = MobileLabPantryRepository(
    endpoint: arguments[0],
    client: http.Client(),
  );
  const itemId = 'integration-item';
  const planId = 'integration-plan';
  if (arguments[1] == 'write') {
    final first = FoodItem(
      id: itemId,
      title: 'Yogur sintético',
      storage: 'Refrigeradora',
      addedAt: DateTime.utc(2026, 12, 7, 9),
      useFirstBy: DateTime.utc(2026, 12, 9, 9),
      portions: 2,
      moment: MealMoment.snack,
      status: FoodStatus.planned,
      notes: 'Creado por verify_mobilelab.py',
      createdAt: DateTime.utc(2026, 12, 5, 8),
      planId: planId,
    );
    final second = FoodItem(
      id: 'integration-item-2',
      title: 'Fresas sintéticas',
      storage: 'Refrigeradora',
      addedAt: DateTime.utc(2026, 12, 7, 9),
      useFirstBy: DateTime.utc(2026, 12, 8, 9),
      portions: 3,
      moment: MealMoment.snack,
      status: FoodStatus.planned,
      notes: 'Creado por verify_mobilelab.py',
      createdAt: DateTime.utc(2026, 12, 5, 8),
      planId: planId,
    );
    await repository.saveFoodItem(first);
    await repository.saveFoodItem(second);
    await repository.savePlan(UsePlan(
      id: planId,
      title: 'Merienda sintética',
      date: DateTime.utc(2026, 12, 7),
      moment: MealMoment.snack,
      foodIds: const [itemId, 'integration-item-2'],
      status: PlanStatus.draft,
      createdAt: DateTime.utc(2026, 12, 5, 8),
    ));
    final snapshot = await repository.load();
    if (!snapshot.items.any((item) => item.id == itemId) ||
        !snapshot.plans.any((item) => item.id == planId)) {
      throw StateError('MobileLab no confirmó ambos recursos.');
    }
    return;
  }
  if (arguments[1] != 'restart') {
    throw ArgumentError('Fase desconocida: ${arguments[1]}');
  }
  final snapshot = await repository.load();
  final persisted =
      snapshot.items.where((item) => item.id == itemId).firstOrNull;
  final plan = snapshot.plans.where((item) => item.id == planId).firstOrNull;
  if (persisted?.planId != planId || plan?.foodIds.length != 2) {
    throw StateError('Los datos no sobrevivieron al reinicio de MobileLab.');
  }
  await repository.deleteFoodItem(itemId);
  if ((await repository.load()).items.any((item) => item.id == itemId)) {
    throw StateError('DELETE no retiró el alimento de integración.');
  }
}
