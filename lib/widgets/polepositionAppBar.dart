
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/authState.dart';

class PolePositionAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  final String title;
  final bool showBackButton;

  const PolePositionAppBar({
    super.key,
    required this.title,
    this.showBackButton = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      title: Text(title),
      backgroundColor: Colors.red,
      foregroundColor: Colors.white,
      leading: showBackButton
          ? IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () {
                context.go('/');
              },
            )
          : null,
      actions: showBackButton
          ? null
          : [
              Builder(
                builder: (context) => IconButton(
                  icon: const Icon(Icons.menu),
                  onPressed: () =>
                      Scaffold.of(context).openEndDrawer(),
                ),
              ),
            ],
    );
  }
}

class PolePositionDrawer extends StatelessWidget {
  const PolePositionDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.red),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(Icons.flag, color: Colors.white, size: 42),
                SizedBox(height: 10),
                Text(
                  'PolePosition',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Toute la Formule 1',
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.article),
            title: const Text('Actualités'),
            onTap: () {
              Navigator.pop(context);
              context.go('/');
            },
          ),
          ListTile(
            leading: const Icon(Icons.star, color: Colors.amber),
            title: const Text('Mes favoris'),
            onTap: () {
              Navigator.pop(context);
              context.go('/favorites');
            },
          ),
          const Divider(),
          const ListTile(
            title: Text(
              'CHAMPIONNATS',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.groups),
            title: const Text('Classement pilotes'),
            onTap: () {
              Navigator.pop(context);
              context.go('/drivers-standings');
            },
          ),
          ListTile(
            leading: const Icon(Icons.groups),
            title: const Text('Classement constructeurs'),
            onTap: () {
              Navigator.pop(context);
              context.go('/constructors-standings');
            },
          ),
          const Divider(),
          const ListTile(
            title: Text(
              'FORMULE 1',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.calendar_month),
            title: const Text('Calendrier'),
            onTap: () {
              Navigator.pop(context);
              context.go('/races');
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Déconnexion'),
            onTap: () {
              Navigator.pop(context);
              context.go('/logout');
            },
          ),
        ],
      ),
    );
  }
}
