import 'package:flutter/material.dart';

import 'models.dart';
import 'pages/bonds.dart';
import 'pages/chars.dart';
import 'pages/info.dart';
import 'pages/strategies.dart';
import 'theme.dart';

void main() {
  runApp(const ShipToolApp());
}

class ShipToolApp extends StatelessWidget {
  const ShipToolApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '卫戍协议小工具',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const Bootstrap(),
    );
  }
}

class Bootstrap extends StatefulWidget {
  const Bootstrap({super.key});

  @override
  State<Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<Bootstrap> {
  late final Future<AppData> _future = AppData.load();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppData>(
      future: _future,
      builder: (context, snap) {
        if (snap.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('数据加载失败：${snap.error}',
                    style: const TextStyle(color: AppColors.red)),
              ),
            ),
          );
        }
        if (!snap.hasData) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: AppColors.accent),
            ),
          );
        }
        return HomeShell(data: snap.data!);
      },
    );
  }
}

class HomeShell extends StatefulWidget {
  final AppData data;

  const HomeShell({super.key, required this.data});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;
  int _season = 0;

  static const _titles = ['盟约图鉴', '干员查询', '策略图鉴', '资料'];
  static const _icons = [
    Icons.shield_outlined,
    Icons.groups_2_outlined,
    Icons.style_outlined,
    Icons.info_outline,
  ];
  static const _selectedIcons = [
    Icons.shield,
    Icons.groups_2,
    Icons.style,
    Icons.info,
  ];

  SeasonData get _seasonData => widget.data.seasons[_season];

  @override
  Widget build(BuildContext context) {
    final upcoming = (widget.data.upcoming?.seasonId == _seasonData.id)
        ? widget.data.upcoming
        : null;
    final pages = [
      BondsPage(
          key: ValueKey('b-${_seasonData.id}'),
          season: _seasonData,
          upcoming: upcoming),
      CharsPage(key: ValueKey('c-${_seasonData.id}'), season: _seasonData),
      StrategiesPage(
          key: ValueKey('s-${_seasonData.id}'), season: _seasonData),
      InfoPage(
        data: widget.data,
        season: _seasonData,
        upcoming: upcoming,
        onSeasonChanged: (s) {
          final i = widget.data.seasons.indexOf(s);
          if (i >= 0) setState(() => _season = i);
        },
      ),
    ];

    return LayoutBuilder(builder: (context, constr) {
      final wide = constr.maxWidth >= 880;
      if (wide) {
        return Scaffold(
          body: Row(
            children: [
              NavigationRail(
                backgroundColor: AppColors.surface,
                selectedIndex: _tab,
                onDestinationSelected: (i) => setState(() => _tab = i),
                extended: constr.maxWidth >= 1080,
                minExtendedWidth: 168,
                labelType: constr.maxWidth >= 1080
                    ? NavigationRailLabelType.none
                    : NavigationRailLabelType.all,
                leading: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Column(
                    children: [
                      if (constr.maxWidth >= 1080)
                        Row(
                          children: const [
                            SizedBox(width: 10),
                            Icon(Icons.gps_fixed,
                                color: AppColors.accent, size: 22),
                            SizedBox(width: 8),
                            Text('卫戍协议',
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.accent)),
                          ],
                        )
                      else
                        const Icon(Icons.gps_fixed,
                            color: AppColors.accent, size: 22),
                    ],
                  ),
                ),
                trailing: Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _SeasonSwitcher(
                    seasons: widget.data.seasons,
                    index: _season,
                    onChanged: (i) => setState(() => _season = i),
                    compact: constr.maxWidth < 1080,
                  ),
                ),
                destinations: [
                  for (var i = 0; i < 4; i++)
                    NavigationRailDestination(
                      icon: Icon(_icons[i], size: 20),
                      selectedIcon: Icon(_selectedIcons[i],
                          size: 20, color: AppColors.accent),
                      label: Text(_titles[i],
                          style: const TextStyle(fontSize: 12.5)),
                    ),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(
                child: Scaffold(
                  appBar: AppBar(
                    title: Text(_titles[_tab]),
                    actions: [
                      if (constr.maxWidth < 1080)
                        Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: _SeasonSwitcher(
                            seasons: widget.data.seasons,
                            index: _season,
                            onChanged: (i) => setState(() => _season = i),
                          ),
                        ),
                    ],
                  ),
                  body: pages[_tab],
                ),
              ),
            ],
          ),
        );
      }
      return Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_titles[_tab]),
              Text(_seasonData.name,
                  style: const TextStyle(
                      fontSize: 11, color: AppColors.textDim)),
            ],
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: _SeasonSwitcher(
                seasons: widget.data.seasons,
                index: _season,
                onChanged: (i) => setState(() => _season = i),
              ),
            ),
          ],
        ),
        body: pages[_tab],
        bottomNavigationBar: NavigationBar(
          height: 62,
          backgroundColor: AppColors.surface,
          indicatorColor: AppColors.accent.withValues(alpha: 0.15),
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          destinations: [
            for (var i = 0; i < 4; i++)
              NavigationDestination(
                icon: Icon(_icons[i], size: 20),
                selectedIcon:
                    Icon(_selectedIcons[i], size: 20, color: AppColors.accent),
                label: _titles[i],
              ),
          ],
        ),
      );
    });
  }
}

class _SeasonSwitcher extends StatelessWidget {
  final List<SeasonData> seasons;
  final int index;
  final ValueChanged<int> onChanged;
  final bool compact;

  const _SeasonSwitcher({
    required this.seasons,
    required this.index,
    required this.onChanged,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final s = seasons[index];
    return PopupMenuButton<int>(
      initialValue: index,
      onSelected: onChanged,
      tooltip: '切换赛季',
      color: AppColors.surfaceAlt,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: AppColors.border),
      ),
      itemBuilder: (context) => [
        for (var i = 0; i < seasons.length; i++)
          PopupMenuItem(
            value: i,
            child: Row(
              children: [
                Icon(
                  i == index
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  size: 15,
                  color:
                      i == index ? AppColors.accent : AppColors.textDim,
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(seasons[i].name,
                        style: const TextStyle(fontSize: 13)),
                    Text(seasons[i].subtitle,
                        style: const TextStyle(
                            fontSize: 10, color: AppColors.textDim)),
                  ],
                ),
              ],
            ),
          ),
      ],
      child: Container(
        padding: compact
            ? const EdgeInsets.all(8)
            : const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.accent.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
          border:
              Border.all(color: AppColors.accent.withValues(alpha: 0.35)),
        ),
        child: compact
            ? const Icon(Icons.event_note,
                size: 18, color: AppColors.accent)
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(s.name,
                      style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.accent,
                          fontWeight: FontWeight.w600)),
                  const Icon(Icons.arrow_drop_down,
                      size: 16, color: AppColors.accent),
                ],
              ),
      ),
    );
  }
}
