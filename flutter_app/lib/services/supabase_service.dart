import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = 'https://pcqcbhzcfgoxvqwmupsj.supabase.co';
const supabaseAnonKey =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InBjcWNiaHpjZmdveHZxd211cHNqIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzk2NzM1NjEsImV4cCI6MjA5NTI0OTU2MX0.sqcIix511nBkbB58ErZt6ZpHVlzzLT3tE6Ci32Y-XcI';

SupabaseClient get supabase => Supabase.instance.client;
