import 'package:supabase_flutter/supabase_flutter.dart';

/// Akses ke instance [SupabaseClient] yang aktif.
SupabaseClient get supabase => Supabase.instance.client;
