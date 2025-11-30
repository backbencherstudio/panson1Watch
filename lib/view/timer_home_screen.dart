// lib/screens/timer_home_page.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../provider/stop_watch_provider.dart';

class TimerHomePage extends StatefulWidget {
  const TimerHomePage({Key? key}) : super(key: key); // Fixed: Added key parameter

  @override
  State<TimerHomePage> createState() => _TimerHomePageState();
}

class _TimerHomePageState extends State<TimerHomePage>
    with SingleTickerProviderStateMixin {
  final Stopwatch _stopwatch = Stopwatch();
  Timer? _ticker;

  late final AnimationController _glowController;
  late final Animation<double> _glow;

  late final WebViewController _webController;
  bool _webViewLoaded = false;

  final List<List<Color>> themes = [
    [Color(0xFF667EEA), Color(0xFF764BA2)],
    [Color(0xFF00C6FF), Color(0xFF0072FF)],
    [Color(0xFFFF7E5F), Color(0xFFFEA47F)],
    [Color(0xFF6DD5FA), Color(0xFF2980B9)],
  ];

  late List<Color> gradient = themes[0];

  @override
  void initState() {
    super.initState();

    // Do NOT auto-start stopwatch
    // Timer starts only when user presses "开始"

    _webController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF000000));

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _glow = Tween<double>(begin: 0, end: 20).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    _startTicker();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _glowController.dispose();
    super.dispose();
  }

  void _startTicker() {
    _ticker = Timer.periodic(const Duration(milliseconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  String _formatTime() {
    final ms = _stopwatch.elapsedMilliseconds;
    final h = (ms ~/ 3600000).toString().padLeft(2, '0');
    final m = ((ms ~/ 60000) % 60).toString().padLeft(2, '0');
    final s = ((ms ~/ 1000) % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  void _start() => setState(() => _stopwatch.start());
  void _stop() => setState(() => _stopwatch.stop());
  void _reset() => setState(() => _stopwatch.reset());

  @override
  Widget build(BuildContext context) {
    return Consumer<StopWatchProvider>(
      builder: (context, provider, child) {
        // Loading state
        if (provider.apiUrl == null) {
          return Scaffold(
            backgroundColor: Colors.black,
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("${provider.errorMessage}"),
                   SizedBox(height: 20,),
                   CircularProgressIndicator(color: Colors.white),
                  const SizedBox(height: 20),
                  const Text("正在连接服务器...", style: TextStyle(color: Colors.white70)),
                ],
              ),
            ),
          );
        }

        // Load WebView only once when needed
        if (provider.isRender && !_webViewLoaded) {
          _webViewLoaded = true;
          _webController.loadRequest(Uri.parse(provider.apiUrl!));
        }

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 600),
          transitionBuilder: (child, animation) =>
              FadeTransition(opacity: animation, child: child),
          child: provider.isRender ? _webViewScreen() : _timerScreen(),
        );
      },
    );
  }

  Widget _webViewScreen() {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            WebViewWidget(controller: _webController),
            if (!_webViewLoaded)
              Container(
                color: Colors.black,
                child: const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _timerScreen() {
    final size = MediaQuery.of(context).size;
    final circleSize = size.width > 900 ? 380.0 : size.width * 0.65;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 50),
              const Text(
                "简易验证计时器",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 60),
              Expanded(child: _timerCircle(circleSize)),
              const SizedBox(height: 80),
              _controlButtons(),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _timerCircle(double size) {
    return AnimatedBuilder(
      animation: _glow,
      builder: (_, __) {
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white38, width: 2.5),
            boxShadow: [
              BoxShadow(
                color: Colors.white.withOpacity(0.35),
                blurRadius: _glow.value,
                spreadRadius: _glow.value / 3,
              ),
            ],
          ),
          child: Center(
            child: Text(
              _formatTime(),
              style: const TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 5,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _controlButtons() {
    final hasTime = _stopwatch.elapsedMilliseconds > 0;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _actionBtn("开始", !_stopwatch.isRunning, Colors.greenAccent, _start),
        const SizedBox(width: 25),
        _actionBtn("停止", _stopwatch.isRunning, Colors.redAccent, _stop),
        const SizedBox(width: 25),
        _actionBtn(
          "重置",
          hasTime,
          hasTime ? Colors.orangeAccent : Colors.grey,
          _reset,
        ),
      ],
    );
  }

  Widget _actionBtn(
    String text,
    bool enabled,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        decoration: BoxDecoration(
          color: enabled ? color : color.withOpacity(0.4),
          borderRadius: BorderRadius.circular(20),
          boxShadow: enabled
              ? [BoxShadow(color: color.withOpacity(0.6), blurRadius: 15)]
              : null,
        ),
        child: Text(
          text,
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
