import 'package:flutter/material.dart';

import '../models.dart';
import '../theme.dart';
import '../widgets.dart';
import 'bonds.dart';

/// 干员查询页
class CharsPage extends StatefulWidget {
  final SeasonData season;

  const CharsPage({super.key, required this.season});

  @override
  State<CharsPage> createState() => _CharsPageState();
}

class _CharsPageState extends State<CharsPage> {
  String _query = '';
  int? _rank;
  String? _bondId;
  String? _profession;

  @override
  void didUpdateWidget(covariant CharsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.season.id != widget.season.id) {
      setState(() {
        _bondId = null;
        _profession = null;
        _rank = null;
        _query = '';
      });
    }
  }

  List<ChessChar> get _filtered {
    return widget.season.chars.where((c) {
      if (_query.isNotEmpty && !c.name.contains(_query)) return false;
      if (_rank != null && c.rank != _rank) return false;
      if (_bondId != null && !c.bonds.contains(_bondId)) return false;
      if (_profession != null && c.profession != _profession) return false;
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    AppColors.of(context);
    final season = widget.season;
    final professions = season.chars.map((c) => c.profession).toSet().toList()
      ..sort();
    final list = _filtered;

    return LayoutBuilder(builder: (context, constr) {
      final w = constr.maxWidth;
      final cols = w >= 1180 ? 5 : (w >= 860 ? 4 : (w >= 560 ? 3 : 2));
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Column(
              children: [
                TextField(
                  onChanged: (v) => setState(() => _query = v.trim()),
                  decoration: const InputDecoration(
                    hintText: '搜索干员名…',
                    prefixIcon: Icon(Icons.search, size: 20),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 34,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _rankChip(null, '全部'),
                      for (var r = 1; r <= 6; r++) _rankChip(r, rankRoman(r)),
                      const SizedBox(width: 8),
                      _dropdown<String>(
                        value: _bondId,
                        hint: '盟约',
                        items: [
                          for (final b in season.bonds)
                            DropdownMenuItem(
                                value: b.id,
                                child: Text(b.name,
                                    style: const TextStyle(fontSize: 12.5))),
                        ],
                        onChanged: (v) => setState(() => _bondId = v),
                      ),
                      const SizedBox(width: 8),
                      _dropdown<String>(
                        value: _profession,
                        hint: '职业',
                        items: [
                          for (final p in professions)
                            DropdownMenuItem(
                                value: p,
                                child: Text(p,
                                    style: const TextStyle(fontSize: 12.5))),
                        ],
                        onChanged: (v) => setState(() => _profession = v),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: Row(
              children: [
                Text('共 ${list.length} 名干员',
                    style: mono(size: 11.5)),
                const Spacer(),
                if (_rank != null || _bondId != null || _profession != null)
                  TextButton(
                    onPressed: () => setState(() {
                      _rank = null;
                      _bondId = null;
                      _profession = null;
                    }),
                    child: const Text('清除筛选',
                        style: TextStyle(fontSize: 12)),
                  ),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const Center(
                    child: EmptyHint('没有符合条件的干员'))
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    itemCount: list.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      // 三个词条的干员会多折一行标签，整格加高避免溢出
                      mainAxisExtent: (list.any((c) => c.bonds
                                  .where((id) => season.bondById.containsKey(id))
                                  .length >=
                              3)
                          ? 110.0
                          : 82.0) *
                          MediaQuery.textScalerOf(context)
                              .scale(1)
                              .clamp(1.0, 1.6),
                    ),
                    itemBuilder: (context, i) {
                      final c = list[i];
                      return _CharCard(
                        season: season,
                        char: c,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                CharDetailPage(season: season, char: c),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      );
    });
  }

  Widget _rankChip(int? rank, String label) {
    final selected = _rank == rank;
    final c = rank == null ? AppColors.current.accent : rankColor(rank);
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: InkWell(
        onTap: () => setState(() => _rank = rank),
        borderRadius: BorderRadius.circular(2),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          alignment: Alignment.center,
          decoration: chamferBox(
            cut: 6,
            color: selected
                ? c.withValues(alpha: 0.18)
                : AppColors.current.surfaceAlt,
            side: BorderSide(
                color: selected
                    ? c.withValues(alpha: 0.7)
                    : AppColors.current.border),
          ),
          child: Text(label,
              style: TextStyle(
                  fontSize: 12,
                  color: selected ? c : AppColors.current.textDim,
                  fontWeight:
                      selected ? FontWeight.w600 : FontWeight.w400)),
        ),
      ),
    );
  }

  Widget _dropdown<T>({
    required T? value,
    required String hint,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: chamferBox(
        cut: 6,
        color: AppColors.current.surfaceAlt,
        side: BorderSide(color: AppColors.current.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          hint: Text(hint,
              style:
                  TextStyle(fontSize: 12, color: AppColors.current.textDim)),
          items: items,
          onChanged: onChanged,
          isDense: true,
          dropdownColor: AppColors.current.surfaceAlt,
          icon: Icon(Icons.expand_more,
              size: 16, color: AppColors.current.textDim),
          style: TextStyle(fontSize: 12, color: AppColors.current.text),
        ),
      ),
    );
  }
}

class _CharCard extends StatelessWidget {
  final SeasonData season;
  final ChessChar char;
  final VoidCallback onTap;

  const _CharCard(
      {required this.season, required this.char, required this.onTap});

  @override
  Widget build(BuildContext context) {
    AppColors.of(context);
    final c = rankColor(char.rank);
    final bondNames = char.bonds
        .map((id) => season.bondById[id]?.name)
        .whereType<String>()
        .toList();
    return HoverCard(
      onTap: onTap,
      radius: 12,
      padding: const EdgeInsets.fromLTRB(10, 9, 10, 8),
      color: AppColors.current.surface,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [c.withValues(alpha: 0.10), AppColors.current.surface],
        stops: const [0, 0.6],
      ),
      child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  RankBadge(char.rank, size: 22),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(char.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                '${char.profession}${char.hidden ? ' · 隐藏' : ''}',
                style: mono(size: 10),
              ),
              const Spacer(),
              Wrap(
                spacing: 4,
                runSpacing: 3,
                children: [
                  for (final n in bondNames.take(3))
                    BondTag(n,
                        isCore: season.bonds
                            .firstWhere((b) => b.name == n,
                                orElse: () => season.bonds.first)
                            .isCore),
                ],
              ),
            ],
      ),
    );
  }
}

/// 干员详情
class CharDetailPage extends StatelessWidget {
  final SeasonData season;
  final ChessChar char;

  const CharDetailPage(
      {super.key, required this.season, required this.char});

  @override
  Widget build(BuildContext context) {
    AppColors.of(context);
    final c = rankColor(char.rank);
    final bonds = char.bonds
        .map((id) => season.bondById[id])
        .whereType<Bond>()
        .toList();
    final n = char.traitNormal;
    final e = char.traitElite;
    final same = n?.desc.trim() == e?.desc.trim();

    return Scaffold(
      backgroundColor: AppColors.current.bg,
      appBar: AppBar(title: Text(char.name)),
      body: Stack(
        children: [
          Positioned.fill(child: GridBackdrop()),
          Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: chamferBox(
                  cut: 12,
                  side: BorderSide(color: AppColors.current.border),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [c.withValues(alpha: 0.18), AppColors.current.surface],
                    stops: const [0, 0.6],
                  ),
                ),
                child: Row(
                  children: [
                    RankBadge(char.rank, size: 46),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          MicroLabel('OPERATOR FILE',
                              color: c.withValues(alpha: 0.8)),
                          const SizedBox(height: 3),
                          Text(char.name,
                              style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: headingStyle(size: 20).fontFamily,
                                  fontFamilyFallback:
                                      headingStyle(size: 20).fontFamilyFallback,
                                  letterSpacing: 0.5)),
                          const SizedBox(height: 4),
                          Text(
                            '${char.profession} · ${char.rank}阶'
                            '${char.hidden ? ' · 隐藏干员' : ''}',
                            style: TextStyle(
                                fontSize: 12.5, color: AppColors.current.textDim),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final b in bonds)
                                BondTag(b.name,
                                    isCore: b.isCore,
                                    onTap: () => Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) => BondDetailPage(
                                                season: season, bond: b),
                                          ),
                                        )),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SectionCard(
                title: '干员特质',
                icon: Icons.auto_awesome_outlined,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _traitRow('普通', n?.desc ?? '—',
                        color: AppColors.current.text),
                    if (!same) ...[
                      const SizedBox(height: 10),
                      _traitRow('精锐', e?.desc ?? '—',
                          color: AppColors.current.accent),
                    ],
                    if (n?.type.isNotEmpty == true) ...[
                      const SizedBox(height: 8),
                      Text('词条：${n!.type}',
                          style: TextStyle(
                              fontSize: 11.5, color: AppColors.current.textDim)),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (bonds.isNotEmpty)
                SectionCard(
                  title: '所属盟约',
                  icon: Icons.link,
                  child: Column(
                    children: [
                      for (final b in bonds)
                        _bondRow(context, b),
                    ],
                  ),
                ),
              const SizedBox(height: 14),
              Text(
                '数值与文本来自游戏内数据与 PRTS 维基整理，实际请以游戏内为准。',
                style: TextStyle(
                    fontSize: 11,
                    color: AppColors.current.textDim.withValues(alpha: 0.7)),
              ),
            ],
          ),
        ),
          ),
        ],
      ),
    );
  }

  Widget _traitRow(String label, String desc, {required Color color}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 40,
          child: Text(label,
              style: TextStyle(
                  fontSize: 11.5,
                  color: label == '精锐'
                      ? AppColors.current.accent
                      : AppColors.current.textDim)),
        ),
        Expanded(
          child: RichDesc(desc,
              style: TextStyle(fontSize: 13.5, height: 1.55, color: color)),
        ),
      ],
    );
  }

  Widget _bondRow(BuildContext context, Bond b) {
    final c = b.isCore ? AppColors.current.core : AppColors.current.regular;
    return InkWell(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => BondDetailPage(season: season, bond: b),
      )),
      borderRadius: BorderRadius.circular(2),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: chamferBox(cut: 2, color: c, side: BorderSide.none),
            ),
            const SizedBox(width: 8),
            Text(b.name,
                style: const TextStyle(
                    fontSize: 13.5, fontWeight: FontWeight.w600)),
            const SizedBox(width: 6),
            Text(b.isCore ? '核心' : '附加',
                style: TextStyle(fontSize: 10.5, color: c)),
            const Spacer(),
            Icon(Icons.chevron_right,
                size: 18, color: AppColors.current.textDim),
          ],
        ),
      ),
    );
  }
}
