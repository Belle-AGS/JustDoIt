import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../team_crud_template.dart' show DashboardScreen;
import 'competitions_screen.dart';
import 'my_competitions_screen.dart';

// ============================================================================
// JUSTDOIT: HOME SCREEN (Week 8: State Management & Widget Lifecycle)
//
// WHAT THIS SCREEN SHOWS (for your presentation):
// 1. Lifting State Up: HomeScreen OWNS the list of joined competitions
//    (`joinedCompetitions`). Other screens borrow it.
// 2. Widget Lifecycle: initState() runs once at the start, dispose() at the end.
// 3. Passing Data Down: CompetitionsScreen(joinedSoFar: joinedCompetitions)
// 4. Returning Data Up: CompetitionsScreen sends the updated list back with
//    Navigator.pop, and HomeScreen calls setState() to redraw the numbers.
// ============================================================================

class HomeScreen extends StatefulWidget {
  final String userName;

  const HomeScreen({super.key, this.userName = 'Student'});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Single Source of Truth: every competition the user has joined
  List<Map<String, dynamic>> joinedCompetitions = [];

  // LIFECYCLE 1: initState() - runs ONCE when the screen is created
  @override
  void initState() {
    super.initState();
    // ignore: avoid_print
    print('=== LIFECYCLE: HomeScreen born (initState) ===');
    // ignore: avoid_print
    print('Welcome to JustDoIt, ${widget.userName}!');
  }

  // LIFECYCLE 2: dispose() - runs when the screen is closed for good
  @override
  void dispose() {
    // ignore: avoid_print
    print('=== LIFECYCLE: HomeScreen closed (dispose) ===');
    super.dispose();
  }

  // Open the competition list and WAIT for the updated joined list
  Future<void> _openCompetitions() async {
    final updatedList = await Navigator.push<List<Map<String, dynamic>>>(
      context,
      MaterialPageRoute(
        builder: (context) => CompetitionsScreen(joinedSoFar: joinedCompetitions),
      ),
    );

    // If the user came back with a list, save it and redraw the screen
    if (updatedList != null) {
      setState(() {
        joinedCompetitions = List<Map<String, dynamic>>.from(updatedList);
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('You have joined ${joinedCompetitions.length} competition(s)!'),
            backgroundColor: AppColors.navy,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  // Show the list of joined competitions
  void _openMyCompetitions() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MyCompetitionsScreen(joined: joinedCompetitions),
      ),
    );
  }

  // Open the deadline planner (Week 14-17 template)
  void _openPlanner() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DashboardScreen(initialUserName: widget.userName),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'JustDoIt',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: AppColors.navy,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        actions: [
          // Joined-count badge in the top-right corner
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Center(
              child: Stack(
                alignment: Alignment.topRight,
                children: [
                  IconButton(
                    icon: const Icon(Icons.bookmark, color: Colors.white),
                    onPressed: _openMyCompetitions,
                  ),
                  if (joinedCompetitions.isNotEmpty)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                        child: Text(
                          '${joinedCompetitions.length}',
                          style: const TextStyle(
                            color: AppColors.navy,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Welcome card
              Card(
                elevation: 1,
                color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.lightBlue,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.emoji_events, color: AppColors.navy, size: 32),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Hi, ${widget.userName}!',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Find a competition and just do it.',
                                  style: TextStyle(fontSize: 13, color: AppColors.textGrey),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 28),
                      // Status box: shows the shared state
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.border, width: 0.5),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline, size: 20, color: AppColors.navy),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'You have joined ${joinedCompetitions.length} competition(s)',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.navy,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),
              const Text(
                'Main Navigation',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
              ),
              const SizedBox(height: 12),

              // Button 1: Browse & search competitions
              ElevatedButton.icon(
                onPressed: _openCompetitions,
                icon: const Icon(Icons.search, color: Colors.white),
                label: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14.0),
                  child: Text(
                    'Search Competitions',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.navy,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 2,
                ),
              ),

              const SizedBox(height: 14),

              // Button 2: My joined competitions
              OutlinedButton.icon(
                onPressed: _openMyCompetitions,
                icon: const Icon(Icons.bookmark_outline, color: AppColors.navy),
                label: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14.0),
                  child: Text(
                    'My Competitions (${joinedCompetitions.length})',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.navy),
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.navy, width: 2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),

              const SizedBox(height: 14),

              // Button 3: Deadline planner (saved on the phone)
              OutlinedButton.icon(
                onPressed: _openPlanner,
                icon: const Icon(Icons.calendar_month, color: AppColors.navy),
                label: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14.0),
                  child: Text(
                    'My Deadline Planner',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.navy),
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.navy, width: 2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),

              const SizedBox(height: 24),

              // Tip box
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.lightBlue,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.lightbulb_outline, color: AppColors.navy),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Tip: Search for a competition, tap "Join", then come back. '
                        'Your count on this screen updates straight away!',
                        style: TextStyle(fontSize: 12, color: AppColors.navy, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
