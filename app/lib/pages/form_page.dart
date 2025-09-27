import 'package:dpg_app/components/form/form_actions.dart';
import 'package:dpg_app/components/form/form_fields.dart';
import 'package:dpg_app/components/form/image_picker_section.dart';
import 'package:dpg_app/components/form/document_picker_section.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:dpg_app/services/api_services.dart';
import 'package:http_parser/http_parser.dart';
import 'package:geolocator/geolocator.dart';

class FormPage extends StatefulWidget {
  const FormPage({Key? key}) : super(key: key);

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  List<Map<String, dynamic>> _departments = [];
  String? _selectedDepartmentId;
  String? _selectedDepartmentName;
  bool _isLoadingDepartments = true;

  // Multi-image support + location
  List<File> _selectedImages = [];
  Position? _imageLocation;

  void _onImagesSelected(List<File> images, Position? location) {
    setState(() {
      _selectedImages = images;
      _imageLocation = location;
    });
  }

  // Multi-document support
  List<File> _selectedDocuments = [];
  void _onDocumentsSelected(List<File> documents) {
    setState(() {
      _selectedDocuments = documents;
    });
  }

  @override
  void initState() {
    super.initState();
    _fetchDepartments();
  }

  Future<void> _fetchDepartments() async {
    try {
      final response = await http.get(
        Uri.parse(
            'https://dpg-m7odk.ondigitalocean.app/api/server/api/departments'),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true && data['data'] is List) {
          setState(() {
            _departments = List<Map<String, dynamic>>.from(
              data['data'].map((dept) => {
                    'name': dept['name'] as String,
                    'id': dept['_id'] as String,
                  }),
            );
            _isLoadingDepartments = false;
          });
        } else {
          setState(() {
            _isLoadingDepartments = false;
          });
        }
      } else {
        setState(() {
          _isLoadingDepartments = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoadingDepartments = false;
      });
    }
  }

  void _onDepartmentChanged(String? value) {
    setState(() {
      _selectedDepartmentName = value;
      _selectedDepartmentId = _departments.firstWhere(
        (dept) => dept['name'] == value,
        orElse: () => {'id': null},
      )['id'];
    });
  }

  Future<void> _submitGrievance() async {
    if (_selectedDepartmentId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select a department"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (_formKey.currentState!.validate()) {
      final grievanceData = {
        'title': _titleController.text,
        'description': _descriptionController.text,
        'code': 'MOBILE',
        'channel': 'MOBILE',
        'department_text': _selectedDepartmentName,
        'department': _selectedDepartmentId,
        // Send location if available
        if (_imageLocation != null) ...{
          'latitude': _imageLocation!.latitude.toString(),
          'longitude': _imageLocation!.longitude.toString(),
        }
      };
      final formActions = FormActions(
        grievanceData: grievanceData,
        onSubmit: () {},
      );
      final grievanceId = await formActions.submitGrievance(context);
      if ((_selectedImages.isNotEmpty || _selectedDocuments.isNotEmpty) &&
          grievanceId != null) {
        await _uploadAttachments(grievanceId);
      }
    }
  }

  Future<void> _uploadAttachments(String grievanceId) async {
    final authToken = await ApiService.getToken();
    final url = Uri.parse(
        'https://dpg-m7odk.ondigitalocean.app/api/server/api/attachments');
    final request = http.MultipartRequest('POST', url)
      ..fields['grievance'] = grievanceId
      ..headers['Authorization'] = 'Bearer $authToken';

    for (var imageFile in _selectedImages) {
      request.files.add(
        await http.MultipartFile.fromPath(
          'supporting_documents',
          imageFile.path,
          contentType: MediaType('image', 'jpeg'),
        ),
      );
    }

    for (var docFile in _selectedDocuments) {
      request.files.add(
        await http.MultipartFile.fromPath(
          'supporting_documents',
          docFile.path,
          contentType: MediaType('application', 'octet-stream'),
        ),
      );
    }

    final response = await request.send();
    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Attachments uploaded successfully!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Attachment upload failed: ${response.statusCode}')),
      );
    }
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
          'File a Grievance',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  spreadRadius: 2,
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _isLoadingDepartments
                    ? const Center(child: CircularProgressIndicator())
                    : FormFields(
                        departments: _departments
                            .map((dept) => dept['name'] as String)
                            .toList(),
                        selectedDepartment: _selectedDepartmentName,
                        titleController: _titleController,
                        descriptionController: _descriptionController,
                        onDepartmentChanged: _onDepartmentChanged,
                      ),
                const SizedBox(height: 16),

                // Image Picker Section (with location)
                ImagePickerSection(
                  selectedImages: _selectedImages,
                  onImagesSelected: _onImagesSelected,
                ),
                if (_imageLocation != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    "Location: Lat=${_imageLocation!.latitude}, Lng=${_imageLocation!.longitude}",
                    style: const TextStyle(fontSize: 14, color: Colors.black87),
                  ),
                ],

                const SizedBox(height: 16),

                // Document Picker Section
                DocumentPickerSection(
                  selectedDocuments: _selectedDocuments,
                  onDocumentsSelected: _onDocumentsSelected,
                ),

                const SizedBox(height: 16),

                FormActions(
                  grievanceData: {
                    'title': _titleController.text,
                    'description': _descriptionController.text,
                    'code': 'MOBILE',
                    'channel': 'MOBILE',
                    'department_text': _selectedDepartmentName,
                    'department': _selectedDepartmentId,
                    if (_imageLocation != null) ...{
                      'latitude': _imageLocation!.latitude.toString(),
                      'longitude': _imageLocation!.longitude.toString(),
                    }
                  },
                  onSubmit: _submitGrievance,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}
