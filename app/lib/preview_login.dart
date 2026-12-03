import 'package:flutter/material.dart';
import 'core/theme.dart';
import 'screens/auth.dart';

/// Temporary entrypoint: renders the auth screens on their own so the layout
/// can be checked without the Supabase boot flow.
void main() => runApp(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const LoginScreen(),
    ));
