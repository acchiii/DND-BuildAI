import 'package:flutter/material.dart';
import 'Views/loading_screen.dart';

void main() {
  runApp(const Loading());
}

class Loading extends StatelessWidget {
  const Loading({super.key});

  @override
  Widget build(BuildContext context){
    return MaterialApp(
       debugShowCheckedModeBanner: false,
      title: 'DND BuildAI',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        useMaterial3: true,
      ),
      home: const LoadingScreen()
    );
  }
}
