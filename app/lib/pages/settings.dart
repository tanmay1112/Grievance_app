import 'package:dpg_app/components/form/user_services.dart';
import 'package:dpg_app/components/settings/logout_section.dart';
import 'package:dpg_app/components/settings/profile.dart';
import 'package:dpg_app/pages/welcome_page.dart';
import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _isLoading = true;
  Map<String, dynamic> _userData = {};
  Map<String, bool> _preferences = {
    'notifications': true,
    'darkMode': false,
    'location': true,
    'biometric': false,
  };

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final userData = await UserService.getUserData();
      setState(() {
        _userData = userData;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackBar('Failed to load user data', Colors.red);
    }
  }

  void _updatePreference(String key, bool value) {
    setState(() {
      _preferences[key] = value;
    });
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: color),
    );
  }

  Future<void> _logout() async {
    await UserService.clearUserData();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const WelcomePage()),
      (route) => false,
    );
    _showSnackBar("Logged out successfully", Colors.green);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Settings',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  Profile(
                    userData: _userData,
                    onUpdate: _loadUserData,
                    showSnackBar: _showSnackBar,
                  ),
                  
                  LogoutSection(onLogout: _logout),
                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }
}