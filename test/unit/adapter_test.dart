import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:primero_se_usa/features/pantry/data/dto.dart';
import 'package:primero_se_usa/features/pantry/data/mobilelab_repository.dart';

import '../support/fixtures.dart';

void main() {
  group('adaptador MobileLab', () {
    test('carga ambos recursos declarados', () async {
      final client = MockClient((request) async {
        if (request.url.path == '/api/foods') {
          return http.Response(
              jsonEncode([FoodDto.fromDomain(fixtureFoodItem())]), 200);
        }
        return http.Response(
            jsonEncode([PlanDto.fromDomain(fixturePlan())]), 200);
      });
      final repository =
          MobileLabPantryRepository(endpoint: 'http://local', client: client);
      final snapshot = await repository.load();
      expect(snapshot.items, hasLength(1));
      expect(snapshot.plans, hasLength(1));
    });

    test('guarda con PUT y elimina con DELETE', () async {
      final methods = <String>[];
      final client = MockClient((request) async {
        methods.add('${request.method} ${request.url}');
        if (request.method == 'PUT') {
          return http.Response(request.body, 200);
        }
        return http.Response('', 204);
      });
      final repository =
          MobileLabPantryRepository(endpoint: 'http://local', client: client);
      await repository.saveFoodItem(fixtureFoodItem(id: 'id con espacio'));
      await repository.deleteFoodItem('id con espacio');
      expect(methods, [
        'PUT http://local/api/foods/id%20con%20espacio',
        'DELETE http://local/api/foods/id%20con%20espacio',
      ]);
    });

    test('traduce HTTP, JSON inválido y timeout', () async {
      final httpFailure = MobileLabPantryRepository(
        endpoint: 'http://local',
        client: MockClient((_) async => http.Response('{}', 500)),
      );
      expect(httpFailure.load(),
          throwsA(predicate((error) => error.toString().contains('500'))));

      final invalid = MobileLabPantryRepository(
        endpoint: 'http://local',
        client: MockClient((_) async => http.Response('{}', 200)),
      );
      expect(
          invalid.load(),
          throwsA(
              predicate((error) => error.toString().contains('no válidos'))));

      final timeout = MobileLabPantryRepository(
        endpoint: 'http://local',
        timeout: const Duration(milliseconds: 1),
        client: MockClient((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          return http.Response('[]', 200);
        }),
      );
      expect(timeout.load(),
          throwsA(predicate((error) => error.toString().contains('demoró'))));
    });
  });
}
