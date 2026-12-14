import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:tournament/utils/auction_assets.dart';
import '../services/auction_socket_service.dart';
import 'auction_arena_screen.dart';

class AuctionLobbyScreen extends StatefulWidget {
  final String userName;
  final String? initialRoomCode; // null if creating

  const AuctionLobbyScreen({Key? key, required this.userName, this.initialRoomCode}) : super(key: key);

  @override
  _AuctionLobbyScreenState createState() => _AuctionLobbyScreenState();
}

class _AuctionLobbyScreenState extends State<AuctionLobbyScreen> {
  final socketService = AuctionSocketService();
  Map<String, dynamic>? roomState;
  String? myTeamId;

  @override
  void initState() {
    super.initState();
    _initSocket();
  }

  void _initSocket() {
    socketService.initSocket(
      onRoomUpdated: (room) {
        if (mounted) {
          setState(() {
            roomState = room;
            final p = (room['players'] as List).firstWhere(
                  (element) => element['socketId'] == socketService.socket?.id,
              orElse: () => null,
            );
            if (p != null) myTeamId = p['teamId'];
          });
        }
      },
      onAuctionStarted: (room) {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => AuctionArenaScreen(
                roomCode: roomState!['code'],
                myTeamId: myTeamId,
                initialRoom: room,
              ),
            ),
          );
        }
      },
      onNewPlayer: (_) {},
      onTimerTick: (_) {},
      onBidPlaced: (_) {},
      onPlayerSold: (_) {},
      onPlayerUnsold: (_) {},
      onAuctionEnded: (_) {},
      onError: (err) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(err),
          backgroundColor: Colors.redAccent,
        ));
      },
    );

    if (widget.initialRoomCode == null) {
      socketService.createRoom(widget.userName);
    } else {
      socketService.joinRoom(widget.initialRoomCode!, widget.userName);
    }
  }

  Color _parseColor(String? hexString) {
    try {
      final hex = hexString?.replaceAll('#', '') ?? '004BA0';
      return Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      return const Color(0xFF004BA0);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (roomState == null) {
      return const Scaffold(
        backgroundColor: Color(0xFF0F141C),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFFFFB300)),
        ),
      );
    }

    final isHost = roomState!['hostId'] == socketService.socket?.id;
    final Map<String, dynamic> teams = roomState!['teams'] ?? {};
    final String roomCode = roomState!['code'] ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E17),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('AUCTION LOBBY', style: GoogleFonts.teko(fontSize: 26, letterSpacing: 2, fontWeight: FontWeight.bold, color: Colors.white)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Room Code Header Banner
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF1B2333), Color(0xFF0D121D)]),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.share_rounded, color: Color(0xFFFFB300), size: 22),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('ROOM CODE', style: GoogleFonts.inter(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
                      Text(roomCode, style: GoogleFonts.teko(fontSize: 24, letterSpacing: 3, fontWeight: FontWeight.bold, color: Colors.white)),
                    ],
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.copy_rounded, color: Colors.white70),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: roomCode));
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Room code copied!')));
                    },
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF23304A),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.casino_outlined, size: 18, color: Color(0xFFFFB300)),
                    label: Text('Random', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white)),
                    onPressed: () => socketService.selectTeam(roomCode, 'RANDOM'),
                  )
                ],
              ),
            ),

            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('SELECT YOUR FRANCHISE', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.grey.shade400, letterSpacing: 1.2)),
              ),
            ),
            const SizedBox(height: 8),

            // Teams Grid
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.2,
                ),
                itemCount: teams.keys.length,
                  // Inside GridView.builder in lobby_screen.dart:
                  itemBuilder: (context, index) {
                    final key = teams.keys.elementAt(index);
                    final team = teams[key];
                    final isSelectedByMe = myTeamId == key;
                    final isBot = team['isBot'] == true;
                    final color = _parseColor(team['color']);
                    final logoUrl = AuctionAssets.getTeamLogo(key);

                    return GestureDetector(
                      onTap: () {
                        if (isBot || isSelectedByMe) {
                          socketService.selectTeam(roomCode, key);
                        }
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF141A29),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isSelectedByMe ? const Color(0xFFFFB300) : color.withOpacity(0.4),
                            width: isSelectedByMe ? 2.5 : 1,
                          ),
                          boxShadow: isSelectedByMe
                              ? [BoxShadow(color: const Color(0xFFFFB300).withOpacity(0.3), blurRadius: 12, spreadRadius: 1)]
                              : [],
                        ),
                        child: Stack(
                          children: [
                            // Background Faded Logo Watermark
                            Positioned(
                              right: -8,
                              bottom: -8,
                              child: Opacity(
                                opacity: 0.18,
                                child: Image.network(
                                  logoUrl,
                                  width: 72,
                                  height: 72,
                                  errorBuilder: (_, __, ___) => const SizedBox(),
                                ),
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    // Team Logo Avatar + Code
                                    Row(
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(8),
                                          child: Image.network(
                                            logoUrl,
                                            width: 28,
                                            height: 28,
                                            fit: BoxFit.contain,
                                            errorBuilder: (_, __, ___) => const Icon(Icons.shield, color: Colors.white54, size: 24),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(key, style: GoogleFonts.teko(fontSize: 20, color: color, fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: isBot ? Colors.white.withOpacity(0.08) : Colors.green.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        isBot ? 'BOT' : (isSelectedByMe ? 'YOU' : 'TAKEN'),
                                        style: GoogleFonts.inter(
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold,
                                          color: isBot ? Colors.grey : (isSelectedByMe ? const Color(0xFFFFB300) : Colors.greenAccent),
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                                const Spacer(),
                                Text(
                                  team['teamName'] ?? '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '₹${team['purse']} Cr',
                                  style: GoogleFonts.teko(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFFFFB300)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }
              ),
            ),

            // Start Auction CTA (Host only)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isHost ? const Color(0xFFFFB300) : const Color(0xFF1B2333),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: isHost ? () => socketService.startAuction(roomCode) : null,
                  child: Text(
                    isHost ? 'START LIVE AUCTION' : 'WAITING FOR HOST TO START...',
                    style: GoogleFonts.teko(fontSize: 20, letterSpacing: 1.5, fontWeight: FontWeight.bold, color: isHost ? Colors.black : Colors.white54),
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}