import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ship_protocol_tool/main.dart';
import 'package:ship_protocol_tool/models.dart';
import 'package:ship_protocol_tool/theme.dart';
import 'package:ship_protocol_tool/widgets.dart';

/// 重设计后的外壳与主流程冒烟测试：
/// 桌面 / 移动两种布局下走一遍 查盟约 → 查干员 → 看策略 → 切赛季。
/// 注意：StatusLed 是无限呼吸动画，全程不能用 pumpAndSettle。
class _TestShellHost extends StatefulWidget {
  final AppData data;

  const _TestShellHost({required this.data});

  @override
  State<_TestShellHost> createState() => _TestShellHostState();
}

class _TestShellHostState extends State<_TestShellHost> {
  AppThemeMode _mode = AppThemeMode.dark;

  void _toggle() {
    setState(() {
      _mode = _mode == AppThemeMode.dark
          ? AppThemeMode.light
          : AppThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: buildTheme(_mode),
      themeAnimationDuration: Duration.zero,
      home: HomeShell(
        data: widget.data,
        themeMode: _mode,
        onToggleTheme: _toggle,
      ),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AppData> loadData(WidgetTester tester) async {
    final data = await tester.runAsync(AppData.load);
    return data!;
  }

  /// 路由 push/pop 后需要两帧：第一帧装入路由，第二帧推进转场
  Future<void> settle(WidgetTester tester, [int ms = 400]) async {
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pump(Duration(milliseconds: ms));
  }

  Future<void> pumpShell(WidgetTester tester, AppData data,
      {required Size size, required double dpr}) async {
    tester.view.physicalSize = size * dpr;
    tester.view.devicePixelRatio = dpr;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_TestShellHost(data: data));
    await tester.pump(const Duration(milliseconds: 350));
  }

  testWidgets('桌面 1440：四个页签 + 盟约详情 + 干员搜索 + 策略弹窗 + 切赛季',
      (tester) async {
    final data = await loadData(tester);
    await pumpShell(tester, data, size: const Size(1440, 900), dpr: 1);

    // 侧栏与顶栏代号
    expect(find.text('盟约图鉴'), findsWidgets);
    expect(find.text('BOND ARCHIVE'), findsOneWidget);
    expect(find.text('核心盟约'), findsOneWidget);

    // 盟约详情：点卡片 → 四格统计 → 跳转锚点
    // 名称从数据里取，避免数据重抓后专名写死导致用例失效
    final coreBond = data.seasons.first.coreBonds.first;
    await tester.tap(find.text(coreBond.name).first);
    await settle(tester);
    expect(find.text('盟约效果'), findsOneWidget);
    await tester.tap(find.text('所属干员').first);
    await tester.pump(const Duration(milliseconds: 600));
    expect(tester.takeException(), isNull);
    await tester.tap(find.byType(BackButton));
    await settle(tester);

    // 干员查询：搜索 + 等阶筛选 + 详情
    await tester.tap(find.text('干员查询').first);
    await tester.pump(const Duration(milliseconds: 350));
    final known = data.seasons.first.chars.first;
    await tester.enterText(find.byType(TextField), known.name);
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text(known.name), findsWidgets);
    await tester.enterText(find.byType(TextField), '');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Ⅵ').first);
    await tester.pump(const Duration(milliseconds: 200));
    final six = data.seasons.first.chars.firstWhere((c) => c.rank == 6);
    await tester.tap(find.text(six.name).first);
    await settle(tester);
    expect(find.text('干员特质'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await settle(tester);

    // 策略图鉴：弹窗开合
    await tester.tap(find.text('策略图鉴').first);
    await tester.pump(const Duration(milliseconds: 350));
    final s0 = data.seasons.first.strategies.first;
    await tester.tap(find.text(s0.name).first);
    await settle(tester);
    expect(find.textContaining('初始生命值'), findsWidgets);
    await tester.tap(find.byIcon(Icons.close));
    await settle(tester);

    // 资料页 + 赛季切换（顶栏下拉）
    await tester.tap(find.text('资料').first);
    await tester.pump(const Duration(milliseconds: 350));
    // seq1 的「平衡性调整」区块很高，赛季资料在首屏缓存区之外，需先滚动
    await tester.scrollUntilVisible(find.text('赛季资料'), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('赛季资料'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_drop_down).first);
    await settle(tester);
    await tester.tap(find.text(data.seasons[1].name).last);
    await settle(tester);
    expect(tester.takeException(), isNull);

    // 反复切页签，确认状态与循环稳定
    for (var round = 0; round < 3; round++) {
      for (final t in ['盟约图鉴', '干员查询', '策略图鉴', '资料']) {
        await tester.tap(find.text(t).first);
        await tester.pump(const Duration(milliseconds: 250));
      }
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('移动 390：底栏导航 + 搜索筛选 + 详情往返 + 赛季行切换',
      (tester) async {
    final data = await loadData(tester);
    await pumpShell(tester, data, size: const Size(390, 844), dpr: 3);

    expect(find.text('盟约图鉴'), findsWidgets);
    // 底栏四个入口都在
    for (final t in ['干员查询', '策略图鉴', '资料']) {
      expect(find.text(t), findsOneWidget);
    }

    await tester.tap(find.text('干员查询').last);
    await tester.pump(const Duration(milliseconds: 350));
    final c0 = data.seasons.first.chars.first;
    await tester.enterText(find.byType(TextField), c0.name);
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);
    await tester.enterText(find.byType(TextField), '');
    await tester.pump(const Duration(milliseconds: 200));

    // 打开第一个干员详情再返回
    await tester.tap(find.text(c0.name).first);
    await settle(tester);
    expect(find.text('干员特质'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await settle(tester);

    // 盟约详情在窄屏不溢出
    await tester.tap(find.text('盟约图鉴').last);
    await tester.pump(const Duration(milliseconds: 350));
    await tester.tap(find.text(data.seasons.first.coreBonds.first.name).first);
    await settle(tester);
    expect(find.text('盟约效果'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('搭配推荐'), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    await tester.tap(find.byType(BackButton));
    await settle(tester);

    // 资料页点赛季行切换
    await tester.tap(find.text('资料').last);
    await tester.pump(const Duration(milliseconds: 350));
    await tester.scrollUntilVisible(find.text(data.seasons[2].name), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text(data.seasons[2].name).last);
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);
  });

  testWidgets('主题按钮：深色切换到浅色，再切回深色', (tester) async {
    final data = await loadData(tester);
    await pumpShell(tester, data, size: const Size(1440, 900), dpr: 1);

    // 默认深色：按钮提示切到浅色，标题保持无衬线
    expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
    var ctx = tester.element(find.text('盟约图鉴').first);
    expect(Theme.of(ctx).brightness, Brightness.dark);
    var brand = tester.widget<Text>(find.text('卫戍协议').first);
    expect(brand.style?.fontFamily, isNull);
    expect(brand.style?.color, AppColors.dark.text);

    await tester.tap(find.byIcon(Icons.light_mode_outlined));
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
    ctx = tester.element(find.text('盟约图鉴').first);
    expect(Theme.of(ctx).brightness, Brightness.light);
    brand = tester.widget<Text>(find.text('卫戍协议').first);
    expect(brand.style?.fontFamily, 'Source Han Serif SC');
    expect(brand.style?.color, AppColors.light.text);

    await tester.tap(find.byIcon(Icons.dark_mode_outlined));
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('浅色主题：四个页签与盟约详情均可用', (tester) async {
    final data = await loadData(tester);
    await pumpShell(tester, data, size: const Size(1440, 900), dpr: 1);

    await tester.tap(find.byIcon(Icons.light_mode_outlined));
    await tester.pump(const Duration(milliseconds: 350));

    // 壳层底色与主题亮度都切到骨白档案
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
    expect(scaffold.backgroundColor, AppColors.light.bg);
    expect(
      Theme.of(tester.element(find.text('盟约图鉴').first)).brightness,
      Brightness.light,
    );

    // 盟约详情路由也继承浅色主题
    await tester.tap(find.text(data.seasons.first.coreBonds.first.name).first);
    await settle(tester);
    expect(find.text('盟约效果'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.text('盟约效果').first)).brightness,
      Brightness.light,
    );
    expect(tester.takeException(), isNull);
    await tester.tap(find.byType(BackButton));
    await settle(tester);

    // 四个页签在浅色下都能构建且不溢出
    for (final t in ['干员查询', '策略图鉴', '资料', '盟约图鉴']) {
      await tester.tap(find.text(t).first);
      await tester.pump(const Duration(milliseconds: 350));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('浅色移动端 390：切换后页面不溢出', (tester) async {
    final data = await loadData(tester);
    await pumpShell(tester, data, size: const Size(390, 844), dpr: 3);

    await tester.tap(find.byIcon(Icons.light_mode_outlined));
    await tester.pump(const Duration(milliseconds: 350));
    expect(
      Theme.of(tester.element(find.text('盟约图鉴').first)).brightness,
      Brightness.light,
    );

    await tester.tap(find.text('干员查询').last);
    await tester.pump(const Duration(milliseconds: 350));
    await tester.enterText(
        find.byType(TextField), data.seasons.first.chars.first.name);
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('盟约图鉴').last);
    await tester.pump(const Duration(milliseconds: 350));
    await tester.tap(find.text(data.seasons.first.coreBonds.first.name).first);
    await settle(tester);
    expect(find.text('盟约效果'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('移动端状态栏安全区：顶栏不会被系统状态栏遮挡', (tester) async {
    final data = await loadData(tester);
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    // 模拟状态栏 24 逻辑像素（72 物理像素）
    tester.view.padding = const FakeViewPadding(top: 72);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_TestShellHost(data: data));
    await tester.pump(const Duration(milliseconds: 350));

    final titleRect = tester.getRect(find.text('盟约图鉴').first);
    expect(titleRect.top, greaterThanOrEqualTo(24));
    expect(tester.takeException(), isNull);
  });

  testWidgets('三个词条的干员卡片不会溢出方框', (tester) async {
    final data = await loadData(tester);
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_TestShellHost(data: data));
    await tester.pump(const Duration(milliseconds: 350));

    final season = data.seasons.first;
    final char = season.chars.firstWhere(
      (c) =>
          c.bonds.where((id) => season.bondById.containsKey(id)).length >= 3,
    );
    final bondNames = char.bonds
        .map((id) => season.bondById[id]?.name)
        .whereType<String>()
        .toList();

    await tester.tap(find.text('干员查询').last);
    await tester.pump(const Duration(milliseconds: 350));
    await tester.enterText(find.byType(TextField), char.name);
    await tester.pump(const Duration(milliseconds: 350));

    final cardName = find.descendant(
        of: find.byType(GridView), matching: find.text(char.name));
    final card = find.ancestor(of: cardName.first, matching: find.byType(HoverCard));
    final cardRect = tester.getRect(card);
    for (final name in bondNames) {
      final tagRect =
          tester.getRect(find.descendant(of: card, matching: find.text(name)));
      expect(tagRect.bottom, lessThanOrEqualTo(cardRect.bottom),
          reason: '「$name」标签超出卡片底部');
    }
    expect(tester.takeException(), isNull);
  });
}