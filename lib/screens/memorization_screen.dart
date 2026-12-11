import 'dart:math';
import 'package:flutter/material.dart';
import '../data/academy_data.dart';
import '../models/models.dart';
import '../services/progress_service.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';
import '../widgets/islamic_pattern.dart';

class MemorizationScreen extends StatefulWidget {
  final ProgressService progress;

  const MemorizationScreen({super.key, required this.progress});

  @override
  State<MemorizationScreen> createState() => _MemorizationScreenState();
}

class _MemorizationScreenState extends State<MemorizationScreen> {
  final TtsService _tts = TtsService();
  final List<Verse> _verses = AcademyData.allVerses;

  int _currentIndex = 0;
  bool _hideSecondHalf = false;
  bool _revealedTemporarily = false;
  bool _repeatLoop = false;
  bool _isSpeaking = false;

  @override
  void initState() {
    super.initState();
    _tts.init(
      onStart: () {
        if (mounted) setState(() => _isSpeaking = true);
      },
      onComplete: () async {
        if (!mounted) return;
        setState(() => _isSpeaking = false);
        if (_repeatLoop) {
          await Future.delayed(const Duration(milliseconds: 700));
          if (mounted && _repeatLoop) {
            _speakCurrent();
          }
        }
      },
      onError: () {
        if (mounted) {
          setState(() {
            _isSpeaking = false;
            _repeatLoop = false;
          });
        }
      },
    );
  }

  @override
  void dispose() {
    _repeatLoop = false;
    _tts.stop();
    super.dispose();
  }

  Future<void> _speakCurrent() async {
    final verse = _verses[_currentIndex];
    final ok = await _tts.speak(verse.spokenText);
    if (!ok && mounted) {
      setState(() {
        _isSpeaking = false;
        _repeatLoop = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذر تشغيل الصوت، تأكد من وجود صوت عربي في إعدادات النطق بالهاتف.'),
        ),
      );
    }
  }

  void _changeVerse(int newIndex) {
    if (newIndex < 0 || newIndex >= _verses.length) return;
    _tts.stop();
    setState(() {
      _currentIndex = newIndex;
      _revealedTemporarily = false;
      _isSpeaking = false;
    });
  }

  void _openGroupMemorizationTest(Lesson groupLesson) {
    _repeatLoop = false;
    _tts.stop();
    Navigator.of(context).push(
      smoothRoute(_GroupMemorizationQuizScreen(lesson: groupLesson)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.progress,
      builder: (context, _) {
        final verse = _verses[_currentIndex];
        final currentLesson = AcademyData.getLessonById(verse.lessonId);
        final isMemorized = widget.progress.memorizedVerses.contains(verse.number);
        final showSecond = !_hideSecondHalf || _revealedTemporarily;

        return Scaffold(
          appBar: AppBar(
            title: const Text('قسم المراجعة والحفظ'),
          ),
          body: IslamicPatternBackground(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                  children: [
                    // Verse counter & lesson indicator
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'البيت ${verse.number} من ${_verses.length}',
                            style: const TextStyle(
                              color: AppColors.goldLight,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Text(
                          'المحفوظ: ${widget.progress.memorizedVerses.length}/${_verses.length}',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'المجموعة ${currentLesson.id}: ${currentLesson.title}',
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Main Verse Card
                    Card(
                      elevation: 3,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 26,
                        ),
                        child: Column(
                          children: [
                            Text(
                              verse.firstHalf,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryDark,
                                height: 1.9,
                              ),
                            ),
                            const SizedBox(height: 14),
                            GestureDetector(
                              onTap: () {
                                if (_hideSecondHalf) {
                                  setState(() {
                                    _revealedTemporarily = !_revealedTemporarily;
                                  });
                                }
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                width: double.infinity,
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: showSecond
                                      ? AppColors.ivory
                                      : AppColors.primary.withAlpha(22),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: showSecond
                                        ? AppColors.gold
                                        : AppColors.primary,
                                  ),
                                ),
                                child: Text(
                                  showSecond
                                      ? verse.secondHalf
                                      : 'اضغط هنا لإظهار الشطر الثاني واختبار حفظك',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: showSecond ? 20 : 15,
                                    fontWeight: FontWeight.bold,
                                    color: showSecond
                                        ? AppColors.primary
                                        : AppColors.textMuted,
                                    height: 1.8,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            // Toggle hide second half + mark memorized
                            Wrap(
                              spacing: 10,
                              runSpacing: 8,
                              alignment: WrapAlignment.center,
                              children: [
                                FilterChip(
                                  selected: _hideSecondHalf,
                                  label: const Text('إخفاء الشطر الثاني'),
                                  avatar: Icon(
                                    _hideSecondHalf
                                        ? Icons.visibility_off_rounded
                                        : Icons.visibility_rounded,
                                    size: 18,
                                  ),
                                  selectedColor: AppColors.goldSoft,
                                  onSelected: (val) {
                                    setState(() {
                                      _hideSecondHalf = val;
                                      _revealedTemporarily = false;
                                    });
                                  },
                                ),
                                FilterChip(
                                  selected: isMemorized,
                                  label: Text(
                                    isMemorized ? 'تم حفظ البيت ✓' : 'تحديد كمحفوظ',
                                  ),
                                  avatar: Icon(
                                    isMemorized
                                        ? Icons.check_circle_rounded
                                        : Icons.bookmark_add_outlined,
                                    size: 18,
                                    color: isMemorized ? AppColors.success : null,
                                  ),
                                  selectedColor: AppColors.success.withAlpha(35),
                                  onSelected: (_) {
                                    widget.progress.toggleMemorizedVerse(verse.number);
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Audio Controls
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                ElevatedButton.icon(
                                  onPressed: () {
                                    if (_isSpeaking) {
                                      setState(() => _repeatLoop = false);
                                      _tts.stop();
                                    } else {
                                      _speakCurrent();
                                    }
                                  },
                                  icon: Icon(
                                    _isSpeaking
                                        ? Icons.stop_rounded
                                        : Icons.volume_up_rounded,
                                  ),
                                  label: Text(_isSpeaking ? 'إيقاف' : 'استماع للبيت'),
                                ),
                                OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor:
                                        _repeatLoop ? AppColors.goldSoft : null,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _repeatLoop = !_repeatLoop;
                                    });
                                    if (_repeatLoop && !_isSpeaking) {
                                      _speakCurrent();
                                    } else if (!_repeatLoop) {
                                      _tts.stop();
                                    }
                                  },
                                  icon: Icon(
                                    _repeatLoop
                                        ? Icons.repeat_one_on_rounded
                                        : Icons.repeat_rounded,
                                  ),
                                  label: Text(
                                    _repeatLoop ? 'إيقاف التكرار' : 'تكرار البيت',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                const Text('سرعة القراءة:', style: TextStyle(fontSize: 13)),
                                Expanded(
                                  child: Slider(
                                    value: _tts.speechRate,
                                    min: 0.25,
                                    max: 0.70,
                                    divisions: 9,
                                    activeColor: AppColors.primary,
                                    onChanged: (v) async {
                                      await _tts.setRate(v);
                                      setState(() {});
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Navigation buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _currentIndex > 0
                                ? () => _changeVerse(_currentIndex - 1)
                                : null,
                            icon: const Icon(Icons.arrow_back_rounded),
                            label: const Text('البيت السابق'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _currentIndex < _verses.length - 1
                                ? () => _changeVerse(_currentIndex + 1)
                                : null,
                            icon: const Icon(Icons.arrow_forward_rounded),
                            label: const Text('البيت التالي'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),

                    // Memorization Test per Group
                    const Text(
                      'اختبار الحفظ بعد كل مجموعة من الأبيات',
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...AcademyData.lessons.map((lesson) {
                      final firstV = lesson.verses.first.number;
                      final lastV = lesson.verses.last.number;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppColors.primary,
                            child: Text(
                              '${lesson.id}',
                              style: const TextStyle(color: AppColors.goldLight),
                            ),
                          ),
                          title: Text(
                            'المجموعة ${lesson.id}: الأبيات ($firstV - $lastV)',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          subtitle: Text(
                            lesson.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.gold,
                              foregroundColor: AppColors.primaryDark,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                            ),
                            onPressed: () => _openGroupMemorizationTest(lesson),
                            child: const Text('اختبر حفظك'),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _GroupMemorizationQuizScreen extends StatefulWidget {
  final Lesson lesson;

  const _GroupMemorizationQuizScreen({required this.lesson});

  @override
  State<_GroupMemorizationQuizScreen> createState() =>
      _GroupMemorizationQuizScreenState();
}

class _GroupMemorizationQuizScreenState
    extends State<_GroupMemorizationQuizScreen> {
  late List<_MemQuestion> _questions;
  int _idx = 0;
  int _score = 0;
  String? _selected;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _buildQuestions();
  }

  void _buildQuestions() {
    final rng = Random();
    final allSecondHalves =
        AcademyData.allVerses.map((v) => v.secondHalf).toList();
    _questions = widget.lesson.verses.map((v) {
      final distractors = allSecondHalves
          .where((s) => s != v.secondHalf)
          .toList()
        ..shuffle(rng);
      final opts = [v.secondHalf, ...distractors.take(3)]..shuffle(rng);
      return _MemQuestion(
        verse: v,
        options: opts,
      );
    }).toList()
      ..shuffle(rng);
    _idx = 0;
    _score = 0;
    _selected = null;
    _finished = false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('اختبار حفظ المجموعة ${widget.lesson.id}'),
      ),
      body: IslamicPatternBackground(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _finished ? _buildSummary() : _buildQuizBody(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuizBody() {
    final q = _questions[_idx];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'البيت ${_idx + 1} من ${_questions.length}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                const Text(
                  'اختر الشطر الثاني الصحيح للبيت التالي:',
                  style: TextStyle(color: AppColors.textMuted),
                ),
                const SizedBox(height: 12),
                Text(
                  q.verse.firstHalf,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryDark,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Expanded(
          child: ListView(
            children: q.options.map((opt) {
              final isChosen = _selected == opt;
              final isCorrect = opt == q.verse.secondHalf;
              Color border = AppColors.gold;
              Color bg = AppColors.cardBg;
              if (_selected != null) {
                if (isCorrect) {
                  border = AppColors.success;
                  bg = AppColors.success.withAlpha(28);
                } else if (isChosen) {
                  border = AppColors.danger;
                  bg = AppColors.danger.withAlpha(28);
                }
              }
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: _selected == null
                      ? () {
                          setState(() {
                            _selected = opt;
                            if (isCorrect) _score++;
                          });
                        }
                      : null,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: border, width: 1.4),
                    ),
                    child: Text(
                      opt,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        if (_selected != null)
          ElevatedButton(
            onPressed: () {
              if (_idx < _questions.length - 1) {
                setState(() {
                  _idx++;
                  _selected = null;
                });
              } else {
                setState(() => _finished = true);
              }
            },
            child: Text(_idx < _questions.length - 1 ? 'البيت التالي' : 'عرض النتيجة'),
          ),
      ],
    );
  }

  Widget _buildSummary() {
    final pct = ((_score * 100) / _questions.length).round();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              pct >= 80 ? Icons.verified_rounded : Icons.replay_circle_filled_rounded,
              size: 60,
              color: pct >= 80 ? AppColors.success : AppColors.warning,
            ),
            const SizedBox(height: 12),
            Text(
              'نتيجة اختبار الحفظ: $_score من ${_questions.length} ($pct%)',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('عودة'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => setState(() => _buildQuestions()),
                    child: const Text('إعادة الاختبار'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MemQuestion {
  final Verse verse;
  final List<String> options;
  const _MemQuestion({required this.verse, required this.options});
}
