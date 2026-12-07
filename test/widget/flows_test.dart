import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:primero_se_usa/features/pantry/presentation/app.dart';
import 'package:primero_se_usa/features/pantry/presentation/pantry_store.dart';

import '../support/fixtures.dart';

void main() {
  testWidgets('formulario valida y crea un alimento', (tester) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = MemoryRepository();
    final store = PantryStore(repository);
    var saved = false;
    await tester.pumpWidget(
      MaterialApp(
        home: FoodFormScreen(
          store: store,
          onBack: () {},
          onSaved: () => saved = true,
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('save-item')));
    await tester.pump();
    expect(find.text('Escribe el nombre del alimento.'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nombre del alimento'),
      'Yogur natural',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Dónde está guardado'),
      'Refrigeradora',
    );
    await tester.tap(find.byKey(const Key('save-item')));
    await tester.pumpAndSettle();
    expect(repository.items, hasLength(1));
    expect(saved, isTrue);
  });

  testWidgets('compone un plan con dos pendientes', (tester) async {
    final repository = MemoryRepository(items: [
      fixtureFoodItem(),
      fixtureFoodItem(id: 'item-2', title: 'Comprar pan')
    ]);
    final store = PantryStore(repository);
    await tester
        .pumpWidget(FirstUseApp(store: store, endpoint: 'http://local'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Planes'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CheckboxListTile).at(0));
    await tester.tap(find.byType(CheckboxListTile).at(1));
    await tester.tap(find.byKey(const Key('save-plan')));
    await tester.pumpAndSettle();
    expect(repository.plans, hasLength(1));
    expect(find.text('2 alimentos · Desayuno'), findsOneWidget);
    expect(find.text('Empezar a usar'), findsOneWidget);
  });
}
