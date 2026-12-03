import 'package:flutter/material.dart';
import '../app_colors.dart';

// ============================================================================
// JUSTDOIT: MY COMPETITIONS SCREEN (Week 8: Reading Shared State)
//
// WHAT THIS SCREEN SHOWS (for your presentation):
// 1. It RECEIVES the joined list from HomeScreen through its constructor.
// 2. It is a StatelessWidget: it does not own any data, it only shows it.
// 3. Empty state: a friendly message when nothing has been joined yet.
// ============================================================================

class MyCompetitionsScreen extends StatelessWidget {
  // The joined competitions, owned by HomeScreen
  final List<Map<String, dynamic>> joined;

  const MyCompetitionsScreen({super.key, required this.joined});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'My Competitions',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: AppColors.navy,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: joined.isEmpty ? _buildEmptyState(context) : _buildList(context),
      ),
    );
  }

  // Shown when the user has not joined anything yet
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: AppColors.lightBlue,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.bookmark_border, size: 64, color: AppColors.navy),
            ),
            const SizedBox(height: 20),
            const Text(
              'No competitions yet',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textDark),
            ),
            const SizedBox(height: 8),
            const Text(
              'You have not joined any competitions. Go back and search for one!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: AppColors.textGrey),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.search, color: Colors.white),
              label: const Text('Back to Home', style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.navy,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Shown when the user has joined at least one competition
  Widget _buildList(BuildContext context) {
    return Column(
      children: [
        // Info bar
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          color: AppColors.lightBlue,
          child: Text(
            'You joined ${joined.length} competition(s):',
            style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.navy),
          ),
        ),

        // The list
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: joined.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final comp = joined[index];
              return Card(
                elevation: 1,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: AppColors.border, width: 0.5),
                ),
                child: ListTile(
                  leading: Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.lightBlue,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(comp['emoji'] as String, style: const TextStyle(fontSize: 22)),
                  ),
                  title: Text(
                    comp['name'] as String,
                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textDark),
                  ),
                  subtitle: Text(
                    '${comp['category']} · ${comp['level']}',
                    style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('Deadline', style: TextStyle(fontSize: 10, color: AppColors.textGrey)),
                      Text(
                        comp['deadline'] as String,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: AppColors.navy,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        // Bottom box with the confirm button
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                offset: const Offset(0, -3),
                blurRadius: 10,
              ),
            ],
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Registered for ${joined.length} competition(s). Good luck — just do it!',
                    ),
                    backgroundColor: AppColors.navy,
                    duration: const Duration(seconds: 3),
                  ),
                );
              },
              icon: const Icon(Icons.how_to_reg, color: Colors.white),
              label: const Padding(
                padding: EdgeInsets.symmetric(vertical: 14.0),
                child: Text(
                  'Confirm Registration',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.navy,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 2,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
