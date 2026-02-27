import 'package:google_generative_ai/google_generative_ai.dart';

class AIService {
  // IMPORTANT: For a production app, this API key should be fetched securely
  // from a backend or encrypted environment variables, NOT hardcoded.
  // We use a placeholder here for the implementation.
  static const String _apiKey = 'AIzaSyBQnLbVq1pAcXXfQhBh1JStbQEw9fzIVSw';

  Future<String> generatePriceEstimate(String deviceType, String issueDescription) async {
    if (_apiKey.isEmpty || _apiKey == 'YOUR_API_KEY_HERE') {
      return "API Key not configured.";
    }

    try {
      final model = GenerativeModel(
        model: 'gemini-1.5-flash',
        apiKey: _apiKey,
      );

      final prompt = '''
You are an expert repair shop technician and pricing estimator. 
A customer has brought in a device with the following details:
Device Type: "$deviceType"
Customer Complaint: "$issueDescription"

Based on standard market rates for electronic repairs, provide a concise estimate consisting of exactly three bullet points:
*   **Estimated Part Cost:** [Cost Range]
*   **Estimated Labor Cost:** [Cost Range]
*   **Recommended Total Quote:** [Total Cost Range]

Please output ONLY the 3 bullet points. Keep it professional and concise. Do not add conversational text.
''';

      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);

      if (response.text != null && response.text!.isNotEmpty) {
        return response.text!.trim();
      } else {
        return "Failed to generate estimate.";
      }
    } catch (e) {
      return "Error connecting to AI service: $e";
    }
  }
}
