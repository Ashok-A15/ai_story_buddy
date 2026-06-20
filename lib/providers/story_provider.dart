import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/quiz_model.dart';
import '../services/tts_service.dart';
import '../utils/constants.dart';

/// Enum representing the different states of the story flow
enum StoryState {
  idle,
  loading,
  playing,
  quiz,
  success,
  error
}

/// Immutable data structure representing the state of the story adventure
@immutable
class StoryStateData {
  final StoryState status;
  final QuizModel? quiz;
  final String? errorMessage;
  final String? selectedAnswer;
  final bool isWrongAnswer;
  final int shakeTrigger; // Incremented to trigger shake animations in the UI

  const StoryStateData({
    required this.status,
    this.quiz,
    this.errorMessage,
    this.selectedAnswer,
    this.isWrongAnswer = false,
    this.shakeTrigger = 0,
  });

  StoryStateData copyWith({
    StoryState? status,
    QuizModel? quiz,
    String? errorMessage,
    String? selectedAnswer,
    bool? isWrongAnswer,
    int? shakeTrigger,
  }) {
    return StoryStateData(
      status: status ?? this.status,
      quiz: quiz ?? this.quiz,
      errorMessage: errorMessage ?? this.errorMessage,
      selectedAnswer: selectedAnswer ?? this.selectedAnswer,
      isWrongAnswer: isWrongAnswer ?? this.isWrongAnswer,
      shakeTrigger: shakeTrigger ?? this.shakeTrigger,
    );
  }
}

/// Fake backend repository layer simulating database or network latency
class StoryRepository {
  Future<QuizModel> fetchQuiz() async {
    // Simulate 1 second network request latency
    await Future.delayed(const Duration(seconds: 1));
    final Map<String, dynamic> jsonMap = jsonDecode(AppStrings.mockQuizJson);
    return QuizModel.fromJson(jsonMap);
  }
}

// Providers definition
final ttsServiceProvider = Provider<TtsService>((ref) {
  final service = TtsService();
  ref.onDispose(() => service.dispose());
  return service;
});

final storyRepositoryProvider = Provider<StoryRepository>((ref) {
  return StoryRepository();
});

final storyNotifierProvider = StateNotifierProvider<StoryNotifier, StoryStateData>((ref) {
  final tts = ref.watch(ttsServiceProvider);
  final repo = ref.watch(storyRepositoryProvider);
  return StoryNotifier(tts, repo);
});

/// StateNotifier that handles narration triggering, TTS hook callbacks,
/// error boundary recovery, and answer checking.
class StoryNotifier extends StateNotifier<StoryStateData> {
  final TtsService _ttsService;
  final StoryRepository _repository;

  StoryNotifier(this._ttsService, this._repository)
      : super(const StoryStateData(status: StoryState.idle));

  /// Trigger the reading workflow. Fetches quiz, then triggers audio narration.
  Future<void> readStory() async {
    state = state.copyWith(
      status: StoryState.loading,
      errorMessage: null,
      selectedAnswer: null,
      isWrongAnswer: false,
    );

    try {
      // Pre-fetch the quiz to ensure a seamless UI transition once narration ends
      final fetchedQuiz = await _repository.fetchQuiz();

      // Trigger Text-to-Speech narration
      await _ttsService.speak(
        AppStrings.storyText,
        onStart: () {
          state = state.copyWith(
            status: StoryState.playing,
            quiz: fetchedQuiz,
          );
        },
        onComplete: () {
          state = state.copyWith(
            status: StoryState.quiz,
          );
        },
        onError: (err) {
          state = state.copyWith(
            status: StoryState.error,
            errorMessage: err.toString(),
          );
        },
      );
    } catch (e) {
      state = state.copyWith(
        status: StoryState.error,
        errorMessage: e.toString(),
      );
    }
  }

  /// Evaluates an answer and transitions the state appropriately.
  void submitAnswer(String answer) {
    if (state.quiz == null || state.status == StoryState.success) return;

    if (state.quiz!.answer == answer) {
      state = state.copyWith(
        status: StoryState.success,
        selectedAnswer: answer,
        isWrongAnswer: false,
      );
    } else {
      // Increments shakeTrigger to let listening animation widgets know they need to shake
      state = state.copyWith(
        selectedAnswer: answer,
        isWrongAnswer: true,
        shakeTrigger: state.shakeTrigger + 1,
      );
      
      // Return robot to normal state after exactly 2 seconds
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted && state.isWrongAnswer && state.status != StoryState.success) {
          resetWrongAnswerState();
        }
      });
    }
  }

  /// Resets wrong answer state so that the robot is no longer in a "thinking" pose
  void resetWrongAnswerState() {
    state = state.copyWith(isWrongAnswer: false);
  }

  /// Resets the whole story journey
  Future<void> resetStory() async {
    await _ttsService.stop();
    state = const StoryStateData(status: StoryState.idle);
  }
}
