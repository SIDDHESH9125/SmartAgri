import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ChatMessage {
  final String text;
  final bool isUser;
  final XFile? image;

  ChatMessage({required this.text, required this.isUser, this.image});
}

final chatProvider = NotifierProvider<ChatNotifier, List<ChatMessage>>(() {
  return ChatNotifier();
});

class ChatNotifier extends Notifier<List<ChatMessage>> {
  @override
  List<ChatMessage> build() {
    return [
      ChatMessage(
        text:
            'Hello! I am your SmartAgri AI assistant. Ask me anything about farming, or send me a picture of a plant to identify diseases.',
        isUser: false,
      ),
    ];
  }

  final GenerativeModel _model = GenerativeModel(
    model: 'gemini-2.0-flash',
    apiKey: dotenv.env['GEMINI_API_KEY'] ?? '',
  );

  Future<void> sendMessage(String text, {XFile? image}) async {
    final currentMessages = state;

    final userMessage = ChatMessage(text: text, isUser: true, image: image);
    state = [...currentMessages, userMessage];

    try {
      GenerateContentResponse response;
      if (image != null) {
        final imageBytes = await image.readAsBytes();

        String mimeType = 'image/jpeg';
        if (image.name.toLowerCase().endsWith('.png')) {
          mimeType = 'image/png';
        } else if (image.name.toLowerCase().endsWith('.webp')) {
          mimeType = 'image/webp';
        }

        final prompt = TextPart(
          text.isEmpty
              ? "What can you tell me about this plant/crop? Is it healthy?"
              : text,
        );
        final imagePart = DataPart(mimeType, imageBytes);

        response = await _model.generateContent([
          Content.multi([prompt, imagePart]),
        ]);
      } else {
        List<Content> historyContext = [];
        for (var msg in currentMessages) {
          if (msg.image == null) {
            historyContext.add(
              msg.isUser
                  ? Content.text(msg.text)
                  : Content.model([TextPart(msg.text)]),
            );
          }
        }
        historyContext.add(Content.text(text));

        response = await _model.generateContent(historyContext);
      }

      final botReplyText =
          response.text ?? 'I could not generate a response. Please try again.';
      final botMessage = ChatMessage(text: botReplyText, isUser: false);

      state = [...state, botMessage];
    } catch (e) {
      final errorMessage = ChatMessage(
        text: 'Error connecting to the AI: $e',
        isUser: false,
      );
      state = [...state, errorMessage];
    }
  }
}
