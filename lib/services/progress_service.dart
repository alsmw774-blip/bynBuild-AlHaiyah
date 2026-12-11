import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProgressService extends ChangeNotifier {
  static const String _storageKey = 'haiyah_academy_progress_v1';
  static const int totalLessons = 8;
  static const int passingScore = 80;

  bool _initialized = false;
  Set<int> _passedLessons = {};
  Map<int, int> _bestScores = {};
  Set<int> _memorizedVerses = {};
  int _lastLessonId = 1;
  int _finalExamBestScore = 0;
  bool _finalExamPassed = false;
  String _studentName = '';
  String _certificateDate = '';

  bool get initialized => _initialized;
  Set<int> get passedLessons => Set.unmodifiable(_passedLessons);
  Map<int, int> get bestScores => Map.unmodifiable(_bestScores);
  Set<int> get memorizedVerses => Set.unmodifiable(_memorizedVerses);
  int get lastLessonId => _lastLessonId;
  int get finalExamBestScore => _finalExamBestScore;
  bool get finalExamPassed => _finalExamPassed;
  String get studentName => _studentName;
  String get certificateDate => _certificateDate;

  int get completedLessonsCount => _passedLessons.length;
  int get lockedLessonsCount {
    int locked = 0;
    for (int i = 1; i <= totalLessons; i++) {
      if (!isLessonUnlocked(i)) locked++;
    }
    return locked;
  }

  double get completionRatio => _passedLessons.length / totalLessons;
  int get completionPercentage => ((completionRatio * 100).round()).clamp(0, 100);

  int get highestScore {
    int maxVal = _finalExamBestScore;
    for (final score in _bestScores.values) {
      if (score > maxVal) maxVal = score;
    }
    return maxVal;
  }

  int get passedQuizzesCount =>
      _passedLessons.length + (_finalExamPassed ? 1 : 0);

  /// Strict programmatic locking rule:
  /// Lesson 1 is always unlocked.
  /// Lesson N (N > 1) is unlocked ONLY if Lesson N-1 is passed (>= 80%).
  bool isLessonUnlocked(int lessonId) {
    if (lessonId <= 1) return true;
    return _passedLessons.contains(lessonId - 1);
  }

  bool isLessonCompleted(int lessonId) => _passedLessons.contains(lessonId);

  int getBestScoreForLesson(int lessonId) => _bestScores[lessonId] ?? 0;

  bool get isFinalExamUnlocked => _passedLessons.length >= totalLessons;

  int get nextActiveLessonId {
    for (int i = 1; i <= totalLessons; i++) {
      if (!_passedLessons.contains(i) && isLessonUnlocked(i)) {
        return i;
      }
    }
    return totalLessons;
  }

  int get safeLastLessonId {
    if (isLessonUnlocked(_lastLessonId)) return _lastLessonId;
    return nextActiveLessonId;
  }

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        _passedLessons = ((data['passedLessons'] as List?) ?? [])
            .map((e) => e as int)
            .toSet();
        final scoresMap = (data['bestScores'] as Map<String, dynamic>?) ?? {};
        _bestScores = scoresMap.map(
          (k, v) => MapEntry(int.parse(k), (v as num).toInt()),
        );
        _memorizedVerses = ((data['memorizedVerses'] as List?) ?? [])
            .map((e) => e as int)
            .toSet();
        _lastLessonId = (data['lastLessonId'] as num?)?.toInt() ?? 1;
        _finalExamBestScore = (data['finalExamBestScore'] as num?)?.toInt() ?? 0;
        _finalExamPassed = (data['finalExamPassed'] as bool?) ?? false;
        _studentName = (data['studentName'] as String?) ?? '';
        _certificateDate = (data['certificateDate'] as String?) ?? '';
      }
    } catch (_) {
      // Fallback safely to fresh state if storage is corrupted
    }
    _initialized = true;
    notifyListeners();
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = {
        'passedLessons': _passedLessons.toList(),
        'bestScores': _bestScores.map((k, v) => MapEntry(k.toString(), v)),
        'memorizedVerses': _memorizedVerses.toList(),
        'lastLessonId': _lastLessonId,
        'finalExamBestScore': _finalExamBestScore,
        'finalExamPassed': _finalExamPassed,
        'studentName': _studentName,
        'certificateDate': _certificateDate,
      };
      await prefs.setString(_storageKey, jsonEncode(data));
    } catch (_) {
      // Ignore write errors gracefully
    }
  }

  Future<void> setLastLesson(int lessonId) async {
    if (!isLessonUnlocked(lessonId)) return;
    _lastLessonId = lessonId;
    await _save();
    notifyListeners();
  }

  Future<bool> recordLessonQuizResult(int lessonId, int scorePercent) async {
    if (!isLessonUnlocked(lessonId)) return false;
    final prev = _bestScores[lessonId] ?? 0;
    if (scorePercent > prev) {
      _bestScores[lessonId] = scorePercent;
    }
    final passed = scorePercent >= passingScore;
    if (passed) {
      _passedLessons.add(lessonId);
      if (lessonId < totalLessons) {
        _lastLessonId = lessonId + 1;
      }
    }
    await _save();
    notifyListeners();
    return passed;
  }

  Future<bool> recordFinalExamResult(int scorePercent) async {
    if (!isFinalExamUnlocked) return false;
    if (scorePercent > _finalExamBestScore) {
      _finalExamBestScore = scorePercent;
    }
    final passed = scorePercent >= passingScore;
    if (passed) {
      _finalExamPassed = true;
      if (_certificateDate.isEmpty) {
        final now = DateTime.now();
        _certificateDate =
            '${now.year}/${now.month.toString().padLeft(2, '0')}/${now.day.toString().padLeft(2, '0')}';
      }
    }
    await _save();
    notifyListeners();
    return passed;
  }

  Future<void> toggleMemorizedVerse(int verseNumber) async {
    if (_memorizedVerses.contains(verseNumber)) {
      _memorizedVerses.remove(verseNumber);
    } else {
      _memorizedVerses.add(verseNumber);
    }
    await _save();
    notifyListeners();
  }

  Future<void> setStudentName(String name) async {
    _studentName = name.trim();
    await _save();
    notifyListeners();
  }
}
