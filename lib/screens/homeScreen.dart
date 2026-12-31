
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:untitled/services/authState.dart';
import '../widgets/pole_position_drawer.dart';

import '../widgets/polePositionAppBar.dart';
import '../widgets/banner_ad_widget.dart';
import '../models/news.dart';
import '../rows/newsRow.dart';

const Color poleBlack = Color(0xFF090909);
const Color poleSurface = Color(0xFF171717);
const Color poleRed = Color(0xFFE10600);
const Color poleGrey = Color(0xFFAAAAAA);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<News> films = [];

  bool isLoading = true;
  bool isLoggingOut = false;
  String? errorMessage;

  Future<void> _initFilms() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    await _loadFilms();
  }

  Future<void> _refreshFilms() async {
    await _loadFilms();

    if (!mounted) return;

    if (errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible d’actualiser les actualités.'),
        ),
      );
    }
  }

  Future<void> _loadFilms() async {
    try {
      final response = await News.fetchNews();

      if (!mounted) return;

      setState(() {
        films = response;
        isLoading = false;
        errorMessage = null;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        errorMessage = error.toString();
        isLoading = false;
      });

      debugPrint('NEWS ERROR: $error');
    }
  }

  @override
  void initState() {
    super.initState();
    _initFilms();
  }

  Future<void> handleLogout() async {
    if (isLoggingOut) return;

    setState(() => isLoggingOut = true);

    try {
      await authState.logout();

      if (!mounted) return;

      context.go('/login');
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: poleSurface,
          content: Text('Erreur de déconnexion : $error'),
        ),
      );

      setState(() => isLoggingOut = false);
    }
  }

  // ----------------------------------
  // LOGO
  // ----------------------------------

  Widget _buildLogo() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 35,
          height: 35,
          decoration: BoxDecoration(
            color: poleRed,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(
            Icons.flag_rounded,
            color: Colors.white,
            size: 22,
          ),
        ),
        const SizedBox(width: 9),
        RichText(
          text: const TextSpan(
            children: [
              TextSpan(
                text: 'POLE',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
              ),
              TextSpan(
                text: 'POSITION',
                style: TextStyle(
                  color: poleRed,
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ----------------------------------
  // DRAWER
  // ----------------------------------

  Widget _buildDrawerHeader() {
    return Container(
      height: 175,
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF242424),
            poleBlack,
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          _buildLogo(),
          const SizedBox(height: 12),
          const Text(
            'THE HOME OF FORMULA 1',
            style: TextStyle(
              color: poleGrey,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: 45,
            height: 3,
            decoration: BoxDecoration(
              color: poleRed,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 17, 16, 7),
      child: Text(
        title,
        style: const TextStyle(
          color: poleRed,
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? iconColor,
    bool selected = false,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 20,
      ),
      leading: Icon(
        icon,
        color: iconColor ?? (selected ? poleRed : poleGrey),
        size: 22,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: selected ? Colors.white : const Color(0xFFDDDDDD),
          fontWeight: selected ? FontWeight.bold : FontWeight.w500,
          fontSize: 14,
        ),
      ),
      selected: selected,
      selectedTileColor: poleRed.withValues(alpha: 0.12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      onTap: onTap,
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: poleBlack,
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _buildDrawerHeader(),

            const SizedBox(height: 8),

            _buildDrawerItem(
              icon: Icons.article_outlined,
              title: 'Actualités',
              selected: true,
              onTap: () => Navigator.pop(context),
            ),

            _buildDrawerItem(
              icon: Icons.star_outline,
              title: 'Mes favoris',
              iconColor: const Color(0xFFFFC107),
              onTap: () {
                Navigator.pop(context);
                context.go('/favorites');
              },
            ),

            _buildDrawerTitle('CHAMPIONNATS'),

            _buildDrawerItem(
              icon: Icons.person_outline,
              title: 'Classement pilotes',
              onTap: () {
                Navigator.pop(context);
                context.go('/drivers-standings');
              },
            ),

            _buildDrawerItem(
              icon: Icons.groups_outlined,
              title: 'Classement constructeurs',
              onTap: () {
                Navigator.pop(context);
                context.go('/constructors-standings');
              },
            ),

            _buildDrawerTitle('FORMULE 1'),

            _buildDrawerItem(
              icon: Icons.calendar_month_outlined,
              title: 'Calendrier',
              onTap: () {
                Navigator.pop(context);
                context.go('/races');
              },
            ),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 18),
              child: Divider(
                color: Color(0xFF303030),
              ),
            ),

            _buildDrawerItem(
              icon: Icons.settings_outlined,
              title: 'Paramètres',
              onTap: () {
                Navigator.pop(context);
                context.push('/settings');
              },
            ),

            _buildDrawerItem(
              icon: Icons.logout,
              title: isLoggingOut
                  ? 'Déconnexion...'
                  : 'Déconnexion',
              iconColor: poleRed,
              onTap: isLoggingOut ? () {} : handleLogout,
            ),

            const SizedBox(height: 25),

            const Center(
              child: Text(
                'POLEPOSITION • FORMULA 1',
                style: TextStyle(
                  color: Color(0xFF555555),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ),

            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }

  // ----------------------------------
  // SECTION ACTUALITES
  // ----------------------------------

  Widget _buildSectionHeader() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 23,
            decoration: BoxDecoration(
              color: poleRed,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            'DERNIÈRES ACTUALITÉS',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
            ),
          ),
          const Spacer(),
          const Icon(
            Icons.bolt,
            color: poleRed,
            size: 20,
          ),
        ],
      ),
    );
  }

  // ----------------------------------
  // CONTENU
  // ----------------------------------

  Widget _buildBody() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: poleRed,
        ),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.wifi_off,
                size: 48,
                color: poleRed,
              ),
              const SizedBox(height: 12),
              const Text(
                'Impossible de charger les actualités.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: poleGrey,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: isLoading ? null : _refreshFilms,
                icon: const Icon(Icons.refresh),
                label: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      );
    }

    if (films.isEmpty) {
      return RefreshIndicator(
        color: poleRed,
        backgroundColor: poleSurface,
        onRefresh: _refreshFilms,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(
              height: 300,
              child: Center(
                child: Text(
                  'Aucune actualité disponible.',
                  style: TextStyle(color: poleGrey),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: poleRed,
      backgroundColor: poleSurface,
      onRefresh: _refreshFilms,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: films.length + (films.length ~/ 6) + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return _buildSectionHeader();
          }

          final contentIndex = index - 1;

          if ((contentIndex + 1) % 7 == 0) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: BannerAdWidget(),
            );
          }

          final newsIndex = contentIndex - (contentIndex ~/ 7);

          return Column(
            children: [
              NewsRow(news: films[newsIndex]),
              if (newsIndex < films.length - 1)
                const Divider(
                  color: Color(0xFF303030),
                  height: 20,
                ),
            ],
          );
        },
      ),
    );
  }

  // ----------------------------------
  // INTERFACE
  // ----------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: poleBlack,

      drawer: const PolePositionDrawer(),

      appBar: PolePositionAppBar(
        title: '',
        showRefreshButton: true,
        onRefresh: _refreshFilms,
      ),

      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: _buildBody(),
      ),

      bottomNavigationBar: const SafeArea(
        child: BannerAdWidget(),
      ),
    );
  }
}

// ----------------------------------
// PLACEHOLDER
// ----------------------------------

class SectionPlaceholder extends StatelessWidget {
  final String title;

  const SectionPlaceholder({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: poleBlack,
      appBar: PolePositionAppBar(
        title: title,
        showBackButton: true,
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.construction,
              size: 48,
              color: poleRed,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Cette rubrique doit encore être connectée aux données F1.',
              style: TextStyle(color: poleGrey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
