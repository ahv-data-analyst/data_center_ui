import 'package:ahv_data_center_ui/components/scanner.dart';
import 'package:ahv_data_center_ui/views/add_record.dart';
import 'package:ahv_data_center_ui/views/home_page.dart';
import 'package:ahv_data_center_ui/views/main_page.dart';
import 'package:ahv_data_center_ui/views/update_assessments.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) =>  MainPage(),
        'home': (context) =>  HomePage(),
        'scanner': (context) =>  QrScannerScreen(),
        'update': (context) =>  UpdateAssessments(),
        'add': (context) => AddRecord(),
      },
    );
  }
}
