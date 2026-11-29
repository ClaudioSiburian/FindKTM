import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../features/beranda/beranda_screen.dart';
import '../features/laporan_saya/laporan_saya_screen.dart';
import '../features/panduan/panduan_tab.dart';
import '../features/profil/profil_screen.dart';

/// Kerangka 4 tab utama. Di layar sempit (HP) memakai komponen BottomNav
/// dari Figma; di layar lebar (tablet/web) berubah jadi NavigationRail.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  static const _items = [
    (Icons.home_outlined, Icons.home_rounded, 'Beranda'),
    (Icons.description_outlined, Icons.description, 'Laporan Saya'),
    (Icons.assignment_turned_in_outlined, Icons.assignment_turned_in,
        'Panduan KTM'),
    (Icons.person_outline, Icons.person, 'Profil'),
  ];

  void _pindahTab(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    final lebar = MediaQuery.sizeOf(context).width >= 840;
    final isi = IndexedStack(
      index: _index,
      children: [
        BerandaScreen(onBukaProfil: () => _pindahTab(3)),
        const LaporanSayaScreen(),
        const PanduanTab(),
        const ProfilScreen(),
      ],
    );

    if (lebar) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _index,
              onDestinationSelected: _pindahTab,
              labelType: NavigationRailLabelType.all,
              backgroundColor: AppColors.surface,
              indicatorColor: AppColors.biruTint,
              selectedIconTheme: const IconThemeData(color: AppColors.biruIts),
              selectedLabelTextStyle: const TextStyle(
                  color: AppColors.biruIts, fontWeight: FontWeight.w700),
              leading: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Icon(Icons.badge, color: AppColors.biruIts, size: 32),
              ),
              destinations: [
                for (final it in _items)
                  NavigationRailDestination(
                    icon: Icon(it.$1),
                    selectedIcon: Icon(it.$2),
                    label: Text(it.$3),
                  ),
              ],
            ),
            const VerticalDivider(width: 1, color: AppColors.border),
            Expanded(child: isi),
          ],
        ),
      );
    }

    return Scaffold(
      body: isi,
      bottomNavigationBar: BottomNav(
          items: _items, index: _index, onTap: _pindahTab),
    );
  }
}

/// Komponen "BottomNav" dari Figma.
class BottomNav extends StatelessWidget {
  const BottomNav({
    super.key,
    required this.items,
    required this.index,
    required this.onTap,
  });

  final List<(IconData, IconData, String)> items;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => onTap(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          i == index ? items[i].$2 : items[i].$1,
                          color: i == index
                              ? AppColors.biruIts
                              : AppColors.teksRedup,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          items[i].$3,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: i == index
                                ? FontWeight.w700
                                : FontWeight.w400,
                            color: i == index
                                ? AppColors.biruIts
                                : AppColors.teksRedup,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
