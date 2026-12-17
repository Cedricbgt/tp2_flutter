import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class FloatingNavItem {
  const FloatingNavItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// [BottomNavigationBar] présentée comme une pilule noire flottante.
/// L'entrée sélectionnée (icône et texte) est de couleur différente.
/// À utiliser avec `extendBody: true` sur le Scaffold.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  static const height = 72.0;
  static const bottomMargin = 24.0;

  /// Espace à réserver en bas des contenus défilants.
  static const reservedHeight = height + bottomMargin + 16;

  final List<FloatingNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final labelStyle = Theme.of(context).textTheme.labelMedium;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, bottomMargin),
        child: ClipPath(
          clipper: const ShapeBorderClipper(shape: StadiumBorder()),
          child: SizedBox(
            height: height,
            child: BottomNavigationBar(
              currentIndex: currentIndex,
              onTap: onTap,
              type: BottomNavigationBarType.fixed,
              backgroundColor: AppColors.ink,
              elevation: 0,
              selectedItemColor: AppColors.accent,
              unselectedItemColor: AppColors.textOnDark,
              selectedLabelStyle: labelStyle?.copyWith(
                fontWeight: FontWeight.w800,
              ),
              unselectedLabelStyle: labelStyle?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              items: [
                for (final item in items)
                  BottomNavigationBarItem(
                    icon: _NavIcon(icon: item.icon, selected: false),
                    activeIcon: _NavIcon(icon: item.icon, selected: true),
                    label: item.label,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Icône d'une entrée ; sélectionnée, elle est posée sur une pastille verte.
class _NavIcon extends StatelessWidget {
  const _NavIcon({required this.icon, required this.selected});

  final IconData icon;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 30,
      margin: const EdgeInsets.only(bottom: 2),
      decoration: ShapeDecoration(
        color: selected ? AppColors.accent : Colors.transparent,
        shape: const StadiumBorder(),
      ),
      child: Icon(
        icon,
        size: 20,
        color: selected ? AppColors.ink : AppColors.textOnDark,
      ),
    );
  }
}
