import 'package:chat_app/Themes/config.dart';
import 'package:chat_app/Widgets/custom_field.dart';
import 'package:flutter/material.dart';

class Appbar_widget extends StatelessWidget {
  final String title;
  final String hintText;
  final Function(String x)? onSubmit;
  const Appbar_widget({
    super.key,
    required this.title,
    required this.hintText,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: MediaQuery.of(context).size.height / 8,
      title: Text(title, style: TextStyle(fontSize: context.LargeFont * 1.8)),
      bottom: AppBar(
        title: Padding(
          padding: const EdgeInsets.only(left: 5, right: 5),
          child: Custom_filed(
            fieldmodel(
              hinttext: hintText,
              onSubmit: onSubmit,
              onChange: onSubmit,
              borderRadius: 10,
            ),
          ),
        ),
      ),
    );
  }
}
