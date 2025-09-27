import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';

class DocumentPickerSection extends StatelessWidget {
  final List<File> selectedDocuments;
  final Function(List<File>) onDocumentsSelected;

  const DocumentPickerSection({
    Key? key,
    required this.selectedDocuments,
    required this.onDocumentsSelected,
  }) : super(key: key);

  Future<void> pickDocuments(BuildContext context) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: [
        'pdf',
        'doc',
        'docx',
        'xls',
        'xlsx',
        'txt'
      ], // common document formats
    );

    if (result != null) {
      List<File> files = result.paths.map((path) => File(path!)).toList();
      onDocumentsSelected(files);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Documents",
          style: TextStyle(
              fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black87),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => pickDocuments(context),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.blue.withOpacity(0.3), width: 2),
              borderRadius: BorderRadius.circular(12),
              color: Colors.blue.withOpacity(0.05),
            ),
            child: selectedDocuments.isNotEmpty
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: selectedDocuments.map((file) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            const Icon(Icons.insert_drive_file,
                                color: Colors.blue),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                file.path.split('/').last,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.blue.withOpacity(0.1),
                        ),
                        child: const Icon(Icons.attach_file_outlined,
                            color: Colors.blue, size: 32),
                      ),
                      const SizedBox(height: 12),
                      const Text("Tap to upload Documents",
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w500)),
                      const Text("Optional",
                          style: TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}
