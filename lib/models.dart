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

  const StackerEntry(
      {required this.char, required this.type, required this.specific});
}

/// 搭配推荐
class Synergy {
  final Bond bond;
  final List<ChessChar> overlap;

  const Synergy({required this.bond, required this.overlap});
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
      );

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
      out.add(StackerEntry(
        char: c,
        type: t?.type ?? '',
        specific: specific,
      ));
    }
    out.sort((a, b) {
      if (a.specific != b.specific) return a.specific ? -1 : 1;
      return a.char.rank.compareTo(b.char.rank);
    });
    return out;
  }

  /// 与某盟约重叠度最高的其他盟约
  List<Synergy> synergiesOf(Bond bond) {
    final counts = <String, List<ChessChar>>{};
    for (final c in membersOf(bond)) {
      for (final bid in c.bonds) {
        if (bid == bond.id) continue;
        counts.putIfAbsent(bid, () => []).add(c);
      }
    }
    final list = counts.entries
        .where((e) => bondById.containsKey(e.key))
        .map((e) => Synergy(bond: bondById[e.key]!, overlap: e.value))
        .toList();
    list.sort((a, b) {
      final c = b.overlap.length.compareTo(a.overlap.length);
      if (c != 0) return c;
      // 重叠人数相同时，成员池更大的盟约更容易凑齐
      final m = b.bond.members.length.compareTo(a.bond.members.length);
      if (m != 0) return m;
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
