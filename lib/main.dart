import 'package:flutter/material.dart';

void main() => runApp(const BajavidApp());

class BajavidApp extends StatelessWidget {
  const BajavidApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bajavid',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFB4CC5C)),
        scaffoldBackgroundColor: const Color(0xFFF2FBE3),
        useMaterial3: true,
      ),
      home: const Scaffold(
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.download_for_offline_outlined, size: 64),
                SizedBox(height: 16),
                Text('Bajavid', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text('La aplicación está en preparación.'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
