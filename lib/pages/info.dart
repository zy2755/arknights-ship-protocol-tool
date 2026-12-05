import 'package:flutter/material.dart';

import '../models.dart';
import '../theme.dart';
import '../widgets.dart';

/// 资料 / 关于
class InfoPage extends StatelessWidget {
  final AppData data;
  final SeasonData season;
  final Upcoming? upcoming;
  final ValueChanged<SeasonData> onSeasonChanged;

  const InfoPage({
    super.key,
    required this.data,
    required this.season,
    this.upcoming,
    required this.onSeasonChanged,
  });

  @override
  Widget build(BuildContext context) {
    AppColors.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 860),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            MicroLabel('GARRISON PROTOCOL // LOCAL TERMINAL',
                color: AppColors.current.accent),
            const SizedBox(height: 6),
            Text('卫戍协议 · 数据终端',
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    fontFamily: headingStyle(size: 22).fontFamily,
                    fontFamilyFallback:
                        headingStyle(size: 22).fontFamilyFallback,
                    letterSpacing: 1,
                    height: 1.2)),
            const SizedBox(height: 10),
            Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.current.accent.withValues(alpha: 0.5),
                    AppColors.current.border.withValues(alpha: 0.2),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 当前赛季
            Container(
              padding: const EdgeInsets.all(16),
              decoration: chamferBox(
                cut: 12,
                side: BorderSide(color: AppColors.current.border),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.current.accent.withValues(alpha: 0.14),
                    AppColors.current.surface,
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.play_circle_outline,
                          size: 18, color: AppColors.current.accent),
                      const SizedBox(width: 6),
                      Text('当前查看',
                          style: TextStyle(
                              fontSize: 12, color: AppColors.current.textDim)),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: chamferBox(
                          cut: 4,
                          color: AppColors.current.accent.withValues(alpha: 0.16),
                          side: BorderSide(
                              color:
                                  AppColors.current.accent.withValues(alpha: 0.35)),
                        ),
                        child: Text(season.subtitle,
                            style: TextStyle(
                                fontSize: 10.5, color: AppColors.current.accent)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(season.name,
                      style: TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w700,
                          fontFamily: headingStyle(size: 20).fontFamily,
                          fontFamilyFallback:
                              headingStyle(size: 20).fontFamilyFallback)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _num('${season.bonds.length}', '盟约'),
                      _num('${season.chars.length}', '干员'),
                      _num('${season.strategies.length}', '策略'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            if (upcoming != null) ...[
              _UpcomingSection(upcoming: upcoming!),
              const SizedBox(height: 14),
            ],

            // 赛季切换
            SectionCard(
              title: '赛季资料',
              icon: Icons.layers_outlined,
              child: Column(
                children: [
                  for (final s in data.seasons)
                    InkWell(
                      onTap: () => onSeasonChanged(s),
                      borderRadius: BorderRadius.circular(2),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 11),
                        decoration: chamferBox(
                          cut: 8,
                          color: s.id == season.id
                              ? AppColors.current.accent.withValues(alpha: 0.10)
                              : AppColors.current.surfaceAlt.withValues(alpha: 0.5),
                          side: BorderSide(
                              color: s.id == season.id
                                  ? AppColors.current.accent.withValues(alpha: 0.5)
                                  : AppColors.current.border),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              s.id == season.id
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_unchecked,
                              size: 16,
                              color: s.id == season.id
                                  ? AppColors.current.accent
                                  : AppColors.current.textDim,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(s.name,
                                      style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 2),
                                  Text(s.subtitle,
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: AppColors.current.textDim)),
                                ],
                              ),
                            ),
                            Text(
                              '${s.bonds.length}盟约 · ${s.chars.length}干员',
                              style: TextStyle(
                                  fontSize: 11, color: AppColors.current.textDim),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 基础规则
            const SectionCard(
              title: '基础规则',
              icon: Icons.menu_book_outlined,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Rule('盟约激活',
                      '干员部署到战场区后才参与盟约计数；激活人数按不同名干员计算，同名干员只计 1 名。'),
                  _Rule('层数叠加',
                      '盟约层数在整场模拟中保留，但只有盟约被激活时才会生效；层数越高效果越强。'),
                  _Rule('特殊计数',
                      '【调和】可以让核心盟约的激活人数 +1；【投资人】【远见】在整备区也能参与激活。'),
                  _Rule('精锐与装备',
                      '两件同名装备可合成更强装备；特定装备组合可为干员赋予额外盟约效果。'),
                  _Rule('叠层来源',
                      '干员特质分为「持续叠加」「单次叠加」等词条；进入盟约详情页可查看全部叠层来源。'),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 模式
            if (season.modes.isNotEmpty)
              SectionCard(
                title: '模拟模式',
                icon: Icons.tune,
                child: Column(
                  children: [
                    for (final m in season.modes)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 3),
                              decoration: chamferBox(
                                cut: 4,
                                color: AppColors.current.cyan.withValues(alpha: 0.10),
                                side: BorderSide(
                                    color: AppColors.current.cyan
                                        .withValues(alpha: 0.35)),
                              ),
                              child: Text(m.code,
                                  style: mono(size: 10.5, color: AppColors.current.cyan)),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(m.name,
                                      style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600)),
                                  if (m.desc.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(m.desc,
                                        style: TextStyle(
                                            fontSize: 11.5,
                                            color: AppColors.current.textDim,
                                            height: 1.4)),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 14),

            // 数据来源
            SectionCard(
              title: '数据来源与说明',
              icon: Icons.info_outline,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Rule('游戏数据',
                      '盟约、干员、特质、策略等基础数据来自《明日方舟》官方游戏数据文件（活动配置与归档）。'),
                  _Rule('详细数值',
                      '盟约详细效果与策略说明整理自 PRTS 维基（prts.wiki），以 CC 协议共享的玩家协作内容为准。'),
                  _Rule('更新',
                      '本工具收录「规程 序列I」及往期「盟约」「盟约 下半」三个赛季的数据，数据整理于 2026 年 11 月。'),
                  SizedBox(height: 6),
                  Text(
                    '本工具为非官方查询工具，与鹰角网络 / Hypergryph 无关。游戏内容如有更新，请以游戏内实际表现为准。',
                    style: TextStyle(
                        fontSize: 11,
                        height: 1.5,
                        color: AppColors.current.textDim),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _num(String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: mono(
                  size: 20,
                  color: AppColors.current.text,
                  weight: FontWeight.w700,
                  spacing: 0)),
          Text(label,
              style: TextStyle(fontSize: 11, color: AppColors.current.textDim)),
        ],
      ),
    );
  }
}

class _Rule extends StatelessWidget {
  final String title;
  final String body;

  const _Rule(this.title, this.body);

  @override
  Widget build(BuildContext context) {
    AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 5),
            width: 5,
            height: 5,
            decoration: BoxDecoration(
                color: AppColors.current.accent, shape: BoxShape.circle),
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
                        fontSize: 12,
                        height: 1.5,
                        color: AppColors.current.textDim)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UpcomingSection extends StatelessWidget {
  final Upcoming upcoming;

  const _UpcomingSection({required this.upcoming});

  @override
  Widget build(BuildContext context) {
    AppColors.of(context);
    return SectionCard(
      title: upcoming.applied ? '${upcoming.title}（已生效）' : upcoming.title,
      icon: Icons.new_releases_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: chamferBox(
              cut: 7,
              color: AppColors.current.red.withValues(alpha: 0.08),
              side: BorderSide(color: AppColors.current.red.withValues(alpha: 0.35)),
            ),
            child: Text(upcoming.summary,
                style: TextStyle(
                    fontSize: 11.5, height: 1.5, color: AppColors.current.text)),
          ),
          const SizedBox(height: 14),
          _group('盟约调整', '${upcoming.bonds.length} 个', AppColors.current.red,
              upcoming.bonds.map((e) => '【${e.name}】${e.note}').toList()),
          const SizedBox(height: 12),
          _group('策略调整', '${upcoming.strategies.length} 个', AppColors.current.cyan,
              upcoming.strategies.map((e) => '【${e.name}】${e.note}').toList()),
          const SizedBox(height: 12),
          _group('装备调整', '${upcoming.equipment.length} 件', AppColors.current.green,
              upcoming.equipment.map((e) => '【${e.name}】${e.note}').toList()),
          const SizedBox(height: 12),
          _group('预设干员',
              '新增 ${upcoming.charsAdded.length} · 暂离 ${upcoming.charsRemoved.length} · 调整盟约 ${upcoming.charsBondChanged.length} · 调整特质 ${upcoming.charsTraitChanged.length}',
              AppColors.current.accent, [
            '新增：${upcoming.charsAdded.join('、')}',
            '暂离：${upcoming.charsRemoved.join('、')}',
            '调整所属盟约：${upcoming.charsBondChanged.join('、')}',
            '调整特质：${upcoming.charsTraitChanged.join('、')}',
          ]),
          const SizedBox(height: 12),
          Text(
              upcoming.applied
                  ? '本次调整已随 12 月 2 日版本更新生效，工具数据已同步；标注为“整理中”的盟约详细数值以游戏内【协议数据库】为准。'
                  : '详细数值请在 12 月 2 日更新后，以游戏内【协议数据库】为准。',
              style: TextStyle(
                  fontSize: 11, color: AppColors.current.textDim, height: 1.4)),
        ],
      ),
    );
  }

  Widget _group(String title, String sub, Color color, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Transform(
              transform: Matrix4.skewX(-0.35),
              child: Container(width: 4, height: 14, color: color),
            ),
            const SizedBox(width: 8),
            Text(title,
                style: const TextStyle(
                    fontSize: 13.5, fontWeight: FontWeight.w800)),
          ],
        ),
        const SizedBox(height: 3),
        Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Text(sub,
              style: TextStyle(
                  fontSize: 11, color: AppColors.current.textDim, height: 1.4)),
        ),
        const SizedBox(height: 8),
        for (final it in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Icon(Icons.circle,
                      size: 4, color: AppColors.current.textDim),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(it,
                      style: TextStyle(
                          fontSize: 12, height: 1.5, color: AppColors.current.textDim)),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
