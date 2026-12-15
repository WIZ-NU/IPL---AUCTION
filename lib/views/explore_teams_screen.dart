import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../utils/auction_assets.dart';
import 'team_detail_screen.dart';

class ExploreTeamsScreen extends StatefulWidget {
  const ExploreTeamsScreen({Key? key}) : super(key: key);

  @override
  _ExploreTeamsScreenState createState() => _ExploreTeamsScreenState();
}

class _ExploreTeamsScreenState extends State<ExploreTeamsScreen> {
  // ⚠️ Use your laptop Wi-Fi IP or 10.0.2.2 for emulator
  final String apiUrl = 'https://ipl-auction-backend-pk30.onrender.com/api/ipl/teams-2027';
  List<dynamic> teams = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchTeams();
  }

  Future<void> _fetchTeams() async {
    try {
      final res = await http.get(Uri.parse(apiUrl));
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        setState(() {
          teams = body['data'] ?? [];
          isLoading = false;
        });
      }
    } catch (e) {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E17),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'IPL 2027 FRANCHISES',
          style: GoogleFonts.teko(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            color: Colors.white,
          ),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFFFB300)))
          : ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        itemCount: teams.length,
        itemBuilder: (context, index) {
          final team = teams[index];
          final code = team['shortName'] ?? '';
          final name = team['name'] ?? '';
          final color = _parseColor(team['color']);
          final venue = team['venue'] ?? 'India';
          final purse = team['purse'] ?? {};
          final remaining = purse['remaining'] ?? 0;
          final availableSlots = purse['availableSlots'] ?? 0;
          final logoUrl = AuctionAssets.getTeamLogo(code);

          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TeamDetailScreen(teamId: team['id'] ?? team['_id']),
                ),
              );
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF141A29),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: color.withOpacity(0.35), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.12),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: Stack(
                children: [
                  // Subtle large watermark of team logo in background
                  Positioned(
                    right: -10,
                    bottom: -10,
                    child: Opacity(
                      opacity: 0.08,
                      child: Image.network(
                        logoUrl,
                        width: 130,
                        height: 130,
                        errorBuilder: (_, __, ___) => const SizedBox(),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        // Team Official Logo
                        Container(
                          width: 64,
                          height: 64,
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white12),
                          ),
                          child: Image.network(
                            logoUrl,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) =>
                                Icon(Icons.shield, color: color, size: 36),
                          ),
                        ),
                        const SizedBox(width: 16),

                        // Team Details
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    code,
                                    style: GoogleFonts.teko(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: color,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.inter(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                venue,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.inter(
                                  fontSize: 11,
                                  color: Colors.grey.shade400,
                                ),
                              ),
                              const SizedBox(height: 10),

                              // Purse & Slots Tags
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFB300).withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      'Purse: ₹$remaining Cr',
                                      style: GoogleFonts.teko(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFFFFB300),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    'Slots: $availableSlots',
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white70,
                                    ),
                                  ),
                                ],
                              )
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white38, size: 16),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ).animate().fadeIn(duration: 250.ms, delay: (index * 40).ms);
        },
      ),
    );
  }
}