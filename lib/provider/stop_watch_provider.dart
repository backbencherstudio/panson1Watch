import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:socket_io_client/socket_io_client.dart' as IO;

import '../model/stop_watch_model.dart';

class StopWatchProvider extends ChangeNotifier {
  String? apiUrl;
  bool isRender = false;
  bool _isDisposed = false;

  String _errorMessage ="";
  String get errorMessage => _errorMessage;

  IO.Socket? socket;

  StopWatchProvider() {
    fetchConfig();
  }

  Future<void> fetchConfig() async {
    try {
      final response = await http.get(
        Uri.parse("http://31.97.214.154:5001/api/info"),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final model = StopWatchModel.fromJson(json);

        apiUrl = model.data?.url;
        isRender = model.data?.isRender ?? false;

        debugPrint("Fetched URL: $apiUrl");
        debugPrint("Fetched isRender: $isRender");

        if (!_isDisposed) notifyListeners();

        _connectSocket();
      }
    } catch (e) {
      debugPrint("Error fetching config: $e");
      Future.delayed(const Duration(seconds: 4), () {
        if (!_isDisposed) fetchConfig();
      });
    }
  }

  void _connectSocket() {
    socket?.clearListeners();
    socket?.disconnect();
    socket?.dispose();

    socket = IO.io(
      'http://31.97.214.154:5001',
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .setReconnectionAttempts(999)
          .setReconnectionDelay(1000)
          .setTimeout(10000)
          .build(),
    );

    if (kDebugMode) {
      socket!.onAny((event, data) {
        debugPrint("Socket Event → $event: $data");
        _errorMessage = "$event: $data";
      });
    }

    socket!.onConnect((_) {
      debugPrint("Socket Connected to Server");
    });

    socket!.on('urlUpdated', (data) {
      debugPrint("Received urlUpdated event: $data");

      // data comes as: { url: { id, url, is_render, ... } }
      final urlData = data['url'];
      if (urlData == null) return;

      final String? newUrl = urlData['url'];
      final bool? newIsRender = urlData['is_render'];

      bool shouldNotify = false;

      bool updatedUrl = false;
      bool updatedRender = false;

      if (newUrl != null && newUrl != apiUrl) {
        apiUrl = newUrl;
        updatedUrl = true;
      }

      if (newIsRender != null && newIsRender != isRender) {
        isRender = newIsRender;
        updatedRender = true;
      }

      if ((updatedUrl || updatedRender) && !_isDisposed) {
        debugPrint("UI Update → isRender: $isRender | URL: $apiUrl");
        notifyListeners();
      }
    });

    socket!.onConnectError((err) => debugPrint("Socket Connect Error: $err"));
    socket!.onError((err) => debugPrint("Socket Error: $err"));
    socket!.onDisconnect((_) => debugPrint("Socket Disconnected – Will reconnect..."));

    socket!.connect();
  }

  @override
  void dispose() {
    _isDisposed = true;
    socket?.clearListeners();
    socket?.disconnect();
    socket?.dispose();
    super.dispose();
  }
}