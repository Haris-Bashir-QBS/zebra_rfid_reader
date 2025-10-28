import 'package:flutter/material.dart';
import 'package:zebra_rfid_reader_android_example/screens/pda_rfid_screen.dart';
import 'package:zebra_rfid_reader_android_example/screens/rfid_flutter_android_screen.dart';
import 'package:zebra_rfid_reader_android_example/screens/zebra_rfid_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Zebra RFID Reader'),
          centerTitle: true,
          elevation: 3,
        ),
        body: const ZebraRfidScreen(),
      ),
    );
  }
}
