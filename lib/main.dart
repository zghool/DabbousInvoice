import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'db/invoice_db.dart';
import 'providers/invoice_provider.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(ChangeNotifierProvider(create: (_) => InvoiceProvider(InvoiceDb.instance), child: const ZghoolApp()));
}

class ZghoolApp extends StatelessWidget {
  const ZghoolApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Zghool Invoice',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0D47A1), brightness: Brightness.light),
          scaffoldBackgroundColor: const Color(0xFFF7F8FA),
          cardTheme: const CardThemeData(elevation: 0, margin: EdgeInsets.zero, shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(18)))),
          inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFDCE1E9))), contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13)),
        ),
        home: const HomeScreen(),
      );
}
