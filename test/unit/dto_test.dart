import 'package:flutter_test/flutter_test.dart';
import 'package:primero_se_usa/features/pantry/data/dto.dart';

import '../support/fixtures.dart';

void main() {
  test('serializa y recupera un alimento', () {
    final original = fixtureFoodItem(planId: 'plan-1');
    final restored = FoodDto(FoodDto.fromDomain(original)).toDomain();
    expect(restored.id, original.id);
    expect(restored.planId, 'plan-1');
    expect(restored.addedAt, original.addedAt);
  });

  test('serializa y recupera un plan', () {
    final original = fixturePlan();
    final restored = PlanDto(PlanDto.fromDomain(original)).toDomain();
    expect(restored.foodIds, original.foodIds);
    expect(restored.status, original.status);
  });

  test('rechaza enumeraciones desconocidas', () {
    final json = FoodDto.fromDomain(fixtureFoodItem())..['moment'] = 'teleport';
    expect(() => FoodDto(json).toDomain(), throwsA(isA<ArgumentError>()));
  });
}
