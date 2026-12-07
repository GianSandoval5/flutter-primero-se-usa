import '../domain/models.dart';

class FoodDto {
  const FoodDto(this.json);
  final Map<String, dynamic> json;

  FoodItem toDomain() => validateFoodItem(FoodItem(
        id: json['id'] as String,
        title: json['title'] as String,
        storage: json['storage'] as String,
        addedAt: DateTime.parse(json['addedAt'] as String),
        useFirstBy: DateTime.parse(json['useFirstBy'] as String),
        portions: json['portions'] as int,
        moment: MealMoment.values.byName(json['moment'] as String),
        status: FoodStatus.values.byName(json['status'] as String),
        notes: json['notes'] as String? ?? '',
        createdAt: DateTime.parse(json['createdAt'] as String),
        planId: json['planId'] as String?,
      ));

  static Map<String, dynamic> fromDomain(FoodItem value) => {
        'id': value.id,
        'title': value.title,
        'storage': value.storage,
        'addedAt': value.addedAt.toUtc().toIso8601String(),
        'useFirstBy': value.useFirstBy.toUtc().toIso8601String(),
        'portions': value.portions,
        'moment': value.moment.name,
        'status': value.status.name,
        'notes': value.notes,
        'createdAt': value.createdAt.toUtc().toIso8601String(),
        if (value.planId case final planId?) 'planId': planId,
      };
}

class PlanDto {
  const PlanDto(this.json);
  final Map<String, dynamic> json;

  UsePlan toDomain() => validatePlan(UsePlan(
        id: json['id'] as String,
        title: json['title'] as String,
        date: DateTime.parse(json['date'] as String),
        moment: MealMoment.values.byName(json['moment'] as String),
        foodIds: (json['foodIds'] as List<dynamic>).cast<String>(),
        status: PlanStatus.values.byName(json['status'] as String),
        createdAt: DateTime.parse(json['createdAt'] as String),
        startedAt: json['startedAt'] == null
            ? null
            : DateTime.parse(json['startedAt'] as String),
        completedAt: json['completedAt'] == null
            ? null
            : DateTime.parse(json['completedAt'] as String),
      ));

  static Map<String, dynamic> fromDomain(UsePlan value) => {
        'id': value.id,
        'title': value.title,
        'date': value.date.toUtc().toIso8601String(),
        'moment': value.moment.name,
        'foodIds': value.foodIds,
        'status': value.status.name,
        'createdAt': value.createdAt.toUtc().toIso8601String(),
        if (value.startedAt case final startedAt?)
          'startedAt': startedAt.toUtc().toIso8601String(),
        if (value.completedAt case final completedAt?)
          'completedAt': completedAt.toUtc().toIso8601String(),
      };
}
