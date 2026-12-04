import 'package:flutter/material.dart';
import 'core/theme.dart';
import 'screens/auth.dart';



void main() => runApp(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const LoginScreen(),
    ));
