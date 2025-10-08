library config.globals;

import 'package:chat_app/Model/messages_model.dart';
import 'package:chat_app/Widgets/responsive_widget.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

extension BuildContextHelper on BuildContext {
  double get ScreenHeight => MediaQuery.of(this).size.height;
  double get ScreenWidth => MediaQuery.of(this).size.width;

  double get LargeFont => largetext(MediaQuery.of(this).size.height);
  double get MiddleFont => middletext(MediaQuery.of(this).size.height);
  double get SmallFont => smalltext(MediaQuery.of(this).size.height);
  double get IconSize => iconSize(MediaQuery.of(this).size.height);

  bool get isDark => MediaQuery.of(this).platformBrightness == Brightness.dark;
  Color get defaultColor => Theme.of(this).textTheme.titleLarge!.color!;

  Color messageColor(bool isMe) =>
      isMe
          ? this.isDark
              ? Color(0xff134d37).withAlpha(230)
              : Color(0xffd8fdd2)
          : this.isDark
          ? Color(0xff242625)
          : Color(0xffffffff);
}

extension StringHelper on String {
  bool get isMe => this == FirebaseAuth.instance.currentUser!.uid;
  String shorten(int len) =>
      this.length > len ? this.substring(0, len) + '...' : this;

  bool get isRtl => Bidi.detectRtlDirectionality(this);
}

extension IntHelper on int {
  String get formatDateTime =>
      DateFormat('hh:mm a').format(DateTime.fromMillisecondsSinceEpoch(this));

  String get formatHour {
    DateTime date = DateTime.fromMillisecondsSinceEpoch(this);
    Duration difference = DateTime.now().difference(date);
    if (difference.inSeconds < 60) {
      return 'Now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else {
      return '${difference.inHours}h ago';
    }
  }
}

extension ListHelper on List {
  bool usersIsDo(String Contact) =>
      this.any((element) => element['uid'] == Contact);
}

extension DateTimeHelper on DateTime {
  String formatDate({bool showHour = false}) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(Duration(days: 1));
    final msgDate = DateTime(this.year, this.month, this.day);

    if (msgDate == today) {
      if (showHour)
        return DateFormat('hh:mm a').format(this);
      else
        return "Today";
    }
    if (msgDate == yesterday) return "Yesterday";
    if (now.difference(msgDate).inDays < 7)
      return DateFormat('EEEE').format(msgDate);
    if (now.difference(msgDate).inDays > 360)
      return DateFormat('dd MMM yyyy').format(msgDate);
    return DateFormat('EE, d MMM').format(msgDate);
  }
}

extension msgModelHelper on MessagesModel {
  String get formatMsgType {
    if (this.Type == 'Record') {
      return '🎙️ ${this.RecordDuration}';
    } else if (this.Type == 'Sticker') {
      return '🗿 Sticker';
    } else if (this.Type == 'Video') {
      return '🎥 Video';
      // } else if (this.Type == 'Photo') {
      //   return '📷 Image';
    } else if (this.Type == 'Media') {
      if (this.Text == '') {
        return '📷 ${this.Media!.length > 1 ? this.Media!.length : ''} Image';
      } else {
        return this.Text;
      }
    } else {
      return this.Text;
    }
  }
}

extension durationHelper on Duration {
  String get format {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(this.inHours.remainder(24));
    final minutes = twoDigits(this.inMinutes.remainder(60));
    final seconds = twoDigits(this.inSeconds.remainder(60));
    return '${this.inHours > 1 ? '$hours:' : ''}$minutes:$seconds';
  }
}
