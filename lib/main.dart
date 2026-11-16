import 'package:flutter/material.dart';

import 'app.dart';

import 'services/supabase_service.dart';

/// Application entry point.
///
/// Everything else hangs off [ProvenderieApp], which builds the shell and owns
/// the shared application state.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseService.initialize();
  runApp(const ProvenderieApp());
}
