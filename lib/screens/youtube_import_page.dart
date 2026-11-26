import 'package:flutter/material.dart';

import '../models/youtube_video_info.dart';
import '../services/youtube_import_service.dart';

class YoutubeImportPage extends StatefulWidget {
  final void Function(
    String transcript,
    YoutubeVideoInfo? video,
  ) onTranscriptReady;

  const YoutubeImportPage({
    super.key,
    required this.onTranscriptReady,
  });

  @override
  State<YoutubeImportPage> createState() =>
      _YoutubeImportPageState();
}

class _YoutubeImportPageState extends State<YoutubeImportPage> {
  final _urlController = TextEditingController();
  final _transcriptController = TextEditingController();
  final _importService = YoutubeImportService();

  YoutubeVideoInfo? _video;
  bool _isLoading = false;
  String? _error;
  String? _status;

  @override
  void dispose() {
    _urlController.dispose();
    _transcriptController.dispose();
    super.dispose();
  }

  Future<void> _importVideo() async {
    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
      _error = null;
      _status = 'Retrieving video information and captions...';
      _video = null;
      _transcriptController.clear();
    });

    try {
      final result = await _importService.importVideo(
        _urlController.text,
      );

      if (!mounted) return;

      setState(() {
        _video = result.video;

        if (result.hasTranscript) {
          _transcriptController.text = result.transcript!;
          _status = 'Captions retrieved successfully.';
        } else {
          _status =
              'Video found, but captions were not available. '
              'You can paste the transcript below.';
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e is FormatException
            ? e.message
            : 'Unable to retrieve this video. '
                'Check the URL and try again.';
        _status = null;
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _continueWithTranscript() {
    final transcript = _transcriptController.text.trim();

    if (transcript.isEmpty) {
      setState(() {
        _error = 'Please retrieve or paste a transcript first.';
      });
      return;
    }

    widget.onTranscriptReady(transcript, _video);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Import from YouTube'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Find the moments worth sharing.',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Paste a podcast video link. Voxobite will '
              'retrieve its information and try to import captions.',
              style: TextStyle(
                color: colors.onSurfaceVariant,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),

            TextField(
              controller: _urlController,
              keyboardType: TextInputType.url,
              decoration: InputDecoration(
                labelText: 'YouTube video URL',
                hintText: 'https://www.youtube.com/watch?v=...',
                prefixIcon: const Icon(Icons.link),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 12),

            SizedBox(
              height: 50,
              child: FilledButton.icon(
                onPressed: _isLoading ? null : _importVideo,
                icon: _isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.download_outlined),
                label: Text(
                  _isLoading
                      ? 'Importing video...'
                      : 'Get video & transcript',
                ),
              ),
            ),

            if (_error != null) ...[
              const SizedBox(height: 14),
              Text(
                _error!,
                style: TextStyle(color: colors.error),
              ),
            ],

            if (_status != null) ...[
              const SizedBox(height: 16),
              Text(
                _status!,
                style: TextStyle(
                  color: colors.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],

            if (_video != null) ...[
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.smart_display,
                            color: colors.primary,
                            size: 30,
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'Video information',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _video!.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text('Channel: ${_video!.channelName}'),
                      Text('Duration: ${_video!.durationLabel}'),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 24),
            const Text(
              'Transcript',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Review or edit the imported captions, or paste '
              'a transcript manually.',
              style: TextStyle(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _transcriptController,
              minLines: 8,
              maxLines: 16,
              decoration: InputDecoration(
                hintText: 'Your podcast transcript goes here...',
                alignLabelWithHint: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),

            const SizedBox(height: 20),
            SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed: _isLoading
                    ? null
                    : _continueWithTranscript,
                icon: const Icon(Icons.auto_awesome),
                label: const Text(
                  'Discover powerful quotes',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}