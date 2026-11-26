
import 'dart:convert';

import 'local_llm_service.dart';

class QuoteCandidate {
  final String text;
  final String category;
  final int score;
  final String reason;

  // Additional conversation-analysis information.
  final String? question;
  final String? answerSummary;
  final String? lifeLesson;

  const QuoteCandidate({
    required this.text,
    required this.category,
    required this.score,
    required this.reason,
    this.question,
    this.answerSummary,
    this.lifeLesson,
  });
}

class QuoteDiscoveryResult {
  final QuoteCandidate? quote;
  final int nextChunkIndex;
  final int totalChunks;

  const QuoteDiscoveryResult({
    required this.quote,
    required this.nextChunkIndex,
    required this.totalChunks,
  });

  bool get hasMore => nextChunkIndex < totalChunks;
}

class AiQuoteDiscovery {
  final LocalLlmService llm;

  AiQuoteDiscovery(this.llm);

  // Larger chunks reduce the number of model requests.
  // Leave context room for the instructions and the model's response,
  // including on GGUF models with shorter context windows.
  static const int _maxChunkCharacters = 2000;

  // Focus on quality instead of generating too many candidates.
  static const int _maxQuotesPerChunk = 1;

  static const List<String> _categories = [
    'Life Lesson',
    'Actionable Advice',
    'Inspiring',
    'Emotional',
    'Insightful',
    'Thought-provoking',
    'Motivational',
    'Educational',
    'Personal',
    'Perspective',
  ];

  Future<QuoteDiscoveryResult> discoverNext(
    String transcript, {
    int startChunkIndex = 0,
    void Function(int completed, int total)? onProgress,
    bool Function()? isCancelled,
  }) async {
    if (!llm.isLoaded) {
      throw StateError('Please load the AI model first.');
    }

    final cleanTranscript = transcript.trim();

    if (cleanTranscript.isEmpty) {
      throw ArgumentError('Please enter a podcast transcript.');
    }

    final chunks = _splitIntoChunks(cleanTranscript);
    final firstChunk = startChunkIndex.clamp(0, chunks.length).toInt();
    onProgress?.call(firstChunk, chunks.length);

    for (var i = firstChunk; i < chunks.length; i++) {
      if (isCancelled?.call() ?? false) {
        return QuoteDiscoveryResult(
          quote: null,
          nextChunkIndex: i,
          totalChunks: chunks.length,
        );
      }
      final chunk = chunks[i];

      final prompt = '''
Analyse this section of a podcast conversation.

Your job is to understand the conversation, especially the
questions asked and the information provided in the answers.

TRANSCRIPT SECTION:
<transcript>
$chunk
</transcript>

ANALYSIS INSTRUCTIONS:

1. Identify important questions asked in this section.
2. Understand the answers and explanations that follow those questions.
3. Extract useful information from the answers.
4. Look for practical life lessons, valuable advice, personal
   experiences, mindset changes and meaningful perspectives.
5. Also identify powerful statements that are valuable even
   when they are not part of a question-and-answer exchange.
6. Ignore introductions, small talk, repetition and filler.
7. Select up to $_maxQuotesPerChunk of the most valuable insights.
8. Prefer insights that are useful, meaningful and memorable.
9. Do not invent information or attribute an answer to the wrong speaker.
10. Keep the original quote EXACTLY as spoken in the transcript.
11. The quote must be a consecutive passage from the transcript.
12. Do not rewrite or improve the original quote.
13. A life lesson or answer summary may be written in your own
    words, but it must accurately reflect the transcript.
14. If no important question exists, use an empty question.
15. Do not invent a question just to fill the field.
16. Return concise explanations.

CATEGORIES:
${_categories.join(', ')}

Return ONLY valid JSON in this structure:

{
  "quotes": [
    {
      "text": "Exact original words from the transcript",
      "category": "Life Lesson",
      "score": 95,
      "reason": "Why this information is valuable",
      "question": "The question that led to this answer, if identifiable",
      "answerSummary": "The useful information contained in the answer",
      "lifeLesson": "The practical lesson people can learn"
    }
  ]
}

If there are no meaningful insights, return:
{"quotes":[]}
''';

      final response = await llm.generate(
        systemPrompt:
            'You are VoxoBite, an expert podcast conversation '
            'analyst. Understand questions, answers and the useful '
            'knowledge contained in conversations. Discover valuable '
            'life lessons and insights. Never invent quotations. '
            'Every quote must be copied exactly from the transcript. '
            'Always return valid JSON.',
        userPrompt: prompt,
        maxTokens: 220,
      );

      onProgress?.call(i + 1, chunks.length);
      if (isCancelled?.call() ?? false) {
        return QuoteDiscoveryResult(
          quote: null,
          nextChunkIndex: i + 1,
          totalChunks: chunks.length,
        );
      }

      final extracted = _parseResponse(response, chunk);
      if (extracted.isNotEmpty) {
        return QuoteDiscoveryResult(
          quote: extracted.first,
          nextChunkIndex: i + 1,
          totalChunks: chunks.length,
        );
      }
    }

    return QuoteDiscoveryResult(
      quote: null,
      nextChunkIndex: chunks.length,
      totalChunks: chunks.length,
    );
  }

  List<String> _splitIntoChunks(String transcript) {
    final sentences = RegExp(
      r'[^.!?\n]+[.!?\n]*',
    ).allMatches(transcript)
        .map((m) => m.group(0)!)
        .where((s) => s.trim().isNotEmpty)
        .toList();

    final chunks = <String>[];
    final buffer = StringBuffer();
    var currentLength = 0;

    void addChunk() {
      final value = buffer.toString().trim();

      if (value.isNotEmpty) {
        chunks.add(value);
      }

      buffer.clear();
      currentLength = 0;
    }

    for (final sentence in sentences) {
      final trimmed = sentence.trim();

      // Handle unusually long sentences or transcripts without
      // useful punctuation.
      if (trimmed.length > _maxChunkCharacters) {
        if (currentLength > 0) {
          addChunk();
        }

        final words = trimmed.split(RegExp(r'\s+'));
        var part = StringBuffer();
        var partLength = 0;

        for (final word in words) {
          if (partLength + word.length + 1 >
                  _maxChunkCharacters &&
              partLength > 0) {
            chunks.add(part.toString().trim());
            part.clear();
            partLength = 0;
          }

          if (partLength > 0) {
            part.write(' ');
            partLength++;
          }

          part.write(word);
          partLength += word.length;
        }

        if (partLength > 0) {
          chunks.add(part.toString().trim());
        }

        continue;
      }

      if (currentLength + trimmed.length > _maxChunkCharacters &&
          currentLength > 0) {
        addChunk();
      }

      buffer.write(trimmed);
      buffer.write(' ');
      currentLength += trimmed.length + 1;
    }

    if (currentLength > 0) {
      addChunk();
    }

    return chunks;
  }

  List<QuoteCandidate> _parseResponse(
    String response,
    String sourceTranscript,
  ) {
    try {
      var jsonText = response.trim();

      jsonText = jsonText
          .replaceAll(
            RegExp(r'^```(?:json)?\s*', caseSensitive: false),
            '',
          )
          .replaceAll(RegExp(r'\s*```$'), '')
          .trim();

      final start = jsonText.indexOf('{');
      final end = jsonText.lastIndexOf('}');

      if (start < 0 || end <= start) {
        return [];
      }

      jsonText = jsonText.substring(start, end + 1);

      final decoded = jsonDecode(jsonText);

      if (decoded is! Map<String, dynamic>) {
        return [];
      }

      final rawQuotes = decoded['quotes'];

      if (rawQuotes is! List) {
        return [];
      }

      final results = <QuoteCandidate>[];

      for (final item in rawQuotes) {
        if (item is! Map) continue;

        final proposedText =
            item['text']?.toString().trim() ?? '';

        if (proposedText.isEmpty) continue;

        final verifiedText = _findExactSourceQuote(
          sourceTranscript,
          proposedText,
        );

        if (verifiedText == null) continue;

        final scoreValue = item['score'];

        final score = scoreValue is num
            ? scoreValue.round().clamp(0, 100)
            : 50;

        final category = _normaliseCategory(
          item['category']?.toString().trim() ?? '',
        );

        results.add(
          QuoteCandidate(
            text: verifiedText,
            category: category,
            score: score,
            reason: item['reason']?.toString().trim() ??
                'A valuable podcast insight.',
            question: _optionalText(item['question']),
            answerSummary: _optionalText(item['answerSummary']),
            lifeLesson: _optionalText(item['lifeLesson']),
          ),
        );
      }

      return results;
    } catch (_) {
      return [];
    }
  }

  String? _optionalText(dynamic value) {
    if (value == null) return null;

    final text = value.toString().trim();

    return text.isEmpty ? null : text;
  }

  String? _findExactSourceQuote(
    String transcript,
    String proposedQuote,
  ) {
    final sourceWords = _extractWords(transcript);
    final proposedWords = _extractWords(proposedQuote);

    if (proposedWords.length < 5 ||
        proposedWords.length > 60) {
      return null;
    }

    if (proposedWords.length > sourceWords.length) {
      return null;
    }

    for (
      var i = 0;
      i <= sourceWords.length - proposedWords.length;
      i++
    ) {
      var matches = true;

      for (var j = 0; j < proposedWords.length; j++) {
        if (sourceWords[i + j].value !=
            proposedWords[j].value) {
          matches = false;
          break;
        }
      }

      if (matches) {
        final start = sourceWords[i].start;
        final end =
            sourceWords[i + proposedWords.length - 1].end;

        return transcript.substring(start, end).trim();
      }
    }

    return null;
  }

  List<_WordToken> _extractWords(String text) {
    final matches = RegExp(
      r"[A-Za-z0-9_]+(?:['’][A-Za-z0-9_]+)*",
    ).allMatches(text);

    return matches.map((match) {
      return _WordToken(
        value: match.group(0)!.toLowerCase(),
        start: match.start,
        end: match.end,
      );
    }).toList();
  }

  String _normaliseCategory(String category) {
    for (final allowed in _categories) {
      if (allowed.toLowerCase() == category.toLowerCase()) {
        return allowed;
      }
    }

    return 'Insightful';
  }

}

class _WordToken {
  final String value;
  final int start;
  final int end;

  const _WordToken({
    required this.value,
    required this.start,
    required this.end,
  });
}
