import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:io';

class ImagePickerSection extends StatelessWidget {
  final List<File> selectedImages;
  final Function(List<File>, Position?) onImagesSelected; // 🔹 Updated callback

  const ImagePickerSection({
    Key? key,
    required this.selectedImages,
    required this.onImagesSelected,
  }) : super(key: key);

  Future<void> showImagePickerOptions(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Choose from Gallery'),
                onTap: () async {
                  Navigator.pop(context);
                  final ImagePicker picker = ImagePicker();
                  final List<XFile>? pickedFiles =
                      await picker.pickMultiImage();
                  if (pickedFiles != null && pickedFiles.isNotEmpty) {
                    // 🔹 Get current location
                    final Position? position = await _getCurrentLocation();

                    // 🔹 Pass images + location back
                    onImagesSelected(
                      pickedFiles.map((xfile) => File(xfile.path)).toList(),
                      position,
                    );
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<Position?> _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return null;
    }
    if (permission == LocationPermission.deniedForever) return null;

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Images",
          style: TextStyle(
              fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black87),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => showImagePickerOptions(context),
          child: Container(
            width: double.infinity,
            height: 160,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.blue.withOpacity(0.3), width: 2),
              borderRadius: BorderRadius.circular(12),
              color: Colors.blue.withOpacity(0.05),
            ),
            child: selectedImages.isNotEmpty
                ? ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: selectedImages.length,
                    itemBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.file(
                          selectedImages[index],
                          width: 120,
                          height: 120,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  )
                : buildImagePlaceholder(),
          ),
        ),
      ],
    );
  }

  Widget buildImagePlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.blue.withOpacity(0.1),
          ),
          child: const Icon(Icons.image_outlined, color: Colors.blue, size: 32),
        ),
        const SizedBox(height: 12),
        const Text("Tap to upload Images",
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        const Text("Optional",
            style: TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}
