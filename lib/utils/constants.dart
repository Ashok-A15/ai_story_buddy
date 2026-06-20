import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryBlue = Color(0xFF4D96FF);
  static const Color yellow = Color(0xFFFFC857);
  static const Color green = Color(0xFF6BCB77);
  static const Color red = Color(0xFFFF6B6B);
  static const Color background = Color(0xFFF5FAFF);
  
  // Neutral kid-friendly colors
  static const Color textDark = Color(0xFF2B3A4A);
  static const Color textLight = Color(0xFF7F8C8D);
  static const Color cardBg = Colors.white;
  static const Color shadow = Color(0x15000000);
}

class AppStrings {
  static const String appTitle = 'AI Story Buddy';
  static const String appSubtitle = "Let's listen to a story and play a quiz!";
  
  static const String storyText = 
      "Once upon a time, a clever little robot named Pip lost his shiny blue gear in the Whispering Woods...";
  
  static const String loadingSpeechMessage = "🤖 Pip is getting ready...";
  static const String playingSpeechMessage = "Listening to Pip's adventure...";
  static const String errorSpeechMessage = "Oh no! Pip couldn't tell the story right now.";
  static const String successMessage = "Awesome! You helped Pip find his blue gear!";
  
  static const String readStoryButton = "Read Me a Story";
  static const String tryAgainButton = "Try Again";
  static const String oopsTryAgain = "Oops! Let's try again!";
  
  static const String mockQuizJson = '''
  {
    "question": "What colour was Pip the Robot's lost gear?",
    "options": [
      "Red",
      "Green",
      "Blue",
      "Yellow"
    ],
    "answer": "Blue"
  }
  ''';
}
