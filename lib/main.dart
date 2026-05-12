import 'package:flutter/material.dart';
import 'pages/ZhuYe.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CiTie_BianJiQi_App());
}

/// 磁贴编辑器应用根组件
class CiTie_BianJiQi_App extends StatelessWidget {
  const CiTie_BianJiQi_App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '开始屏幕磁贴编辑器',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0078D4),
          brightness: Brightness.dark,
          surface: const Color(0xFF1E1E1E),
          onSurface: const Color(0xFFE0E0E0),
        ),
        useMaterial3: true,
        fontFamily: 'Microsoft YaHei',
        scaffoldBackgroundColor: const Color(0xFF1A1A1A),
      ),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0078D4),
        ),
        useMaterial3: true,
        fontFamily: 'Microsoft YaHei',
      ),
      home: const ZhuYe(),
    );
  }
}
