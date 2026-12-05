import 'package:flutter/material.dart';

import '../models.dart';
import '../theme.dart';
import '../widgets.dart';

/// 策略图鉴
class StrategiesPage extends StatefulWidget {
  final SeasonData season;

  const StrategiesPage({super.key, required this.season});

  @override
  State<StrategiesPage> createState() => _StrategiesPageState();
}

class _StrategiesPageState extends State<StrategiesPage> {
  String _query = '';

  @override
  void didUpdateWidget(covariant StrategiesPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.season.id != widget.season.id) {
      setState(() => _query = '');
    }
  }

  @override
  Widget build(BuildContext context) {
    AppColors.of(context);
    final list = widget.season.strategies
        .where((s) =>
            _query.isEmpty ||
            s.name.contains(_query) ||
            s.partner.contains(_query))
        .toList();

    return LayoutBuilder(builder: (context, constr) {
      final w = constr.maxWidth;
      final cols = w >= 1180 ? 3 : (w >= 760 ? 2 : 1);
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: TextField(
              onChanged: (v) => setState(() => _query = v.trim()),
              decoration: const InputDecoration(
                hintText: '搜索策略 / 发起人…',
                prefixIcon: Icon(Icons.search, size: 20),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
            child: Row(
              children: [
                Text('共 ${list.length} 个策略',
                    style: mono(size: 11.5)),
                const Spacer(),
                Text('按初始生命值排序',
                    style:
                        TextStyle(fontSize: 11, color: AppColors.current.textDim)),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const Center(child: EmptyHint('没有符合条件的策略'))
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: list.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      mainAxisExtent: 150 *
                          MediaQuery.textScalerOf(context)
                              .scale(1)
                              .clamp(1.0, 1.6),
                    ),
                    itemBuilder: (context, i) {
                      final s = list[i];
                      return _StrategyCard(
                        strategy: s,
                        onTap: () => _showDetail(context, s),
                      );
                    },
                  ),
          ),
        ],
      );
    });
  }

  void _showDetail(BuildContext context, Strategy s) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.current.surface,
        shape: ChamferShape(
          cut: 14,
          side: BorderSide(color: AppColors.current.border),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520, maxHeight: 560),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: chamferBox(
                        cut: 8,
                        cutBottomLeft: true,
                        color: AppColors.current.accent.withValues(alpha: 0.14),
                        side: BorderSide(
                            color: AppColors.current.accent.withValues(alpha: 0.5)),
                      ),
                      child: Text('${s.hp}',
                          style: mono(
                              size: 15,
                              color: AppColors.current.accent,
                              weight: FontWeight.w700,
                              spacing: 0)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.name,
                              style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          Text(
                            '${s.partner.isEmpty ? '发起人未知' : s.partner} · 初始生命值 ${s.hp}',
                            style: TextStyle(
                                fontSize: 12, color: AppColors.current.textDim),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon: Icon(Icons.close,
                          size: 18, color: AppColors.current.textDim),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                RichDesc(s.desc,
                    style: TextStyle(
                        fontSize: 13.5, height: 1.6, color: AppColors.current.text)),
                if (s.unlock.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: chamferBox(
                      cut: 7,
                      color: AppColors.current.surfaceAlt,
                      side: BorderSide(
                          color: AppColors.current.border.withValues(alpha: 0.7)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.lock_open,
                            size: 14, color: AppColors.current.green),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text('解锁：${s.unlock}',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.current.textDim)),
                        ),
                      ],
                    ),
                  ),
                ],
                if (s.note.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  RichDesc(s.note,
                      style: TextStyle(
                          fontSize: 12,
                          height: 1.5,
                          color: AppColors.current.textDim)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StrategyCard extends StatelessWidget {
  final Strategy strategy;
  final VoidCallback onTap;

  const _StrategyCard({required this.strategy, required this.onTap});

  @override
  Widget build(BuildContext context) {
    AppColors.of(context);
    return HoverCard(
      onTap: onTap,
      radius: 14,
      padding: const EdgeInsets.all(14),
      color: AppColors.current.surface,
      child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: chamferBox(
                      cut: 6,
                      cutBottomLeft: true,
                      color: AppColors.current.accent.withValues(alpha: 0.12),
                      side: BorderSide(
                          color: AppColors.current.accent.withValues(alpha: 0.4)),
                    ),
                    child: Text('${strategy.hp}',
                        style: mono(
                            size: 12.5,
                            color: AppColors.current.accent,
                            weight: FontWeight.w700,
                            spacing: 0)),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(strategy.name,
                            style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600)),
                        Text(
                          strategy.partner.isEmpty
                              ? '发起人未知'
                              : strategy.partner,
                          style: TextStyle(
                              fontSize: 11, color: AppColors.current.textDim),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              Expanded(
                child: RichDesc(strategy.desc,
                    maxLines: 3,
                    style: TextStyle(
                        fontSize: 11.5,
                        height: 1.5,
                        color: AppColors.current.textDim)),
              ),
            ],
      ),
    );
  }
}
