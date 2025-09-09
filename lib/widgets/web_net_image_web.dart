// ignore_for_file: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:ui';
import 'dart:ui_web';

import 'package:flutter/material.dart';

class WebNetImage extends StatefulWidget {
  final String url;
  final BoxFit fit;
  final double? width;
  final double? height;

  const WebNetImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
  });

  @override
  State<WebNetImage> createState() => _WebNetImageState();
}

class _WebNetImageState extends State<WebNetImage> {
  static int _seq = 0;
  late final String _viewType;

  @override
  void initState() {
    super.initState();
    _viewType = 'web-net-image-${_seq++}-${widget.url.hashCode}';

    final safeUrl = Uri.encodeFull(widget.url.trim());

    platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
      final container = html.DivElement()
        ..style.width = widget.width != null ? '${widget.width}px' : '100%'
        ..style.height = widget.height != null ? '${widget.height}px' : '100%'
        ..style.display = 'flex'
        ..style.alignItems = 'center'
        ..style.justifyContent = 'center'
        ..style.overflow = 'hidden'
        ..style.backgroundColor = 'transparent';

      // placeholder simples
      container.append(html.DivElement()
        ..text = 'Carregando...'
        ..style.fontSize = '12px'
        ..style.color = '#666');

      final img = html.ImageElement()
        ..src = safeUrl
        ..referrerPolicy = 'no-referrer'
        ..crossOrigin = 'anonymous'
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.objectFit = _fitToCss(widget.fit);

      img.onLoad.listen((_) {
        container.children
          ..clear()
          ..add(img);
      });

      img.onError.listen((_) {
        container.children
          ..clear()
          ..add(html.DivElement()
            ..text = 'Erro ao carregar imagem'
            ..style.fontSize = '12px'
            ..style.color = '#c00'
            ..style.textAlign = 'center');
      });

      return container;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: HtmlElementView(viewType: _viewType),
    );
  }

  String _fitToCss(BoxFit fit) {
    switch (fit) {
      case BoxFit.cover:
        return 'cover';
      case BoxFit.fill:
        return 'fill';
      case BoxFit.contain:
      case BoxFit.fitWidth:
      case BoxFit.fitHeight:
      case BoxFit.none:
      case BoxFit.scaleDown:
      default:
        return 'contain';
    }
  }
}
