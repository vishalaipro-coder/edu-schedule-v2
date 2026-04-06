import 'dart:convert';
import 'dart:typed_data';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../../shared/models/models.dart';

/// Service to handle AI-based Vision parsing of Timetables.
/// Uses Gemini Pro Vision to extract structural data from images/PDFs.
class TimetableVisionService {
  final GenerativeModel _model;

  TimetableVisionService({required String apiKey})
      : _model = GenerativeModel(
          model: 'gemini-1.5-flash',
          apiKey: apiKey,
        );

  /// Analyzes a batch of timetable images.
  /// Uses multi-image context to resolve headers from the first page across all others.
  Future<Map<String, dynamic>> parseTimetableImages(List<Uint8List> images) async {
    final prompt = '''
      You are an expert school administrator. I am providing images of a school timetable.
      
      INSTRUCTIONS:
      1. These images represent different pages of a SINGLE timetable. 
      2. Image 1 usually contains the header row (Period 1, 2, 3...) and times.
      3. Subsequent images might not have the header, but follow the same column structure as Image 1.
      4. Extract all faculty (teachers), all classes, and all period assignments.
      
      OUTPUT FORMAT (Strict JSON):
      {
        "teachers": ["Name 1", "Name 2"],
        "classes": ["Class 10A", "Class 11B"],
        "periods": [{"id": "p1", "name": "Period 1", "start": "08:00", "end": "08:45"}],
        "slots": [
           {"teacher": "Name 1", "class": "10A", "period": "p1", "subject": "Math", "day": "Monday"}
        ]
      }
      
      If a cell is empty or unclear, mark teacher as null.
    ''';

    final content = [
      Content.multi([
        TextPart(prompt),
        ...images.map((img) => DataPart('image/jpeg', img)),
      ])
    ];

    final response = await _model.generateContent(content);
    final text = response.text;
    
    if (text == null) throw Exception("AI failed to generate response");
    
    // Extract JSON from markdown code block if present
    final jsonStr = text.contains('```json')
        ? text.split('```json')[1].split('```')[0]
        : text;
        
    return jsonDecode(jsonStr);
  }
}
