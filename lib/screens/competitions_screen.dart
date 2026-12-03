import 'package:flutter/material.dart';
import '../app_colors.dart';

// ============================================================================
// JUSTDOIT: COMPETITIONS SCREEN (Search + Join)
//
// WHAT THIS SCREEN SHOWS (for your presentation):
// 1. Constructor parameter: receives `joinedSoFar` from HomeScreen (Week 8).
// 2. initState(): copies it into a local list `_localJoined`.
// 3. Search: a TextField + setState() filters the list while you type.
// 4. Category chips: tap one to show only that type of competition.
// 5. Navigator.pop(context, _localJoined): sends the updated list back home.
// ============================================================================

class CompetitionsScreen extends StatefulWidget {
  // The competitions the user had already joined before opening this screen
  final List<Map<String, dynamic>> joinedSoFar;

  const CompetitionsScreen({super.key, this.joinedSoFar = const []});

  @override
  State<CompetitionsScreen> createState() => _CompetitionsScreenState();
}

class _CompetitionsScreenState extends State<CompetitionsScreen> {
  // Local copy of the joined list (sent back to HomeScreen at the end)
  late List<Map<String, dynamic>> _localJoined;

  // What the user typed in the search box
  String _searchText = '';

  // Which category chip is selected
  String _selectedCategory = 'All';

  final List<String> categories = ['All', 'Science', 'Tech', 'Arts', 'Language', 'Business'];

  // --------------------------------------------------------------------------
  // SAMPLE DATA: replace these with REAL competitions your team researched!
  // Each competition is a Map with the same keys.
  // --------------------------------------------------------------------------
  final List<Map<String, dynamic>> allCompetitions = [
    {
      'name': 'Student Robotics Challenge',
      'organizer': 'Robotics Club Network',
      'category': 'Tech',
      'level': 'National',
      'deadline': '15 Jan 2027',
      'emoji': '🤖',
      'desc': 'Build and program a robot to finish an obstacle course.',
    },
    {
      'name': 'Mobile App Hackathon',
      'organizer': 'Youth Coders',
      'category': 'Tech',
      'level': 'Regional',
      'deadline': '20 Feb 2027',
      'emoji': '💻',
      'desc': '24-hour challenge to build an app that helps your school.',
    },
    {
      'name': 'Math Olympiad',
      'organizer': 'Math Teachers Forum',
      'category': 'Science',
      'level': 'National',
      'deadline': '10 Jan 2027',
      'emoji': '🧮',
      'desc': 'Written test with problem-solving and logic questions.',
    },
    {
      'name': 'Young Scientist Fair',
      'organizer': 'Science Education Board',
      'category': 'Science',
      'level': 'International',
      'deadline': '1 Mar 2027',
      'emoji': '🔬',
      'desc': 'Show a science project you designed and tested yourself.',
    },
    {
      'name': 'Short Film Festival',
      'organizer': 'Student Film Society',
      'category': 'Arts',
      'level': 'Regional',
      'deadline': '28 Feb 2027',
      'emoji': '🎬',
      'desc': 'Make a 5-minute short film about your community.',
    },
    {
      'name': 'Poster Design Contest',
      'organizer': 'Green Earth Campaign',
      'category': 'Arts',
      'level': 'School',
      'deadline': '5 Feb 2027',
      'emoji': '🎨',
      'desc': 'Design a poster that encourages people to recycle.',
    },
    {
      'name': 'English Essay Competition',
      'organizer': 'Language Teachers Club',
      'category': 'Language',
      'level': 'National',
      'deadline': '25 Jan 2027',
      'emoji': '✍️',
      'desc': 'Write an 800-word essay about the future of education.',
    },
    {
      'name': 'Debate Championship',
      'organizer': 'Schools Debate League',
      'category': 'Language',
      'level': 'Regional',
      'deadline': '12 Feb 2027',
      'emoji': '🎤',
      'desc': 'Teams of 3 debate current topics in English.',
    },
    {
      'name': 'Young Entrepreneur Pitch',
      'organizer': 'Startup Youth Forum',
      'category': 'Business',
      'level': 'National',
      'deadline': '18 Mar 2027',
      'emoji': '💡',
      'desc': 'Pitch a business idea to a panel of judges in 3 minutes.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _localJoined = List<Map<String, dynamic>>.from(widget.joinedSoFar);
    // ignore: avoid_print
    print('=== LIFECYCLE: CompetitionsScreen born (initState) ===');
  }

  @override
  void dispose() {
    // ignore: avoid_print
    print('=== LIFECYCLE: CompetitionsScreen closed (dispose) ===');
    super.dispose();
  }

  // SEARCH + FILTER: only keep competitions that match the text AND the chip
  List<Map<String, dynamic>> get _filteredCompetitions {
    final query = _searchText.toLowerCase();
    return allCompetitions.where((comp) {
      final matchesCategory =
          _selectedCategory == 'All' || comp['category'] == _selectedCategory;
      final matchesSearch = query.isEmpty ||
          (comp['name'] as String).toLowerCase().contains(query) ||
          (comp['organizer'] as String).toLowerCase().contains(query);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  // Has the user already joined this competition?
  bool _isJoined(Map<String, dynamic> comp) {
    return _localJoined.any((joined) => joined['name'] == comp['name']);
  }

  // Join (or leave) a competition
  void _toggleJoin(Map<String, dynamic> comp) {
    final wasJoined = _isJoined(comp);
    setState(() {
      if (wasJoined) {
        _localJoined.removeWhere((joined) => joined['name'] == comp['name']);
      } else {
        _localJoined.add(comp);
      }
    });

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(wasJoined
            ? 'You left ${comp['name']}'
            : '${comp['emoji']} You joined ${comp['name']}!'),
        duration: const Duration(milliseconds: 1200),
        backgroundColor: AppColors.navy,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final results = _filteredCompetitions;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Find Competitions',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: AppColors.navy,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            // Send the updated list back to HomeScreen
            Navigator.pop(context, _localJoined);
          },
        ),
        actions: [
          // Joined count pill
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.bookmark, size: 16, color: AppColors.navy),
                    const SizedBox(width: 4),
                    Text(
                      '${_localJoined.length}',
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // ------------------------------------------------------------
            // SEARCH BOX
            // ------------------------------------------------------------
            Container(
              color: AppColors.lightBlue,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search by name or organizer...',
                  prefixIcon: const Icon(Icons.search, color: AppColors.navy),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (value) {
                  // Every time the user types, redraw the list
                  setState(() {
                    _searchText = value;
                  });
                },
              ),
            ),

            // ------------------------------------------------------------
            // CATEGORY CHIPS (scroll sideways)
            // ------------------------------------------------------------
            Container(
              color: AppColors.lightBlue,
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: categories.map((cat) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        label: Text(cat),
                        selected: _selectedCategory == cat,
                        selectedColor: AppColors.navy,
                        labelStyle: TextStyle(
                          color: _selectedCategory == cat ? Colors.white : AppColors.navy,
                          fontWeight: FontWeight.w600,
                        ),
                        showCheckmark: false,
                        onSelected: (_) {
                          setState(() {
                            _selectedCategory = cat;
                          });
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            // ------------------------------------------------------------
            // RESULTS LIST
            // ------------------------------------------------------------
            Expanded(
              child: results.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32.0),
                        child: Text(
                          'No competitions found.\nTry another word or category.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14, color: AppColors.textGrey),
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                      itemCount: results.length,
                      itemBuilder: (context, index) {
                        final comp = results[index];
                        final joined = _isJoined(comp);
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          elevation: 1,
                          color: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: const BorderSide(color: AppColors.border, width: 0.5),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Row(
                              children: [
                                // Emoji box
                                Container(
                                  width: 52,
                                  height: 52,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: AppColors.lightBlue,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    comp['emoji'] as String,
                                    style: const TextStyle(fontSize: 28),
                                  ),
                                ),
                                const SizedBox(width: 14),

                                // Details
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        comp['name'] as String,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textDark,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${comp['organizer']} · ${comp['level']}',
                                        style: const TextStyle(fontSize: 12, color: AppColors.blue),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        comp['desc'] as String,
                                        style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          const Icon(Icons.event, size: 14, color: AppColors.navy),
                                          const SizedBox(width: 4),
                                          Text(
                                            'Deadline: ${comp['deadline']}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.navy,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),

                                // Join / Joined button
                                ElevatedButton(
                                  onPressed: () => _toggleJoin(comp),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: joined ? Colors.white : AppColors.navy,
                                    foregroundColor: joined ? AppColors.navy : Colors.white,
                                    side: const BorderSide(color: AppColors.navy),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(joined ? Icons.check : Icons.add, size: 16),
                                      const SizedBox(width: 4),
                                      Text(
                                        joined ? 'Joined' : 'Join',
                                        style: const TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),

      // Done button: sends the updated list back to HomeScreen
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pop(context, _localJoined);
        },
        icon: const Icon(Icons.check_circle_outline, color: Colors.white),
        label: Text(
          'Done (${_localJoined.length} joined)',
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: AppColors.navy,
      ),
    );
  }
}
