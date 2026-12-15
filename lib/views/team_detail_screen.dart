import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../utils/auction_assets.dart';

class TeamDetailScreen extends StatefulWidget {
  final String teamId;

  const TeamDetailScreen({Key? key, required this.teamId}) : super(key: key);

  @override
  _TeamDetailScreenState createState() => _TeamDetailScreenState();
}

class _TeamDetailScreenState extends State<TeamDetailScreen> with SingleTickerProviderStateMixin {
  final String baseUrl = 'https://ipl-auction-backend-pk30.onrender.com/api/ipl/teams-2027';
  Map<String, dynamic>? teamData;
  bool isLoading = true;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchTeamDetail();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchTeamDetail() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/${widget.teamId}'));
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        setState(() {
          teamData = body['data'];
          isLoading = false;
        });
      }
    } catch (_) {
      setState(() => isLoading = false);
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

  Widget _buildPlayerAvatar(String name) {
    final initials = name.trim().split(' ').map((e) => e.isNotEmpty ? e[0] : '').take(2).join();
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF1F293D),
        border: Border.all(color: const Color(0xFFFFB300).withOpacity(0.5)),
      ),
      alignment: Alignment.center,
      child: Text(
        initials.isEmpty ? '🏏' : initials,
        style: GoogleFonts.teko(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFFFFB300)),
      ),
    );
  }

  Widget _buildPlayerList(List<dynamic> players, {required bool isRetained}) {
    if (players.isEmpty) {
      return Center(
        child: Text(
          'No players in this section',
          style: GoogleFonts.inter(color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: players.length,
      itemBuilder: (context, index) {
        final p = players[index];
        final name = p['name'] ?? '';
        final isOverseas = p['isOverseas'] == true;
        final movement = p['movement'] ?? '';
        final photoUrl = AuctionAssets.getPlayerImage(name);

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF141A29),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
          ),
          child: Row(
            children: [
              // Player Photo or Initials
              SizedBox(
                width: 50,
                height: 50,
                child: photoUrl != null
                    ? Image.network(
                  photoUrl,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => _buildPlayerAvatar(name),
                )
                    : _buildPlayerAvatar(name),
              ),
              const SizedBox(width: 14),

              // Player Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        if (isOverseas)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.blueAccent.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              '✈️ OS',
                              style: TextStyle(color: Colors.blueAccent, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      movement,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: isRetained ? Colors.greenAccent : Colors.redAccent.shade100,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading || teamData == null) {
      return const Scaffold(
        backgroundColor: Color(0xFF0A0E17),
        body: Center(child: CircularProgressIndicator(color: Color(0xFFFFB300))),
      );
    }

    final code = teamData!['shortName'] ?? '';
    final name = teamData!['name'] ?? '';
    final color = _parseColor(teamData!['color']);
    final venue = teamData!['venue'] ?? '';
    final purse = teamData!['purse'] ?? {};
    final remaining = purse['remaining'] ?? 0;
    final allPlayers = (teamData!['players'] as List? ?? []);

    final retainedPlayers = allPlayers.where((p) => p['status'] == 'Retained').toList();
    final releasedPlayers = allPlayers.where((p) => p['status'] == 'Released').toList();

    final logoUrl = AuctionAssets.getTeamLogo(code);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E17),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              expandedHeight: 220,
              pinned: true,
              backgroundColor: const Color(0xFF101522),
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color.withOpacity(0.4), const Color(0xFF0A0E17)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.network(
                            logoUrl,
                            height: 72,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => Icon(Icons.shield, color: color, size: 60),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            name,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.teko(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              height: 1.1,
                            ),
                          ),
                          Text(
                            'Purse Remaining: ₹$remaining Cr',
                            style: GoogleFonts.teko(
                              fontSize: 18,
                              color: const Color(0xFFFFB300),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              bottom: TabBar(
                controller: _tabController,
                indicatorColor: const Color(0xFFFFB300),
                indicatorWeight: 3,
                labelColor: const Color(0xFFFFB300),
                unselectedLabelColor: Colors.grey,
                labelStyle: GoogleFonts.teko(fontSize: 18, fontWeight: FontWeight.bold),
                tabs: [
                  Tab(text: 'RETAINED SQUAD (${retainedPlayers.length})'),
                  Tab(text: 'RELEASED POOL (${releasedPlayers.length})'),
                ],
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildPlayerList(retainedPlayers, isRetained: true),
            _buildPlayerList(releasedPlayers, isRetained: false),
          ],
        ),
      ),
    );
  }
}