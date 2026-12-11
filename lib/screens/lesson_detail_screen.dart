import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/progress_service.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';
import '../widgets/islamic_pattern.dart';
import 'quiz_screen.dart';

class LessonDetailScreen extends StatefulWidget {
  final Lesson lesson;
  final ProgressService progress;

  const LessonDetailScreen({
    super.key,
    required this.lesson,
    required this.progress,
  });

  @override
  State<LessonDetailScreen> createState() => _LessonDetailScreenState();
}

class _LessonDetailScreenState extends State<LessonDetailScreen> {
  final TtsService _tts = TtsService();
  int? _playingVerseNumber;

  @override
  void initState() {
    super.initState();
    _tts.init(
      onComplete: () {
        if (mounted) setState(() => _playingVerseNumber = null);
      },
      onError: () {
        if (mounted) setState(() => _playingVerseNumber = null);
      },
    );
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  Future<void> _speakVerse(Verse verse) async {
    if (_playingVerseNumber == verse.number) {
      await _tts.stop();
      setState(() => _playingVerseNumber = null);
      return;
    }
    setState(() => _playingVerseNumber = verse.number);
    final ok = await _tts.speak(verse.spokenText);
    if (!ok && mounted) {
      setState(() => _playingVerseNumber = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذر تشغيل الصوت على هذا الجهاز، تأكد من تفعيل محرك النطق العربي.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final lesson = widget.lesson;

    // Extra programmatic safety check
    if (!widget.progress.isLessonUnlocked(lesson.id)) {
      return Scaffold(
        appBar: AppBar(title: const Text('درس مقفل')),
        body: const Center(
          child: Text('لا يمكن فتح هذا الدرس قبل اجتياز اختبار الدرس السابق بنسبة 80%.'),
        ),
      );
    }

    return AnimatedBuilder(
      animation: widget.progress,
      builder: (context, _) {
        final completed = widget.progress.isLessonCompleted(lesson.id);
        final bestScore = widget.progress.getBestScoreForLesson(lesson.id);

        return Scaffold(
          appBar: AppBar(
            title: Text('الدرس ${lesson.id}'),
            actions: [
              if (completed)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Icon(Icons.verified_rounded, color: AppColors.goldLight),
                ),
            ],
          ),
          body: IslamicPatternBackground(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 860),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                  children: [
                    // 1. عنوان الدرس
                    _buildHeaderCard(lesson, completed, bestScore),
                    const SizedBox(height: 16),

                    // 2. الأبيات الخاصة بالدرس بالتشكيل
                    _buildSectionCard(
                      icon: Icons.auto_stories_rounded,
                      title: 'أبيات الدرس بالتشكيل',
                      child: Column(
                        children: lesson.verses.map((v) => _buildVerseBox(v)).toList(),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 3. شرح الكلمات والمفردات
                    _buildSectionCard(
                      icon: Icons.translate_rounded,
                      title: 'شرح الكلمات والمفردات',
                      child: Column(
                        children: lesson.vocabulary.map((item) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.goldSoft,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: AppColors.gold),
                                  ),
                                  child: Text(
                                    item.word,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primaryDark,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    item.meaning,
                                    style: const TextStyle(height: 1.65, fontSize: 14),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 4. الشرح العلمي المفصل
                    _buildSectionCard(
                      icon: Icons.menu_book_rounded,
                      title: 'الشرح العلمي المفصل للأبيات',
                      child: Text(
                        lesson.detailedExplanation,
                        style: const TextStyle(fontSize: 15, height: 1.85),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 5. المسائل العقدية الواردة
                    _buildSectionCard(
                      icon: Icons.account_balance_rounded,
                      title: 'المسائل العقدية الواردة في الدرس',
                      child: _buildBulletList(lesson.creedalIssues, AppColors.primary),
                    ),
                    const SizedBox(height: 14),

                    // 6. الأدلة من القرآن والسنة
                    _buildSectionCard(
                      icon: Icons.library_books_rounded,
                      title: 'الأدلة من القرآن الكريم والسنة النبوية',
                      child: Column(
                        children: lesson.evidences.map((ev) {
                          final isQuran = ev.type == 'القرآن الكريم';
                          return Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: isQuran
                                  ? AppColors.primary.withAlpha(14)
                                  : AppColors.goldSoft.withAlpha(160),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isQuran
                                    ? AppColors.primary.withAlpha(65)
                                    : AppColors.gold,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ev.type,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12.5,
                                    color: isQuran
                                        ? AppColors.primary
                                        : AppColors.primaryDark,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  ev.text,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    height: 1.8,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'المصدر: ${ev.source}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 7. أقوال العلماء مع التوثيق
                    _buildSectionCard(
                      icon: Icons.format_quote_rounded,
                      title: 'أقوال العلماء الموثقة',
                      child: Column(
                        children: lesson.scholarQuotes.map((sq) {
                          return Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.ivory,
                              borderRadius: BorderRadius.circular(12),
                              border: const Border(
                                right: BorderSide(color: AppColors.gold, width: 4),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  sq.scholar,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '«${sq.quote}»',
                                  style: const TextStyle(fontSize: 14.5, height: 1.75),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'المصدر: ${sq.source}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 8. أمثلة توضيحية
                    _buildSectionCard(
                      icon: Icons.lightbulb_outline_rounded,
                      title: 'أمثلة توضيحية',
                      child: _buildBulletList(lesson.examples, AppColors.warning),
                    ),
                    const SizedBox(height: 14),

                    // 9. أهم الفوائد المستنبطة
                    _buildSectionCard(
                      icon: Icons.stars_rounded,
                      title: 'أهم الفوائد المستنبطة',
                      child: _buildBulletList(lesson.benefits, AppColors.success),
                    ),
                    const SizedBox(height: 14),

                    // 10. ملخص الدرس
                    _buildSectionCard(
                      icon: Icons.summarize_rounded,
                      title: 'ملخص الدرس',
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withAlpha(14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          lesson.summary,
                          style: const TextStyle(
                            fontSize: 14.5,
                            height: 1.8,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),

                    // زر الاختبار الإلزامي
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.primary, AppColors.primaryLight],
                        ),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.gold, width: 1.5),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'اختبار الدرس الإلزامي',
                            style: TextStyle(
                              color: AppColors.goldLight,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            '١٠ أسئلة متنوعة • ١٠٠ درجة • درجة النجاح 80% لفتح الدرس التالي',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.ivory, fontSize: 13),
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.gold,
                                foregroundColor: AppColors.primaryDark,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                              onPressed: () {
                                _tts.stop();
                                Navigator.of(context).push(
                                  smoothRoute(
                                    QuizScreen.lesson(
                                      lesson: lesson,
                                      progress: widget.progress,
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.quiz_rounded),
                              label: Text(
                                completed ? 'إعادة اختبار الدرس' : 'ابدأ اختبار الدرس الآن',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeaderCard(Lesson lesson, bool completed, int bestScore) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.gold, width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.gold,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'الدرس ${lesson.id}',
                  style: const TextStyle(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (bestScore > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(35),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'أعلى درجة: $bestScore%',
                    style: const TextStyle(color: AppColors.ivory, fontSize: 12.5),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            lesson.title,
            style: const TextStyle(
              color: AppColors.ivory,
              fontSize: 19,
              fontWeight: FontWeight.bold,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            lesson.subtitle,
            style: const TextStyle(color: AppColors.goldLight, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildVerseBox(Verse verse) {
    final isPlaying = _playingVerseNumber == verse.number;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.ivory,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isPlaying ? AppColors.primary : AppColors.gold,
          width: isPlaying ? 1.8 : 1.1,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CircleAvatar(
                radius: 13,
                backgroundColor: AppColors.primary,
                child: Text(
                  '${verse.number}',
                  style: const TextStyle(color: AppColors.goldLight, fontSize: 12),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: isPlaying ? 'إيقاف' : 'استماع للبيت',
                icon: Icon(
                  isPlaying ? Icons.stop_circle_rounded : Icons.volume_up_rounded,
                  color: AppColors.primary,
                ),
                onPressed: () => _speakVerse(verse),
              ),
            ],
          ),
          Text(
            verse.firstHalf,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryDark,
              height: 1.8,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            verse.secondHalf,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
              height: 1.8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required IconData icon,
    required String title,
    required Widget child,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.primary, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 20, color: AppColors.goldLight),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildBulletList(List<String> items, Color bulletColor) {
    return Column(
      children: items.map((text) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 7),
                child: Icon(Icons.circle, size: 8, color: bulletColor),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(fontSize: 14.5, height: 1.75),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
