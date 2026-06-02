// ============================================================
//  main.dart  –  CricFlow entry point
//  Initializes Supabase + Notifications then launches SplashScreen
// ============================================================

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cricflow/core/notification_service.dart';
import 'package:cricflow/presentation/screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ── Supabase ──────────────────────────────────────────────
  await Supabase.initialize(
    url:     'https://ypqszyaqvollskvgxzeg.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InlwcXN6eWFxdm9sbHNrdmd4emVnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODAyODA5NDEsImV4cCI6MjA5NTg1Njk0MX0.xtP0pVYidtCQmwU_4rsb_0yM0JhKEyiGVIYbp8LMaTs',
  );

  // ── Notifications ─────────────────────────────────────────
  await NotificationService.instance.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.mouse},
      ),
      title:                  'CricFlow',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        useMaterial3:  true,
      ),
      home: const SplashScreen(),
    );
  }
}