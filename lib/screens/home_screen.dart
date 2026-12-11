import 'package:flutter/material.dart';
import '../data/academy_data.dart';
import '../models/models.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import '../widgets/islamic_pattern.dart';
import 'certificate_screen.dart';
import 'dashboard_screen.dart';
import 'lesson_detail_screen.dart';
import 'library_screen.dart';
import 'memorization_screen.dart';
import 'quiz_screen.dart';

class HomeScreen extends StatelessWidget {
  final ProgressService progress;

  const HomeScreen({super.key, required this.progress});

  void _openLesson(BuildContext context, Lesson lesson) {
    if (!progress.isLessonUnlocked(lesson.id)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'هذا الدرس مقفل 🔒 يجب اجتياز اختبار الدرس ${lesson.id - 1} بنسبة 80% على الأقل لفتحه.',
          ),
          backgroundColor: AppColors.primaryDark,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    progress.setLastLesson(lesson.id);
    Navigator.of(context).push(
      smoothRoute(LessonDetailScreen(lesson: lesson, progress: progress)),
    );
  }

  void _openFinalExam(BuildContext context) {
    if (!progress.isFinalExamUnlocked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'الاختبار النهائي مقفل 🔒 أكمل جميع الدروس الثمانية واجتز اختباراتها أولاً.',
          ),
          backgroundColor: AppColors.primaryDark,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    Navigator.of(context).push(
      smoothRoute(QuizScreen.finalExam(progress: progress)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: progress,
      builder: (context, _) {
        final activeLesson = AcademyData.getLessonById(progress.nextActiveLessonId);
        final lastLesson = AcademyData.getLessonById(progress.safeLastLessonId);

        return Scaffold(
          appBar: AppBar(
            title: const Text('أكاديمية الحائية'),
            actions: [
              IconButton(
                tooltip: 'لوحة التحكم',
                icon: const Icon(Icons.dashboard_rounded),
                onPressed: () {
                  Navigator.of(context).push(
                    smoothRoute(DashboardScreen(progress: progress)),
                  );
                },
              ),
            ],
          ),
          body: IslamicPatternBackground(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isTablet = constraints.maxWidth >= 700;
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 900),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                      children: [
                        _buildHeroBanner(context, activeLesson, lastLesson),
                        const SizedBox(height: 16),
                        _buildProgressCard(context),
                        const SizedBox(height: 16),
                        _buildQuickSections(context, isTablet),
                        const SizedBox(height: 24),
                        _buildRoadmapHeader(),
                        const SizedBox(height: 12),
                        ...AcademyData.lessons.map(
                          (lesson) => _buildLessonNode(context, lesson),
                        ),
                        const SizedBox(height: 8),
                        _buildFinalExamNode(context),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeroBanner(
    BuildContext context,
    Lesson activeLesson,
    Lesson lastLesson,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.gold, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withAlpha(55),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          const Row(
            children: [
              AcademyEmblem(size: 62),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'أكاديمية الحائية',
                      style: TextStyle(
                        color: AppColors.goldLight,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'شرح وحفظ واختبار منظومة الإمام أبي بكر ابن أبي داود في العقيدة',
                      style: TextStyle(
                        color: AppColors.ivory,
                        fontSize: 13.5,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gold,
                    foregroundColor: AppColors.primaryDark,
                  ),
                  onPressed: () => _openLesson(context, activeLesson),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('ابدأ التعلم'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.ivory,
                    side: const BorderSide(color: AppColors.goldLight, width: 1.3),
                  ),
                  onPressed: () => _openLesson(context, lastLesson),
                  icon: const Icon(Icons.history_rounded),
                  label: const Text('متابعة من حيث توقفت'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard(BuildContext context) {
    final pct = progress.completionPercentage;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.verified_rounded, color: AppColors.primary),
                    SizedBox(width: 8),
                    Text(
                      'نسبة الإنجاز العام',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.goldSoft,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.gold),
                  ),
                  child: Text(
                    '$pct%',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress.completionRatio,
                minHeight: 10,
                backgroundColor: AppColors.surfaceAlt,
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.gold),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'الدروس المكتملة: ${progress.completedLessonsCount} من ${ProgressService.totalLessons}',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                ),
                Text(
                  'المحفوظ: ${progress.memorizedVerses.length} / ${AcademyData.allVerses.length} بيت',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickSections(BuildContext context, bool isTablet) {
    final items = [
      _QuickCardData(
        title: 'المراجعة والحفظ',
        subtitle: 'حفظ بيتاً بيتاً، صوت واختبار',
        icon: Icons.record_voice_over_rounded,
        onTap: () => Navigator.of(context).push(
          smoothRoute(MemorizationScreen(progress: progress)),
        ),
      ),
      _QuickCardData(
        title: 'مكتبة الأبيات',
        subtitle: '٣٣ بيتاً بالتشكيل والبحث',
        icon: Icons.menu_book_rounded,
        onTap: () => Navigator.of(context).push(
          smoothRoute(const LibraryScreen()),
        ),
      ),
      _QuickCardData(
        title: 'الاختبار النهائي',
        subtitle: progress.isFinalExamUnlocked
            ? '٥٠ سؤالاً شاملاً + الشهادة'
            : 'يُفتح بعد إكمال الدروس',
        icon: progress.isFinalExamUnlocked
            ? Icons.workspace_premium_rounded
            : Icons.lock_outline_rounded,
        onTap: () => _openFinalExam(context),
      ),
      _QuickCardData(
        title: 'لوحة التحكم',
        subtitle: 'الإحصائيات والدرجات والشهادة',
        icon: Icons.analytics_rounded,
        onTap: () => Navigator.of(context).push(
          smoothRoute(DashboardScreen(progress: progress)),
        ),
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isTablet ? 4 : 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: isTablet ? 1.25 : 1.32,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        return InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: item.onTap,
          child: Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(20),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(item.icon, color: AppColors.primary, size: 26),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    item.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14.5,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.subtitle,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRoadmapHeader() {
    return const Row(
      children: [
        Icon(Icons.map_rounded, color: AppColors.primary),
        SizedBox(width: 8),
        Text(
          'خريطة الدروس والمراحل',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildLessonNode(BuildContext context, Lesson lesson) {
    final unlocked = progress.isLessonUnlocked(lesson.id);
    final completed = progress.isLessonCompleted(lesson.id);
    final bestScore = progress.getBestScoreForLesson(lesson.id);

    final Color badgeBg = completed
        ? AppColors.success
        : (unlocked ? AppColors.primary : Colors.grey.shade400);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: unlocked ? AppColors.cardBg : AppColors.surfaceAlt.withAlpha(180),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openLesson(context, lesson),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: badgeBg,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: unlocked ? AppColors.gold : Colors.grey.shade500,
                    width: 1.5,
                  ),
                ),
                child: Center(
                  child: completed
                      ? const Icon(Icons.check_rounded, color: Colors.white)
                      : unlocked
                          ? Text(
                              '${lesson.id}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            )
                          : const Icon(Icons.lock_rounded, color: Colors.white, size: 22),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'الدرس ${lesson.id}: ${lesson.title}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: unlocked ? AppColors.textDark : AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      lesson.subtitle,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        _statusChip(
                          completed
                              ? 'مكتمل ✓'
                              : (unlocked ? 'متاح للتعلم' : 'مقفل 🔒'),
                          completed
                              ? AppColors.success
                              : (unlocked ? AppColors.primary : AppColors.textMuted),
                        ),
                        if (bestScore > 0)
                          _statusChip('أعلى درجة: $bestScore%', AppColors.gold),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(
                unlocked ? Icons.arrow_forward_ios_rounded : Icons.lock_outline_rounded,
                size: 18,
                color: unlocked ? AppColors.primary : Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFinalExamNode(BuildContext context) {
    final unlocked = progress.isFinalExamUnlocked;
    final passed = progress.finalExamPassed;

    return Card(
      color: unlocked ? AppColors.primary : AppColors.surfaceAlt,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: unlocked ? AppColors.gold : Colors.grey.shade400,
                  child: Icon(
                    passed
                        ? Icons.workspace_premium_rounded
                        : (unlocked ? Icons.quiz_rounded : Icons.lock_rounded),
                    color: unlocked ? AppColors.primaryDark : Colors.white,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'الاختبار النهائي الشامل (٥٠ سؤالاً)',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15.5,
                          color: unlocked ? AppColors.goldLight : AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        passed
                            ? 'اجتزت الاختبار بنجاح! أعلى درجة: ${progress.finalExamBestScore}%'
                            : (unlocked
                                ? 'مفتوح الآن — درجة النجاح 80% للحصول على الشهادة'
                                : 'يُفتح تلقائياً بعد اجتياز جميع الدروس الثمانية بنسبة 80%'),
                        style: TextStyle(
                          fontSize: 12.5,
                          color: unlocked ? AppColors.ivory : AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: unlocked ? AppColors.gold : Colors.grey.shade400,
                      foregroundColor: AppColors.primaryDark,
                    ),
                    onPressed: () => _openFinalExam(context),
                    icon: Icon(unlocked ? Icons.edit_note_rounded : Icons.lock_rounded),
                    label: Text(passed ? 'إعادة الاختبار النهائي' : 'بدء الاختبار النهائي'),
                  ),
                ),
                if (passed) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.goldLight,
                        side: const BorderSide(color: AppColors.goldLight),
                      ),
                      onPressed: () {
                        Navigator.of(context).push(
                          smoothRoute(CertificateScreen(progress: progress)),
                        );
                      },
                      icon: const Icon(Icons.card_membership_rounded),
                      label: const Text('عرض الشهادة'),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(24),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withAlpha(90)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.bold,
          color: color == AppColors.gold ? AppColors.primaryDark : color,
        ),
      ),
    );
  }
}

class _QuickCardData {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _QuickCardData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });
}
