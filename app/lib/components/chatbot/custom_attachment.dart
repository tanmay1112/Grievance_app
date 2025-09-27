import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';

class CustomAttachment extends StatefulWidget {
  final Function(List<String>) onFilesSelected;
  const CustomAttachment({Key? key, required this.onFilesSelected})
      : super(key: key);

  @override
  State<CustomAttachment> createState() => _CustomAttachmentState();
}

class _CustomAttachmentState extends State<CustomAttachment> {
  List<File> selectedFiles = [];

  Future<void> pickImages() async {
    final picker = ImagePicker();
    final pickedFiles = await picker.pickMultiImage();
    if (pickedFiles != null && pickedFiles.isNotEmpty) {
      setState(() {
        selectedFiles.addAll(pickedFiles.map((pf) => File(pf.path)));
      });
    }
  }

  Future<void> pickDocuments() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx', 'txt', 'xls', 'xlsx'],
      allowMultiple: true,
    );
    if (result != null && result.files.isNotEmpty) {
      setState(() {
        selectedFiles.addAll(result.files
            .where((file) => file.path != null)
            .map((file) => File(file.path!)));
      });
    }
  }

  void removeFile(int index) {
    setState(() {
      selectedFiles.removeAt(index);
    });
  }

  void submitFiles() {
    if (selectedFiles.isNotEmpty) {
      widget.onFilesSelected(selectedFiles.map((f) => f.path).toList());
      setState(() {
        selectedFiles.clear();
      });
    }
  }

  void skipFiles() {
    widget.onFilesSelected(['skip']);
    setState(() {
      selectedFiles.clear();
    });
  }

  Widget buildAttachmentButton(
      {required IconData icon,
      required String label,
      required Color color,
      required VoidCallback onPressed}) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
      icon: Icon(icon),
      label: Text(label),
      onPressed: onPressed,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
                child: buildAttachmentButton(
              icon: Icons.image_rounded,
              label: "Images",
              color: Colors.green.shade700,
              onPressed: pickImages,
            )),
            const SizedBox(width: 12),
            Expanded(
                child: buildAttachmentButton(
              icon: Icons.description_rounded,
              label: "Documents",
              color: Colors.blue.shade700,
              onPressed: pickDocuments,
            )),
          ],
        ),
        const SizedBox(height: 16),
        if (selectedFiles.isNotEmpty)
          ...selectedFiles
              .asMap()
              .entries
              .map(
                (entry) => ListTile(
                  leading: Icon(
                    [
                      'jpg',
                      'jpeg',
                      'png',
                      'gif'
                    ].contains(entry.value.path.split('.').last.toLowerCase())
                        ? Icons.image_rounded
                        : Icons.description_rounded,
                  ),
                  title: Text(entry.value.path.split('/').last),
                  trailing: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => removeFile(entry.key),
                  ),
                ),
              )
              .toList(),
        if (selectedFiles.isNotEmpty)
          Row(
            children: [
              ElevatedButton(
                onPressed: skipFiles,
                child: const Text('Skip'),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: submitFiles,
                child: const Text('Submit'),
              ),
            ],
          ),
        if (selectedFiles.isEmpty)
          Row(
            children: [
              ElevatedButton(
                onPressed: skipFiles,
                child: const Text('Skip'),
              ),
            ],
          ),
      ],
    );
  }
}
