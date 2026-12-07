enum MealMoment { breakfast, lunch, dinner, snack }

enum FoodStatus { available, planned, used }

enum PlanStatus { draft, active, completed }

class FoodItem {
  const FoodItem({
    required this.id,
    required this.title,
    required this.storage,
    required this.addedAt,
    required this.useFirstBy,
    required this.portions,
    required this.moment,
    required this.status,
    required this.notes,
    required this.createdAt,
    this.planId,
  });

  final String id;
  final String title;
  final String storage;
  final DateTime addedAt;
  final DateTime useFirstBy;
  final int portions;
  final MealMoment moment;
  final FoodStatus status;
  final String notes;
  final DateTime createdAt;
  final String? planId;

  FoodItem copyWith(
      {FoodStatus? status, String? planId, bool clearPlan = false}) {
    return FoodItem(
      id: id,
      title: title,
      storage: storage,
      addedAt: addedAt,
      useFirstBy: useFirstBy,
      portions: portions,
      moment: moment,
      status: status ?? this.status,
      notes: notes,
      createdAt: createdAt,
      planId: clearPlan ? null : planId ?? this.planId,
    );
  }
}

class UsePlan {
  const UsePlan({
    required this.id,
    required this.title,
    required this.date,
    required this.moment,
    required this.foodIds,
    required this.status,
    required this.createdAt,
    this.startedAt,
    this.completedAt,
  });

  final String id;
  final String title;
  final DateTime date;
  final MealMoment moment;
  final List<String> foodIds;
  final PlanStatus status;
  final DateTime createdAt;
  final DateTime? startedAt;
  final DateTime? completedAt;

  UsePlan copyWith({
    PlanStatus? status,
    DateTime? startedAt,
    DateTime? completedAt,
  }) {
    return UsePlan(
      id: id,
      title: title,
      date: date,
      moment: moment,
      foodIds: foodIds,
      status: status ?? this.status,
      createdAt: createdAt,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}

FoodItem validateFoodItem(FoodItem value) {
  if (value.id.trim().isEmpty ||
      value.title.trim().isEmpty ||
      value.title.length > 80 ||
      value.storage.trim().isEmpty ||
      value.storage.length > 60 ||
      value.notes.length > 300 ||
      value.portions < 1 ||
      value.portions > 50 ||
      value.useFirstBy.isBefore(value.addedAt)) {
    throw const FormatException('Alimento inválido');
  }
  return value;
}

UsePlan validatePlan(UsePlan value) {
  if (value.id.trim().isEmpty ||
      value.title.trim().isEmpty ||
      value.title.length > 80 ||
      value.foodIds.length < 2 ||
      value.foodIds.toSet().length != value.foodIds.length) {
    throw const FormatException('Plan inválido');
  }
  return value;
}

bool datesAreClose(FoodItem first, FoodItem second) {
  return first.useFirstBy.difference(second.useFirstBy).inDays.abs() <= 3;
}

int compatibilityScore(FoodItem first, FoodItem second) {
  var score = 0;
  if (first.storage.trim().toLowerCase() ==
      second.storage.trim().toLowerCase()) {
    score += 2;
  }
  if (first.moment == second.moment) {
    score += 1;
  }
  if (datesAreClose(first, second)) {
    score += 1;
  }
  return score;
}

UsePlan createPlan({
  required String id,
  required String title,
  required DateTime date,
  required MealMoment moment,
  required List<FoodItem> items,
  required DateTime now,
}) {
  if (items.length < 2) {
    throw StateError('Selecciona al menos dos alimentos para el plan');
  }
  if (items.any((item) => item.status != FoodStatus.available)) {
    throw StateError('Todos los alimentos deben estar disponibles');
  }
  return validatePlan(UsePlan(
    id: id,
    title: title.trim(),
    date: date,
    moment: moment,
    foodIds: items.map((item) => item.id).toList(growable: false),
    status: PlanStatus.draft,
    createdAt: now,
  ));
}

UsePlan startPlan(UsePlan plan, DateTime now) {
  if (plan.status != PlanStatus.draft) {
    throw StateError('Solo puedes iniciar un plan preparado');
  }
  return plan.copyWith(status: PlanStatus.active, startedAt: now);
}

UsePlan completePlan(
  UsePlan plan,
  List<FoodItem> items,
  DateTime now,
) {
  if (plan.status != PlanStatus.active ||
      items.any((item) => item.status != FoodStatus.used)) {
    throw StateError('Marca todos los alimentos antes de cerrar el plan');
  }
  return plan.copyWith(status: PlanStatus.completed, completedAt: now);
}

String momentLabel(MealMoment moment) => switch (moment) {
      MealMoment.breakfast => 'Desayuno',
      MealMoment.lunch => 'Almuerzo',
      MealMoment.dinner => 'Cena',
      MealMoment.snack => 'Otro momento',
    };

String itemStatusLabel(FoodStatus status) => switch (status) {
      FoodStatus.available => 'Disponible',
      FoodStatus.planned => 'En plan',
      FoodStatus.used => 'Usado',
    };

String planStatusLabel(PlanStatus status) => switch (status) {
      PlanStatus.draft => 'Preparado',
      PlanStatus.active => 'En uso',
      PlanStatus.completed => 'Completado',
    };
