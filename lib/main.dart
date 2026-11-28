import 'package:flutter/material.dart';

import 'app/app.dart';
import 'app/services/supabase_bootstrap.dart';
import 'app/services/supabase_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final authentication = await SupabaseBootstrap.initialize(
    const SupabaseConfig.fromEnvironment(),
  );
  runApp(CNemaApp(authentication: authentication));
}
