
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:untitled/services/authState.dart';

const Color poleBlack = Color(0xFF090909);
const Color poleRed = Color(0xFFE10600);
const Color poleGrey = Color(0xFFAAAAAA);
const Color poleSurface = Color(0xFF171717);

class PolePositionDrawer extends StatefulWidget {
  const PolePositionDrawer({super.key});

  @override
  State<PolePositionDrawer> createState() =>
      _PolePositionDrawerState();
}

class _PolePositionDrawerState extends State<PolePositionDrawer> {
  bool isLoggingOut = false;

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
        const Text.rich(
          TextSpan(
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

  Widget _buildHeader() {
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
            'TOUT L''ACTU DE LA FORMULE 1',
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

  Widget _buildTitle(String title) {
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

  Widget _buildItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      leading: Icon(
        icon,
        color: iconColor ?? poleGrey,
        size: 22,
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: Color(0xFFDDDDDD),
          fontWeight: FontWeight.w500,
          fontSize: 14,
        ),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      onTap: onTap,
    );
  }

  Future<void> _logout() async {
    if (isLoggingOut) return;

    setState(() => isLoggingOut = true);

    try {
      await authState.logout();

      if (!mounted) return;

      Navigator.of(context).pop();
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

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: poleBlack,
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _buildHeader(),

            const SizedBox(height: 8),

            _buildItem(
              icon: Icons.article_outlined,
              title: 'Actualités',
              onTap: () {
                Navigator.pop(context);
                context.go('/');
              },
            ),

            _buildItem(
              icon: Icons.star_outline,
              title: 'Mes favoris',
              iconColor: const Color(0xFFFFC107),
              onTap: () {
                Navigator.pop(context);
                context.go('/favorites');
              },
            ),

            _buildTitle('CHAMPIONNATS'),

            _buildItem(
              icon: Icons.person_outline,
              title: 'Classement pilotes',
              onTap: () {
                Navigator.pop(context);
                context.go('/drivers-standings');
              },
            ),

            _buildItem(
              icon: Icons.groups_outlined,
              title: 'Classement constructeurs',
              onTap: () {
                Navigator.pop(context);
                context.go('/constructors-standings');
              },
            ),

            _buildTitle('FORMULE 1'),

            _buildItem(
              icon: Icons.calendar_month_outlined,
              title: 'Calendrier',
              onTap: () {
                Navigator.pop(context);
                context.go('/races');
              },
            ),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 18),
              child: Divider(color: Color(0xFF303030)),
            ),

            _buildItem(
              icon: Icons.settings_outlined,
              title: 'Paramètres',
              onTap: () {
                Navigator.pop(context);
                context.push('/settings');
              },
            ),

            _buildItem(
              icon: Icons.logout,
              title: isLoggingOut ? 'Déconnexion...' : 'Déconnexion',
              iconColor: poleRed,
              onTap: _logout,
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
}
