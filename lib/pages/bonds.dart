import 'package:flutter/material.dart';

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
    final core = widget.season.coreBonds;
    final regular = widget.season.regularBonds;
    return LayoutBuilder(builder: (context, constr) {
      final w = constr.maxWidth;
      final cols = w >= 1180 ? 4 : (w >= 860 ? 3 : (w >= 560 ? 2 : 1));
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _groupTitle('核心盟约', '${core.length} 个 · 以地区划分，决定队伍主轴', AppColors.core),
          _grid(core, cols),
          const SizedBox(height: 20),
          _groupTitle('附加盟约', '${regular.length} 个 · 与核心盟约叠加搭配', AppColors.regular),
          _grid(regular, cols),
        ],
      );
    });
  }

  Widget _groupTitle(String title, String sub, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
                color: color, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(width: 8),
          Text(title,
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(sub,
                style:
                    const TextStyle(fontSize: 12, color: AppColors.textDim),
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }

  Widget _grid(List<Bond> bonds, int cols) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: bonds.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        mainAxisExtent: 128,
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
    final c = bond.isCore ? AppColors.core : AppColors.regular;
    final text = bond.wikiDesc.isNotEmpty ? bond.wikiDesc : bond.desc;
    final changed = upcoming?.isBondChanged(bond.name) ?? false;
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                c.withValues(alpha: 0.10),
                AppColors.surface,
                AppColors.surface,
              ],
              stops: const [0, 0.55, 1],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(bond.name,
                        style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text)),
                  ),
                  if (changed)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.red.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(
                            color: AppColors.red.withValues(alpha: 0.5)),
                      ),
                      child: const Text('12.2 更新',
                          style: TextStyle(
                              fontSize: 9.5, color: AppColors.red)),
                    ),
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: c.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text('激活 ${bond.activeCount}',
                        style: TextStyle(fontSize: 11, color: c)),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.people_alt_outlined,
                      size: 12, color: AppColors.textDim),
                  const SizedBox(width: 4),
                  Text('$memberCount 名干员',
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textDim)),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: RichDesc(
                  text,
                  maxLines: 3,
                  style: const TextStyle(
                      fontSize: 11.5, height: 1.45, color: AppColors.textDim),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 盟约详情页
class BondDetailPage extends StatelessWidget {
  final SeasonData season;
  final Bond bond;
  final Upcoming? upcoming;

  const BondDetailPage(
      {super.key, required this.season, required this.bond, this.upcoming});

  @override
  Widget build(BuildContext context) {
    final c = bond.isCore ? AppColors.core : AppColors.regular;
    final members = season.membersOf(bond);
    final stackers = season.stackersOf(bond);
    final synergies = season.synergiesOf(bond);
    final strategies = season.strategiesForBond(bond);
    final maxW = 920.0;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: c, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Text(bond.name),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: c.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(bond.isCore ? '核心盟约' : '附加盟约',
                  style: TextStyle(fontSize: 10.5, color: c)),
            ),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxW),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            children: [
              if (upcoming?.isBondChanged(bond.name) ?? false) ...[
                _UpcomingBanner(note: upcoming!.bondNote(bond.name)!),
                const SizedBox(height: 14),
              ],
              // 概览
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      c.withValues(alpha: 0.16),
                      AppColors.surface,
                    ],
                  ),
                ),
                child: Row(
                  children: [
                    _stat('激活人数', '${bond.activeCount}', c),
                    _divider(),
                    _stat('所属干员', '${members.length}', AppColors.text),
                    _divider(),
                    _stat('叠层来源', '${stackers.length}', AppColors.cyan),
                    _divider(),
                    _stat('可搭配', '${synergies.length}', AppColors.regular),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 盟约效果
              SectionCard(
                title: '盟约效果',
                icon: Icons.auto_awesome_outlined,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (bond.desc.isNotEmpty) RichDesc(bond.desc),
                    if (bond.wikiDesc.isNotEmpty &&
                        bond.wikiDesc.trim() != bond.desc.trim()) ...[
                      const SizedBox(height: 10),
                      const Text('详细数值',
                          style: TextStyle(
                              fontSize: 12,
                              color: AppColors.accent,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      RichDesc(bond.wikiDesc,
                          style: const TextStyle(
                              fontSize: 13,
                              height: 1.6,
                              color: AppColors.textDim)),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 叠层方法
              SectionCard(
                title: '叠层方法',
                icon: Icons.stacked_line_chart,
                trailing: Text('${stackers.length} 名干员',
                    style: const TextStyle(
                        fontSize: 11.5, color: AppColors.textDim)),
                child: stackers.isEmpty
                    ? const EmptyHint('暂无干员特质可叠加此盟约层数')
                    : Column(
                        children: [
                          for (final s in stackers)
                            _StackerTile(
                              season: season,
                              entry: s,
                              bond: bond,
                            ),
                        ],
                      ),
              ),
              const SizedBox(height: 14),

              // 搭配推荐
              SectionCard(
                title: '搭配推荐',
                icon: Icons.hub_outlined,
                child: synergies.isEmpty
                    ? const EmptyHint('暂无搭配数据')
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '按与该盟约重叠的干员数量排序，重叠越多越容易组出双盟约',
                            style: TextStyle(
                                fontSize: 11.5,
                                color: AppColors.textDim.withValues(alpha: 0.9)),
                          ),
                          const SizedBox(height: 10),
                          for (final s in synergies)
                            _SynergyTile(season: season, synergy: s),
                        ],
                      ),
              ),
              const SizedBox(height: 14),

              // 所属干员
              SectionCard(
                title: '所属干员',
                icon: Icons.groups_2_outlined,
                trailing: Text('${members.length} 名',
                    style: const TextStyle(
                        fontSize: 11.5, color: AppColors.textDim)),
                child: members.isEmpty
                    ? const EmptyHint('此盟约不限定所属干员')
                    : _MembersByRank(season: season, members: members),
              ),

              // 相关策略
              if (strategies.isNotEmpty) ...[
                const SizedBox(height: 14),
                SectionCard(
                  title: '相关策略',
                  icon: Icons.style_outlined,
                  child: Column(
                    children: [
                      for (final s in strategies.take(6))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(top: 2),
                                child: Icon(Icons.style_outlined,
                                    size: 14, color: AppColors.cyan),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                        '${s.partner.isEmpty ? '' : '${s.partner} · '}${s.name}',
                                        style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 3),
                                    RichDesc(s.desc,
                                        maxLines: 3,
                                        style: const TextStyle(
                                            fontSize: 12,
                                            height: 1.5,
                                            color: AppColors.textDim)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _stat(String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: color,
                  height: 1.1)),
          const SizedBox(height: 3),
          Text(label,
              style:
                  const TextStyle(fontSize: 11, color: AppColors.textDim)),
        ],
      ),
    );
  }

  Widget _divider() => Container(
      width: 1, height: 28, color: AppColors.border);
}

class _StackerTile extends StatelessWidget {
  final SeasonData season;
  final StackerEntry entry;
  final Bond bond;

  const _StackerTile(
      {required this.season, required this.entry, required this.bond});

  @override
  Widget build(BuildContext context) {
    final ch = entry.char;
    final n = ch.traitNormal;
    final e = ch.traitElite;
    final same = n?.desc.trim() == e?.desc.trim();
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              RankBadge(ch.rank, size: 22),
              const SizedBox(width: 8),
              Text(ch.name,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(width: 8),
              if (entry.type.isNotEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                    color: (entry.type.contains('单次')
                            ? AppColors.accent
                            : AppColors.cyan)
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    entry.specific ? entry.type : '${entry.type} · 通用',
                    style: TextStyle(
                        fontSize: 10,
                        color: entry.type.contains('单次')
                            ? AppColors.accent
                            : AppColors.cyan),
                  ),
                ),
              const Spacer(),
              InkWell(
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) =>
                      CharDetailPage(season: season, char: ch),
                )),
                child: const Text('详情',
                    style: TextStyle(
                        fontSize: 11, color: AppColors.textDim)),
              ),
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
                      style: const TextStyle(
                          fontSize: 10.5, color: AppColors.textDim)),
                ),
                Expanded(
                  child: RichDesc(n.desc,
                      style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.5,
                          color: AppColors.text)),
                ),
              ],
            ),
          ],
          if (!same && e != null && e.desc.isNotEmpty) ...[
            const SizedBox(height: 5),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(
                  width: 34,
                  child: Text('精锐',
                      style: TextStyle(
                          fontSize: 10.5, color: AppColors.accent)),
                ),
                Expanded(
                  child: RichDesc(e.desc,
                      style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.5,
                          color: AppColors.textDim)),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _SynergyTile extends StatelessWidget {
  final SeasonData season;
  final Synergy synergy;

  const _SynergyTile({required this.season, required this.synergy});

  @override
  Widget build(BuildContext context) {
    final b = synergy.bond;
    final c = b.isCore ? AppColors.core : AppColors.regular;
    final names = synergy.overlap.take(4).map((e) => e.name).join('、');
    final more = synergy.overlap.length > 4
        ? ' 等 ${synergy.overlap.length} 人'
        : '';
    return InkWell(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => BondDetailPage(season: season, bond: b),
      )),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surfaceAlt.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: c.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: c.withValues(alpha: 0.5)),
              ),
              child: Text(
                b.name.characters.take(1).toString(),
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w700, color: c),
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
                      Text('重叠 ${synergy.overlap.length} 人',
                          style: TextStyle(fontSize: 11.5, color: c)),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text('$names$more',
                      style: const TextStyle(
                          fontSize: 11.5, color: AppColors.textDim),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            const Icon(Icons.chevron_right,
                size: 18, color: AppColors.textDim),
          ],
        ),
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
                          borderRadius: BorderRadius.circular(7),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceAlt,
                              borderRadius: BorderRadius.circular(7),
                              border:
                                  Border.all(color: AppColors.border),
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
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: AppColors.red.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.red.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.new_releases_outlined,
              size: 18, color: AppColors.red),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('12.2 平衡性调整前瞻',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.red)),
                const SizedBox(height: 5),
                Text(note,
                    style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.5,
                        color: AppColors.text)),
                const SizedBox(height: 4),
                const Text('精确数值以 12 月 2 日更新后的游戏内【协议数据库】为准。',
                    style: TextStyle(
                        fontSize: 11, color: AppColors.textDim)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
