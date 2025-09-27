import 'package:dpg_app/components/grievance/grievance.dart';
import 'package:dpg_app/components/grievance/grievance_card.dart';
import 'package:dpg_app/components/grievance/grievance_search_bar.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';


class TrackGrievance extends StatefulWidget {
  const TrackGrievance({Key? key}) : super(key: key);

  @override
  State<TrackGrievance> createState() => _TrackGrievanceState();
}

class _TrackGrievanceState extends State<TrackGrievance> {
  List<Grievance> grievances = [];
  bool isLoading = false;
  String? errorMessage;

  Future<void> searchGrievance(String trackingId) async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await http.get(
        Uri.parse(
            'https://your-api-endpoint.com/api/grievances/search?tracking_id=$trackingId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        if (jsonData['success']) {
          setState(() {
            grievances = [Grievance.fromJson(jsonData['data'])];
            isLoading = false;
          });
        } else {
          setState(() {
            errorMessage =
                jsonData['message'] ?? 'Failed to fetch grievance';
            isLoading = false;
          });
        }
      } else {
        setState(() {
          errorMessage = 'Failed to fetch grievance. Please try again.';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Network error. Please check your connection.';
        isLoading = false;
      });
    }
  }

  void clearSearch() {
    setState(() {
      grievances.clear();
      errorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Track Grievance',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.amber[800],
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          GrievanceSearchBar(
            onSearch: searchGrievance,
            onClear: clearSearch,
            isLoading: isLoading,
          ),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage != null) {
      return Center(child: Text(errorMessage!));
    }

    if (grievances.isEmpty) {
      return const Center(
        child: Text('Enter a tracking ID to search for grievances'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 20),
      itemCount: grievances.length,
      itemBuilder: (context, index) {
        return GrievanceCard(grievance: grievances[index]);
      },
    );
  }
}
