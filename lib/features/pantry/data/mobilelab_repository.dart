import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/models.dart';
import '../domain/repository.dart';
import 'dto.dart';

class DataFailure implements Exception {
  const DataFailure(this.message);
  final String message;
  @override
  String toString() => message;
}

class MobileLabPantryRepository implements PantryRepository {
  MobileLabPantryRepository({
    required this.endpoint,
    required http.Client client,
    this.timeout = const Duration(seconds: 5),
  }) : _client = client;

  final String endpoint;
  final http.Client _client;
  final Duration timeout;

  Uri _uri(String resource, [String? id]) => Uri.parse(
        '$endpoint/api/$resource${id == null ? '' : '/${Uri.encodeComponent(id)}'}',
      );

  Future<http.Response> _send(Future<http.Response> request) async {
    try {
      final response = await request.timeout(timeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw DataFailure('MobileLab respondió ${response.statusCode}.');
      }
      return response;
    } on DataFailure {
      rethrow;
    } on TimeoutException {
      throw const DataFailure('MobileLab demoró demasiado en responder.');
    } catch (_) {
      throw const DataFailure('No se pudo conectar con MobileLab.');
    }
  }

  List<Map<String, dynamic>> _list(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! List<dynamic>) {
        throw const FormatException();
      }
      return decoded.cast<Map<String, dynamic>>();
    } catch (_) {
      throw const DataFailure('MobileLab devolvió datos no válidos.');
    }
  }

  @override
  Future<PantrySnapshot> load() async {
    final responses = await Future.wait([
      _send(_client.get(_uri('foods'))),
      _send(_client.get(_uri('plans'))),
    ]);
    return PantrySnapshot(
      items:
          _list(responses[0]).map((json) => FoodDto(json).toDomain()).toList(),
      plans:
          _list(responses[1]).map((json) => PlanDto(json).toDomain()).toList(),
    );
  }

  Future<Map<String, dynamic>> _save(
    String resource,
    String id,
    Map<String, dynamic> body,
  ) async {
    final response = await _send(_client.put(
      _uri(resource, id),
      headers: const {'content-type': 'application/json'},
      body: jsonEncode(body),
    ));
    try {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw const DataFailure('MobileLab no confirmó el cambio.');
    }
  }

  @override
  Future<FoodItem> saveFoodItem(FoodItem value) async {
    validateFoodItem(value);
    return FoodDto(await _save('foods', value.id, FoodDto.fromDomain(value)))
        .toDomain();
  }

  @override
  Future<UsePlan> savePlan(UsePlan value) async {
    validatePlan(value);
    return PlanDto(await _save('plans', value.id, PlanDto.fromDomain(value)))
        .toDomain();
  }

  @override
  Future<void> deleteFoodItem(String id) async {
    await _send(_client.delete(_uri('foods', id)));
  }
}
