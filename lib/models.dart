import 'dart:convert';

import 'package:flutter/services.dart';

/// 特质信息
class TraitInfo {
  final String desc;
  final String type;

  const TraitInfo({required this.desc, required this.type});

  factory TraitInfo.fromJson(Map<String, dynamic> j) =>
      TraitInfo(desc: j['desc'] ?? '', type: j['type'] ?? '');
}

/// 干员棋子
class ChessChar {
  final String id;
  final String name;
  final String profession;
  final int rank;
  final int rarity;
  final List<String> bonds;
  final bool hidden;
  final TraitInfo? traitNormal;
  final TraitInfo? traitElite;

  const ChessChar({
    required this.id,
    required this.name,
    required this.profession,
    required this.rank,
    required this.rarity,
    required this.bonds,
    required this.hidden,
    this.traitNormal,
    this.traitElite,
  });

  factory ChessChar.fromJson(Map<String, dynamic> j) => ChessChar(
        id: j['id'] ?? '',
        name: j['name'] ?? '',
        profession: j['profession'] ?? '',
        rank: j['rank'] ?? 1,
        rarity: j['rarity'] ?? 1,
        bonds: List<String>.from(j['bonds'] ?? const []),
        hidden: j['hidden'] ?? false,
        traitNormal: j['traitNormal'] == null
            ? null
            : TraitInfo.fromJson(Map<String, dynamic>.from(j['traitNormal'])),
        traitElite: j['traitElite'] == null
            ? null
            : TraitInfo.fromJson(Map<String, dynamic>.from(j['traitElite'])),
      );
}

/// 盟约
class Bond {
  final String id;
  final String name;
  final String kind; // core / regular
  final int activeCount;
  final String desc;
  final String wikiDesc;
  final int order;
  final List<String> members;

  const Bond({
    required this.id,
    required this.name,
    required this.kind,
    required this.activeCount,
    required this.desc,
    required this.wikiDesc,
    required this.order,
    required this.members,
  });

  bool get isCore => kind == 'core';

  factory Bond.fromJson(Map<String, dynamic> j) => Bond(
        id: j['id'] ?? '',
        name: j['name'] ?? '',
        kind: j['kind'] ?? 'regular',
        activeCount: j['activeCount'] ?? 0,
        desc: j['desc'] ?? '',
        wikiDesc: j['wikiDesc'] ?? '',
        order: j['order'] ?? 99,
        members: List<String>.from(j['members'] ?? const []),
      );
}

/// 策略（S.W.E.E.P.）
class Strategy {
  final String id;
  final String name;
  final String partner;
  final int hp;
  final String desc;
  final String unlock;
  final String note;
  final List<String> relateBonds;

  const Strategy({
    required this.id,
    required this.name,
    required this.partner,
    required this.hp,
    required this.desc,
    required this.unlock,
    required this.note,
    required this.relateBonds,
  });

  factory Strategy.fromJson(Map<String, dynamic> j) => Strategy(
        id: j['id'] ?? '',
        name: j['name'] ?? '',
        partner: j['partner'] ?? '',
        hp: j['hp'] ?? 0,
        desc: j['desc'] ?? '',
        unlock: j['unlock'] ?? '',
        note: j['note'] ?? '',
        relateBonds: List<String>.from(j['relateBonds'] ?? const []),
      );
}

class ModeInfo {
  final String name;
  final String code;
  final String desc;

  const ModeInfo({required this.name, required this.code, required this.desc});

  factory ModeInfo.fromJson(Map<String, dynamic> j) => ModeInfo(
      name: j['name'] ?? '', code: j['code'] ?? '', desc: j['desc'] ?? '');
}

/// 叠层来源
class StackerEntry {
  final ChessChar char;
  final String type;
  final bool specific;

  /// 叠层触发时机归类：rest / acquire / combat / bench / generic / other
  final String category;

  /// 触发时机原文（如「获得时」「休整期结束时」）
  final String trigger;

  /// 普通 / 精锐特质单次提供的层数，如「+2」；无法解析时为空串
  final String normalGain;
  final String eliteGain;

  const StackerEntry({
    required this.char,
    required this.type,
    required this.specific,
    this.category = 'other',
    this.trigger = '',
    this.normalGain = '',
    this.eliteGain = '',
  });

  /// 精锐收益是否高于普通
  bool get eliteBetter => eliteGain.isNotEmpty && eliteGain != normalGain;
}

int _categoryRank(String c) {
  switch (c) {
    case 'rest':
      return 0;
    case 'acquire':
      return 1;
    case 'combat':
      return 2;
    case 'bench':
      return 3;
    case 'other':
      return 4;
    default:
      return 5;
  }
}

String _stackCategory(String text, bool specific) {
  if (!specific) return 'generic';
  if (text.contains('获得时')) return 'acquire';
  if (text.contains('休整期')) return 'rest';
  if (text.contains('战斗中') ||
      text.contains('部署时') ||
      text.contains('开启技能')) {
    return 'combat';
  }
  if (text.contains('整备区')) return 'bench';
  return 'other';
}

String _stackTrigger(String text) {
  const keys = [
    '获得时',
    '晋升',
    '进入休整期',
    '休整期结束',
    '休整期',
    '战斗中',
    '部署时',
    '开启技能',
    '整备区',
    '每回合',
  ];
  for (final k in keys) {
    if (text.contains(k)) return k;
  }
  return '';
}

/// 从特质描述里解析单次提供的层数，返回「+2」这类文案
String _stackGain(String desc, String? bondName) {
  if (desc.isEmpty) return '';
  var start = 0;
  if (bondName != null) {
    final i = desc.indexOf('【$bondName】');
    if (i >= 0) start = i;
  }
  final sub = desc.substring(start);
  final m = RegExp(r'层数\s*(?:<[^>]*>)?\s*\+\s*(\d+(?:\s*/\s*\d+)?)')
      .firstMatch(sub);
  if (m != null) return '+${m.group(1)!.replaceAll(' ', '')}';
  if (sub.contains('调度中心等级')) return '按调度等级';
  return '';
}

/// 搭配推荐
class Synergy {
  final Bond bond;
  final List<ChessChar> overlap;

  /// 还需要补多少名干员才能激活对方盟约
  final int gap;

  /// 补位建议（缺口存在时，对方盟约里阶数最低、尚未重叠的干员）
  final ChessChar? filler;

  const Synergy({
    required this.bond,
    required this.overlap,
    this.gap = 0,
    this.filler,
  });

  bool get canDoubleOpen => gap == 0;
}

/// 词条数值
class GlossaryStat {
  final String label;
  final String value;

  const GlossaryStat({required this.label, required this.value});

  factory GlossaryStat.fromJson(Map<String, dynamic> j) =>
      GlossaryStat(label: j['label'] ?? '', value: j['value'] ?? '');
}

/// 词条分段（形态 / 技能 / 天赋等）
class GlossarySection {
  final String title;
  final String body;

  const GlossarySection({required this.title, required this.body});

  factory GlossarySection.fromJson(Map<String, dynamic> j) =>
      GlossarySection(title: j['title'] ?? '', body: j['body'] ?? '');
}

/// 词条：召唤物、特殊单位等盟约效果里「参见」的内容
class GlossaryEntry {
  final String id;
  final String name;
  final String category;
  final String desc;
  final List<GlossaryStat> stats;
  final List<GlossarySection> sections;
  final List<String> bonds;
  final List<String> keywords;
  final String source;

  const GlossaryEntry({
    required this.id,
    required this.name,
    required this.category,
    required this.desc,
    required this.stats,
    required this.sections,
    required this.bonds,
    required this.keywords,
    required this.source,
  });

  factory GlossaryEntry.fromJson(Map<String, dynamic> j) => GlossaryEntry(
        id: j['id'] ?? '',
        name: j['name'] ?? '',
        category: j['category'] ?? '',
        desc: j['desc'] ?? '',
        stats: (j['stats'] as List? ?? const [])
            .map((e) => GlossaryStat.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        sections: (j['sections'] as List? ?? const [])
            .map(
                (e) => GlossarySection.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        bonds: List<String>.from(j['bonds'] ?? const []),
        keywords: List<String>.from(j['keywords'] ?? const []),
        source: j['source'] ?? '',
      );
}

/// 单个赛季数据
class SeasonData {
  final String id;
  final String name;
  final String subtitle;
  final List<Bond> bonds;
  final List<ChessChar> chars;
  final List<Strategy> strategies;
  final List<ModeInfo> modes;
  final List<GlossaryEntry> glossary;
  final Map<String, Bond> bondById;
  final Map<String, ChessChar> charById;

  SeasonData({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.bonds,
    required this.chars,
    required this.strategies,
    required this.modes,
    this.glossary = const [],
  })  : bondById = {for (final b in bonds) b.id: b},
        charById = {for (final c in chars) c.id: c};

  factory SeasonData.fromJson(Map<String, dynamic> j) => SeasonData(
        id: j['id'] ?? '',
        name: j['name'] ?? '',
        subtitle: j['subtitle'] ?? '',
        bonds: (j['bonds'] as List? ?? const [])
            .map((e) => Bond.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        chars: (j['chars'] as List? ?? const [])
            .map((e) => ChessChar.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        strategies: (j['strategies'] as List? ?? const [])
            .map((e) => Strategy.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        modes: (j['modes'] as List? ?? const [])
            .map((e) => ModeInfo.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        glossary: (j['glossary'] as List? ?? const [])
            .map((e) => GlossaryEntry.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      );

  /// 与某个盟约相关的词条（按 id 关联，或正文里提到了词条关键词）
  List<GlossaryEntry> glossaryFor(Bond bond) => glossary.where((g) {
        if (g.bonds.contains(bond.id)) return true;
        for (final k in g.keywords) {
          if (bond.desc.contains(k) || bond.wikiDesc.contains(k)) return true;
        }
        return false;
      }).toList();

  List<Bond> get coreBonds => bonds.where((b) => b.isCore).toList();
  List<Bond> get regularBonds => bonds.where((b) => !b.isCore).toList();

  List<ChessChar> membersOf(Bond bond) =>
      bond.members.map((id) => charById[id]).whereType<ChessChar>().toList();

  /// 找出能为某盟约叠层的干员
  List<StackerEntry> stackersOf(Bond bond) {
    final out = <StackerEntry>[];
    for (final c in chars) {
      final t = c.traitNormal;
      final te = c.traitElite;
      final d = '${t?.desc ?? ''}\n${te?.desc ?? ''}';
      if (!d.contains('层数')) continue;
      final specific = d.contains('【${bond.name}】');
      if (!specific) {
        // 通用叠层：描述中没有具体盟约名，但提到「盟约层数」
        final hasAnyBond = RegExp(r'【[^】]+】').hasMatch(d);
        if (hasAnyBond || !d.contains('盟约层数')) continue;
      }
      final nd = t?.desc ?? '';
      final ed = te?.desc ?? '';
      out.add(StackerEntry(
        char: c,
        type: t?.type ?? '',
        specific: specific,
        category: _stackCategory(d, specific),
        trigger: _stackTrigger(nd.isNotEmpty ? nd : ed),
        normalGain: _stackGain(nd, specific ? bond.name : null),
        eliteGain: _stackGain(ed, specific ? bond.name : null),
      ));
    }
    out.sort((a, b) {
      if (a.specific != b.specific) return a.specific ? -1 : 1;
      final c = _categoryRank(a.category).compareTo(_categoryRank(b.category));
      if (c != 0) return c;
      return a.char.rank.compareTo(b.char.rank);
    });
    return out;
  }

  /// 与某盟约重叠度最高的其他盟约，并给出双开成本
  List<Synergy> synergiesOf(Bond bond) {
    final counts = <String, List<ChessChar>>{};
    for (final c in membersOf(bond)) {
      for (final bid in c.bonds) {
        if (bid == bond.id) continue;
        counts.putIfAbsent(bid, () => []).add(c);
      }
    }
    final list = <Synergy>[];
    for (final e in counts.entries) {
      final b = bondById[e.key];
      if (b == null) continue;
      final overlapIds = e.value.map((c) => c.id).toSet();
      final raw = b.activeCount - e.value.length;
      final gap = raw < 0 ? 0 : raw;
      ChessChar? filler;
      if (gap > 0) {
        // 补位建议：对方盟约里还没重叠、阶数最低的干员，越好凑
        final pool = membersOf(b)
            .where((c) => !overlapIds.contains(c.id))
            .toList()
          ..sort((x, y) {
            final r = x.rank.compareTo(y.rank);
            return r != 0 ? r : x.name.compareTo(y.name);
          });
        filler = pool.isEmpty ? null : pool.first;
      }
      list.add(Synergy(
          bond: b, overlap: e.value, gap: gap, filler: filler));
    }
    list.sort((a, b) {
      // 先看能不能双开，再看补位成本，最后看重叠人数
      final g = a.gap.compareTo(b.gap);
      if (g != 0) return g;
      final f = (a.filler?.rank ?? 99).compareTo(b.filler?.rank ?? 99);
      if (f != 0) return f;
      final o = b.overlap.length.compareTo(a.overlap.length);
      if (o != 0) return o;
      return a.bond.order.compareTo(b.bond.order);
    });
    return list.take(8).toList();
  }

  /// 策略里提到某盟约的
  List<Strategy> strategiesForBond(Bond bond) => strategies
      .where((s) =>
          s.desc.contains('【${bond.name}】') ||
          (s.relateBonds.contains(bond.id)))
      .toList();
}

/// 前瞻条目（单个改动）
class UpcomingEntry {
  final String name;
  final String note;

  const UpcomingEntry({required this.name, required this.note});

  factory UpcomingEntry.fromJson(Map<String, dynamic> j) =>
      UpcomingEntry(name: j['name'] ?? '', note: j['note'] ?? '');
}

/// 版本更新前瞻（针对规程序列I）
class Upcoming {
  final String title;
  final String date;
  final String seasonId;
  final bool applied;
  final String summary;
  final List<UpcomingEntry> bonds;
  final List<UpcomingEntry> strategies;
  final List<UpcomingEntry> equipment;
  final List<String> charsAdded;
  final List<String> charsRemoved;
  final List<String> charsBondChanged;
  final List<String> charsTraitChanged;
  final Map<String, String> _bondNotes;

  Upcoming({
    required this.title,
    required this.date,
    required this.seasonId,
    required this.applied,
    required this.summary,
    required this.bonds,
    required this.strategies,
    required this.equipment,
    required this.charsAdded,
    required this.charsRemoved,
    required this.charsBondChanged,
    required this.charsTraitChanged,
  }) : _bondNotes = {for (final b in bonds) b.name: b.note};

  factory Upcoming.fromJson(Map<String, dynamic> j) => Upcoming(
        title: j['title'] ?? '',
        date: j['date'] ?? '',
        seasonId: j['season'] ?? '',
        applied: j['applied'] ?? false,
        summary: j['summary'] ?? '',
        bonds: (j['bonds'] as List? ?? const [])
            .map((e) => UpcomingEntry.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        strategies: (j['strategies'] as List? ?? const [])
            .map((e) => UpcomingEntry.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        equipment: (j['equipment'] as List? ?? const [])
            .map((e) => UpcomingEntry.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        charsAdded: List<String>.from(j['charsAdded'] ?? const []),
        charsRemoved: List<String>.from(j['charsRemoved'] ?? const []),
        charsBondChanged: List<String>.from(j['charsBondChanged'] ?? const []),
        charsTraitChanged: List<String>.from(j['charsTraitChanged'] ?? const []),
      );

  /// 某个盟约的前瞻说明（不在列表内返回 null）
  String? bondNote(String bondName) => _bondNotes[bondName];

  bool isBondChanged(String bondName) => _bondNotes.containsKey(bondName);
}

/// 全量数据
class AppData {
  final List<SeasonData> seasons;
  final Upcoming? upcoming;

  const AppData({required this.seasons, this.upcoming});

  static Future<AppData> load() async {
    final raw = await rootBundle.loadString('assets/data/spdata.json');
    final j = json.decode(raw) as Map<String, dynamic>;
    final seasons = (j['seasons'] as List)
        .map((e) => SeasonData.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    Upcoming? upcoming;
    try {
      final uraw = await rootBundle.loadString('assets/data/upcoming.json');
      upcoming =
          Upcoming.fromJson(json.decode(uraw) as Map<String, dynamic>);
    } catch (_) {
      upcoming = null;
    }
    return AppData(seasons: seasons, upcoming: upcoming);
  }
}
