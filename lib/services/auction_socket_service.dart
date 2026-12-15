import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

class AuctionSocketService {
  static final AuctionSocketService _instance = AuctionSocketService._internal();
  factory AuctionSocketService() => _instance;
  AuctionSocketService._internal();

  IO.Socket? socket;

  final String serverUrl = 'https://ipl-auction-backend-pk30.onrender.com';

  void initSocket({
    required Function(Map<String, dynamic>) onRoomUpdated,
    required Function(Map<String, dynamic>) onAuctionStarted,
    required Function(Map<String, dynamic>) onNewPlayer,
    required Function(int) onTimerTick,
    required Function(Map<String, dynamic>) onBidPlaced,
    required Function(Map<String, dynamic>) onPlayerSold,
    required Function(Map<String, dynamic>) onPlayerUnsold,
    required Function(Map<String, dynamic>) onAuctionEnded,
    required Function(String) onError,
  }) {
    // If already connected, do NOT dispose or reconnect, just update the listeners!
    if (socket != null && socket!.connected) {
      debugPrint('⚡ Socket already connected, updating listeners...');
      _attachListeners(
        onRoomUpdated: onRoomUpdated,
        onAuctionStarted: onAuctionStarted,
        onNewPlayer: onNewPlayer,
        onTimerTick: onTimerTick,
        onBidPlaced: onBidPlaced,
        onPlayerSold: onPlayerSold,
        onPlayerUnsold: onPlayerUnsold,
        onAuctionEnded: onAuctionEnded,
        onError: onError,
      );
      return;
    }

    // Clean up if closed or null
    socket?.offAny();

    socket = IO.io(
      serverUrl,
      IO.OptionBuilder()
          .setTransports(['websocket']) // Use websocket directly
          .disableAutoConnect()
          .enableReconnection()
          .setReconnectionAttempts(10)
          .setReconnectionDelay(2000)
          .build(),
    );

    _attachListeners(
      onRoomUpdated: onRoomUpdated,
      onAuctionStarted: onAuctionStarted,
      onNewPlayer: onNewPlayer,
      onTimerTick: onTimerTick,
      onBidPlaced: onBidPlaced,
      onPlayerSold: onPlayerSold,
      onPlayerUnsold: onPlayerUnsold,
      onAuctionEnded: onAuctionEnded,
      onError: onError,
    );

    socket!.connect();
  }

  void _attachListeners({
    required Function(Map<String, dynamic>) onRoomUpdated,
    required Function(Map<String, dynamic>) onAuctionStarted,
    required Function(Map<String, dynamic>) onNewPlayer,
    required Function(int) onTimerTick,
    required Function(Map<String, dynamic>) onBidPlaced,
    required Function(Map<String, dynamic>) onPlayerSold,
    required Function(Map<String, dynamic>) onPlayerUnsold,
    required Function(Map<String, dynamic>) onAuctionEnded,
    required Function(String) onError,
  }) {
    if (socket == null) return;

    // Remove existing event listeners to avoid duplicates
    socket!.off('connect');
    socket!.off('disconnect');
    socket!.off('connect_error');
    socket!.off('room_created');
    socket!.off('room_updated');
    socket!.off('auction_started');
    socket!.off('new_player_round');
    socket!.off('timer_tick');
    socket!.off('bid_placed');
    socket!.off('player_sold');
    socket!.off('player_unsold');
    socket!.off('auction_ended');
    socket!.off('bid_rejected');
    socket!.off('error');

    socket!.onConnect((_) {
      debugPrint('⚡ Connected to Auction Server: ${socket?.id}');
    });

    socket!.onDisconnect((reason) {
      debugPrint('🔌 Disconnected: $reason');
    });

    socket!.onConnectError((err) {
      debugPrint('❌ Connection Error: $err');
    });

    socket!.on('room_created', (data) => onRoomUpdated(Map<String, dynamic>.from(data['room'])));
    socket!.on('room_updated', (data) => onRoomUpdated(Map<String, dynamic>.from(data)));
    socket!.on('auction_started', (data) => onAuctionStarted(Map<String, dynamic>.from(data)));
    socket!.on('new_player_round', (data) => onNewPlayer(Map<String, dynamic>.from(data)));
    socket!.on('timer_tick', (data) => onTimerTick(data['timer']));
    socket!.on('bid_placed', (data) => onBidPlaced(Map<String, dynamic>.from(data)));
    socket!.on('player_sold', (data) => onPlayerSold(Map<String, dynamic>.from(data)));
    socket!.on('player_unsold', (data) => onPlayerUnsold(Map<String, dynamic>.from(data)));
    socket!.on('auction_ended', (data) => onAuctionEnded(Map<String, dynamic>.from(data)));
    socket!.on('bid_rejected', (msg) => onError(msg.toString()));
    socket!.on('error', (msg) => onError(msg.toString()));
  }

  void createRoom(String userName) {
    if (socket?.connected == true) {
      socket!.emit('create_room', {'userName': userName});
    } else {
      socket?.once('connect', (_) {
        socket!.emit('create_room', {'userName': userName});
      });
    }
  }

  void joinRoom(String roomCode, String userName) {
    if (socket?.connected == true) {
      socket!.emit('join_room', {'roomCode': roomCode.trim().toUpperCase(), 'userName': userName});
    } else {
      socket?.once('connect', (_) {
        socket!.emit('join_room', {'roomCode': roomCode.trim().toUpperCase(), 'userName': userName});
      });
    }
  }

  void selectTeam(String roomCode, String teamId) {
    socket?.emit('select_team', {'roomCode': roomCode, 'teamId': teamId});
  }

  void startAuction(String roomCode) {
    socket?.emit('start_auction', {'roomCode': roomCode});
  }

  void placeBid(String roomCode) {
    socket?.emit('place_bid', {'roomCode': roomCode});
  }
}