
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

const Color poleBlack = Color(0xFF090909);
const Color poleRed = Color(0xFFE10600);
const Color poleGrey = Color(0xFFAAAAAA);

class PolePositionAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  final String title;
  final bool showBackButton;
  final bool showRefreshButton;
  final VoidCallback? onRefresh;

  const PolePositionAppBar({
    super.key,
    required this.title,
    this.showBackButton = false,
    this.showRefreshButton = false,
    this.onRefresh,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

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

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: poleBlack,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,

      leading: showBackButton
          ? IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/');
                }
              },
            )
          : Builder(
              builder: (context) => IconButton(
                icon: const Icon(Icons.menu),
                onPressed: () {
                  Scaffold.of(context).openDrawer();
                },
              ),
            ),

      title: title.isEmpty ? _buildLogo() : Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),

      actions: [
        if (showRefreshButton)
          IconButton(
            onPressed: onRefresh,
            icon: const Icon(
              Icons.refresh,
              color: Colors.white,
            ),
            tooltip: 'Actualiser',
          ),
        const SizedBox(width: 5),
      ],
    );
  }
}
