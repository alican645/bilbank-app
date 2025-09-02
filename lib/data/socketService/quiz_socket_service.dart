import 'dart:developer';

import 'package:socket_io_client/socket_io_client.dart' as IO;

class QuizSocketService {
  static final QuizSocketService _instance = QuizSocketService._internal();
  factory QuizSocketService() => _instance;
  QuizSocketService._internal();

  IO.Socket? _socket;
  String? _token;

  Function(String event, dynamic data)? _notifierCallback;

  void setNotifierCallback(Function(String, dynamic) callback) {
    _notifierCallback = callback;
  }

  /// Bağlı olup olmadığını kontrol et
  bool get isConnected => _socket?.connected ?? false;

  /// Socket'i başlat
  void initSocket({required String token}) {
    _token = token;

    if (_socket != null && _socket!.connected) return;

    _socket = IO.io(
      'http://localhost:3000/quiz', // <-- sunucu IP/port uyarlamalı
      IO.OptionBuilder()
          .setTransports(['websocket']) // only websocket
          .enableForceNew()
          .enableReconnection()
          .setExtraHeaders({'Authorization': token}) // header token
          .setQuery({'token': token}) // query token
          .build(),
    );

    _registerListeners();
  }

  /// Socket bağlantısını başlat
  void connect() {
    _socket?.connect();
  }

  /// Bağlantıyı kes
  void disconnect() {
    _socket?.disconnect();
  }

  /// Odaya katıl
  void joinRoom(String roomId) {
    _socket?.emit('joinRoom', {'roomId': roomId});
  }

  /// Odadan çık
  void leaveRoom(String roomId) {
    _socket?.emit('leaveRoom', {'roomId': roomId});
  }

  /// Odayı başlat (admin/test için)
  void startRoom(String roomId, {Map<String, dynamic>? meta}) {
    _socket?.emit('startRoom', {'roomId': roomId, 'meta': meta ?? {}});
  }

  /// Odayı bitir (admin/test için)
  void endRoom(String roomId, {String reason = 'finished'}) {
    _socket?.emit('endRoom', {'roomId': roomId, 'reason': reason});
  }

  void answer(String roomId, String questionId,bool answer,int wheelMultiplier) {
    _socket?.emit('answer', {'roomId': roomId,'questionId': questionId, 'answer': answer,'wheelMultiplier':wheelMultiplier});
  }

  void getRank(String roomId) {
    _socket?.emit('getRank', {'roomId': roomId});

    _socket?.on('rankResult', (data) {
      log('🔥 Rank Result: $data', name: 'SocketEvent.rankResult');
      _notifierCallback?.call('rankResult', data);
    });
  }


  void _registerListeners() {
    _socket?.onConnect((_) {
      log('✅ Socket connected: ${_socket?.id}', name: 'SocketService');
    });

    _socket?.onDisconnect((_) {
      log('❌ Socket disconnected', name: 'SocketService');
    });

    _socket?.onConnectError((error) {
      log('⚠️ Connect error: $error', name: 'SocketService');
    });

    _socket?.onError((error) {
      log('❌ Socket error: $error', name: 'SocketService');
    });

    // --- Sunucudan gelen event'ler ---
    _socket?.on('hello', (data) {
      log('👋 Hello: $data', name: 'SocketEvent.hello');
      _notifierCallback?.call('hello', data);
    });

    _socket?.on('joined', (data) {
      log('🎉 Joined room: $data', name: 'SocketEvent.joined');
      _notifierCallback?.call('joined', data);
    });

    _socket?.on('left', (data) {
      log('👋 Left room: $data', name: 'SocketEvent.left');
      _notifierCallback?.call('left', data);
    });

    _socket?.on('userJoined', (data) {
      log('👤 User joined: $data', name: 'SocketEvent.userJoined');
      _notifierCallback?.call('userJoined', data);
    });

    _socket?.on('userLeft', (data) {
      log('🚪 User left: $data', name: 'SocketEvent.userLeft');
      _notifierCallback?.call('userLeft', data);
    });

    _socket?.on('roomStarted', (data) {
      log('🚀 Room started: $data', name: 'SocketEvent.roomStarted');
      _notifierCallback?.call('roomStarted', data);
    });

    _socket?.on('intervalTimeLeft', (data) {
      log('🛑 Interval Time Left: $data', name: 'SocketEvent.intervalTimeLeft');
      _notifierCallback?.call('intervalTimeLeft', data);
    });

    _socket?.on('intervalPing', (data) {
      log('⏳ Interval ping: $data', name: 'SocketEvent.intervalPing');
      _notifierCallback?.call('intervalPing', data);
    });

    _socket?.on('started', (data) {
      log('🔥 Room is already running: $data', name: 'SocketEvent.started');
      _notifierCallback?.call('started', data);
    });

    _socket?.on('timeLeft', (data) {
      log('🔥 Time Left: $data', name: 'SocketEvent.timeLeft');
      _notifierCallback?.call('timeLeft', data);
    });

    _socket?.on('answerResult', (data) {
      log('🔥 Answer Result: $data', name: 'SocketEvent.answerResult');
      _notifierCallback?.call('answerResult', data);
    });

    _socket?.on('score', (data) {
      log('🔥 score: $data', name: 'SocketEvent.score');
      _notifierCallback?.call('score', data);
    });

    _socket?.on('rankResult', (data) {
      log('🔥 Rank Result: $data', name: 'SocketEvent.rankResult');
      _notifierCallback?.call('rankResult', data);
    });

  }
}
