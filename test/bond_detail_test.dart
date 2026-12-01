import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ship_protocol_tool/models.dart';
import 'package:ship_protocol_tool/pages/bonds.dart';
import 'package:ship_protocol_tool/theme.dart';
import 'package:ship_protocol_tool/widgets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// 资源读取是真实 IO，必须放在 tester.runAsync 里，否则 fake-async 会一直挂起
  Future<AppData> loadData(WidgetTester tester) async {
    final data = await tester.runAsync(AppData.load);
    return data!;
  }

  testWidgets('谢拉格详情页：词条、教程、搭配都能渲染', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    final data = await loadData(tester);
    final season = data.seasons.firstWhere((s) => s.id == 'seq1');
    final bond = season.bonds.firstWhere((b) => b.name == '谢拉格');

    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(),
      home: BondDetailPage(season: season, bond: bond, upcoming: data.upcoming),
    ));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('盟约效果'), findsOneWidget);

    // 词条区：往下滚到「相关词条」，确认不眠雪山内容存在
    await tester.scrollUntilVisible(find.text('相关词条'), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('相关词条'), findsOneWidget);
    expect(find.textContaining('不眠雪山'), findsWidgets);

    // 教程区
    await tester.scrollUntilVisible(find.text('叠层教程'), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('叠层教程'), findsOneWidget);

    // 搭配区
    await tester.scrollUntilVisible(find.text('搭配推荐'), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('搭配推荐'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });

  testWidgets('炎详情页：四格统计点击可跳转且不报错', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    final data = await loadData(tester);
    final season = data.seasons.firstWhere((s) => s.id == 'seq1');
    final bond = season.bonds.firstWhere((b) => b.name == '炎');

    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(),
      home: BondDetailPage(season: season, bond: bond),
    ));
    await tester.pump(const Duration(milliseconds: 300));

    Future<void> scrollToTop() async {
      // 往上滚直到统计条重新回到可视区，比一次大位移拖拽更稳
      await tester.scrollUntilVisible(
        find.text('激活人数').first,
        -240,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(tester.getRect(find.text('激活人数').first).top, lessThan(800));
    }

    // 每次点完回到顶部，再点下一格；跳转后标题应落在可视区域内
    final targets = {
      '激活人数': '盟约效果',
      '所属干员': '所属干员',
      '叠层来源': '叠层教程',
      '可搭配': '搭配推荐',
    };
    for (final label in ['激活人数', '所属干员', '叠层来源', '可搭配']) {
      await tester.tap(find.text(label).first);
      await tester.pump(); // 先起动画帧
      await tester.pumpAndSettle(); // 再推进到动画结束
      final section = targets[label]!;
      final sectionTitle = find.descendant(
          of: find.byType(SectionCard), matching: find.text(section));
      expect(sectionTitle, findsWidgets);
      final rect = tester.getRect(sectionTitle.first);
      expect(rect.top, greaterThanOrEqualTo(0),
          reason: '点「$label」后应滚动到对应区块');
      expect(rect.top, lessThan(800), reason: '「$section」应进入可视区');
      await scrollToTop();
    }

    expect(tester.takeException(), isNull);
  });

  testWidgets('叠层教程能解析层数收益与分组', (tester) async {
    final data = await loadData(tester);
    final season = data.seasons.firstWhere((s) => s.id == 'seq1');
    final bond = season.bonds.firstWhere((b) => b.name == '炎');
    final stackers = season.stackersOf(bond);

    expect(stackers, isNotEmpty);
    expect(stackers.where((s) => s.category == 'acquire'), isNotEmpty);
    expect(stackers.any((s) => s.normalGain.startsWith('+')), isTrue);
  });

  testWidgets('搭配推荐能给出双开结论与补位建议', (tester) async {
    final data = await loadData(tester);
    final season = data.seasons.firstWhere((s) => s.id == 'seq1');
    final bond = season.bonds.firstWhere((b) => b.name == '炎');
    final synergies = season.synergiesOf(bond);

    expect(synergies, isNotEmpty);
    expect(synergies.first.gap, lessThanOrEqualTo(synergies.last.gap));
    expect(synergies.any((s) => s.gap > 0 && s.filler != null), isTrue);
  });
}
