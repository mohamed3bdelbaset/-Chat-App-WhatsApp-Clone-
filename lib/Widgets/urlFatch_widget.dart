import 'package:cached_network_image/cached_network_image.dart';
import 'package:chat_app/Themes/config.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:html/parser.dart' as parser;
import 'package:http/http.dart' as http;

class UrlFetch_widget extends StatefulWidget {
  final String url;
  final bool inChat;
  const UrlFetch_widget({super.key, this.inChat = false, required this.url});

  @override
  State<UrlFetch_widget> createState() => _UrlFetch_widgetState();
}

class _UrlFetch_widgetState extends State<UrlFetch_widget> {
  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: fetchLinkPreview(widget.url),
      builder: (context, snapshot) => urlWidgetView(snapshot, widget.url),
    );
  }

  Future<Map<String, String>> fetchLinkPreview(String url) async {
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      var document = parser.parse(response.body);
      String? title =
          document
              .querySelector('meta[property="og:title"]')
              ?.attributes['content'] ??
          document.querySelector('title')?.text;
      String? description =
          document
              .querySelector('meta[property="og:url"]')
              ?.attributes['content'];
      String? image =
          document
              .querySelector('meta[property="og:image"]')
              ?.attributes['content'];

      return {'title': title!, 'description': description!, 'image': image!};
    } else {
      throw Exception('Failed to load URL data');
    }
  }

  Container urlWidgetView(
    AsyncSnapshot<Map<String, String>>? snapshot,
    String url,
  ) {
    return Container(
      margin:
          widget.inChat ? EdgeInsets.zero : EdgeInsets.fromLTRB(10, 0, 10, 5),
      decoration: BoxDecoration(color: Colors.black12.withAlpha(10)),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        onTap: () => launchUrl(Uri.parse(url)),
        leading:
            snapshot!.data != null
                ? CachedNetworkImage(
                  height: context.ScreenHeight / 15,
                  width: context.ScreenHeight / 15,
                  imageUrl: snapshot.data!['image']!,
                )
                : Container(
                  height: context.ScreenHeight / 15,
                  width: context.ScreenHeight / 15,
                  child: Icon(Icons.error_outline),
                ),

        title: Text(
          snapshot.data != null
              ? snapshot.data!['title']!.shorten(25)
              : url.shorten(60),
        ),
        subtitle:
            snapshot.data != null
                ? Text(snapshot.data!['description']!.shorten(80))
                : null,
      ),
    );
  }
}
