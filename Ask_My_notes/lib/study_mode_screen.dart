import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_state.dart';

class StudyModeScreen extends StatefulWidget {
  const StudyModeScreen({super.key});

  @override
  State<StudyModeScreen> createState() => _StudyModeScreenState();
}

class _StudyModeScreenState extends State<StudyModeScreen> {
  int currentStep = 1; // Tracks progress (1 of 8 total questions)

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context, listen: false);
    final subject = appState.subjects[appState.selectedIndex];

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF5D5FEF)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          children: [
            const Text(
              "STUDY MODE",
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey,
                letterSpacing: 1.2,
              ),
            ),
            Text(
              subject.name,
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: FutureBuilder<void>(
        future: appState.startQuiz(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Color(0xFF5D5FEF)),
                  SizedBox(height: 20),
                  Text(
                    "AI is generating your custom quiz...",
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildProgressBar(),
                const SizedBox(height: 30),
                _buildQuestionHeader(),
                const SizedBox(height: 16),
                _buildQuizCard("No content found."),
                const SizedBox(height: 30),
                _buildLockedSection(),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: _buildBottomAction(),
    );
  }

  Widget _buildProgressBar() {
    double progress = currentStep / 8; // 5 MCQs + 3 Short Answers
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "QUIZ PROGRESS",
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFF5D5FEF),
              ),
            ),
            Text(
              "${(progress * 100).toInt()}% Complete",
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: const Color(0xFFE2E8F0),
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF5D5FEF)),
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          currentStep <= 5
              ? "MULTIPLE CHOICE ($currentStep OF 5)"
              : "SHORT ANSWER (${currentStep - 5} OF 3)",
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
        TextButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.description_outlined, size: 14),
          label: const Text("VIEW SOURCE"),
          style: TextButton.styleFrom(
            backgroundColor: const Color(0xFFF5F3FF),
            foregroundColor: const Color(0xFF5D5FEF),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuizCard(String content) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Text(content, style: const TextStyle(fontSize: 15, height: 1.6)),
    );
  }

  Widget _buildLockedSection() {
    return Opacity(
      opacity: currentStep <= 5 ? 0.5 : 1.0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                "SHORT ANSWER SECTION",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
              if (currentStep <= 5) ...[
                const SizedBox(width: 8),
                const Icon(Icons.lock_outline, size: 14, color: Colors.grey),
              ],
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            "Complete all MCQs to unlock deep-dive questions.",
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomAction() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFF1F5F9))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "QUESTION TYPE",
                style: TextStyle(fontSize: 10, color: Colors.grey),
              ),
              Text(
                "AI-Generated",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          ElevatedButton(
            onPressed: () {
              if (currentStep < 8) {
                setState(() => currentStep++);
              } else {
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF5D5FEF),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            child: Row(
              children: [
                Text(
                  currentStep < 8 ? "Next Question" : "Finish Quiz",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward, color: Colors.white, size: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
