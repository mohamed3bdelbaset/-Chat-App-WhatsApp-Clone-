import 'dart:io';

import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';

class selected_widget extends StatefulWidget {
  final List<AssetEntity> images;
  final int index;
  final List<File> selectedImages;
  const selected_widget({
    super.key,
    required this.images,
    required this.index,
    required this.selectedImages,
  });

  @override
  State<selected_widget> createState() => _selected_widgetState();
}

class _selected_widgetState extends State<selected_widget> {
  File? bytes;
  @override
  void initState() {
    getImages();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    if (bytes != null)
      return GestureDetector(
        onTap: () {
          if (widget.selectedImages.contains(bytes)) {
            widget.selectedImages.remove(bytes!);
          } else {
            widget.selectedImages.add(bytes!);
          }
          setState(() {});
        },
        child: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: FileImage(bytes!),
                  fit: BoxFit.cover,
                ),
              ),
              alignment: Alignment.bottomRight,
              child:
                  widget.selectedImages.contains(bytes)
                      ? Container(
                        padding: EdgeInsets.all(8.0),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.green,
                        ),
                        child: Text(
                          (widget.selectedImages.indexWhere(
                                    (element) => element == bytes,
                                  ) +
                                  1)
                              .toString(),
                          style: TextStyle(color: Colors.white),
                        ),
                      )
                      : null,
            ),
            if (widget.selectedImages.contains(bytes))
              Container(color: Colors.black26),
          ],
        ),
      );
    return SizedBox();
  }

  Future getImages() async {
    bytes = await widget.images[widget.index].file;
    setState(() {});
  }
}
