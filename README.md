# AI Story Buddy 🤖

AI Story Buddy is a production-quality single-screen mobile application built with Flutter, designed to deliver a joyful, interactive storytelling and learning experience for children aged 6–12. The app presents a short story, narrates it using Text-to-Speech (TTS), and reveals an interactive quiz driven by a dynamic JSON-parsed engine.

---

🎥 Demo Video

Watch the complete application walkthrough:

🔗 Demo Video: https://drive.google.com/file/d/1nhRTG_VYTc8WjePkAmWbxekmqO7CgefF/view?usp=sharing

## 1. Project Overview
The application follows a delightful children's theme containing pastel gradients, rounded button cards, micro-animations, and a custom-drawn interactive robot buddy named **Pip**.
- **The Story**: "Once upon a time, a clever little robot named Pip lost his shiny blue gear in the Whispering Woods..."
- **The Quiz**: A dynamic multiple-choice question where children help Pip find his blue gear.
- **The Rewards**: Bursting confetti animations, shiny star badges (+10 Stars), explorer trophies, and happy celebration reactions from Pip when children answer correctly.

---

## 2. Architecture Overview
The project is built using a clean, feature-focused directory structure implementing clean separation of presentation, business logic, and services:

- **Riverpod State Management**: Drives the application using an immutable state notifier (`StoryNotifier` managing `StoryStateData`). This is the single source of truth for the narration and quiz progression.
- **TTS Service**: Encapsulated in `TtsService`, wrapping the `flutter_tts` package. Configures kid-friendly speech parameters (slower speed rate `0.42` and slightly higher pitch `1.15`).
- **Quiz Model**: Defined in `QuizModel`, parsing backend JSON data dynamically to render question text and list options with any arbitrary length.
- **State Flow & Presentation**: Widgets in `widgets/` and `screens/` observe Riverpod state selectors, updating UI blocks on state changes.

---

## 3. State Flow Diagram

Below is the state progression representation mapping the complete narrative workflow:

```mermaid
graph TD
    Idle[idle: Pip has a gentle smile, soft float] -->|Press 'Read Me a Story'| Loading[loading: Pip jumps excitedly, antenna pulses]
    Loading -->|TTS Audio Starts| Playing[playing: Pip's mouth pulses with voice waveforms]
    Playing -->|Audio Narration Completes| Quiz[quiz: Quiz Card scale-fades & slides up, Pip waits]
    Quiz -->|Wrong AnswerSelected| QuizWrong[quiz: Card shakes, haptics trigger, Pip is confused for 2s]
    QuizWrong -->|Auto-return after 2 seconds| Quiz
    Quiz -->|Correct AnswerSelected| Success[success: Confetti, Pip bounces, sparkles float, +10 Stars award]
    Success -->|Press 'Listen Again'| Idle
```

---

## 4. Data-Driven Quiz Design
To ensure that question sheets are fully dynamic and do not require code changes for layout adjustments:
- **No Hardcoded Options**: The `QuizModel` class parses the quiz JSON.
- **ListView.builder**: Rendered dynamically using a non-scrollable builder list.
- **Flexible UI Layouts**: The UI automatically shifts and renders cleanly whether there are 3 options, 4 options, or 5+ options, supporting varying lengths of text without overflow or clipping.

---

## 5. Audio Loading & Error Handling
The speech narration pipeline runs asynchronously:
1. When narration begins, the app transitions to `loading`, showing: `"🤖 Pip is getting ready..."`
2. **Kid-Friendly TTS Audio Pitch & Speed**:
   - Audio speech rate is set to `0.42` (slower speech rate) to ensure children aged 6-12 follow easily.
   - Pitch is set to `1.15` (slightly higher pitch) to make Pip sound like a friendly, cute companion robot.
3. Native callbacks (`setStartHandler`, `setCompletionHandler`, `setErrorHandler`) coordinate transitions to `playing`, `quiz`, and `error` states.
4. **Error Recovery**: If TTS fails (e.g. system permissions or TTS engine missing), a try-catch blocks it, displays a red error card asking the child to try again, and never crashes.

---

## 6. Performance Optimizations
Optimized specifically for mid-range Android devices with **3GB RAM**:
- **Minimal Rebuilds & Riverpod Selectors**: The main UI screen listens to specific properties of the `StoryNotifier` where appropriate, preventing full-screen rebuilds on minor state ticks.
- **Lightweight Animations**: Custom painted twinkling stars and vector robot structures use layout-neutral GPU transforms (`Transform.translate`, `Transform.scale`, `Transform.rotate`), maintaining a lock at **60 FPS** (rendering under 16ms/frame).
- **Memory-Efficient State Management**: State controllers and syntesizers are properly disposed on teardown, preventing memory leaks.
- **Test Optimization**: Custom checking stops infinite repeating animations in test runs, preventing pending timers.

---

## 7. Future Improvements
- **Multiple Stories**: A slider or tab layout containing multiple stories for the child to choose from.
- **AI-Generated Quizzes**: Integration with a real backend LLM to generate fresh questions about the story on the fly.
- **Voice Conversations with Pip**: Speech-to-Text integration letting children talk to answer quiz questions or read segments aloud.
- **Multi-language Support**: Voice narration and quiz sheets translated dynamically to support regional dialects:
  - English
  - Kannada (ಕನ್ನಡ)
  - Hindi (हिन्दी)
- **Progress Tracking**: A dashboard showing the child's daily reading streak, stars earned, and reading speed.

---

## 8. AI Usage Disclosure
Artificial Intelligence was used to assist in the development of this app for:
- Brainstorming the kid-friendly color variables and button designs.
- Recommending state transition definitions.
- Formatting the CustomPainter math paths for stars.

### Rejected Suggestion Example
* **AI Suggestion**: Use standard Lottie JSON animation files for Pip's expressions.
* **Reason for Rejection**: Lottie animations require external file caching, inflate the app package size, and can drop frames on older 3GB RAM devices due to heavy layout calculations. Custom widget drawing combined with `flutter_animate` GPU transforms ensured a solid 60 FPS performance, lower package size, and zero loading lag.
