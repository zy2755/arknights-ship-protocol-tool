import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_info.dart';
import 'models.dart';
import 'pages/bonds.dart';
import 'pages/chars.dart';
import 'pages/info.dart';
import 'pages/strategies.dart';
import 'theme.dart';
import 'theme_store.dart';
import 'widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final mode = await ThemeStore.load();
  runApp(ShipToolApp(initialMode: mode, version: kAppVersion));
}

class ShipToolApp extends StatefulWidget {
  final AppThemeMode initialMode;
  final String version;

  const ShipToolApp({
    super.key,
    this.initialMode = AppThemeMode.dark,
    this.version = '',
  });

  @override
  State<ShipToolApp> createState() => _ShipToolAppState();
}

class _ShipToolAppState extends State<ShipToolApp> {
  late AppThemeMode _mode;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
  }

  void _toggleTheme() {
    setState(() {
      _mode = _mode == AppThemeMode.dark
          ? AppThemeMode.light
          : AppThemeMode.dark;
    });
    ThemeStore.save(_mode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '卫戍协议小工具',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(_mode),
      themeAnimationDuration: Duration.zero,
      home: Bootstrap(
        themeMode: _mode,
        onToggleTheme: _toggleTheme,
        version: widget.version,
      ),
    );
  }
}

class Bootstrap extends StatefulWidget {
  final AppThemeMode themeMode;
  final VoidCallback onToggleTheme;
  final String version;

  const Bootstrap({
    super.key,
    required this.themeMode,
    required this.onToggleTheme,
    this.version = '',
  });

  @override
  State<Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<Bootstrap> {
  late final Future<AppData> _future = AppData.load();

  @override
  Widget build(BuildContext context) {
    AppColors.of(context);
    return FutureBuilder<AppData>(
      future: _future,
      builder: (context, snap) {
        if (snap.hasError) {
          return Scaffold(
            backgroundColor: AppColors.current.bg,
            body: Center(
              child: Container(
                margin: const EdgeInsets.all(24),
                padding: const EdgeInsets.all(16),
                decoration: chamferBox(
                  cut: 10,
                  color: AppColors.current.red.withValues(alpha: 0.08),
                  side: BorderSide(
                    color: AppColors.current.red.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 18,
                      color: AppColors.current.red,
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        '数据加载失败：${snap.error}',
                        style: TextStyle(
                          color: AppColors.current.red,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        if (!snap.hasData) {
          return Scaffold(
            backgroundColor: AppColors.current.bg,
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: chamferBox(
                      cut: 10,
                      cutBottomLeft: true,
                      color: AppColors.current.accent.withValues(alpha: 0.10),
                      side: BorderSide(
                        color: AppColors.current.accent.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Icon(
                      Icons.gps_fixed,
                      color: AppColors.current.accent,
                      size: 22,
                    ),
                  ),
                  const SizedBox(height: 14),
                  MicroLabel(
                    'LOADING PROTOCOL DATA',
                    color: AppColors.current.accent,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: 140,
                    child: LinearProgressIndicator(
                      minHeight: 2,
                      color: AppColors.current.accent,
                      backgroundColor: AppColors.current.border,
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        return HomeShell(
          data: snap.data!,
          themeMode: widget.themeMode,
          onToggleTheme: widget.onToggleTheme,
          version: widget.version,
        );
      },
    );
  }
}

class HomeShell extends StatefulWidget {
  final AppData data;
  final AppThemeMode themeMode;
  final VoidCallback onToggleTheme;
  final String version;

  const HomeShell({
    super.key,
    required this.data,
    required this.themeMode,
    required this.onToggleTheme,
    this.version = '',
  });

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;
  int _season = 0;

  static const _titles = ['盟约图鉴', '干员查询', '策略图鉴', '资料'];
  static const _codes = [
    'BOND ARCHIVE',
    'OPERATOR INDEX',
    'S.W.E.E.P. STRATEGIES',
    'DATA TERMINAL',
  ];

  SeasonData get _seasonData => widget.data.seasons[_season];

  @override
  Widget build(BuildContext context) {
    AppColors.of(context);
    final upcoming = (widget.data.upcoming?.seasonId == _seasonData.id)
        ? widget.data.upcoming
        : null;
    final pages = [
      BondsPage(
        key: ValueKey('b-${_seasonData.id}'),
        season: _seasonData,
        upcoming: upcoming,
      ),
      CharsPage(key: ValueKey('c-${_seasonData.id}'), season: _seasonData),
      StrategiesPage(key: ValueKey('s-${_seasonData.id}'), season: _seasonData),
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

    return Scaffold(
      backgroundColor: AppColors.current.bg,
      // Android 15 起默认全屏铺满，这里按主题调整状态栏图标明暗
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: Theme.of(context).brightness == Brightness.light
            ? SystemUiOverlayStyle.dark.copyWith(
                statusBarColor: Colors.transparent,
              )
            : SystemUiOverlayStyle.light.copyWith(
                statusBarColor: Colors.transparent,
              ),
        child: Stack(
          children: [
            Positioned.fill(child: GridBackdrop()),
            // 顶部避让状态栏；底部由 _BottomNav 自行处理安全区
            Positioned.fill(
              child: SafeArea(
                top: true,
                bottom: false,
                child: LayoutBuilder(
                  builder: (context, constr) {
                    final wide = constr.maxWidth >= 880;
                    final extended = constr.maxWidth >= 1080;
                    if (wide) {
                      return Row(
                        children: [
                          _SideNav(
                            extended: extended,
                            tab: _tab,
                            onTab: (i) => setState(() => _tab = i),
                            seasons: widget.data.seasons,
                            season: _season,
                            onSeason: (i) => setState(() => _season = i),
                            version: widget.version,
                          ),
                          Container(width: 1, color: AppColors.current.border),
                          Expanded(
                            child: Column(
                              children: [
                                _TopBar(
                                  title: _titles[_tab],
                                  code: _codes[_tab],
                                  showStatus: constr.maxWidth >= 1180,
                                  seasons: widget.data.seasons,
                                  season: _season,
                                  onSeason: (i) => setState(() => _season = i),
                                  themeMode: widget.themeMode,
                                  onToggleTheme: widget.onToggleTheme,
                                ),
                                Expanded(child: pages[_tab]),
                              ],
                            ),
                          ),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        _TopBar(
                          title: _titles[_tab],
                          code: _codes[_tab],
                          subtitle: _seasonData.name,
                          showStatus: false,
                          seasons: widget.data.seasons,
                          season: _season,
                          onSeason: (i) => setState(() => _season = i),
                          themeMode: widget.themeMode,
                          onToggleTheme: widget.onToggleTheme,
                        ),
                        Expanded(child: pages[_tab]),
                        _BottomNav(
                          tab: _tab,
                          onTab: (i) => setState(() => _tab = i),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 顶栏：页面代号 + 数据状态灯 + 赛季切换
class _TopBar extends StatelessWidget {
  final String title;
  final String code;
  final String? subtitle;
  final bool showStatus;
  final List<SeasonData> seasons;
  final int season;
  final ValueChanged<int> onSeason;
  final AppThemeMode themeMode;
  final VoidCallback onToggleTheme;

  const _TopBar({
    required this.title,
    required this.code,
    this.subtitle,
    required this.showStatus,
    required this.seasons,
    required this.season,
    required this.onSeason,
    required this.themeMode,
    required this.onToggleTheme,
  });

  @override
  Widget build(BuildContext context) {
    AppColors.of(context);
    return Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.current.surface.withValues(alpha: 0.66),
        border: Border(bottom: BorderSide(color: AppColors.current.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: headingStyle(size: 16, spacing: 0.6, height: 1.2),
                ),
                MicroLabel(
                  subtitle == null ? code : '$code · $subtitle',
                  color: AppColors.current.accent.withValues(alpha: 0.75),
                  size: 8.5,
                ),
              ],
            ),
          ),
          if (showStatus) ...[
            StatusLed(),
            const SizedBox(width: 7),
            MicroLabel(
              'DATA SYNCED · $kDataSyncedOn',
              color: AppColors.current.textDim.withValues(alpha: 0.85),
            ),
            const SizedBox(width: 14),
          ],
          _ThemeToggle(mode: themeMode, onToggle: onToggleTheme),
          const SizedBox(width: 8),
          _SeasonSwitcher(seasons: seasons, index: season, onChanged: onSeason),
        ],
      ),
    );
  }
}

/// 桌面侧栏：编号导航 + 切角选中态
class _SideNav extends StatelessWidget {
  final bool extended;
  final int tab;
  final ValueChanged<int> onTab;
  final List<SeasonData> seasons;
  final int season;
  final ValueChanged<int> onSeason;
  final String version;

  const _SideNav({
    required this.extended,
    required this.tab,
    required this.onTab,
    required this.seasons,
    required this.season,
    required this.onSeason,
    this.version = '',
  });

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

  @override
  Widget build(BuildContext context) {
    AppColors.of(context);
    return Container(
      width: extended ? 212 : 76,
      color: AppColors.current.surfaceAlt.withValues(alpha: 0.86),
      child: Column(
        crossAxisAlignment: extended
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
            child: extended
                ? Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: chamferBox(
                          cut: 8,
                          cutBottomLeft: true,
                          color: AppColors.current.accent.withValues(
                            alpha: 0.10,
                          ),
                          side: BorderSide(
                            color: AppColors.current.accent.withValues(
                              alpha: 0.5,
                            ),
                          ),
                        ),
                        child: Icon(
                          Icons.gps_fixed,
                          color: AppColors.current.accent,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '卫戍协议',
                              style: headingStyle(
                                size: 15,
                                spacing: 1,
                                color: AppColors.current.text,
                              ),
                            ),
                            MicroLabel(
                              'GARRISON PROTOCOL',
                              size: 8,
                              color: AppColors.current.accent.withValues(
                                alpha: 0.7,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: chamferBox(
                      cut: 8,
                      cutBottomLeft: true,
                      color: AppColors.current.accent.withValues(alpha: 0.10),
                      side: BorderSide(
                        color: AppColors.current.accent.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Icon(
                      Icons.gps_fixed,
                      color: AppColors.current.accent,
                      size: 18,
                    ),
                  ),
          ),
          for (var i = 0; i < 4; i++) _item(i),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: _SeasonSwitcher(
              seasons: seasons,
              index: season,
              onChanged: onSeason,
              compact: !extended,
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.only(bottom: 12, left: 16, right: 16),
            child: MicroLabel(
              version.isEmpty
                  ? (extended ? 'LOCAL DATA' : 'LOCAL')
                  : (extended ? 'V$version · LOCAL DATA' : 'V$version'),
              size: 8,
              color: AppColors.current.textDim.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _item(int i) {
    final selected = tab == i;
    final row = Row(
      mainAxisAlignment: extended
          ? MainAxisAlignment.start
          : MainAxisAlignment.center,
      children: [
        Container(
          width: 3,
          height: 16,
          color: selected ? AppColors.current.accent : Colors.transparent,
        ),
        if (extended) const SizedBox(width: 9),
        Icon(
          selected ? _selectedIcons[i] : _icons[i],
          size: 19,
          color: selected
              ? AppColors.current.accent
              : AppColors.current.textDim,
        ),
        if (extended) ...[
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              _titles[i],
              style: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected
                    ? AppColors.current.text
                    : AppColors.current.textDim,
              ),
            ),
          ),
          MicroLabel(
            '0${i + 1}',
            size: 9,
            color: selected
                ? AppColors.current.accent.withValues(alpha: 0.85)
                : AppColors.current.textDim.withValues(alpha: 0.5),
          ),
        ],
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: InkWell(
        onTap: () => onTab(i),
        borderRadius: BorderRadius.circular(2),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: chamferBox(
            cut: 8,
            color: selected
                ? AppColors.current.accent.withValues(alpha: 0.10)
                : Colors.transparent,
            side: BorderSide(
              color: selected
                  ? AppColors.current.accent.withValues(alpha: 0.4)
                  : Colors.transparent,
            ),
          ),
          child: extended ? row : Tooltip(message: _titles[i], child: row),
        ),
      ),
    );
  }
}

/// 移动端底栏：顶部指示条式导航
class _BottomNav extends StatelessWidget {
  final int tab;
  final ValueChanged<int> onTab;

  const _BottomNav({required this.tab, required this.onTab});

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

  @override
  Widget build(BuildContext context) {
    AppColors.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.current.surface,
        border: Border(top: BorderSide(color: AppColors.current.border)),
      ),
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
      child: SizedBox(
        height: 58,
        child: Row(
          children: [
            for (var i = 0; i < 4; i++)
              Expanded(
                child: InkWell(
                  onTap: () => onTab(i),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        height: 2,
                        width: 26,
                        color: i == tab
                            ? AppColors.current.accent
                            : Colors.transparent,
                      ),
                      const SizedBox(height: 6),
                      Icon(
                        i == tab ? _selectedIcons[i] : _icons[i],
                        size: 19,
                        color: i == tab
                            ? AppColors.current.accent
                            : AppColors.current.textDim,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _titles[i],
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: i == tab
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: i == tab
                              ? AppColors.current.text
                              : AppColors.current.textDim,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 深浅主题切换：太阳 / 月亮按钮，切换后立即重建整棵树。
class _ThemeToggle extends StatelessWidget {
  final AppThemeMode mode;
  final VoidCallback onToggle;

  const _ThemeToggle({required this.mode, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    AppColors.of(context);
    final isLight = mode == AppThemeMode.light;
    final c = AppColors.current;
    return Tooltip(
      message: isLight ? '切换到深色终端' : '切换到骨白档案',
      child: InkWell(
        onTap: onToggle,
        borderRadius: BorderRadius.circular(2),
        child: Container(
          width: 34,
          height: 30,
          alignment: Alignment.center,
          decoration: chamferBox(
            cut: 6,
            color: c.accent.withValues(alpha: 0.08),
            side: BorderSide(color: c.accent.withValues(alpha: 0.4)),
          ),
          child: Icon(
            isLight ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
            size: 16,
            color: c.accent,
          ),
        ),
      ),
    );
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
    AppColors.of(context);
    final s = seasons[index];
    return PopupMenuButton<int>(
      initialValue: index,
      onSelected: onChanged,
      tooltip: '切换赛季',
      color: AppColors.current.surfaceAlt,
      shape: ChamferShape(
        cut: 10,
        side: BorderSide(color: AppColors.current.border),
      ),
      itemBuilder: (context) => [
        for (var i = 0; i < seasons.length; i++)
          PopupMenuItem(
            value: i,
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: chamferBox(
                    cut: 3,
                    color: i == index
                        ? AppColors.current.accent
                        : Colors.transparent,
                    side: BorderSide(
                      color: i == index
                          ? AppColors.current.accent
                          : AppColors.current.border,
                    ),
                  ),
                ),
                const SizedBox(width: 9),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      seasons[i].name,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: i == index
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                    Text(seasons[i].subtitle, style: mono(size: 9.5)),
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
        decoration: chamferBox(
          cut: 6,
          color: AppColors.current.accent.withValues(alpha: 0.08),
          side: BorderSide(
            color: AppColors.current.accent.withValues(alpha: 0.4),
          ),
        ),
        child: compact
            ? Icon(Icons.event_note, size: 18, color: AppColors.current.accent)
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    s.name,
                    style: mono(
                      size: 11.5,
                      color: AppColors.current.accent,
                      weight: FontWeight.w700,
                      spacing: 0.3,
                    ),
                  ),
                  Icon(
                    Icons.arrow_drop_down,
                    size: 16,
                    color: AppColors.current.accent,
                  ),
                ],
              ),
      ),
    );
  }
}
