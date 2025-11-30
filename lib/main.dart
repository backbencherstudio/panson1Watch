import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:watch/view/timer_home_screen.dart';

import 'provider/stop_watch_provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => StopWatchProvider()),
      ],
      child: MaterialApp(
        title: '简易验证计时器 Pro',
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark(),
        home:  TimerHomePage(),
      ),
    );
  }
}