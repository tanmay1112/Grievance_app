import 'package:flutter/material.dart';
import 'package:dpg_app/components/home/my_textfield.dart';

class FormFields extends StatelessWidget {
  final List<String> departments;
  final String? selectedDepartment;
  final TextEditingController titleController;
  final TextEditingController descriptionController;
  final ValueChanged<String?> onDepartmentChanged;

  const FormFields({
    Key? key,
    required this.departments,
    required this.selectedDepartment,
    required this.titleController,
    required this.descriptionController,
    required this.onDepartmentChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Department Dropdown
        _buildDepartmentDropdown(),
        const SizedBox(height: 16),

        // Title Field
        MyTextfield(
          label: 'Grievance Title',
          hint: 'Enter a brief title for your grievance',
          controller: titleController,
          isRequired: true,
        ),
        const SizedBox(height: 16),

        // Description Field
        _buildDescriptionField(),
      ],
    );
  }

  Widget _buildDepartmentDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Department *',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: selectedDepartment,
          decoration: InputDecoration(
            hintText: 'Select the relevant department',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 16),
          ),
          items: departments.map((String department) {
            return DropdownMenuItem<String>(
              value: department,
              child: Text(department),
            );
          }).toList(),
          onChanged: onDepartmentChanged,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please select a department';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildDescriptionField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Description *',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: descriptionController,
          maxLines: 6,
          decoration: InputDecoration(
            hintText: 'Describe your grievance in detail...',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please provide a description';
            }
            if (value.trim().length < 10) {
              return 'Description must be at least 10 characters';
            }
            return null;
          },
        ),
      ],
    );
  }
}