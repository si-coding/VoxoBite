
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'services/local_llm_service.dart';
import 'services/ai_quote_discovery.dart';
import 'screens/quote_card_preview_page.dart';
import 'screens/youtube_import_page.dart';

const Color forestGreen = Color(0xFF5B37F5);
const Color deepGreen = Color(0xFF251B5E);
const Color warmIvory = Color(0xFFF8F6FF);
const Color softGreen = Color(0xFFECE8FF);
const Color mutedText = Color(0xFF77728A);
const Color biteCoral = Color(0xFFFF6A55);

const String modelPreferenceKey = 'voxobite_model_path';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const VoxobiteApp());
}

class VoxobiteApp extends StatelessWidget {
  const VoxobiteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VoxoBite',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: warmIvory,
        colorScheme: ColorScheme.fromSeed(
          seedColor: forestGreen,
          primary: forestGreen,
          secondary: const Color(0xFFC7BCFF),
          surface: warmIvory,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: warmIvory,
          foregroundColor: deepGreen,
          elevation: 0,
          centerTitle: false,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          hintStyle: const TextStyle(color: mutedText),
          labelStyle: const TextStyle(color: forestGreen),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE6E9E4)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: forestGreen,
              width: 1.5,
            ),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: forestGreen,
            foregroundColor: Colors.white,
            disabledBackgroundColor: Colors.grey.shade300,
            disabledForegroundColor: Colors.grey.shade600,
            minimumSize: const Size(double.infinity, 54),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      home: const DiscoverPage(),
    );
  }
}

// ------------------------------------------------------------
// VOXOBITE LOGO
// ------------------------------------------------------------

class VoxobiteLogo extends StatelessWidget {
  final double size;
  final bool showWordmark;

  const VoxobiteLogo({
    super.key,
    this.size = 52,
    this.showWordmark = true,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: forestGreen,
            borderRadius: BorderRadius.circular(size * 0.28),
            boxShadow: [
              BoxShadow(
                color: forestGreen.withValues(alpha: 0.16),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: CustomPaint(
            painter: VoxobiteMarkPainter(),
            size: Size.square(size),
          ),
        ),
        if (showWordmark) ...[
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              RichText(
                text: TextSpan(
                  style: TextStyle(
                    fontSize: size * 0.43,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
                  ),
                  children: const [
                    TextSpan(
                      text: 'Voxo',
                      style: TextStyle(color: deepGreen),
                    ),
                    TextSpan(
                      text: 'Bite',
                      style: TextStyle(color: biteCoral),
                    ),
                  ],
                ),
              ),
              Text(
                'IDEAS WORTH SHARING',
                style: TextStyle(
                  fontSize: size * 0.15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: mutedText,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

}

class VoxobiteMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide;
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final white = Paint()..color = const Color(0xFFFFF8F2);
    final purple = Paint()..color = forestGreen;
    final micBody = Rect.fromCenter(
      center: Offset(centerX, centerY - scale * 0.07),
      width: scale * 0.25,
      height: scale * 0.38,
    );

    final arch = Path()
      ..moveTo(centerX - scale * 0.215, centerY - scale * 0.015)
      ..cubicTo(
        centerX - scale * 0.215,
        centerY + scale * 0.16,
        centerX - scale * 0.12,
        centerY + scale * 0.225,
        centerX,
        centerY + scale * 0.225,
      )
      ..cubicTo(
        centerX + scale * 0.12,
        centerY + scale * 0.225,
        centerX + scale * 0.215,
        centerY + scale * 0.16,
        centerX + scale * 0.215,
        centerY - scale * 0.015,
      );
    canvas.drawPath(
      arch,
      Paint()
        ..color = const Color(0xFFFFF8F2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = scale * 0.048
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(micBody, Radius.circular(scale * 0.12)),
      white,
    );

    for (final offsetY in [-0.15, -0.085, -0.02]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(centerX - scale * 0.005, centerY + scale * offsetY),
            width: scale * 0.13,
            height: scale * 0.022,
          ),
          Radius.circular(scale * 0.012),
        ),
        purple,
      );
    }

    // The purple circle cuts a clean bite out of the mic's upper-right edge.
    canvas.drawCircle(
      Offset(centerX + scale * 0.125, centerY - scale * 0.245),
      scale * 0.065,
      purple,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(centerX, centerY + scale * 0.29),
          width: scale * 0.048,
          height: scale * 0.145,
        ),
        Radius.circular(scale * 0.024),
      ),
      white,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(centerX, centerY + scale * 0.38),
          width: scale * 0.23,
          height: scale * 0.045,
        ),
        Radius.circular(scale * 0.023),
      ),
      white,
    );
  }

  @override
  bool shouldRepaint(covariant VoxobiteMarkPainter oldDelegate) => false;
}

// ------------------------------------------------------------
// MAIN DISCOVERY PAGE
// ------------------------------------------------------------

class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key});

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController speakerController = TextEditingController();
  final TextEditingController transcriptController =
      TextEditingController();

  final LocalLlmService _llm = LocalLlmService();

  late final AiQuoteDiscovery _discovery;

  bool _modelLoaded = false;
  bool _isLoadingModel = false;
  bool _isAnalysing = false;
  bool _cancelAnalysisRequested = false;
  bool hasAnalysed = false;
  int _analysisChunksCompleted = 0;
  int _analysisChunksTotal = 0;
  int _nextChunkIndex = 0;
  bool _hasMoreQuotes = false;
  String? _activeTranscript;

  String? _modelName;
  String? _modelError;

  List<QuoteCandidate> quotes = [];

  static const String sampleTranscript = '''
Welcome to today's podcast. Today we are talking about life,
personal growth and the lessons that shape who we become.

One of the biggest lessons I have learned is that success is not
about being better than someone else. It is about becoming a
better version of yourself every single day.

People often wait for the perfect moment to start something.
But the truth is, you do not need the perfect conditions.
You need the courage to take the first step.

Failure is not the opposite of success. It is part of success.
Every mistake teaches you something that success alone cannot teach.

I believe that your environment has a huge impact on your future.
Surround yourself with people who challenge you, support you
and encourage you to keep growing.

The most valuable investment you can make is in yourself.
Learn something new, develop your skills and never stop being curious.

At the end of the day, happiness is not about having everything.
It is about appreciating what you have while working towards
what you want to become.

Do not compare your journey with someone else's.
Everyone has a different starting point, different challenges
and a different definition of success.

If you want to make a difference in the world,
start by making a difference in someone's life today.
''';

  @override
  void initState() {
    super.initState();
    _discovery = AiQuoteDiscovery(_llm);
    unawaited(_restoreModel());
  }

  @override
  void dispose() {
    titleController.dispose();
    speakerController.dispose();
    transcriptController.dispose();

    unawaited(_llm.dispose());

    super.dispose();
  }

  // ----------------------------------------------------------
  // RESTORE PREVIOUSLY SELECTED MODEL
  // ----------------------------------------------------------

  Future<void> _restoreModel() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedPath = prefs.getString(modelPreferenceKey);

      if (savedPath == null || !await File(savedPath).exists()) {
        return;
      }

      if (mounted) {
        setState(() {
          _isLoadingModel = true;
          _modelError = null;
        });
      }

      await _llm.loadModel(savedPath);

      if (!mounted) return;

      setState(() {
        _modelLoaded = true;
        _modelName = savedPath.split(Platform.pathSeparator).last;
      });
    } catch (e) {
      debugPrint('Could not restore Voxobite model: $e');

      if (mounted) {
        setState(() {
          _modelLoaded = false;
          _modelError = 'Could not restore the saved model.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingModel = false);
      }
    }
  }

  // ----------------------------------------------------------
  // SELECT AND LOAD LOCAL GGUF MODEL
  // ----------------------------------------------------------

  Future<void> _pickAndLoadModel() async {
    if (_isLoadingModel) return;

    setState(() {
      _isLoadingModel = true;
      _modelError = null;
    });

    try {
      final selected = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['gguf'],
      );

      if (selected == null) return;
      final sourcePath = selected.path;

      if (sourcePath == null) {
        throw Exception('Could not access the selected model file.');
      }

      final sourceFile = File(sourcePath);

      if (!await sourceFile.exists()) {
        throw Exception('The selected model file does not exist.');
      }

      // Copy the model into Voxobite's private app storage.
      final appDirectory = await getApplicationSupportDirectory();

      final modelsDirectory = Directory(
        '${appDirectory.path}${Platform.pathSeparator}models',
      );

      await modelsDirectory.create(recursive: true);

      final target = File(
        '${modelsDirectory.path}${Platform.pathSeparator}${selected.name}',
      );

      if (await target.exists()) {
        await target.delete();
      }

      await sourceFile.copy(target.path);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Model copied. Loading local AI...'),
        ),
      );

      await _llm.loadModel(target.path);

      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(
        modelPreferenceKey,
        target.path,
      );

      if (!mounted) return;

      setState(() {
        _modelLoaded = true;
        _modelName = selected.name;
        _modelError = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Voxobite AI model loaded successfully.'),
        ),
      );
    } catch (e) {
      debugPrint('Model loading failed: $e');

      if (!mounted) return;

      setState(() {
        _modelLoaded = false;
        _modelError = 'Model loading failed. Please check the file.';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Model loading failed: $e'),
          duration: const Duration(seconds: 7),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoadingModel = false);
      }
    }
  }

// ----------------------------------------------------------
// IMPORT TRANSCRIPT FROM YOUTUBE
// ----------------------------------------------------------

Future<void> _openYoutubeImport() async {
  await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => YoutubeImportPage(
        onTranscriptReady: (transcript, video) {
          setState(() {
            if (video != null) {
              titleController.text = video.title;
              speakerController.text = video.channelName;
            }

            transcriptController.text = transcript;
            quotes = [];
            hasAnalysed = false;
            _activeTranscript = null;
            _nextChunkIndex = 0;
            _hasMoreQuotes = false;
          });

          _showMessage(
            'Transcript imported. Ready to discover quotes.',
          );
        },
      ),
    ),
  );
}
  // ----------------------------------------------------------
  // LOAD SAMPLE TRANSCRIPT
  // ----------------------------------------------------------

  void _loadSampleTranscript() {
    setState(() {
      titleController.text = 'Lessons in Life';
      speakerController.text = 'Podcast Guest';
      transcriptController.text = sampleTranscript;

      quotes = [];
      hasAnalysed = false;
      _activeTranscript = null;
      _nextChunkIndex = 0;
      _hasMoreQuotes = false;
    });
  }

  // ----------------------------------------------------------
  // DISCOVER QUOTES USING LOCAL AI
  // ----------------------------------------------------------

  Future<void> analyseTranscript() async {
    final transcript = transcriptController.text.trim();

    if (transcript.isEmpty) {
      _showMessage('Please enter a podcast transcript first.');
      return;
    }

    if (!_llm.isLoaded) {
      _showMessage('Please load a local AI model first.');
      return;
    }

    setState(() {
      _activeTranscript = transcript;
      _nextChunkIndex = 0;
      _hasMoreQuotes = false;
      quotes = [];
      hasAnalysed = false;
    });

    await _discoverNextQuote(startChunkIndex: 0);
  }

  Future<void> _loadNextQuote() async {
    if (_activeTranscript == null || !_hasMoreQuotes) return;
    await _discoverNextQuote(startChunkIndex: _nextChunkIndex);
  }

  Future<void> _discoverNextQuote({required int startChunkIndex}) async {
    if (!_llm.isLoaded) {
      _showMessage('Please load a local AI model first.');
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isAnalysing = true;
      _cancelAnalysisRequested = false;
      if (startChunkIndex == 0) _analysisChunksCompleted = 0;
    });

    try {
      final result = await _discovery.discoverNext(
        _activeTranscript!,
        startChunkIndex: startChunkIndex,
        isCancelled: () => _cancelAnalysisRequested,
        onProgress: (completed, total) {
          if (!mounted) return;
          setState(() {
            _analysisChunksCompleted = completed;
            _analysisChunksTotal = total;
          });
        },
      );

      if (!mounted) return;

      if (_cancelAnalysisRequested) {
        setState(() => _nextChunkIndex = result.nextChunkIndex);
        _showMessage('Scanning stopped. Your found quotes are saved.');
        return;
      }

      setState(() {
        if (result.quote != null) quotes.add(result.quote!);
        _nextChunkIndex = result.nextChunkIndex;
        _analysisChunksTotal = result.totalChunks;
        _hasMoreQuotes = result.hasMore;
        hasAnalysed = true;
      });

      _showMessage(result.quote == null
          ? 'No more meaningful quotes found.'
          : 'Quote found. Tap Next quote when you are ready.');
    } catch (e) {
      debugPrint('AI quote discovery failed: $e');

      if (!mounted) return;

      if (_cancelAnalysisRequested) {
        _showMessage('Scanning stopped. Your found quotes are saved.');
        return;
      }

      _showMessage('AI analysis failed: $e');
    } finally {
      if (mounted) {
        setState(() => _isAnalysing = false);
      }
    }
  }

  Future<void> _cancelAnalysis() async {
    if (!_isAnalysing) return;
    setState(() => _cancelAnalysisRequested = true);
    await _llm.stop();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  // ----------------------------------------------------------
  // PAGE UI
  // ----------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 78,
        title: const VoxobiteLogo(
          size: 48,
          showWordmark: true,
        ),
        actions: [
          IconButton(
            tooltip: 'Load sample transcript',
            onPressed: _loadSampleTranscript,
            icon: const Icon(
              Icons.auto_awesome_outlined,
              color: forestGreen,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcomeSection(),
              const SizedBox(height: 22),
              _buildPodcastDetailsSection(),
              const SizedBox(height: 18),
              _buildTranscriptSection(),
              const SizedBox(height: 18),
              _buildModelSection(),
              const SizedBox(height: 18),
              if (!hasAnalysed) _buildDiscoverButton(),
              if (_isAnalysing) ...[
                const SizedBox(height: 18),
                _buildAnalysisProgress(),
              ],
              if (hasAnalysed) ...[
                const SizedBox(height: 28),
                _buildResultsSection(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // WELCOME SECTION
  // ----------------------------------------------------------

  Widget _buildWelcomeSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [forestGreen, deepGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Every Voice Has a Moment Worth Sharing.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              height: 1.25,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Discover powerful ideas, memorable statements '
            'and meaningful quotes hidden inside podcast conversations.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.83),
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              const Icon(
                Icons.auto_awesome,
                color: Color(0xFFD9E9D9),
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                'Powered by on-device AI',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  // PODCAST DETAILS
  // ----------------------------------------------------------

  Widget _buildPodcastDetailsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading(
          'Podcast details',
          'Add some basic information about the conversation.',
        ),
        const SizedBox(height: 14),
        TextField(
          controller: titleController,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Podcast title',
            hintText: 'e.g. The Power of Mindset',
            prefixIcon: Icon(Icons.podcasts),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: speakerController,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Guest / Speaker name',
            hintText: 'e.g. John Smith',
            prefixIcon: Icon(Icons.person_outline),
          ),
        ),
      ],
    );
  }

  // ----------------------------------------------------------
  // TRANSCRIPT SECTION
  // ----------------------------------------------------------

  // ----------------------------------------------------------
// TRANSCRIPT SECTION
// ----------------------------------------------------------

Widget _buildTranscriptSection() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(
            child: _sectionHeading(
              'Podcast transcript',
              'Import a YouTube video or paste a transcript.',
            ),
          ),
          TextButton.icon(
            onPressed: _loadSampleTranscript,
            icon: const Icon(
              Icons.auto_awesome,
              size: 16,
            ),
            label: const Text('Sample'),
            style: TextButton.styleFrom(
              foregroundColor: forestGreen,
            ),
          ),
        ],
      ),

      const SizedBox(height: 14),

      // YouTube import action
      SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: _openYoutubeImport,
          icon: const Icon(Icons.play_circle_outline),
          label: const Text('Import from YouTube'),
          style: OutlinedButton.styleFrom(
            foregroundColor: forestGreen,
            minimumSize: const Size(double.infinity, 50),
            side: const BorderSide(
              color: forestGreen,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),

      const SizedBox(height: 14),

      // Manual transcript input
      TextField(
        controller: transcriptController,
        readOnly: _isAnalysing,
        minLines: 8,
        maxLines: 14,
        textCapitalization: TextCapitalization.sentences,
        onChanged: (_) {
          if (!hasAnalysed) return;
          setState(() {
            quotes = [];
            hasAnalysed = false;
            _activeTranscript = null;
            _nextChunkIndex = 0;
            _hasMoreQuotes = false;
          });
        },
        decoration: const InputDecoration(
          hintText:
              'Paste your podcast transcript here...\n\n'
              'Voxobite will identify the strongest statements '
              'and meaningful moments.',
          alignLabelWithHint: true,
        ),
      ),

      const SizedBox(height: 8),

      Row(
        children: [
          const Icon(
            Icons.info_outline,
            size: 14,
            color: mutedText,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              'You can import YouTube captions or enter a '
              'transcript manually.',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade600,
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

  // ----------------------------------------------------------
  // LOCAL AI MODEL SECTION
  // ----------------------------------------------------------

  Widget _buildModelSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE6E9E4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: softGreen,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.memory,
                  color: forestGreen,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'On-device AI model',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: deepGreen,
                  ),
                ),
              ),
              Icon(
                _modelLoaded
                    ? Icons.check_circle
                    : Icons.circle_outlined,
                color: _modelLoaded ? Colors.green : mutedText,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            _isLoadingModel
                ? 'Loading model... Please wait.'
                : _modelLoaded
                    ? 'Ready: ${_modelName ?? 'Local model'}'
                    : 'No AI model loaded on this device.',
            style: const TextStyle(
              color: mutedText,
              fontSize: 12,
            ),
          ),
          if (_modelError != null) ...[
            const SizedBox(height: 8),
            Text(
              _modelError!,
              style: const TextStyle(
                color: Colors.red,
                fontSize: 12,
              ),
            ),
          ],
          const SizedBox(height: 14),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: _isLoadingModel ? null : _pickAndLoadModel,
            icon: _isLoadingModel
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.folder_open),
            label: Text(
              _isLoadingModel
                  ? 'Loading model...'
                  : _modelLoaded
                      ? 'Change AI model'
                      : 'Select GGUF model',
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: forestGreen,
              minimumSize: const Size(double.infinity, 46),
              side: const BorderSide(color: forestGreen),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'The model is stored on this phone and can be reused '
            'without downloading it again.',
            style: TextStyle(
              fontSize: 11,
              height: 1.4,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  // DISCOVER BUTTON
  // ----------------------------------------------------------

  Widget _buildDiscoverButton() {
    return ElevatedButton.icon(
      onPressed: _isAnalysing
          ? _cancelAnalysis
          : _modelLoaded
              ? analyseTranscript
              : null,
      icon: Icon(
        _isAnalysing ? Icons.stop_circle_outlined : Icons.auto_awesome,
      ),
      label: Text(
        _isAnalysing
            ? 'Stop analysis'
            : 'Discover powerful quotes',
      ),
    );
  }

  Widget _buildAnalysisProgress() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: softGreen,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Analyzing section ${_analysisChunksCompleted + 1} '
              'of $_analysisChunksTotal. Local AI can warm your phone; '
              'tap Stop analysis if it gets too hot.',
              style: TextStyle(
                color: deepGreen,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  // RESULTS SECTION
  // ----------------------------------------------------------

  Widget _buildResultsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Discovered moments',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: deepGreen,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 11,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: softGreen,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${quotes.length} ${quotes.length == 1 ? 'quote' : 'quotes'}',
                style: const TextStyle(
                  color: forestGreen,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'The strongest statements identified from your transcript.',
          style: TextStyle(
            color: mutedText,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 16),
        if (quotes.isEmpty)
          _buildEmptyResults()
        else
          ...List.generate(
            quotes.length,
            (index) => _buildQuoteCard(quotes[index], index),
          ),
        if (_hasMoreQuotes || (_isAnalysing && quotes.isNotEmpty)) ...[
          const SizedBox(height: 4),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _isAnalysing ? _cancelAnalysis : _loadNextQuote,
              icon: Icon(
                _isAnalysing ? Icons.stop_circle_outlined : Icons.navigate_next,
              ),
              label: Text(_isAnalysing ? 'Stop scanning' : 'Next quote'),
              style: OutlinedButton.styleFrom(
                foregroundColor: forestGreen,
                minimumSize: const Size(double.infinity, 50),
                side: const BorderSide(color: forestGreen),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildEmptyResults() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.search_off,
            size: 40,
            color: mutedText,
          ),
          SizedBox(height: 10),
          Text(
            'No verified quotes found',
            style: TextStyle(
              color: deepGreen,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Try a longer transcript or another conversation.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: mutedText,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  // INDIVIDUAL QUOTE CARD
  // ----------------------------------------------------------

  Widget _buildQuoteCard(QuoteCandidate quote, int index) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: const Color(0xFFE9EBE6),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: softGreen,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'QUOTE ${index + 1}',
                  style: const TextStyle(
                    color: forestGreen,
                    fontWeight: FontWeight.w800,
                    fontSize: 10,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.auto_awesome,
                size: 14,
                color: Color(0xFFB18A42),
              ),
              const SizedBox(width: 5),
              Text(
                '${quote.score}/100',
                style: const TextStyle(
                  color: deepGreen,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            '“',
            style: TextStyle(
              color: forestGreen,
              fontSize: 38,
              height: 0.8,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            quote.text,
            style: const TextStyle(
              color: deepGreen,
              fontSize: 17,
              height: 1.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F2E9),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              quote.category,
              style: const TextStyle(
                color: Color(0xFF806B42),
                fontWeight: FontWeight.w600,
                fontSize: 11,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            quote.reason,
            style: const TextStyle(
              color: mutedText,
              fontSize: 12,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.person_outline,
                size: 16,
                color: mutedText,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  speakerController.text.trim().isEmpty
                      ? 'Podcast speaker'
                      : speakerController.text.trim(),
                  style: const TextStyle(
                    color: mutedText,
                    fontSize: 11,
                  ),
                ),
              ),
              Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton.icon(
                  onPressed: () => _copyQuote(quote.text),
                  icon: const Icon(Icons.copy),
                  label: const Text('Copy'),
                ),
                IconButton(
                  icon: const Icon(Icons.share_outlined),
                  tooltip: 'Create shareable quote card',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => QuoteCardPreviewPage(
                          quote: quote,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _copyQuote(String quote) async {
    await Clipboard.setData(
      ClipboardData(text: quote),
    );

    if (!mounted) return;

    _showMessage('Quote copied to clipboard.');
  }

  // ----------------------------------------------------------
  // REUSABLE SECTION HEADING
  // ----------------------------------------------------------

  Widget _sectionHeading(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: deepGreen,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(
            color: mutedText,
            fontSize: 12,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
