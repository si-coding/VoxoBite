
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../services/ai_quote_discovery.dart';

enum _CardTemplate { minimal, elegant, bold, podcast }

enum _CardBackground { ivory, forest, charcoal, sunset }

enum _ExportFormat { post, story, square }

class QuoteCardPreviewPage extends StatefulWidget {
  final QuoteCandidate quote;
  final String? podcastName;

  const QuoteCardPreviewPage({
    super.key,
    required this.quote,
    this.podcastName,
  });

  @override
  State<QuoteCardPreviewPage> createState() =>
      _QuoteCardPreviewPageState();
}

class _QuoteCardPreviewPageState
    extends State<QuoteCardPreviewPage> {
  final GlobalKey _cardKey = GlobalKey();

  late final TextEditingController _quoteController;
  late final TextEditingController _podcastController;
  final TextEditingController _guestController =
      TextEditingController();
  final TextEditingController _episodeController =
      TextEditingController();

  bool _isSharing = false;

  _CardTemplate _template = _CardTemplate.minimal;
  _CardBackground _background = _CardBackground.ivory;
  _ExportFormat _format = _ExportFormat.post;

  double _fontSize = 27;

  static const Color forestGreen = Color(0xFF5B37F5);
  static const Color warmIvory = Color(0xFFF8F6FF);

  @override
  void initState() {
    super.initState();

    _quoteController =
        TextEditingController(text: widget.quote.text);

    _podcastController = TextEditingController(
      text: widget.podcastName ?? '',
    );
  }

  @override
  void dispose() {
    _quoteController.dispose();
    _podcastController.dispose();
    _guestController.dispose();
    _episodeController.dispose();
    super.dispose();
  }

  String get _formatLabel {
    switch (_format) {
      case _ExportFormat.post:
        return 'Instagram Post';
      case _ExportFormat.story:
        return 'Instagram Story';
      case _ExportFormat.square:
        return 'Square';
    }
  }

  double get _cardHeight {
    switch (_format) {
      case _ExportFormat.post:
        return 450;
      case _ExportFormat.story:
        return 640;
      case _ExportFormat.square:
        return 360;
    }
  }

  Color get _textColor {
    switch (_background) {
      case _CardBackground.ivory:
        return forestGreen;
      case _CardBackground.forest:
      case _CardBackground.charcoal:
      case _CardBackground.sunset:
        return Colors.white;
    }
  }

  Color get _accentColor {
    if (_template == _CardTemplate.podcast) {
      return const Color(0xFFE4B96A);
    }

    return _textColor;
  }

  Color get _mutedTextColor =>
      _textColor.withValues(alpha: 0.72);

  Decoration get _cardDecoration {
    switch (_background) {
      case _CardBackground.ivory:
        return BoxDecoration(
          color: warmIvory,
          borderRadius: BorderRadius.circular(24),
        );

      case _CardBackground.forest:
        return BoxDecoration(
          color: forestGreen,
          borderRadius: BorderRadius.circular(24),
        );

      case _CardBackground.charcoal:
        return BoxDecoration(
          color: const Color(0xFF252A29),
          borderRadius: BorderRadius.circular(24),
        );

      case _CardBackground.sunset:
        return BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF8B4C3D),
              Color(0xFF4D3545),
              Color(0xFF253E3B),
            ],
          ),
          borderRadius: BorderRadius.circular(24),
        );
    }
  }

  Future<String> _createImage() async {
    await WidgetsBinding.instance.endOfFrame;

    final renderObject =
        _cardKey.currentContext?.findRenderObject();

    if (renderObject is! RenderRepaintBoundary) {
      throw Exception('Could not capture the quote card.');
    }

    final ui.Image image = await renderObject.toImage(
      pixelRatio: 3,
    );

    try {
      final byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );

      if (byteData == null) {
        throw Exception('Could not create PNG image.');
      }

      final Uint8List bytes =
          byteData.buffer.asUint8List();

      final directory = await getTemporaryDirectory();

      final fileName =
          'voxobite_${_format.name}_${DateTime.now().millisecondsSinceEpoch}.png';

      final file = File('${directory.path}/$fileName');

      await file.writeAsBytes(bytes, flush: true);

      return file.path;
    } finally {
      image.dispose();
    }
  }

  Future<void> _shareCard() async {
    if (_isSharing) return;

    if (_quoteController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a quote before sharing.'),
        ),
      );
      return;
    }

    setState(() => _isSharing = true);

    try {
      final imagePath = await _createImage();

      await SharePlus.instance.share(
        ShareParams(
          title: 'Share this Voxobite quote',
          text: 'A moment worth sharing. Discovered with Voxobite.',
          files: [
            XFile(imagePath, mimeType: 'image/png'),
          ],
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to share quote: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSharing = false);
      }
    }
  }

  Widget _buildQuoteCard() {
    final bool isElegant =
        _template == _CardTemplate.elegant;
    final bool isBold =
        _template == _CardTemplate.bold;
    final bool isPodcast =
        _template == _CardTemplate.podcast;

    final double padding = _format == _ExportFormat.story
        ? 34
        : 28;

    return RepaintBoundary(
      key: _cardKey,
      child: SizedBox(
        width: 360,
        height: _cardHeight,
        child: Container(
          padding: EdgeInsets.all(padding),
          decoration: _cardDecoration,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'VOXOBITE',
                    style: TextStyle(
                      color: _accentColor,
                      fontSize: isBold ? 25 : 21,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: _textColor.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(20),
                      border: isPodcast
                          ? Border.all(
                              color: _accentColor.withValues(
                                alpha: 0.65,
                              ),
                            )
                          : null,
                    ),
                    child: Text(
                      widget.quote.category.toUpperCase(),
                      style: TextStyle(
                        color: _accentColor,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ],
              ),

              if (isPodcast) ...[
                const SizedBox(height: 22),
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _accentColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],

              const Spacer(),

              Text(
                '“',
                style: TextStyle(
                  color: _accentColor,
                  fontSize: isBold ? 78 : 65,
                  height: 0.8,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              Expanded(
                flex: 5,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return Align(
                      alignment: Alignment.centerLeft,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: 360 - (padding * 2),
                          ),
                          child: SizedBox(
                            width: 360 - (padding * 2),
                            child: Text(
                              _quoteController.text,
                              style: TextStyle(
                                color: _textColor,
                                fontSize: _fontSize,
                                height: 1.3,
                                fontWeight: isBold
                                    ? FontWeight.w900
                                    : FontWeight.w700,
                                fontStyle: isElegant
                                    ? FontStyle.italic
                                    : FontStyle.normal,
                                fontFamily: isElegant
                                    ? 'Georgia'
                                    : null,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 12),

              if (_podcastController.text.trim().isNotEmpty ||
                  _guestController.text.trim().isNotEmpty ||
                  _episodeController.text.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      if (_guestController.text.trim().isNotEmpty)
                        Text(
                          '— ${_guestController.text.trim()}',
                          style: TextStyle(
                            color: _textColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      if (_podcastController.text.trim().isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            _podcastController.text.trim(),
                            style: TextStyle(
                              color: _mutedTextColor,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      if (_episodeController.text.trim().isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Text(
                            _episodeController.text.trim(),
                            style: TextStyle(
                              color: _mutedTextColor,
                              fontSize: 11,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

              const Spacer(),

              Divider(
                color: _textColor.withValues(alpha: 0.35),
              ),

              const SizedBox(height: 10),

              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'A MOMENT WORTH SHARING',
                      style: TextStyle(
                        color: _mutedTextColor,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  Icon(
                    isPodcast
                        ? Icons.graphic_eq
                        : Icons.auto_awesome,
                    color: _accentColor,
                    size: 19,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: forestGreen,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTemplateSelector() {
    final templates = [
      (_CardTemplate.minimal, 'Minimal', Icons.crop_square),
      (_CardTemplate.elegant, 'Elegant', Icons.auto_awesome),
      (_CardTemplate.bold, 'Bold', Icons.format_bold),
      (_CardTemplate.podcast, 'Podcast', Icons.graphic_eq),
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: templates.map((item) {
        final selected = _template == item.$1;

        return ChoiceChip(
          selected: selected,
          avatar: Icon(
            item.$3,
            size: 17,
            color: selected ? Colors.white : forestGreen,
          ),
          label: Text(item.$2),
          selectedColor: forestGreen,
          labelStyle: TextStyle(
            color: selected ? Colors.white : forestGreen,
            fontWeight: FontWeight.w600,
          ),
          onSelected: (_) {
            setState(() => _template = item.$1);
          },
        );
      }).toList(),
    );
  }

  Widget _buildBackgroundSelector() {
    final backgrounds = [
      (_CardBackground.ivory, 'Ivory', warmIvory),
      (_CardBackground.forest, 'Forest', forestGreen),
      (_CardBackground.charcoal, 'Charcoal', const Color(0xFF252A29)),
      (_CardBackground.sunset, 'Sunset', const Color(0xFF8B4C3D)),
    ];

    return Wrap(
      spacing: 12,
      runSpacing: 10,
      children: backgrounds.map((item) {
        final selected = _background == item.$1;

        return GestureDetector(
          onTap: () {
            setState(() => _background = item.$1);
          },
          child: Column(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: item.$3,
                  gradient: item.$1 == _CardBackground.sunset
                      ? const LinearGradient(
                          colors: [
                            Color(0xFF8B4C3D),
                            Color(0xFF4D3545),
                            Color(0xFF253E3B),
                          ],
                        )
                      : null,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected
                        ? forestGreen
                        : Colors.grey.shade300,
                    width: selected ? 3 : 1,
                  ),
                ),
                child: selected
                    ? const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 19,
                      )
                    : null,
              ),
              const SizedBox(height: 5),
              Text(
                item.$2,
                style: const TextStyle(fontSize: 11),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFormatSelector() {
    final formats = [
      (_ExportFormat.post, 'Post', '4:5'),
      (_ExportFormat.story, 'Story', '9:16'),
      (_ExportFormat.square, 'Square', '1:1'),
    ];

    return Row(
      children: formats.map((item) {
        final selected = _format == item.$1;

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 7),
            child: OutlinedButton(
              onPressed: () {
                setState(() => _format = item.$1);
              },
              style: OutlinedButton.styleFrom(
                backgroundColor:
                    selected ? forestGreen : Colors.white,
                foregroundColor:
                    selected ? Colors.white : forestGreen,
                side: BorderSide(
                  color: selected
                      ? forestGreen
                      : Colors.grey.shade300,
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    item.$2,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.$3,
                    style: const TextStyle(fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTextEditor() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(
          'Your quote',
          'Edit the wording before sharing.',
        ),
        TextField(
          controller: _quoteController,
          minLines: 3,
          maxLines: 6,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Enter your quote...',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        const SizedBox(height: 15),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Quote font size',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            Text(
              '${_fontSize.round()}',
              style: const TextStyle(color: Colors.black54),
            ),
          ],
        ),
        Slider(
          value: _fontSize,
          min: 18,
          max: 36,
          divisions: 18,
          activeColor: forestGreen,
          onChanged: (value) {
            setState(() => _fontSize = value);
          },
        ),
      ],
    );
  }

  Widget _buildAttributionEditor() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(
          'Podcast details',
          'Optional details displayed on your card.',
        ),
        TextField(
          controller: _podcastController,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            labelText: 'Podcast name',
            prefixIcon: Icon(Icons.podcasts),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _guestController,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            labelText: 'Guest / Speaker name',
            prefixIcon: Icon(Icons.person_outline),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _episodeController,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            labelText: 'Episode details',
            prefixIcon: Icon(Icons.headphones),
            border: OutlineInputBorder(),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F5),
      appBar: AppBar(
        title: const Text('Quote Card Studio'),
        backgroundColor: const Color(0xFFF8F8F5),
        foregroundColor: forestGreen,
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  18, 8, 18, 20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Text(
                        'YOUR QUOTE PREVIEW',
                        style: TextStyle(
                          color: forestGreen.withValues(alpha: 0.7),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      height: 340,
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECEDE8),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.contain,
                          child: _buildQuoteCard(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    _sectionTitle(
                      'Choose a template',
                      'Select the style that expresses your quote.',
                    ),
                    _buildTemplateSelector(),

                    const SizedBox(height: 22),

                    _sectionTitle(
                      'Background',
                      'Choose a colour or gradient.',
                    ),
                    _buildBackgroundSelector(),

                    const SizedBox(height: 22),

                    _sectionTitle(
                      'Export format',
                      'Choose where you want to share your card.',
                    ),
                    _buildFormatSelector(),

                    const SizedBox(height: 24),

                    _buildTextEditor(),

                    const SizedBox(height: 24),

                    _buildAttributionEditor(),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(
                18, 10, 18, 18,
              ),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: _isSharing ? null : _shareCard,
                  icon: _isSharing
                      ? const SizedBox(
                          width: 19,
                          height: 19,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.share),
                  label: Text(
                    _isSharing
                        ? 'Preparing image...'
                        : 'Share $_formatLabel',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: forestGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
