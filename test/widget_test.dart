import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peblo_story_buddy/main.dart';
import 'package:peblo_story_buddy/models/quiz_model.dart';
import 'package:peblo_story_buddy/providers/story_provider.dart';
import 'package:peblo_story_buddy/services/tts_service.dart';
import 'package:peblo_story_buddy/utils/constants.dart';
import 'package:peblo_story_buddy/widgets/story_card.dart';
import 'package:peblo_story_buddy/widgets/quiz_card.dart';
import 'package:google_fonts/google_fonts.dart';

// Fake TTS Service to avoid MissingPluginException on native channel calls during tests
class FakeTtsService extends TtsService {
  VoidCallback? onStartCallback;
  VoidCallback? onCompleteCallback;
  Function(dynamic error)? onErrorCallback;

  @override
  Future<void> speak(
    String text, {
    required VoidCallback onStart,
    required VoidCallback onComplete,
    required Function(dynamic error) onError,
  }) async {
    onStartCallback = onStart;
    onCompleteCallback = onComplete;
    onErrorCallback = onError;
    // Auto-trigger start for testing state flow
    onStart();
  }

  void triggerComplete() {
    onCompleteCallback?.call();
  }

  void triggerError(String err) {
    onErrorCallback?.call(err);
  }

  @override
  Future<void> stop() async {}
  
  @override
  void dispose() {}
}

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;

  group('QuizModel Tests', () {
    test('Should parse valid Quiz JSON dynamically', () {
      final jsonMap = jsonDecode(AppStrings.mockQuizJson);
      final model = QuizModel.fromJson(jsonMap);

      expect(model.question, equals("What colour was Pip the Robot's lost gear?"));
      expect(model.options, equals(["Red", "Green", "Blue", "Yellow"]));
      expect(model.answer, equals("Blue"));
    });

    test('Should handle dynamic number of options', () {
      const dynamicJson = '''
      {
        "question": "Choose a letter?",
        "options": ["A", "B", "C"],
        "answer": "B"
      }
      ''';
      final model = QuizModel.fromJson(jsonDecode(dynamicJson));
      expect(model.options.length, equals(3));
      expect(model.options, equals(["A", "B", "C"]));
    });
  });

  group('StoryNotifier State Machine Tests', () {
    late FakeTtsService fakeTts;
    late ProviderContainer container;

    setUp(() {
      fakeTts = FakeTtsService();
      container = ProviderContainer(
        overrides: [
          ttsServiceProvider.overrideWithValue(fakeTts),
          // Override repository to run instantly without delay during unit testing
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('Initial State should be idle', () {
      final state = container.read(storyNotifierProvider);
      expect(state.status, equals(StoryState.idle));
      expect(state.quiz, isNull);
      expect(state.isWrongAnswer, isFalse);
    });

    test('Flow test: idle -> loading -> playing -> quiz -> success', () async {
      final notifier = container.read(storyNotifierProvider.notifier);
      
      // Trigger reading
      final readFuture = notifier.readStory();
      
      // Should immediately go to loading
      expect(container.read(storyNotifierProvider).status, equals(StoryState.loading));
      
      // Wait for repository fetch simulation (we have a 1s delay in repo)
      await readFuture;
      
      // Once repo completes and TTS speak starts, state should be playing
      expect(container.read(storyNotifierProvider).status, equals(StoryState.playing));
      expect(container.read(storyNotifierProvider).quiz, isNotNull);
      
      // Trigger completion of TTS
      fakeTts.triggerComplete();
      expect(container.read(storyNotifierProvider).status, equals(StoryState.quiz));
      
      // Submit wrong answer
      notifier.submitAnswer("Green");
      var state = container.read(storyNotifierProvider);
      expect(state.status, equals(StoryState.quiz));
      expect(state.isWrongAnswer, isTrue);
      expect(state.shakeTrigger, equals(1));
      
      // Reset wrong state
      notifier.resetWrongAnswerState();
      expect(container.read(storyNotifierProvider).isWrongAnswer, isFalse);
      
      // Submit correct answer
      notifier.submitAnswer("Blue");
      expect(container.read(storyNotifierProvider).status, equals(StoryState.success));
      expect(container.read(storyNotifierProvider).isWrongAnswer, isFalse);
    });

    test('Error Handling: should transition to error state if TTS fails', () async {
      final notifier = container.read(storyNotifierProvider.notifier);
      
      await notifier.readStory();
      expect(container.read(storyNotifierProvider).status, equals(StoryState.playing));
      
      // Trigger error in speech engine
      fakeTts.triggerError("Audio hardware failure");
      expect(container.read(storyNotifierProvider).status, equals(StoryState.error));
      expect(container.read(storyNotifierProvider).errorMessage, contains("Audio hardware failure"));
    });
  });

  group('Widget Presentation Tests', () {
    testWidgets('Verify Header Title, Character illustration and read button exist', (WidgetTester tester) async {
      await tester.runAsync(() async {
        // Build the app within a ProviderScope
        await tester.pumpWidget(
          const ProviderScope(
            child: MediaQuery(
              data: MediaQueryData(disableAnimations: true),
              child: StoryBuddyApp(),
            ),
          ),
        );

        // Verify header texts are present
        expect(find.text('AI Story Buddy'), findsOneWidget);
        expect(find.text("Let's listen to a story and play a quiz!"), findsOneWidget);

        // Verify custom StoryCard exists
        expect(find.byType(StoryCard), findsOneWidget);

        // Verify the read me button is present
        expect(find.text('Read Me a Story'), findsOneWidget);
      });
    });
  });
}
