// Navigasi utama: Beranda, Belajar, Kuis, Rumus, Progres.
import 'package:flutter/material.dart';

import '../app.dart';
import 'formulas_screen.dart';
import 'home_screen.dart';
import 'learn_screen.dart';
import 'progress_screen.dart';
import 'quiz_hub_screen.dart';

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  static const List<Widget> _pages = [
    HomeScreen(),
    LearnScreen(),
    QuizHubScreen(),
    FormulasScreen(),
    ProgressScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    if (!state.ready) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (state.error != null && state.subjects.isEmpty) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Gagal memuat materi:\n${state.error}',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.school_outlined),
            selectedIcon: Icon(Icons.school),
            label: 'Belajar',
          ),
          NavigationDestination(
            icon: Icon(Icons.quiz_outlined),
            selectedIcon: Icon(Icons.quiz),
            label: 'Kuis',
          ),
          NavigationDestination(
            icon: Icon(Icons.functions),
            selectedIcon: Icon(Icons.functions),
            label: 'Rumus',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Progres',
          ),
        ],
      ),
    );
  }
}
