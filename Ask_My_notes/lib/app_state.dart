import 'dart:convert'; // Required for JSON parsing
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppState extends ChangeNotifier {
  final List<SubjectData> subjects = [
    SubjectData(name: "Subject 1"),
    SubjectData(name: "Subject 2"),
    SubjectData(name: "Subject 3"),
  ];

  int selectedIndex = 0;
  int currentQuestionIndex = 0;
  List<dynamic> quizQuestions = [];
  bool isSearching = false;

  void setSelectedIndex(int index) {
    if (selectedIndex == index) return;
    selectedIndex = index;
    // Reset state for the new subject
    currentQuestionIndex = 0;
    quizQuestions = [];
    notifyListeners();
  }

  void nextQuestion() {
    if (currentQuestionIndex < quizQuestions.length - 1) {
      currentQuestionIndex++;
      notifyListeners();
    }
  }

  // --- 1. UPLOAD LOGIC ---
  Future<void> uploadPDF(int index) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        withData: true, // Crucial for Web
      );

      if (result != null && result.files.first.bytes != null) {
        PlatformFile file = result.files.first;
        String? userId = FirebaseAuth.instance.currentUser?.uid;
        if (userId == null) return;

        // Extract Text from PDF
        final PdfDocument document = PdfDocument(inputBytes: file.bytes);
        String text = PdfTextExtractor(document).extractText();
        document.dispose();

        // Firestore 1MB limit check (approx 800k chars)
        if (text.length > 800000) {
          text = text.substring(0, 800000);
        }

        // Save directly to Firestore (The "Cheap" Storage alternative)
        await FirebaseFirestore.instance
            .collection('users')
            .doc(userId)
            .collection('subjects')
            .doc('subject_${index + 1}')
            .set({
              'name': subjects[index].name,
              'notesText': text,
              'fileName': file.name,
            }, SetOptions(merge: true));

        subjects[index].notesText = text;
        subjects[index].fileNames = [file.name];
        notifyListeners();
      }
    } catch (e) {
      debugPrint("PDF Upload Error: $e");
    }
  }

  // --- 2. AI DOUBT SOLVER LOGIC ---
  Future<String> askAI(String question) async {
    final currentSubject = subjects[selectedIndex];
    if (currentSubject.notesText.isEmpty) {
      return "Please upload your notes first!";
    }

    isSearching = true;
    notifyListeners();

    try {
      final apiKey = dotenv.env['GEMINI_API_KEY'] ?? "";
      final model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: apiKey);

      final prompt =
          """
      You are a study assistant for ${currentSubject.name}.
      STRICT CONTEXT FROM STUDENT NOTES: ${currentSubject.notesText}
      
      If the answer is not in the notes, say: "Not found in your notes for ${currentSubject.name}".
      Otherwise, provide a clear answer based on the notes.
      """;

      final content = [Content.text("$prompt \n\n User Question: $question")];
      final response = await model.generateContent(content);

      return response.text ?? "AI could not generate a response.";
    } catch (e) {
      return "AI Error: Check if Gemini API is enabled in Google Cloud Console.";
    } finally {
      isSearching = false;
      notifyListeners();
    }
  }

  // --- 3. QUIZ GENERATOR LOGIC (JSON SUPPORTED) ---
  Future<void> startQuiz() async {
    isSearching = true;
    notifyListeners();

    try {
      final apiKey = dotenv.env['GEMINI_API_KEY'] ?? "";
      final model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: apiKey);
      final currentSubject = subjects[selectedIndex];

      if (currentSubject.notesText.isEmpty) {
        throw "No notes found for this subject.";
      }

      final prompt =
          """
      You are an exam generator. Based ONLY on these notes: ${currentSubject.notesText}
      Generate a quiz in JSON format. Do not include markdown or backticks.
      
      Structure:
      {
        "questions": [
          {
            "question": "The question?",
            "options": ["A", "B", "C", "D"],
            "answer": "A",
            "explanation": "Why this is correct."
          }
        ]
      }
      """;

      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);

      if (response.text != null) {
        // Parse the raw string into a real list for the UI
        final Map<String, dynamic> data = jsonDecode(response.text!);
        quizQuestions = data['questions'];
        currentQuestionIndex = 0;
      }
    } catch (e) {
      debugPrint("Quiz Error: $e");
      quizQuestions = [];
    } finally {
      isSearching = false;
      notifyListeners();
    }
  }

  // --- 4. DATA SYNC LOGIC ---
  Future<void> syncDataFromFirestore() async {
    String? userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    for (int i = 0; i < 3; i++) {
      var doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('subjects')
          .doc('subject_${i + 1}')
          .get();

      if (doc.exists) {
        subjects[i].notesText = doc.data()?['notesText'] ?? "";
        var name = doc.data()?['fileName'];
        subjects[i].fileNames = name != null ? [name] : [];
      }
    }
    notifyListeners();
  }
}

class SubjectData {
  String name;
  String notesText = "";
  List<String> fileNames = [];
  SubjectData({required this.name});
}
