import 'package:flutter/material.dart';

import 'theme.dart';

/// 解析游戏内富文本标记：<@ba.vup>高亮</>、<@autochess.gray>灰</> 等
List<InlineSpan> parseRichText(String text, TextStyle base) {
  final spans = <InlineSpan>[];
  final stack = <TextStyle>[base];
  final re = RegExp(r'<@[\w.\-]+>|</>');
  var last = 0;
  for (final m in re.allMatches(text)) {
    if (m.start > last) {
      spans.add(TextSpan(text: text.substring(last, m.start), style: stack.last));
    }
    final tag = m.group(0)!;
    if (tag == '</>') {
      if (stack.length > 1) stack.removeLast();
    } else {
      stack.add(_styleFor(tag, stack.last));
    }
    last = m.end;
  }
  if (last < text.length) {
    spans.add(TextSpan(text: text.substring(last), style: stack.last));
  }
  return spans;
}

TextStyle _styleFor(String tag, TextStyle parent) {
  final t = tag.toLowerCase();
  if (t.contains('vup') || t.contains('kw')) {
    return parent.copyWith(color: AppColors.cyan, fontWeight: FontWeight.w600);
  }
  if (t.contains('vdown')) {
    return parent.copyWith(color: AppColors.red);
  }
  if (t.contains('dgreen')) {
    return parent.copyWith(color: AppColors.green);
  }
  if (t.contains('gray') || t.contains('grey')) {
    return parent.copyWith(color: AppColors.textDim);
  }
  return parent;
}

/// 富文本描述
class RichDesc extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final int? maxLines;

  const RichDesc(this.text, {super.key, this.style, this.maxLines});

  @override
  Widget build(BuildContext context) {
    final base = style ??
        const TextStyle(
            fontSize: 13.5, height: 1.55, color: AppColors.text);
    return Text.rich(
      TextSpan(children: parseRichText(text, base)),
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
    );
  }
}

/// 等阶徽章
class RankBadge extends StatelessWidget {
  final int rank;
  final double size;

  const RankBadge(this.rank, {super.key, this.size = 26});

  @override
  Widget build(BuildContext context) {
    final c = rankColor(rank);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: c.withValues(alpha: 0.65)),
      ),
      child: Text(
        rankRoman(rank),
        style: TextStyle(
          color: c,
          fontSize: size * 0.52,
          fontWeight: FontWeight.w700,
          height: 1,
        ),
      ),
    );
  }
}

/// 盟约小标签
class BondTag extends StatelessWidget {
  final String name;
  final bool isCore;
  final VoidCallback? onTap;

  const BondTag(this.name,
      {super.key, this.isCore = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = isCore ? AppColors.core : AppColors.regular;
    final child = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: c.withValues(alpha: 0.4)),
      ),
      child: Text(name,
          style: TextStyle(fontSize: 11.5, color: c, height: 1.2)),
    );
    if (onTap == null) return child;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: child,
    );
  }
}

/// 带标题的分区卡片
class SectionCard extends StatelessWidget {
  final String title;
  final IconData? icon;
  final Widget? trailing;
  final Widget child;
  final EdgeInsetsGeometry padding;

  const SectionCard({
    super.key,
    required this.title,
    this.icon,
    this.trailing,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(16, 14, 16, 16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 17, color: AppColors.accent),
                const SizedBox(width: 6),
              ],
              Text(title,
                  style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text)),
              const Spacer(),
              ?trailing,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

/// 空状态提示
class EmptyHint extends StatelessWidget {
  final String text;

  const EmptyHint(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Center(
        child: Text(text,
            style: const TextStyle(color: AppColors.textDim, fontSize: 13)),
      ),
    );
  }
}
