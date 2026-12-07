import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;

import 'features/pantry/data/mobilelab_repository.dart';
import 'features/pantry/presentation/app.dart';
import 'features/pantry/presentation/pantry_store.dart';

void main() {
  const configured = String.fromEnvironment('MOBILELAB_URL');
  final endpoint = configured.isNotEmpty ? configured : 'http://10.0.2.2:4566';
  final repository = MobileLabPantryRepository(
    endpoint: endpoint,
    client: http.Client(),
  );
  runApp(FirstUseApp(store: PantryStore(repository), endpoint: endpoint));
}
