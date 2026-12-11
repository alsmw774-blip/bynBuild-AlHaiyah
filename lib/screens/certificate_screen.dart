import 'package:flutter/material.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import '../widgets/islamic_pattern.dart';

class CertificateScreen extends StatefulWidget {
  final ProgressService progress;

  const CertificateScreen({super.key, required this.progress});

  @override
  State<CertificateScreen> createState() => _CertificateScreenState();
}

class _CertificateScreenState extends State<CertificateScreen> {
  late TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.progress.studentName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String _gradeLabel(int score) {
    if (score >= 95) return 'امتياز مع مرتبة الشرف';
    if (score >= 90) return 'ممتاز';
    if (score >= 85) return 'جيد جداً مرتفع';
    return 'جيد جداً';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.progress,
      builder: (context, _) {
        final name = widget.progress.studentName.isEmpty
            ? 'طالب العلم الكريم'
            : widget.progress.studentName;
        final score = widget.progress.finalExamBestScore;
        final date = widget.progress.certificateDate.isEmpty
            ? '${DateTime.now().year}/${DateTime.now().month.toString().padLeft(2, '0')}/${DateTime.now().day.toString().padLeft(2, '0')}'
            : widget.progress.certificateDate;

        return Scaffold(
          appBar: AppBar(title: const Text('شهادة إتمام المنظومة')),
          body: IslamicPatternBackground(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _nameController,
                                decoration: const InputDecoration(
                                  labelText: 'اكتب اسمك ليظهر على الشهادة',
                                  prefixIcon: Icon(Icons.person_rounded),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            ElevatedButton(
                              onPressed: () {
                                widget.progress
                                    .setStudentName(_nameController.text);
                                FocusScope.of(context).unfocus();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('تم حفظ الاسم على الشهادة'),
                                  ),
                                );
                              },
                              child: const Text('حفظ'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: AppColors.gold, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryDark.withAlpha(70),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 28,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.ivory,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.gold, width: 1.8),
                        ),
                        child: Column(
                          children: [
                            const AcademyEmblem(size: 72),
                            const SizedBox(height: 12),
                            const Text(
                              'أكاديمية الحائية',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.goldSoft,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: AppColors.gold),
                              ),
                              child: const Text(
                                'شهادة إتمام وإتقان',
                                style: TextStyle(
                                  color: AppColors.primaryDark,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              'تشهد أكاديمية الحائية بأن طالب العلم:',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              name,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.primaryDark,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              'قد أتمّ دراسة وشرح جميع دروس منظومة الحائية في العقيدة للإمام أبي بكر ابن أبي داود السجستاني رحمه الله، واجتاز جميع الاختبارات المرحلية والاختبار النهائي الشامل بنجاح.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 15,
                                height: 1.85,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withAlpha(14),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppColors.gold.withAlpha(130),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  _certMeta('الدرجة النهائية', '$score%'),
                                  _certMeta('التقدير', _gradeLabel(score)),
                                  _certMeta('التاريخ', date),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              '«إِذَا مَا اعْتَقَدْتَ الدَّهْرَ يَا صَاحِ هَذِهِ ... فَأَنْتَ عَلَى خَيْرٍ تَبِيتُ وَتُصْبِحُ»',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 13.5,
                              ),
                            ),
                          ],
                        ),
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

  Widget _certMeta(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.bold,
            color: AppColors.primaryDark,
          ),
        ),
      ],
    );
  }
}
