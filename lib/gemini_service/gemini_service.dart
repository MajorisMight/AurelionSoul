// lib/services/gemini_service.dart

import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:healthe/features/assessment/assessment_screen.dart'; // We need the questions list
import 'package:healthe/features/profile/profile_summary_screen.dart'; // We need the ProfileInsights model

class GeminiService {
  // Get the API key from the environment variables
  final String? _apiKey = dotenv.env['GEMINI_API_KEY'];

  // The Gemini model instance
  late final GenerativeModel _model;

  GeminiService() {
    if (_apiKey == null) {
      print('GEMINI_API_KEY is not set in the .env file.');
      throw Exception('API Key not found.');
    }
    // Initialize the model with the API key and a specific model name
    _model = GenerativeModel(model: 'gemini-2.5-pro', apiKey: _apiKey);
  }

  /// Takes the user's assessment answers, formats them into a prompt,
  /// calls the Gemini API, and returns the parsed insights.
  Future<ProfileInsights> getInsights(Map<int, int> answers) async {
    try {
      // 1. Format the assessment data into a readable string
      final formattedAnswers = _formatAnswersForPrompt(answers);

      // 2. Engineer the full prompt
      final prompt = _createPrompt(formattedAnswers);

      // 3. Generate content from the model
      final response = await _model.generateContent([Content.text(prompt)]);
      
      // 4. Decode the JSON response and return the structured data
      String raw = response.text ?? '';
      // Remove markdown code fences if present
      raw = raw.trim();
      if (raw.startsWith('```')) {
        raw = raw.replaceAll(RegExp(r'```(\w+)?'), '').trim();
      }

      final decodedJson = jsonDecode(raw);

      
      return ProfileInsights.fromJson(decodedJson);

    } catch (e) {
      print("Error fetching insights from Gemini: $e");
      // In case of an error, you can re-throw or return a default/error state
      throw Exception('Failed to load insights from the AI.');
    }
  }

  /// Helper to convert the answer map into a string for the prompt
  String _formatAnswersForPrompt(Map<int, int> answers) {
    // We get the original questions from the AssessmentScreen's static list
    final questions = AssessmentScreen.questions;
    // Map each answer to its corresponding question text
    return answers.entries.map((entry) {
      final questionIndex = entry.key;
      final answerValue = entry.value;
      // Ensure the index is valid
      if (questionIndex < questions.length) {
        final questionText = questions[questionIndex].statement;
        return "- '$questionText': $answerValue";
      }
      return '';
    }).where((s) => s.isNotEmpty).join('\n');
  }

  /// The master prompt template
  String _createPrompt(String formattedAnswers) {
    return '''
      **Role:** You are a compassionate and insightful mental wellness coach.

      **Task:** Analyze the following user assessment data to identify their current strengths, areas for focus, and a personalized introductory message. Also, calculate an overall wellness score out of 100.
      The data represents answers to a series of statements on a scale of 1 (Strongly Disagree) to 5 (Strongly Agree). A higher score is generally better for positive statements (e.g., "I felt hopeful"), while a lower score is better for negative statements (e.g., "I felt down").

      **Assessment Data:**
      $formattedAnswers

      **Output Requirements:**
      - Be encouraging, empathetic, and supportive in your tone.
      - The `personalMessage` should be a 2-3 sentence summary.
      - The `wellnessScore` should be an integer between 0 and 100, calculated based on an overall assessment of the answers.
      - Keep the `strengths` and `focusAreas` bullet points concise and easy to understand (under 10 words each).
      - **CRITICAL:** Provide your response ONLY in the following JSON format. Do not include markdown (```json), explanations, or any text outside of the JSON structure.

      {
        "personalMessage": "string",
        "wellnessScore": integer,
        "strengths": [
          "string",
          "string",
          "string"
        ],
        "focusAreas": [
          "string",
          "string",
          "string"
        ]
      }
    ''';
  }
}

// You'll also need to update your ProfileInsights model with a `fromJson` factory
// and move it to the profile_summary_screen.dart file.
// I have done that in the code for the profile summary screen in the next step.