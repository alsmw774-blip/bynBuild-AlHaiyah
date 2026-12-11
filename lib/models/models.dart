enum QuestionType { mcq, trueFalse, fillBlank }

class Verse {
  final int number;
  final int lessonId;
  final String firstHalf;
  final String secondHalf;

  const Verse({
    required this.number,
    required this.lessonId,
    required this.firstHalf,
    required this.secondHalf,
  });

  String get fullText => '$firstHalf ... $secondHalf';
  String get spokenText => '$firstHalf، $secondHalf';
}

class VocabItem {
  final String word;
  final String meaning;

  const VocabItem({required this.word, required this.meaning});
}

class EvidenceItem {
  final String type; // القرآن الكريم | السنة النبوية
  final String text;
  final String source;

  const EvidenceItem({
    required this.type,
    required this.text,
    required this.source,
  });
}

class ScholarQuote {
  final String scholar;
  final String quote;
  final String source;

  const ScholarQuote({
    required this.scholar,
    required this.quote,
    required this.source,
  });
}

class QuizQuestion {
  final String id;
  final int lessonId;
  final QuestionType type;
  final String prompt;
  final List<String> options; // For mcq & trueFalse
  final String correctAnswer;
  final List<String> acceptedAnswers; // For fillBlank
  final String explanation;

  const QuizQuestion({
    required this.id,
    required this.lessonId,
    required this.type,
    required this.prompt,
    this.options = const [],
    required this.correctAnswer,
    this.acceptedAnswers = const [],
    required this.explanation,
  });
}

class Lesson {
  final int id;
  final String title;
  final String subtitle;
  final List<Verse> verses;
  final List<VocabItem> vocabulary;
  final String detailedExplanation;
  final List<String> creedalIssues;
  final List<EvidenceItem> evidences;
  final List<ScholarQuote> scholarQuotes;
  final List<String> examples;
  final List<String> benefits;
  final String summary;
  final List<QuizQuestion> questionPool;

  const Lesson({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.verses,
    required this.vocabulary,
    required this.detailedExplanation,
    required this.creedalIssues,
    required this.evidences,
    required this.scholarQuotes,
    required this.examples,
    required this.benefits,
    required this.summary,
    required this.questionPool,
  });
}

String normalizeArabic(String input) {
  String s = input.trim();
  // Remove Arabic diacritics (tashkeel) and tatweel
  s = s.replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '');
  // Normalize alef forms
  s = s.replaceAll(RegExp(r'[أإآٱ]'), 'ا');
  // Normalize teh marbuta and alef maksura
  s = s.replaceAll('ة', 'ه');
  s = s.replaceAll('ى', 'ي');
  // Remove punctuation
  s = s.replaceAll(RegExp(r"""[،,.؟?!:؛"'()\[\]]"""), '');
  // Collapse whitespace
  s = s.replaceAll(RegExp(r'\s+'), ' ').trim();
  return s;
}
