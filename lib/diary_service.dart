import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

abstract class FeedbackService {
  Future<AiFeedback> review(String text, CorrectionStyle style);
}

/// Offline MVP implementation. Replace this at the composition root with a
/// backend implementation; API keys must never be embedded in the app.
class DemoFeedbackService implements FeedbackService {
  @override
  Future<AiFeedback> review(String text, CorrectionStyle style) async {
    await Future<void>.delayed(const Duration(milliseconds: 650));
    var corrected = text.trim();
    if (corrected.isNotEmpty) {
      corrected = corrected[0].toUpperCase() + corrected.substring(1);
      if (!RegExp(r'[.!?]$').hasMatch(corrected)) corrected = '$corrected.';
    }
    final reason = switch (style) {
      CorrectionStyle.light => '文頭の大文字と文末の記号だけ整えました。',
      CorrectionStyle.standard => '意味とあなたらしさを保ちながら、読みやすい文に整えました。',
      CorrectionStyle.thorough => '文法、語順、句読点を確認し、自然に伝わる形へ整えました。',
    };
    return AiFeedback(
      correctedText: corrected,
      reason: reason,
      nativeExpression: corrected,
      reply: '今日のことを言葉にできましたね。短い一文でも、立派な前進です！',
      followUpQuestion: 'What made you feel that way today?',
    );
  }
}

class DiaryStore extends ChangeNotifier {
  DiaryStore({FeedbackService? feedbackService})
    : feedbackService = feedbackService ?? DemoFeedbackService();

  static const _entriesKey = 'diary_entries_v1';
  static const _settingsKey = 'settings_v1';
  final FeedbackService feedbackService;
  final List<DiaryEntry> _entries = [];
  List<DiaryEntry> get entries => List.unmodifiable(_entries);

  String language = '英語';
  String level = '初級';
  String reminderTime = '21:00';
  CorrectionStyle correctionStyle = CorrectionStyle.standard;
  bool restDayEnabled = true;
  bool isReady = false;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_entriesKey);
    if (raw != null) {
      final decoded = jsonDecode(raw) as List<dynamic>;
      _entries
        ..clear()
        ..addAll(
          decoded.map((e) => DiaryEntry.fromJson(e as Map<String, dynamic>)),
        );
      _entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }
    final settingsRaw = prefs.getString(_settingsKey);
    if (settingsRaw != null) {
      final value = jsonDecode(settingsRaw) as Map<String, dynamic>;
      language = value['language'] as String? ?? language;
      level = value['level'] as String? ?? level;
      reminderTime = value['reminderTime'] as String? ?? reminderTime;
      correctionStyle = CorrectionStyle.values.firstWhere(
        (e) => e.name == value['correctionStyle'],
        orElse: () => CorrectionStyle.standard,
      );
      restDayEnabled = value['restDayEnabled'] as bool? ?? restDayEnabled;
    }
    isReady = true;
    notifyListeners();
  }

  bool hasEntryOn(DateTime date) =>
      _entries.any((entry) => _sameDay(entry.createdAt, date));

  int get streak {
    if (_entries.isEmpty) return 0;
    var cursor = DateTime.now();
    if (!hasEntryOn(cursor)) cursor = cursor.subtract(const Duration(days: 1));
    var count = 0;
    while (hasEntryOn(cursor)) {
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }

  int get thisWeekCount {
    final now = DateTime.now();
    final start = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - 1));
    return _entries.where((entry) => !entry.createdAt.isBefore(start)).length;
  }

  Future<void> addEntry(DiaryEntry entry) async {
    _entries.insert(0, entry);
    await _persistEntries();
    notifyListeners();
  }

  Future<void> saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _settingsKey,
      jsonEncode({
        'language': language,
        'level': level,
        'reminderTime': reminderTime,
        'correctionStyle': correctionStyle.name,
        'restDayEnabled': restDayEnabled,
      }),
    );
    notifyListeners();
  }

  Future<void> deleteAll() async {
    _entries.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_entriesKey);
    notifyListeners();
  }

  String exportJson() => const JsonEncoder.withIndent(
    '  ',
  ).convert(_entries.map((e) => e.toJson()).toList());

  Future<void> _persistEntries() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _entriesKey,
      jsonEncode(_entries.map((e) => e.toJson()).toList()),
    );
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
