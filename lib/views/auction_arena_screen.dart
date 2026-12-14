import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lottie/lottie.dart';
import 'package:tournament/utils/auction_assets.dart';
import '../services/auction_socket_service.dart';

class AuctionArenaScreen extends StatefulWidget {
  final String roomCode;
  final String? myTeamId;
  final Map<String, dynamic> initialRoom;

  const AuctionArenaScreen({
    Key? key,
    required this.roomCode,
    this.myTeamId,
    required this.initialRoom,
  }) : super(key: key);

  @override
  _AuctionArenaScreenState createState() => _AuctionArenaScreenState();
}

class _AuctionArenaScreenState extends State<AuctionArenaScreen>
    with TickerProviderStateMixin {
  final socketService = AuctionSocketService();

  Map<String, dynamic>? currentPlayer;
  double currentBid = 2.0;
  String? highestTeam;
  String? highestTeamName;
  int timer = 10;
  double nextIncrement = 0.20;

  // Outcome state
  bool isOutcomeActive = false;
  bool isSold = false;
  String outcomeTitle = '';
  String outcomeSubtitle = '';

  Map<String, dynamic> teams = {};

  @override
  void initState() {
    super.initState();
    teams = widget.initialRoom['teams'] ?? {};
    _setupAuctionListeners();
  }

  void _setupAuctionListeners() {
    socketService.initSocket(
      onRoomUpdated: (r) => setState(() => teams = r['teams'] ?? teams),
      onAuctionStarted: (_) {},
      onNewPlayer: (data) {
        setState(() {
          isOutcomeActive = false;
          currentPlayer = data['player'];
          currentBid = (data['currentBid'] as num).toDouble();
          highestTeam = data['highestTeam'];
          highestTeamName = null;
          timer = data['timer'] ?? 10;
          nextIncrement = (data['nextIncrement'] as num).toDouble();
        });
      },
      onTimerTick: (t) => setState(() => timer = t),
      onBidPlaced: (data) {
        setState(() {
          highestTeam = data['highestTeam'];
          highestTeamName = data['teamName'];
          currentBid = (data['currentBid'] as num).toDouble();
          nextIncrement = (data['nextIncrement'] as num).toDouble();
          timer = data['timer'] ?? 10;
        });
      },
      onPlayerSold: (data) {
        setState(() {
          isOutcomeActive = true;
          isSold = true;
          outcomeTitle = 'SOLD TO ${data['teamName']}!';
          outcomeSubtitle = 'Winning Bid: ₹${data['soldPrice']} Cr';
        });
      },
      onPlayerUnsold: (data) {
        setState(() {
          isOutcomeActive = true;
          isSold = false;
          outcomeTitle = 'UNSOLD!';
          outcomeSubtitle = 'No bids placed for this player.';
        });
      },
      onAuctionEnded: (data) => _showEndAuctionDialog(data),
      onError: (msg) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: Colors.redAccent),
        );
      },
    );
  }

  void _showEndAuctionDialog(Map<String, dynamic> data) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF141A29),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'AUCTION COMPLETED',
          style: GoogleFonts.teko(color: const Color(0xFFFFB300), fontSize: 28),
        ),
        content: const Text(
          'All released players have passed through the hammer!',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFB300),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'VIEW SUMMARY',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInitialsAvatar(String name) {
    final initials = name.trim().split(' ').map((e) => e.isNotEmpty ? e[0] : '').take(2).join();
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [Color(0xFF2E3D59), Color(0xFF141A29)],
        ),
        border: Border.all(color: const Color(0xFFFFB300).withOpacity(0.6), width: 1.5),
      ),
      alignment: Alignment.center,
      child: Text(
        initials.isEmpty ? '🏏' : initials,
        style: GoogleFonts.teko(fontSize: 32, fontWeight: FontWeight.bold, color: const Color(0xFFFFB300)),
      ),
    );
  }

  Color _teamColor(String? teamId) {
    if (teamId == null || !teams.containsKey(teamId))
      return const Color(0xFFFFB300);
    final hex = teams[teamId]['color']?.replaceAll('#', '') ?? 'FFB300';
    return Color(int.parse('FF$hex', radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    final myTeam = widget.myTeamId != null ? teams[widget.myTeamId] : null;
    final isOverseas = currentPlayer?['isOverseas'] == true;

    return Scaffold(
      backgroundColor: const Color(0xFF090D15),
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar: My Team Purse Status
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF111723),
                border: Border(
                  bottom: BorderSide(color: Colors.white.withOpacity(0.06)),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _teamColor(widget.myTeamId),
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: _teamColor(widget.myTeamId).withOpacity(0.3),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: Text(
                      widget.myTeamId ?? 'SPECTATOR',
                      style: GoogleFonts.teko(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  if (myTeam != null) ...[
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PURSE LEFT',
                          style: GoogleFonts.inter(
                            fontSize: 9,
                            color: Colors.grey,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '₹${myTeam['purse']} Cr',
                          style: GoogleFonts.teko(
                            fontSize: 20,
                            color: const Color(0xFFFFB300),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'SLOTS OPEN',
                          style: GoogleFonts.inter(
                            fontSize: 9,
                            color: Colors.grey,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${myTeam['availableSlots']} (OS: ${myTeam['availableOverseasSlots']})',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            Expanded(
              child: Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Timer Countdown with animated Ring
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 86,
                              height: 86,
                              child: CircularProgressIndicator(
                                value: timer / 10,
                                strokeWidth: 7,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  timer <= 3
                                      ? Colors.redAccent
                                      : const Color(0xFFFFB300),
                                ),
                                backgroundColor: Colors.white10,
                              ),
                            ),
                            Text(
                              '$timer',
                              style: GoogleFonts.teko(
                                fontSize: 38,
                                fontWeight: FontWeight.bold,
                                color: timer <= 3
                                    ? Colors.redAccent
                                    : Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Current Player Card
                        // Inside AuctionArenaScreen inside the Current Player Card Container:
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF1B2333), Color(0xFF101521)],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: Colors.white.withOpacity(0.08)),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 20, offset: const Offset(0, 10)),
                            ],
                          ),
                          child: Column(
                            children: [
                              if (isOverseas)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                  margin: const EdgeInsets.only(bottom: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.blueAccent.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: Colors.blueAccent),
                                  ),
                                  child: Text('✈️ OVERSEAS PLAYER', style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
                                ),

                              // --- PLAYER PHOTO CUTOUT OR STYLIZED INITIALS AVATAR ---
                              // Inside the player card in AuctionArenaScreen:
                              Builder(
                                builder: (_) {
                                  final playerName = currentPlayer?['name'] ?? '';
                                  final imageUrl = AuctionAssets.getPlayerImage(playerName);

                                  if (imageUrl != null) {
                                    return SizedBox(
                                      height: 125,
                                      child: Image.network(
                                        imageUrl,
                                        fit: BoxFit.contain,
                                        loadingBuilder: (_, child, loading) =>
                                        loading == null ? child : const Center(
                                          child: SizedBox(
                                            width: 24,
                                            height: 24,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Color(0xFFFFB300),
                                            ),
                                          ),
                                        ),
                                        // If the network drops or CDN is slow, fallback to the stylized avatar
                                        errorBuilder: (_, __, ___) => _buildInitialsAvatar(playerName),
                                      ),
                                    );
                                  } else {
                                    // Clean initials avatar for uncapped/emerging players
                                    return _buildInitialsAvatar(playerName);
                                  }
                                },
                              ),
                              const SizedBox(height: 8),

                              Text(
                                currentPlayer?['name'] ?? 'PREPARING AUCTION...',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.teko(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white, height: 1.1),
                              ),
                              const SizedBox(height: 2),
                              Text('BASE PRICE: ₹${currentPlayer?['basePrice'] ?? '2.0'} Cr', style: GoogleFonts.inter(fontSize: 13, color: Colors.grey)),
                              const Divider(color: Colors.white12, height: 24),

                              // Current Highest Bid Area
                              Text('CURRENT HIGHEST BID', style: GoogleFonts.inter(fontSize: 11, letterSpacing: 1.5, color: Colors.grey, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text(
                                '₹${currentBid.toStringAsFixed(2)} Cr',
                                style: GoogleFonts.teko(fontSize: 48, fontWeight: FontWeight.bold, color: const Color(0xFFFFB300)),
                              ).animate(key: ValueKey(currentBid)).scale(duration: 200.ms),

                              // Highest Bidder Banner WITH TEAM LOGO
                              if (highestTeam != null)
                                Container(
                                  margin: const EdgeInsets.only(top: 6),
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: _teamColor(highestTeam).withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: _teamColor(highestTeam).withOpacity(0.6)),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Image.network(
                                        AuctionAssets.getTeamLogo(highestTeam!),
                                        width: 22,
                                        height: 22,
                                        errorBuilder: (_, __, ___) => const Icon(Icons.shield, size: 18, color: Colors.white),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Held by $highestTeamName',
                                        style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: _teamColor(highestTeam)),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),

                        const Spacer(),

                        // Primary Action: Bid Button
                        SizedBox(
                          width: double.infinity,
                          height: 62,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFFB300),
                              disabledBackgroundColor: const Color(0xFF23304A),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 10,
                            ),
                            onPressed: (highestTeam == widget.myTeamId)
                                ? null
                                : () => socketService.placeBid(widget.roomCode),
                            child: Text(
                              highestTeam == widget.myTeamId
                                  ? 'YOU ARE HIGHEST BIDDER'
                                  : 'BID ₹${(currentBid + nextIncrement).toStringAsFixed(2)} Cr (+₹$nextIncrement)',
                              style: GoogleFonts.teko(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.2,
                                color: highestTeam == widget.myTeamId
                                    ? Colors.white54
                                    : Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ==========================================
                  // 💥 FULLSCREEN LOTTIE OUTCOME OVERLAY (SOLD / UNSOLD)
                  // ==========================================
                  // ==========================================
                  // 💥 FULLSCREEN LOTTIE OUTCOME OVERLAY (SOLD / UNSOLD)
                  // ==========================================
                  if (isOutcomeActive)
                    Container(
                      color: Colors.black.withOpacity(0.88),
                      child: Center(
                        child: Container(
                          width: 320,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 28,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF141A29),
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: isSold
                                  ? const Color(0xFFFFB300)
                                  : Colors.redAccent,
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    (isSold
                                            ? const Color(0xFFFFB300)
                                            : Colors.redAccent)
                                        .withOpacity(0.3),
                                blurRadius: 30,
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // FREE PUBLIC LOTTIE NETWORK ANIMATIONS
                              SizedBox(
                                height: 140,
                                width: 140,
                                child: isSold
                                    ? Lottie.network(
                                        'https://assets10.lottiefiles.com/packages/lf20_obhph3sh.json',
                                        // Confetti
                                        repeat: true,
                                        errorBuilder: (_, __, ___) =>
                                            const Icon(
                                              Icons.check_circle_outline,
                                              size: 80,
                                              color: Color(0xFFFFB300),
                                            ).animate().scale(),
                                      )
                                    : Lottie.network(
                                        'https://assets9.lottiefiles.com/packages/lf20_h4th9ofg.json',
                                        // Unsold Cross
                                        repeat: false,
                                        errorBuilder: (_, __, ___) =>
                                            const Icon(
                                              Icons.cancel_outlined,
                                              size: 80,
                                              color: Colors.redAccent,
                                            ).animate().shake(),
                                      ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                outcomeTitle,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.teko(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: isSold
                                      ? const Color(0xFFFFB300)
                                      : Colors.redAccent,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                outcomeSubtitle,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ).animate().scale(duration: 350.ms, curve: Curves.easeOutBack),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
