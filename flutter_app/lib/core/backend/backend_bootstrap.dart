import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_config.dart';

class BackendBootstrap {
  const BackendBootstrap._();

  /// Returns false when credentials are not supplied; the app can run in demo mode.
  static Future<bool> initialize() async {
    if (!AppConfig.hasSupabase) return false;

    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabaseAnonKey,
    );
    return true;
  }
}
