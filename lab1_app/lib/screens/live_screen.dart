import 'dart:async';
import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

enum ConnectionBannerState { connecting, live, disconnected }

class LiveScreen extends StatefulWidget {
  const LiveScreen({super.key});

  @override
  State<LiveScreen> createState() => _LiveScreenState();
}

class _LiveScreenState extends State<LiveScreen> {
  static const int _maxMessages = 50;
  final TextEditingController _controller = TextEditingController();
  final List<String> _messages = [];

  WebSocketChannel? _channel;
  StreamSubscription? _subscription;
  ConnectionBannerState _status = ConnectionBannerState.connecting;
  Timer? _reconnectTimer;

  @override
  void initState() {
    super.initState();
    _connect();
  }

  Future<void> _connect() async {
    _reconnectTimer?.cancel();
    if (!mounted) return;
    setState(() => _status = ConnectionBannerState.connecting);

    try {
      final channel = WebSocketChannel.connect(
        Uri.parse('ws://10.0.2.2:8080/echo'),
      );
      await channel.ready;
      if (!mounted) {
        await channel.sink.close();
        return;
      }

      _channel = channel;
      setState(() => _status = ConnectionBannerState.live);

      _subscription = channel.stream.listen(
        (data) {
          if (!mounted) return;
          setState(() {
            _messages.insert(0, data.toString());
            if (_messages.length > _maxMessages) {
              _messages.removeLast();
            }
          });
        },
        onError: (_) => _handleDisconnect(),
        onDone: _handleDisconnect,
      );
    } catch (_) {
      _handleDisconnect();
    }
  }

  void _handleDisconnect() {
    if (!mounted) return;
    setState(() => _status = ConnectionBannerState.disconnected);
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 3), _connect);
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty || _status != ConnectionBannerState.live) return;
    _channel?.sink.add(text);
    _controller.clear();
  }

  @override
  void dispose() {
    _reconnectTimer?.cancel();
    _subscription?.cancel();
    _channel?.sink.close();
    _controller.dispose();
    super.dispose();
  }

  Color _bannerColor() {
    switch (_status) {
      case ConnectionBannerState.connecting:
        return Colors.orange;
      case ConnectionBannerState.live:
        return Colors.green;
      case ConnectionBannerState.disconnected:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Live WebSocket')),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: _bannerColor(),
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
            child: Text(
              'Status: ${_status.name.toUpperCase()}',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: ListView.builder(
              reverse: true,
              itemCount: _messages.length,
              itemBuilder: (context, index) => ListTile(
                title: Text(_messages[index]),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(hintText: 'Send echo message...'),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _status == ConnectionBannerState.live ? _sendMessage : null,
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}