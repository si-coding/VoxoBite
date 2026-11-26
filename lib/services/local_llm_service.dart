
import 'package:llama_flutter_android/llama_flutter_android.dart';

class LocalLlmService {
  LlamaController? _controller;
  String? _modelPath;

  bool get isLoaded => _controller != null && _modelPath != null;

  String? get modelPath => _modelPath;

  Future<void> loadModel(String path) async {
    await dispose();

    final controller = LlamaController();

    await controller.loadModel(
      modelPath: path,
      // Keep CPU usage moderate on phones during local inference.
      threads: 2,
      contextSize: 4096,
    );

    _controller = controller;
    _modelPath = path;
  }

  Future<String> generate({
    required String systemPrompt,
    required String userPrompt,
    int maxTokens = 220,
    void Function(String token)? onToken,
  }) async {
    final controller = _controller;

    if (controller == null) {
      throw StateError('Please load the AI model first.');
    }

    final output = StringBuffer();

    await for (final token in controller.generateChat(
      messages: [
        ChatMessage(
          role: 'system',
          content: systemPrompt,
        ),
        ChatMessage(
          role: 'user',
          content: userPrompt,
        ),
      ],
      // Let llama.cpp use the chat template embedded in the GGUF. Models
      // such as Llama, Gemma, and Mistral do not all use ChatML.
      template: null,
      temperature: 0.2,
      maxTokens: maxTokens,
    )) {
      output.write(token);
      onToken?.call(token);
    }

    return output.toString();
  }

  Future<void> stop() async {
    final controller = _controller;
    if (controller?.isGenerating ?? false) {
      await controller!.stop();
    }
  }

  Future<void> dispose() async {
    final oldController = _controller;

    _controller = null;
    _modelPath = null;

    if (oldController != null) {
      await oldController.dispose();
    }
  }
}
