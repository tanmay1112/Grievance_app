import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:dpg_app/services/api_services.dart';

class FormActions extends StatelessWidget {
  final VoidCallback onSubmit;
  final Map<String, dynamic> grievanceData; // Add this to pass form data

  const FormActions({
    Key? key,
    required this.onSubmit,
    required this.grievanceData,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Info Notice
        _buildInfoNotice(),
        const SizedBox(height: 20),

        // Submit Button
        _buildSubmitButton(),
      ],
    );
  }

  Widget _buildInfoNotice() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.amber[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.amber[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.amber[700], size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Your grievance will be reviewed within 7 business days. You will receive updates via email.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.amber[800],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<String?> submitGrievance(BuildContext context) async {
    showLoadingDialog(context);
    try {
      final authToken = await ApiService.getToken();
      final response = await http.post(
        Uri.parse(
            'https://dpg-m7odk.ondigitalocean.app/api/server/api/grievances'),
        headers: {
          'Content-Type': 'application/json',
          if (authToken != null) 'Authorization': 'Bearer $authToken',
        },
        body: jsonEncode(grievanceData),
      );
      hideLoadingDialog(context);
      final respJson = jsonDecode(response.body);
      if (response.statusCode == 200 && respJson['success'] == true) {
        final grievanceId = respJson['data']?['_id'];
        final message =
            respJson['message'] ?? "Grievance submitted successfully.";
        // Show the message in a dialog
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Submission Status'),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
        );
        return grievanceId;
      } else {
        _showErrorDialog(context, respJson['message'] ?? response.body);
        return null;
      }
    } catch (e) {
      hideLoadingDialog(context);
      _showErrorDialog(context, e.toString());
      return null;
    }
  }

  void _showErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Error'),
          content: Text(message),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: onSubmit,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.black87,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.send, size: 20),
            SizedBox(width: 8),
            Text(
              'Submit Grievance',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Static methods for dialog management
  static void showLoadingDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const Center(child: CircularProgressIndicator());
      },
    );
  }

  static void hideLoadingDialog(BuildContext context) {
    Navigator.pop(context);
  }

  static void showSuccessDialog(BuildContext context,
      {required VoidCallback onOkPressed}) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Success'),
          content: const Text(
              'Your grievance has been submitted successfully. You will receive an acknowledgment email shortly.'),
          actions: [
            ElevatedButton(
              onPressed: onOkPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black87,
                foregroundColor: Colors.white,
              ),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }
}
