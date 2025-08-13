import 'package:firebase_fire/firebase_exports.dart';
import 'package:flutter/material.dart';

FirebaseFireManager firebaseManager = FirebaseFireManager();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await firebaseManager.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: ElevatedButton(
            // onPressed: () => FirebaseCrashlytics.instance.crash(),
            onPressed: () async{
              final analyticsManager = await firebaseManager.analyticsManager;
              // await analyticsManager.recordError('This is my Description', reason: 'errorReason');
              await analyticsManager.toggleOptIn(optIn: true);
              await analyticsManager.logEvent(name: 'CHECK_Pressed', eventParameters: {'OO' : ' TT'});
              // throw Exception();
            },
            child: const Text("Crash App"),
          ),
        ),
      ),
    );
  }
}