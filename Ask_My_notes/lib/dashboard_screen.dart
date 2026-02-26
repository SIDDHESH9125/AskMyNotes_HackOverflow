import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'app_state.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentNavIndex = 0;

  @override
  void initState() {
    super.initState();
    // Requirement #1: Fetch saved data from Firestore on load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AppState>(context, listen: false).syncDataFromFirestore();
    });
  }

  // Helper to switch between the main dashboard and other placeholder views
  Widget _getScreen(AppState appState) {
    switch (_currentNavIndex) {
      case 0:
        return _buildMainDashboard(appState);
      case 1:
        return const Center(child: Text("AI Insights & Analytics Coming Soon"));
      case 2:
        return _buildSettingsView();
      default:
        return _buildMainDashboard(appState);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          "Ask My Notes",
          style: TextStyle(
            color: Color(0xFF0D9488),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.grey),
            tooltip: "Logout",
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (mounted) Navigator.pushReplacementNamed(context, '/');
            },
          ),
          const Padding(
            padding: EdgeInsets.only(right: 16),
            child: CircleAvatar(child: Icon(Icons.person, size: 20)),
          ),
        ],
      ),
      body: _getScreen(appState),

      // WORKING BOTTOM NAVIGATION
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentNavIndex,
        onTap: (index) {
          setState(() {
            _currentNavIndex = index;
          });
        },
        selectedItemColor: const Color(0xFF0D9488),
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_rounded),
            label: 'Subjects',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics_outlined),
            label: 'Insights',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            label: 'Settings',
          ),
        ],
      ),

      // FLOATING ACTION BUTTON: Requirement #2 Quick Access
      floatingActionButton: _currentNavIndex == 0
          ? FloatingActionButton(
              onPressed: () => Navigator.pushNamed(context, '/chat'),
              backgroundColor: const Color(0xFF0D9488),
              child: const Icon(Icons.chat_bubble_outline, color: Colors.white),
            )
          : null,
    );
  }

  Widget _buildMainDashboard(AppState appState) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Your Subjects",
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const Text(
            "Manage your exactly three study scopes.",
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: ListView.separated(
              itemCount: 3, // Requirement #1: Fixed at 3
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final subject = appState.subjects[index];
                if (subject.notesText.isNotEmpty) {
                  return _buildActiveCard(
                    context,
                    appState,
                    index,
                    subject.name,
                    subject.fileNames.join(", "),
                    subject.fileNames.length,
                  );
                } else {
                  return _buildEmptySlot(context, subject.name, index);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveCard(
    BuildContext context,
    AppState state,
    int index,
    String title,
    String sub,
    int files,
  ) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xFFF0FDFA),
                child: Text("Σ", style: TextStyle(color: Color(0xFF0D9488))),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDFA),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  "$files Files",
                  style: const TextStyle(
                    color: Color(0xFF0D9488),
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          Text(
            sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.grey, fontSize: 13),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              state.setSelectedIndex(index); // Requirement #2: Set Scope
              Navigator.pushNamed(context, '/chat');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0D9488),
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              "Study Now",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptySlot(BuildContext context, String label, int index) {
    return GestureDetector(
      onTap: () =>
          Provider.of<AppState>(context, listen: false).uploadPDF(index),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFCBD5E1), width: 1.5),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.add_circle_outline,
              color: Color(0xFF64748B),
              size: 36,
            ),
            const SizedBox(height: 12),
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Color(0xFF1E293B),
              ),
            ),
            const Text(
              "Tap to upload study materials",
              style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsView() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          "Settings",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        ListTile(
          leading: const Icon(Icons.person_outline),
          title: const Text("Profile Name"),
          subtitle: const Text("Siddhesh"), //
          onTap: () {},
        ),
        const Divider(),
        const ListTile(
          leading: Icon(Icons.dark_mode_outlined),
          title: Text("Dark Mode"),
          trailing: Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}
