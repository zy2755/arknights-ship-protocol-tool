import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../models.dart';
import '../theme.dart';
import '../widgets.dart';
import 'chars.dart';

/// 盟约图鉴列表
class BondsPage extends StatefulWidget {
  final SeasonData season;
  final Upcoming? upcoming;

  const BondsPage({super.key, required this.season, this.upcoming});

  @override
  State<BondsPage> createState() => _BondsPageState();
}

class _BondsPageState extends State<BondsPage> {
  @override
  Widget build(BuildContext context) {
    AppColors.of(context);
    final core = widget.season.coreBonds;
    final regular = widget.season.regularBonds;
    return LayoutBuilder(builder: (context, constr) {
      final w = constr.maxWidth;
      final cols = w >= 1180 ? 4 : (w >= 860 ? 3 : (w >= 560 ? 2 : 1));
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          GroupHeader(
              title: '核心盟约',
              sub: '${core.length} 个 · 以地区划分，决定队伍主轴',
              color: AppColors.current.core,
              code: 'CORE'),
          _grid(context, core, cols),
          const SizedBox(height: 20),
          GroupHeader(
              title: '附加盟约',
              sub: '${regular.length} 个 · 与核心盟约叠加搭配',
              color: AppColors.current.regular,
              code: 'AUX'),
          _grid(context, regular, cols),
        ],
      );
    });
  }

  Widget _grid(BuildContext context, List<Bond> bonds, int cols) {
    // 跟随系统字体缩放，避免大字号时三行描述被裁切
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6);
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: bonds.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        // 128 时第三行描述会被裁掉半行字形，150 保证三行完整 + 省略号
        mainAxisExtent: 150 * scale,
      ),
      itemBuilder: (context, i) {
        final b = bonds[i];
        return _BondCard(
          bond: b,
          memberCount: b.members.length,
          upcoming: widget.upcoming,
          onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => BondDetailPage(
                season: widget.season,
                bond: b,
                upcoming: widget.upcoming),
          )),
        );
      },
    );
  }
}

class _BondCard extends StatelessWidget {
  final Bond bond;
  final int memberCount;
  final Upcoming? upcoming;
  final VoidCallback onTap;

  const _BondCard(
      {required this.bond,
      required this.memberCount,
      this.upcoming,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    AppColors.of(context);
    final c = bond.isCore ? AppColors.current.core : AppColors.current.regular;
    final text = bond.wikiDesc.isNotEmpty ? bond.wikiDesc : bond.desc;
    final changed = !(upcoming?.applied ?? false) &&
        (upcoming?.isBondChanged(bond.name) ?? false);
    return HoverCard(
      onTap: onTap,
      radius: 14,
      padding: const EdgeInsets.all(14),
      color: AppColors.current.surface,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          c.withValues(alpha: 0.10),
          AppColors.current.surface,
          AppColors.current.surface,
        ],
        stops: const [0, 0.55, 1],
      ),
      child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(bond.name,
                        style: headingStyle(
                            size: 17,
                            weight: FontWeight.w700,
                            color: AppColors.current.text)),
                  ),
                  if (changed)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: chamferBox(
                        cut: 4,
                        color: AppColors.current.red.withValues(alpha: 0.14),
                        side: BorderSide(
                            color: AppColors.current.red.withValues(alpha: 0.5)),
                      ),
                      child: Text('12.2 更新',
                          style: TextStyle(
                              fontSize: 9.5, color: AppColors.current.red)),
                    ),
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: chamferBox(
                      cut: 4,
                      color: c.withValues(alpha: 0.14),
                      side: BorderSide(color: c.withValues(alpha: 0.35)),
                    ),
                    child: Text('激活 ${bond.activeCount}',
                        style: mono(size: 10.5, color: c, spacing: 0.2)),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.people_alt_outlined,
                      size: 12, color: AppColors.current.textDim),
                  const SizedBox(width: 4),
                  Text('$memberCount 名干员',
                      style: mono(size: 10.5)),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: RichDesc(
                  text,
                  maxLines: 3,
                  style: TextStyle(
                      fontSize: 11.5, height: 1.45, color: AppColors.current.textDim),
                ),
              ),
            ],
      ),
    );
  }
}

/// 盟约详情页
class BondDetailPage extends StatefulWidget {
  final SeasonData season;
  final Bond bond;
  final Upcoming? upcoming;

  const BondDetailPage(
      {super.key, required this.season, required this.bond, this.upcoming});

  @override
  State<BondDetailPage> createState() => _BondDetailPageState();
}

class _BondDetailPageState extends State<BondDetailPage> {
  final _effectKey = GlobalKey();
  final _stackKey = GlobalKey();
  final _synergyKey = GlobalKey();
  final _membersKey = GlobalKey();
  final _ctrl = ScrollController();
  bool _showTop = false;

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(() {
      final show = _ctrl.offset > 320;
      if (show != _showTop) setState(() => _showTop = show);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  /// 跳到指定区块：自己算偏移，避免 ensureVisible 对「比屏幕还高」的区块贴底
  void _jumpTo(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx == null) return;
    final box = ctx.findRenderObject() as RenderBox?;
    if (box == null) return;
    final viewport = RenderAbstractViewport.of(box) as RenderBox;
    final dy = box.localToGlobal(Offset.zero, ancestor: viewport).dy;
    final target =
        (_ctrl.offset + dy - 8).clamp(0.0, _ctrl.position.maxScrollExtent);
    _ctrl.animateTo(
      target,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    AppColors.of(context);
    final season = widget.season;
    final bond = widget.bond;
    final c = bond.isCore ? AppColors.current.core : AppColors.current.regular;
    final members = season.membersOf(bond);
    final stackers = season.stackersOf(bond);
    final synergies = season.synergiesOf(bond);
    final strategies = season.strategiesForBond(bond);
    final glossary = season.glossaryFor(bond);
    const maxW = 920.0;

    return Scaffold(
      backgroundColor: AppColors.current.bg,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 9,
              height: 9,
              decoration: chamferBox(cut: 2.5, color: c, side: BorderSide.none),
            ),
            const SizedBox(width: 9),
            Text(bond.name),
            const SizedBox(width: 9),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: chamferBox(
                cut: 4,
                color: c.withValues(alpha: 0.14),
                side: BorderSide(color: c.withValues(alpha: 0.35)),
              ),
              child: Text(bond.isCore ? '核心盟约' : '附加盟约',
                  style: TextStyle(fontSize: 10.5, color: c)),
            ),
          ],
        ),
      ),
      floatingActionButton: _showTop
          ? FloatingActionButton.small(
              onPressed: () => _ctrl.animateTo(
                0,
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOutCubic,
              ),
              backgroundColor: AppColors.current.surfaceAlt,
              foregroundColor: AppColors.current.text,
              elevation: 2,
              tooltip: '回到顶部',
              child: const Icon(Icons.arrow_upward, size: 18),
            )
          : null,
      body: Stack(
        children: [
          Positioned.fill(child: GridBackdrop()),
          Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxW),
          // 用 SingleChildScrollView：整页一次构建，跳转锚点才拿得到 context
          child: SingleChildScrollView(
            controller: _ctrl,
            padding: EdgeInsets.fromLTRB(
                18, 4, 18, 24 + MediaQuery.paddingOf(context).bottom),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              if ((widget.upcoming?.isBondChanged(bond.name) ?? false) &&
                  !(widget.upcoming?.applied ?? true)) ...[
                _UpcomingBanner(note: widget.upcoming!.bondNote(bond.name)!),
                const SizedBox(height: 14),
              ],
              // 概览（四格可点击跳转）
              Row(
                children: [
                  Expanded(
                    child: _statTile(
                        icon: Icons.shield_outlined,
                        label: '激活人数',
                        value: '${bond.activeCount}',
                        color: c,
                        onTap: () => _jumpTo(_effectKey)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _statTile(
                        icon: Icons.groups_2_outlined,
                        label: '所属干员',
                        value: '${members.length}',
                        color: AppColors.current.text,
                        onTap: () => _jumpTo(_membersKey)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _statTile(
                        icon: Icons.school_outlined,
                        label: '叠层来源',
                        value: '${stackers.length}',
                        color: AppColors.current.cyan,
                        onTap: () => _jumpTo(_stackKey)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _statTile(
                        icon: Icons.hub_outlined,
                        label: '可搭配',
                        value: '${synergies.length}',
                        color: AppColors.current.regular,
                        onTap: () => _jumpTo(_synergyKey)),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // 盟约效果
              SectionCard(
                key: _effectKey,
                title: '盟约效果',
                icon: Icons.auto_awesome_outlined,
                child: _EffectBlock(bond: bond),
              ),
              if (glossary.isNotEmpty) ...[
                const SizedBox(height: 14),
                SectionCard(
                  title: '相关词条',
                  icon: Icons.menu_book_outlined,
                  trailing: Text('盟约效果里「参见」的内容',
                      style: TextStyle(
                          fontSize: 11, color: AppColors.current.textDim)),
                  child: Column(
                    children: [
                      for (final g in glossary) _GlossaryBlock(entry: g),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),

              // 叠层教程
              SectionCard(
                key: _stackKey,
                title: '叠层教程',
                icon: Icons.school_outlined,
                trailing: Text('${stackers.length} 名干员',
                    style: TextStyle(
                        fontSize: 11.5, color: AppColors.current.textDim)),
                child: _Tutorial(
                  season: season,
                  bond: bond,
                  stackers: stackers,
                ),
              ),
              const SizedBox(height: 14),

              // 搭配推荐
              SectionCard(
                key: _synergyKey,
                title: '搭配推荐',
                icon: Icons.hub_outlined,
                child: _SynergyBlock(
                  season: season,
                  bond: bond,
                  synergies: synergies,
                ),
              ),
              const SizedBox(height: 14),

              // 所属干员
              SectionCard(
                key: _membersKey,
                title: '所属干员',
                icon: Icons.groups_2_outlined,
                trailing: Text('${members.length} 名',
                    style: TextStyle(
                        fontSize: 11.5, color: AppColors.current.textDim)),
                child: members.isEmpty
                    ? const EmptyHint('此盟约不限定所属干员')
                    : _MembersByRank(season: season, members: members),
              ),

              // 相关策略
              if (strategies.isNotEmpty) ...[
                const SizedBox(height: 14),
                _StrategyLinks(strategies: strategies, bond: bond),
              ],
              ],
            ),
          ),
        ),
          ),
        ],
      ),
    );
  }

  Widget _statTile({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        mouseCursor: SystemMouseCursors.click,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
          decoration: chamferBox(
            cut: 10,
            side: BorderSide(color: AppColors.current.border),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [color.withValues(alpha: 0.10), AppColors.current.surface],
            ),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 12, color: color.withValues(alpha: 0.9)),
                  const SizedBox(width: 5),
                  Text(value,
                      style: mono(
                          size: 20,
                          color: color,
                          weight: FontWeight.w700,
                          spacing: 0,
                          height: 1.1)),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(label,
                      style: TextStyle(
                          fontSize: 11, color: AppColors.current.textDim)),
                  const SizedBox(width: 2),
                  Icon(Icons.south, size: 9, color: AppColors.current.textDim),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 盟约效果正文
class _EffectBlock extends StatelessWidget {
  final Bond bond;

  const _EffectBlock({required this.bond});

  @override
  Widget build(BuildContext context) {
    AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (bond.desc.isNotEmpty) RichDesc(bond.desc),
        if (bond.wikiDesc.isNotEmpty &&
            bond.wikiDesc.trim() != bond.desc.trim()) ...[
          const SizedBox(height: 10),
          Text('详细数值',
              style: TextStyle(
                  fontSize: 12,
                  color: AppColors.current.accent,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          RichDesc(bond.wikiDesc,
              style: TextStyle(
                  fontSize: 13, height: 1.6, color: AppColors.current.textDim)),
        ],
        if (bond.wikiDesc.isEmpty) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.hourglass_empty,
                  size: 13, color: AppColors.current.textDim),
              SizedBox(width: 5),
              Expanded(
                child: Text('详细数值整理中，当前以游戏内【协议数据库】为准。',
                    style: TextStyle(
                        fontSize: 11.5,
                        height: 1.4,
                        color: AppColors.current.textDim)),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// 词条块（召唤物等）
class _GlossaryBlock extends StatelessWidget {
  final GlossaryEntry entry;

  const _GlossaryBlock({required this.entry});

  @override
  Widget build(BuildContext context) {
    AppColors.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: chamferBox(
        cut: 8,
        color: AppColors.current.surfaceAlt.withValues(alpha: 0.55),
        side: BorderSide(color: AppColors.current.border.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.pest_control_outlined,
                  size: 15, color: AppColors.current.cyan),
              const SizedBox(width: 6),
              Text(entry.name,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w700)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(entry.category,
                    style: TextStyle(
                        fontSize: 10.5, color: AppColors.current.cyan),
                    overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          const SizedBox(height: 8),
          RichDesc(entry.desc,
              style: TextStyle(
                  fontSize: 12.5, height: 1.55, color: AppColors.current.text)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final s in entry.stats)
                Container(
                  width: 100,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 6),
                  decoration: chamferBox(
                    cut: 5,
                    color: AppColors.current.bg.withValues(alpha: 0.5),
                    side: BorderSide(
                        color: AppColors.current.border.withValues(alpha: 0.7)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.value,
                          style: mono(
                              size: 13,
                              color: AppColors.current.cyan,
                              weight: FontWeight.w700,
                              spacing: 0,
                              height: 1.2)),
                      const SizedBox(height: 2),
                      Text(s.label,
                          style: TextStyle(
                              fontSize: 10, color: AppColors.current.textDim)),
                    ],
                  ),
                ),
            ],
          ),
          for (final sec in entry.sections) ...[
            const SizedBox(height: 10),
            Text(sec.title,
                style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.current.accent)),
            const SizedBox(height: 4),
            RichDesc(sec.body,
                style: TextStyle(
                    fontSize: 12.5, height: 1.55, color: AppColors.current.textDim)),
          ],
          if (entry.source.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('来源：${entry.source}',
                style: TextStyle(
                    fontSize: 10.5,
                    color: AppColors.current.textDim.withValues(alpha: 0.7))),
          ],
        ],
      ),
    );
  }
}

/// 叠层教程：先说怎么叠，再按触发时机分组列出干员
class _Tutorial extends StatelessWidget {
  final SeasonData season;
  final Bond bond;
  final List<StackerEntry> stackers;

  const _Tutorial(
      {required this.season, required this.bond, required this.stackers});

  @override
  Widget build(BuildContext context) {
    AppColors.of(context);
    if (stackers.isEmpty) {
      return const EmptyHint('暂无干员特质可叠加此盟约层数');
    }

    List<StackerEntry> of(String cat) =>
        stackers.where((s) => s.category == cat).toList();

    final rest = of('rest');
    final bench = of('bench');
    final acquire = of('acquire');
    final combat = of('combat');
    final generic = of('generic');
    final other = of('other');

    final groups = <_StackerGroup>[
      if (rest.isNotEmpty)
        _StackerGroup('休整期自动叠层', '每回合结算，放在场上或整备区都能吃到',
            AppColors.current.green, rest),
      if (bench.isNotEmpty)
        _StackerGroup('整备区生效', '不占战场格，留在整备区也能加层',
            AppColors.current.cyan, bench),
      if (acquire.isNotEmpty)
        _StackerGroup('买入即叠层', '获得干员时立刻结算，精锐收益翻倍，可反复买卖',
            AppColors.current.accent, acquire),
      if (combat.isNotEmpty)
        _StackerGroup('战斗中叠层', '部署、开技能或击倒敌人时结算，需要实际占场',
            AppColors.current.regular, combat),
      if (other.isNotEmpty)
        _StackerGroup('其他方式', '按各自特质的触发条件结算', AppColors.current.textDim,
            other),
      if (generic.isNotEmpty)
        _StackerGroup('通用叠层', '不限盟约，给「已激活且层数最多的盟约」加层',
            AppColors.current.textDim, generic),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: chamferBox(
            cut: 8,
            color: AppColors.current.surfaceAlt.withValues(alpha: 0.5),
            side: BorderSide(color: AppColors.current.border.withValues(alpha: 0.7)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _step(
                '1',
                '先激活',
                '同时上场 ${bond.activeCount} 名不同的【${bond.name}】干员（同名只算 1 名）才会激活。层数在整场模拟里保留，但未激活时不生效，所以先把人数凑够。',
              ),
              const SizedBox(height: 8),
              _step(
                '2',
                '再叠层',
                '${stackers.length} 名干员能提供层数：${_catSummary(rest, '休整期')}${_catSummary(bench, '整备区')}${_catSummary(acquire, '买入')}${_catSummary(combat, '战斗中')}${generic.isEmpty ? '' : '，另有 ${generic.length} 名通用叠层干员'}。',
              ),
              const SizedBox(height: 8),
              _step(
                '3',
                '攒精锐',
                '精锐特质收益基本是普通的两倍，叠层干员优先升精锐再叠；单次叠加的干员重复买入也能重复结算。',
              ),
            ],
          ),
        ),
        for (final g in groups) ...[
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                width: 4,
                height: 14,
                decoration: BoxDecoration(
                    color: g.color, borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(width: 8),
              Text(g.title,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w700)),
              const SizedBox(width: 6),
              Text('${g.items.length} 名',
                  style:
                      TextStyle(fontSize: 11, color: g.color)),
            ],
          ),
          const SizedBox(height: 2),
          Text(g.subtitle,
              style: TextStyle(fontSize: 11, color: AppColors.current.textDim)),
          const SizedBox(height: 8),
          for (final s in g.items)
            _StackerTile(season: season, entry: s, bond: bond, color: g.color),
        ],
      ],
    );
  }

  String _catSummary(List<StackerEntry> list, String label) =>
      list.isEmpty ? '' : '$label ${list.length} 名、';

  Widget _step(String index, String title, String body) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 16,
          height: 16,
          alignment: Alignment.center,
          decoration: chamferBox(
            cut: 4,
            color: AppColors.current.accent.withValues(alpha: 0.16),
            side: BorderSide(color: AppColors.current.accent.withValues(alpha: 0.35)),
          ),
          child: Text(index,
              style: mono(size: 10, color: AppColors.current.accent, spacing: 0)),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 12.5, fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(body,
                  style: TextStyle(
                      fontSize: 11.5,
                      height: 1.5,
                      color: AppColors.current.textDim)),
            ],
          ),
        ),
      ],
    );
  }
}

class _StackerGroup {
  final String title;
  final String subtitle;
  final Color color;
  final List<StackerEntry> items;

  const _StackerGroup(this.title, this.subtitle, this.color, this.items);
}

class _StackerTile extends StatelessWidget {
  final SeasonData season;
  final StackerEntry entry;
  final Bond bond;
  final Color? color;

  const _StackerTile(
      {required this.season,
      required this.entry,
      required this.bond,
      this.color});

  @override
  Widget build(BuildContext context) {
    AppColors.of(context);
    final ch = entry.char;
    final n = ch.traitNormal;
    final e = ch.traitElite;
    final same = n?.desc.trim() == e?.desc.trim();
    return HoverCard(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => CharDetailPage(season: season, char: ch),
      )),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      radius: 10,
      color: AppColors.current.surfaceAlt.withValues(alpha: 0.55),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              RankBadge(ch.rank, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(ch.name,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600)),
                    if (entry.type.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 1),
                        decoration: chamferBox(
                          cut: 3,
                          color: (entry.type.contains('单次')
                                  ? AppColors.current.accent
                                  : AppColors.current.cyan)
                              .withValues(alpha: 0.12),
                          side: BorderSide.none,
                        ),
                        child: Text(
                          entry.specific
                              ? entry.type
                              : '${entry.type} · 通用',
                          style: TextStyle(
                              fontSize: 10,
                              color: entry.type.contains('单次')
                                  ? AppColors.current.accent
                                  : AppColors.current.cyan),
                        ),
                      ),
                    if (entry.normalGain.isNotEmpty)
                      _gainChip(entry.normalGain, color ?? AppColors.current.accent),
                    if (entry.eliteBetter)
                      _gainChip('精锐 ${entry.eliteGain}', AppColors.current.accent),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.chevron_right,
                  size: 16, color: AppColors.current.textDim),
            ],
          ),
          const SizedBox(height: 6),
          if (n != null && n.desc.isNotEmpty) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 34,
                  child: Text(same ? '特质' : '普通',
                      style: TextStyle(
                          fontSize: 10.5, color: AppColors.current.textDim)),
                ),
                Expanded(
                  child: RichDesc(n.desc,
                      style: TextStyle(
                          fontSize: 12.5,
                          height: 1.5,
                          color: AppColors.current.text)),
                ),
              ],
            ),
          ],
          if (!same && e != null && e.desc.isNotEmpty) ...[
            const SizedBox(height: 5),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 34,
                  child: Text('精锐',
                      style: TextStyle(
                          fontSize: 10.5, color: AppColors.current.accent)),
                ),
                Expanded(
                  child: RichDesc(e.desc,
                      style: TextStyle(
                          fontSize: 12.5,
                          height: 1.5,
                          color: AppColors.current.textDim)),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _gainChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: chamferBox(
        cut: 3,
        color: color.withValues(alpha: 0.12),
        side: BorderSide.none,
      ),
      child: Text(text,
          style: mono(size: 10, color: color, spacing: 0.2)),
    );
  }
}

/// 搭配推荐：把「重叠几个」翻译成「能不能双开、还差几个」
class _SynergyBlock extends StatelessWidget {
  final SeasonData season;
  final Bond bond;
  final List<Synergy> synergies;

  const _SynergyBlock(
      {required this.season, required this.bond, required this.synergies});

  @override
  Widget build(BuildContext context) {
    AppColors.of(context);
    if (synergies.isEmpty) {
      return const EmptyHint('暂无搭配数据');
    }

    // 直接能双开或只差 1 人的，凑成推荐组合
    final picks = synergies
        .where((s) => s.gap <= 1 && s.bond.members.isNotEmpty)
        .take(3)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '重叠 = 本盟约成员里同时属于对方盟约的干员。重叠人数已经达到对方激活人数的，同一套阵容就能双开；不够的，看还差几名、用谁补。',
          style: TextStyle(
              fontSize: 11.5,
              height: 1.5,
              color: AppColors.current.textDim.withValues(alpha: 0.9)),
        ),
        if (picks.isNotEmpty) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: chamferBox(
              cut: 8,
              color: AppColors.current.green.withValues(alpha: 0.08),
              side: BorderSide(
                  color: AppColors.current.green.withValues(alpha: 0.35)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.check_circle_outline,
                        size: 14, color: AppColors.current.green),
                    const SizedBox(width: 6),
                    Text('推荐组合',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.current.green)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  [bond.name, ...picks.map((s) => s.bond.name)].join(' + '),
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      height: 1.4),
                ),
                const SizedBox(height: 3),
                Text(
                  picks.every((s) => s.gap == 0)
                      ? '这几条盟约的激活人数都能被现有阵容覆盖，补位成本最低。'
                      : '其中 ${picks.where((s) => s.gap == 0).length} 条可直接双开，其余各差 1 名，按下方补位建议挑一个低阶干员即可。',
                  style: TextStyle(
                      fontSize: 11, height: 1.5, color: AppColors.current.textDim),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        for (final s in synergies) _SynergyTile(season: season, synergy: s),
      ],
    );
  }
}

class _SynergyTile extends StatelessWidget {
  final SeasonData season;
  final Synergy synergy;

  const _SynergyTile({required this.season, required this.synergy});

  @override
  Widget build(BuildContext context) {
    AppColors.of(context);
    final b = synergy.bond;
    final c = b.isCore ? AppColors.current.core : AppColors.current.regular;
    final names = synergy.overlap.take(4).map((e) => e.name).join('、');
    final more = synergy.overlap.length > 4
        ? ' 等 ${synergy.overlap.length} 人'
        : '';
    final ok = synergy.canDoubleOpen;
    return HoverCard(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => BondDetailPage(season: season, bond: b),
      )),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      radius: 10,
      color: AppColors.current.surfaceAlt.withValues(alpha: 0.55),
      child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: chamferBox(
                cut: 7,
                color: c.withValues(alpha: 0.14),
                side: BorderSide(color: c.withValues(alpha: 0.5)),
              ),
              child: Text(
                b.name.characters.take(1).toString(),
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w700, color: c,
                    fontFamily: headingStyle(size: 15).fontFamily,
                    fontFamilyFallback:
                        headingStyle(size: 15).fontFamilyFallback),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(b.name,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w600)),
                      const SizedBox(width: 6),
                      Text(b.isCore ? '核心' : '附加',
                          style: TextStyle(
                              fontSize: 10,
                              color: c.withValues(alpha: 0.85))),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: chamferBox(
                          cut: 4,
                          color: (ok ? AppColors.current.green : AppColors.current.accent)
                              .withValues(alpha: 0.12),
                          side: BorderSide(
                              color: (ok ? AppColors.current.green : AppColors.current.accent)
                                  .withValues(alpha: 0.35)),
                        ),
                        child: Text(
                          ok ? '可直接双开' : '还差 ${synergy.gap} 名',
                          style: TextStyle(
                              fontSize: 10,
                              color: ok
                                  ? AppColors.current.green
                                  : AppColors.current.accent),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    synergy.overlap.isEmpty
                        ? '暂无重叠干员'
                        : '重叠：$names$more',
                    style: TextStyle(
                        fontSize: 11.5, color: AppColors.current.textDim),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (!ok && synergy.filler != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      '还差 ${synergy.gap} 名，可补 ${synergy.filler!.name}（${synergy.filler!.rank} 阶）等低阶干员',
                      style: TextStyle(
                          fontSize: 11,
                          color: AppColors.current.textDim.withValues(alpha: 0.85)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            Icon(Icons.chevron_right,
                size: 18, color: AppColors.current.textDim),
          ],
      ),
    );
  }
}

/// 相关策略
class _StrategyLinks extends StatelessWidget {
  final List<Strategy> strategies;
  final Bond bond;

  const _StrategyLinks({required this.strategies, required this.bond});

  @override
  Widget build(BuildContext context) {
    AppColors.of(context);
    return SectionCard(
      title: '相关策略',
      icon: Icons.style_outlined,
      trailing: Text('${strategies.length} 个',
          style: TextStyle(fontSize: 11.5, color: AppColors.current.textDim)),
      child: Column(
        children: [
          for (final s in strategies.take(8))
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(Icons.style_outlined,
                        size: 14, color: AppColors.current.cyan),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            '${s.partner.isEmpty ? '' : '${s.partner} · '}${s.name}',
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 3),
                        RichDesc(s.desc,
                            maxLines: 3,
                            style: TextStyle(
                                fontSize: 12,
                                height: 1.5,
                                color: AppColors.current.textDim)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _MembersByRank extends StatelessWidget {
  final SeasonData season;
  final List<ChessChar> members;

  const _MembersByRank({required this.season, required this.members});

  @override
  Widget build(BuildContext context) {
    AppColors.of(context);
    final groups = <int, List<ChessChar>>{};
    for (final c in members) {
      groups.putIfAbsent(c.rank, () => []).add(c);
    }
    final ranks = groups.keys.toList()..sort();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final r in ranks)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: RankBadge(r, size: 24),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final c in groups[r]!)
                        InkWell(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  CharDetailPage(season: season, char: c),
                            ),
                          ),
                          borderRadius: BorderRadius.circular(2),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 5),
                            decoration: chamferBox(
                              cut: 5,
                              color: AppColors.current.surfaceAlt,
                              side: BorderSide(color: AppColors.current.border),
                            ),
                            child: Text(c.name,
                                style: const TextStyle(fontSize: 12.5)),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _UpcomingBanner extends StatelessWidget {
  final String note;

  const _UpcomingBanner({required this.note});

  @override
  Widget build(BuildContext context) {
    AppColors.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: chamferBox(
        cut: 10,
        color: AppColors.current.red.withValues(alpha: 0.08),
        side: BorderSide(color: AppColors.current.red.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.new_releases_outlined,
              size: 18, color: AppColors.current.red),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('12.2 平衡性调整前瞻',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.current.red)),
                const SizedBox(height: 5),
                Text(note,
                    style: TextStyle(
                        fontSize: 12.5,
                        height: 1.5,
                        color: AppColors.current.text)),
                const SizedBox(height: 4),
                Text('精确数值以 12 月 2 日更新后的游戏内【协议数据库】为准。',
                    style: TextStyle(
                        fontSize: 11, color: AppColors.current.textDim)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
