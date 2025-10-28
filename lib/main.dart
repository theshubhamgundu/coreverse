import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:saveup_flutter/providers/user_data_provider.dart';
import 'package:saveup_flutter/providers/theme_provider.dart';
import 'package:saveup_flutter/providers/security_provider.dart';
import 'package:saveup_flutter/screens/splash_screen.dart';

void main() {
  runApp(const SaveUpApp());
}

class SaveUpApp extends StatelessWidget {
  const SaveUpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => UserDataProvider()),
        ChangeNotifierProvider(create: (_) => SecurityProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: 'SaveUp',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF6C63FF),
                brightness: Brightness.light,
              ),
              fontFamily: 'Inter',
            ),
            darkTheme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF6C63FF),
                brightness: Brightness.dark,
              ),
              fontFamily: 'Inter',
            ),
            themeMode: themeProvider.themeMode,
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
