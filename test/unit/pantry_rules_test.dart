import 'package:flutter_test/flutter_test.dart';
import 'package:primero_se_usa/features/pantry/domain/models.dart';

import '../support/fixtures.dart';

void main() {
  group('reglas de alimentos', () {
    test('valida fechas y porciones', () {
      final valid = fixtureFoodItem();
      expect(validateFoodItem(valid), same(valid));
      expect(
        () => validateFoodItem(FoodItem(
          id: valid.id,
          title: valid.title,
          storage: valid.storage,
          addedAt: valid.useFirstBy,
          useFirstBy: valid.addedAt,
          portions: 2,
          moment: valid.moment,
          status: valid.status,
          notes: valid.notes,
          createdAt: valid.createdAt,
        )),
        throwsFormatException,
      );
    });

    test('calcula afinidad por ubicación, momento y cercanía', () {
      final first = fixtureFoodItem();
      final second = fixtureFoodItem(id: 'item-2');
      final distant = fixtureFoodItem(
        id: 'item-3',
        storage: 'Norte',
        moment: MealMoment.snack,
      );
      expect(compatibilityScore(first, second), 4);
      expect(compatibilityScore(first, distant), 1);
      expect(datesAreClose(first, second), isTrue);
    });

    test('exige dos disponibles y evita ids repetidos', () {
      expect(
        () => createPlan(
          id: 'plan',
          title: 'Una sola alimento',
          date: DateTime.utc(2026, 12, 5),
          moment: MealMoment.breakfast,
          items: [fixtureFoodItem()],
          now: DateTime.utc(2026, 12, 5),
        ),
        throwsStateError,
      );
      expect(
        () => validatePlan(fixturePlan(ids: const ['same', 'same'])),
        throwsFormatException,
      );
    });

    test('inicia y finaliza solo cuando todos los alimentos fueron usados', () {
      final active = startPlan(fixturePlan(), DateTime.utc(2026, 12, 5, 9));
      expect(active.status, PlanStatus.active);
      expect(
        () => completePlan(active, [fixtureFoodItem()], DateTime.now()),
        throwsStateError,
      );
      final done = [
        fixtureFoodItem(status: FoodStatus.used),
        fixtureFoodItem(id: 'item-2', status: FoodStatus.used),
      ];
      expect(
        completePlan(active, done, DateTime.utc(2026, 12, 5, 10)).status,
        PlanStatus.completed,
      );
    });
  });
}
