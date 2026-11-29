import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'screens/home_screen.dart';
import 'screens/login_screen.dart';

// Team customization. The gate, dashboard and item editor share these settings.
const appTitle = 'JustDoIt';
const itemNoun = 'competition';
const inputHintText = 'e.g. School Science Fair';
const itemIcon = Icons.emoji_events_rounded;
const themeColor = Color(0xFF17499F);
const itemCategories = [
  'Mathematics',
  'Writing',
  'Arts',
  'Science',
  'Technology',
  'Speaking',
  'General',
];

/// Tier one saves the student's name. Tier two opens only after the save succeeds.
class TeamCrudTemplate extends StatefulWidget {
  const TeamCrudTemplate({super.key});

  @override
  State<TeamCrudTemplate> createState() => _TeamCrudTemplateState();
}

class _TeamCrudTemplateState extends State<TeamCrudTemplate> {
  String? _profile;

  @override
  Widget build(BuildContext context) {
    final name = _profile;
    if (name == null) {
      return WelcomeScreen(
          onLogin: (savedName) => setState(() => _profile = savedName));
    }
    return DashboardScreen(profileName: name);
  }
}

class Competition {
  const Competition({
    required this.id,
    required this.name,
    required this.category,
    this.price = 0,
    this.date = 'To be announced',
    this.deadline = 'To be announced',
    this.description = '',
  });

  const Competition.custom({
    required this.id,
    required this.name,
    required this.category,
    this.price = 0,
    this.description = '',
    this.date = 'To be announced',
    this.deadline = 'To be announced',
  });

  final String id;
  final String name;
  final String category;
  final int price;
  final String date;
  final String deadline;
  final String description;

  IconData get icon => switch (category) {
        'Mathematics' => Icons.calculate_rounded,
        'Writing' => Icons.menu_book_rounded,
        'Arts' => Icons.palette_rounded,
        'Science' => Icons.science_rounded,
        'Technology' => Icons.smart_toy_rounded,
        'Speaking' => Icons.mic_rounded,
        _ => itemIcon,
      };

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'price': price,
        'date': date,
        'deadline': deadline,
        'description': description,
      };

  factory Competition.fromJson(Map<String, dynamic> json) {
    String field(String key, [String fallback = '']) {
      final value = json[key];
      return value is String && value.trim().isNotEmpty
          ? value.trim()
          : fallback;
    }

    final id = field('id');
    final name = field('name');
    if (id.isEmpty || name.isEmpty) {
      throw const FormatException('A saved competition needs an ID and name.');
    }
    final price = json['price'];
    return Competition(
      id: id,
      name: name,
      category: field('category', 'General'),
      price: price is int && price >= 0 ? price : 0,
      date: field('date', 'To be announced'),
      deadline: field('deadline', 'To be announced'),
      description: field('description'),
    );
  }

  Competition copyWith(
          {String? name, String? category, int? price, String? description}) =>
      Competition(
        id: id,
        name: name ?? this.name,
        category: category ?? this.category,
        price: price ?? this.price,
        date: date,
        deadline: deadline,
        description: description ?? this.description,
      );
}

const competitionCatalog = [
  Competition(
    id: 'math',
    name: 'International Math Olympiad 2027',
    category: 'Mathematics',
    price: 300000,
    date: '18 June 2027',
    deadline: '15 January 2027',
    description:
        'Solve challenging mathematics problems in an international student competition.',
  ),
  Competition(
    id: 'essay',
    name: 'Cambridge Essay Competition',
    category: 'Writing',
    price: 150000,
    date: '30 October 2027',
    deadline: '28 February 2027',
    description:
        'Explore a question in depth and build an argument in an original essay.',
  ),
  Competition(
    id: 'art',
    name: 'National Art Competition',
    category: 'Arts',
    price: 100000,
    date: '18 December 2026',
    deadline: '12 December 2026',
    description:
        'Submit an original artwork inspired by the theme “New Horizons.”',
  ),
  Competition(
    id: 'science',
    name: 'Energon Science Research Challenge',
    category: 'Science',
    price: 350000,
    date: '19 March 2027',
    deadline: '28 February 2027',
    description:
        'Investigate a scientific question and present your results to a panel of scientists.',
  ),
  Competition(
    id: 'robotics',
    name: 'Future Makers Robotics Cup',
    category: 'Technology',
    price: 250000,
    date: '12 March 2027',
    deadline: '10 February 2027',
    description:
        'Work with your team to design, build and program a robot for an engineering challenge.',
  ),
  Competition(
    id: 'debate',
    name: 'Youth Public Speaking & Debate',
    category: 'Speaking',
    price: 125000,
    date: '8 April 2027',
    deadline: '14 March 2027',
    description:
        'Prepare a speech and defend your position in a student debate.',
  ),
];

final _rupiah =
    NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
String formatRupiah(int amount) => _rupiah.format(amount);
