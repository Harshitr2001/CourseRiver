import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

/// Shows a photo that was chosen but not sent yet.
class PickedImage extends StatefulWidget {
  const PickedImage(this.file, {super.key});

  final XFile file;

  @override
  State<PickedImage> createState() => _PickedImageState();
}

class _PickedImageState extends State<PickedImage> {
  late Future<Uint8List> _bytes = widget.file.readAsBytes();

  @override
  void didUpdateWidget(PickedImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.file != widget.file) _bytes = widget.file.readAsBytes();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _bytes,
      builder: (context, snapshot) => snapshot.hasData
          ? Image.memory(snapshot.requireData, fit: BoxFit.cover, semanticLabel: 'Chosen image')
          : const SizedBox.expand(),
    );
  }
}
