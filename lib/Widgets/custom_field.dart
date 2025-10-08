import 'package:chat_app/Themes/config.dart';
import 'package:flutter/material.dart';

enum Fieldtype { email, password, text, phone }

class fieldmodel {
  final String? labelText;
  final Widget? icon;
  final Widget? suffixIcon;
  final TextInputType? texttype;
  final TextInputAction? actiontype;
  TextEditingController? controller;
  bool issecure;
  bool autofocus;
  final Fieldtype? fieldtype;
  bool expands;
  bool enabled;
  final Key? key;
  final int? maxLines;
  final int? lenght;
  final Function(String x)? onSubmit;
  final Function(String x)? onChange;
  final Function()? onTap;
  final Color disabledBorder;
  final Color enabledBorder;
  final double borderRadius;
  final String? hinttext;

  fieldmodel({
    this.icon,
    this.suffixIcon,
    this.labelText,
    this.texttype = TextInputType.text,
    this.controller,
    this.actiontype = TextInputAction.next,
    this.issecure = false,
    this.autofocus = false,
    this.fieldtype = Fieldtype.text,
    this.enabled = true,
    this.expands = false,
    this.disabledBorder = Colors.grey,
    this.enabledBorder = Colors.grey,
    this.borderRadius = 0,
    this.key,
    this.lenght,
    this.maxLines = 1,
    this.onSubmit,
    this.onChange,
    this.hinttext,
    this.onTap,
  });
}

class Custom_filed extends StatefulWidget {
  final fieldmodel model;
  const Custom_filed(this.model, {super.key});

  @override
  State<Custom_filed> createState() => _custom_filedState();
}

class _custom_filedState extends State<Custom_filed> {
  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: widget.model.key,
      validator: (x) {
        if (x!.isEmpty) {
          return 'some field requird';
        }
        return null;
      },
      decoration: InputDecoration(
        border: filedborder(Colors.transparent, widget.model.borderRadius),
        enabledBorder: filedborder(
          widget.model.enabledBorder,
          widget.model.borderRadius,
        ),
        disabledBorder: filedborder(
          widget.model.disabledBorder,
          widget.model.borderRadius,
        ),
        focusedBorder: filedborder(
          widget.model.enabledBorder,
          widget.model.borderRadius,
        ),
        errorBorder: filedborder(
          widget.model.enabledBorder,
          widget.model.borderRadius,
        ),
        prefixIcon: widget.model.icon,
        labelText: widget.model.labelText,
        labelStyle: TextStyle(color: Colors.grey, fontSize: context.MiddleFont),
        hintText: widget.model.hinttext,
        hintStyle: TextStyle(fontSize: context.MiddleFont),
        suffixIcon:
            widget.model.fieldtype == Fieldtype.password
                ? IconButton(
                  onPressed: () {
                    setState(() {
                      widget.model.issecure = !widget.model.issecure;
                    });
                  },
                  icon: Icon(Icons.remove_red_eye_outlined),
                  iconSize: context.IconSize,
                  color: Colors.grey,
                )
                : widget.model.suffixIcon,
      ),
      keyboardType: widget.model.texttype,
      textInputAction: widget.model.actiontype,
      controller: widget.model.controller,
      obscureText: widget.model.issecure,
      enabled: widget.model.enabled,
      maxLength: widget.model.lenght,
      expands: widget.model.expands,
      maxLines: widget.model.maxLines,
      onTapOutside: (event) => FocusManager.instance.primaryFocus!.unfocus(),
      onFieldSubmitted: widget.model.onSubmit,
      onChanged: widget.model.onChange,
      onTap: widget.model.onTap,
      autofocus: widget.model.autofocus,
    );
  }
}

OutlineInputBorder filedborder(Color color, double borderRadius) {
  return OutlineInputBorder(
    borderRadius: BorderRadius.circular(borderRadius),
    borderSide: BorderSide(color: color, width: 1.0),
  );
}
