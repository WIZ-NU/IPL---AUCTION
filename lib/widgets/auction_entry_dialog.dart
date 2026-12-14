import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tournament/views/lobby_screen.dart';

void showAuctionEntryDialog(BuildContext context, {required String defaultUserName}) {
  final TextEditingController nameController = TextEditingController(text: defaultUserName);
  final TextEditingController codeController = TextEditingController();

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF141A29),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (context) {
      return Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'IPL MULTIPLAYER AUCTION',
              textAlign: TextAlign.center,
              style: GoogleFonts.teko(
                fontSize: 28,
                letterSpacing: 1.5,
                fontWeight: FontWeight.bold,
                color: const Color(0xFFFFB300),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Bid against real players or AI bots in real time!',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 24),

            // Player Name Field
            TextField(
              controller: nameController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Your Name / Nickname',
                labelStyle: const TextStyle(color: Colors.grey),
                prefixIcon: const Icon(Icons.person_outline, color: Color(0xFFFFB300)),
                filled: true,
                fillColor: const Color(0xFF1B2333),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 16),

            // BUTTON 1: CREATE NEW ROOM
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFB300),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.add_circle_outline, color: Colors.black),
                label: Text(
                  'CREATE NEW ROOM (BE HOST)',
                  style: GoogleFonts.teko(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black, letterSpacing: 1.2),
                ),
                onPressed: () {
                  final name = nameController.text.trim();
                  if (name.isEmpty) return;

                  Navigator.pop(context); // Close bottom sheet
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AuctionLobbyScreen(
                        userName: name,
                        initialRoomCode: null, // null triggers Create Room
                      ),
                    ),
                  );
                },
              ),
            ),

            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Row(
                children: [
                  Expanded(child: Divider(color: Colors.white12)),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text('OR JOIN EXISTING', style: TextStyle(color: Colors.grey, fontSize: 12)),
                  ),
                  Expanded(child: Divider(color: Colors.white12)),
                ],
              ),
            ),

            // Room Code Field
            TextField(
              controller: codeController,
              textCapitalization: TextCapitalization.characters,
              style: GoogleFonts.teko(fontSize: 20, letterSpacing: 3, color: Colors.white),
              decoration: InputDecoration(
                hintText: 'ENTER 6-DIGIT ROOM CODE',
                hintStyle: GoogleFonts.inter(fontSize: 13, letterSpacing: 1, color: Colors.grey.shade600),
                prefixIcon: const Icon(Icons.tag, color: Colors.white70),
                filled: true,
                fillColor: const Color(0xFF1B2333),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 12),

            // BUTTON 2: JOIN ROOM
            SizedBox(
              height: 50,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFFFB300), width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(
                  'JOIN ROOM',
                  style: GoogleFonts.teko(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFFFFB300), letterSpacing: 1.2),
                ),
                onPressed: () {
                  final name = nameController.text.trim();
                  final code = codeController.text.trim().toUpperCase();
                  if (name.isEmpty || code.isEmpty) return;

                  Navigator.pop(context); // Close bottom sheet
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AuctionLobbyScreen(
                        userName: name,
                        initialRoomCode: code, // joins with this code
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      );
    },
  );
}