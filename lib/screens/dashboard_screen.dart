import 'package:flutter/material.dart';
import '../data/academy_data.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import '../widgets/islamic_pattern.dart';
import 'certificate_screen.dart';

class DashboardScreen extends StatelessWidget {
  final ProgressService progress;

  const DashboardScreen({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: progress,
      builder: (context, _) {
        final lastLesson = AcademyData.getLessonById(progress.safeLastLessonId);

        final stats = [
          _StatTile('إجمالي الدروس', '${ProgressService.totalLessons}',
              Icons.menu_book_rounded, AppColors.primary),
          _StatTile('الدروس المكتملة', '${progress.completedLessonsCount}',
              Icons.check_circle_rounded, AppColors.success),
          _StatTile('الدروس المقفلة', '${progress.lockedLessonsCount}',
              Icons.lock_rounded, AppColors.textMuted),
          _StatTile('الاختبارات المجتازة', '${progress.passedQuizzesCount}',
              Icons.quiz_rounded, AppColors.primaryLight),
          _StatTile('أعلى درجة', '${progress.highestScore}%',
              Icons.emoji_events_rounded, AppColors.gold),
          _StatTile('نسبة التقدم', '${progress.completionPercentage}%',
              Icons.trending_up_rounded, AppColors.warning),
        ];

        return Scaffold(
          appBar: AppBar(title: const Text('لوحة تحكم الطالب')),
          body: IslamicPatternBackground(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isTablet = constraints.maxWidth >= 700;
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 880),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                      children: [
                        Card(
                          color: AppColors.primary,
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'آخر درس وصلت إليه',
                                  style: TextStyle(
                                    color: AppColors.goldLight,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'الدرس ${lastLesson.id}: ${lastLesson.title}',
                                  style: const TextStyle(
                                    color: AppColors.ivory,
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: LinearProgressIndicator(
                                    value: progress.completionRatio,
                                    minHeight: 10,
                                    backgroundColor: Colors.white.withAlpha(45),
                                    valueColor: const AlwaysStoppedAnimation<Color>(
                                      AppColors.gold,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'الأبيات المحفوظة: ${progress.memorizedVerses.length} من ${AcademyData.allVerses.length} بيتاً',
                                  style: const TextStyle(
                                    color: AppColors.goldLight,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: stats.length,
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: isTablet ? 3 : 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: isTablet ? 1.55 : 1.4,
                          ),
                          itemBuilder: (context, index) {
                            final st = stats[index];
                            return Card(
                              margin: EdgeInsets.zero,
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(st.icon, color: st.color, size: 28),
                                    const SizedBox(height: 8),
                                    Text(
                                      st.value,
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primaryDark,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      st.label,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 18),
                        if (progress.finalExamPassed) ...[
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.gold,
                              foregroundColor: AppColors.primaryDark,
                            ),
                            onPressed: () {
                              Navigator.of(context).push(
                                smoothRoute(CertificateScreen(progress: progress)),
                              );
                            },
                            icon: const Icon(Icons.workspace_premium_rounded),
                            label: const Text('عرض شهادة إتمام المنظومة'),
                          ),
                          const SizedBox(height: 18),
                        ],
                        const Text(
                          'سجل درجات الدروس',
                          style: TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ...AcademyData.lessons.map((l) {
                          final unlocked = progress.isLessonUnlocked(l.id);
                          final completed = progress.isLessonCompleted(l.id);
                          final score = progress.getBestScoreForLesson(l.id);
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: completed
                                    ? AppColors.success
                                    : (unlocked
                                        ? AppColors.primary
                                        : Colors.grey.shade400),
                                child: Icon(
                                  completed
                                      ? Icons.check_rounded
                                      : (unlocked
                                          ? Icons.play_arrow_rounded
                                          : Icons.lock_rounded),
                                  color: Colors.white,
                                ),
                              ),
                              title: Text(
                                'الدرس ${l.id}: ${l.title}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              subtitle: Text(
                                completed
                                    ? 'مكتمل بنجاح'
                                    : (unlocked ? 'مفتوح ولم يُجتز بعد' : 'مقفل'),
                              ),
                              trailing: Text(
                                score > 0 ? '$score%' : '--',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: score >= 80
                                      ? AppColors.success
                                      : AppColors.textMuted,
                                ),
                              ),
                            ),
                          );
                        }),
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
}

class _StatTile {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _StatTile(this.label, this.value, this.icon, this.color);
}
