import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import 'runtime_asset_archive.dart';

/// Dynamic data supplied before a print animation starts.
/// Avatar bytes are deliberately separate from M1 PrintJob persistence.
class PrinterCardArtworkInput {
  const PrinterCardArtworkInput({
    required this.templateId,
    required this.avatarBytes,
    required this.displayName,
    this.gratitudeText = '',
    this.followText = '',
  });

  final String templateId;
  final Uint8List avatarBytes;
  final String displayName;
  final String gratitudeText;
  final String followText;
}

/// Dynamic copy for one approved Dedication V2 page.
class PrinterDedicationArtworkInput {
  const PrinterDedicationArtworkInput({
    required this.templateId,
    required this.headline,
    required this.message,
    required this.recipientName,
  });

  final String templateId;
  final String headline;
  final String message;
  final String recipientName;
}

class PreparedFreeSmallSheet {
  PreparedFreeSmallSheet({
    required this.artwork,
    required this.expectedSlotCount,
    required List<PrinterFreeSmallSlotGeometry> slots,
  }) : slots = List<PrinterFreeSmallSlotGeometry>.unmodifiable(slots) {
    if (expectedSlotCount <= 0 || this.slots.length > expectedSlotCount) {
      throw ArgumentError('Invalid physical sheet slot count.');
    }
  }

  final ui.Image artwork;
  final int expectedSlotCount;
  final List<PrinterFreeSmallSlotGeometry> slots;

  void dispose() => artwork.dispose();
}

class PrinterFreeSmallSlotGeometry {
  PrinterFreeSmallSlotGeometry({
    required this.slotIndex,
    required this.transform,
    required List<ui.Offset> targetQuad,
    required this.frameRect,
    required this.scanRect,
    required this.nameRect,
    this.footerRect,
    required this.frameStrokeWidth,
    required this.innerAccentWidth,
  }) : targetQuad = List<ui.Offset>.unmodifiable(targetQuad) {
    if (slotIndex < 0 || this.targetQuad.length != 4 || frameRect.isEmpty ||
        scanRect.isEmpty ||
        nameRect.isEmpty ||
        (footerRect?.isEmpty ?? false) ||
        frameStrokeWidth <= 0 ||
        innerAccentWidth <= 0) {
      throw ArgumentError('Invalid Free/Small slot print geometry.');
    }
  }

  final int slotIndex;
  final PrinterProjectiveTransform transform;
  final List<ui.Offset> targetQuad;
  final ui.Rect frameRect;
  final ui.Rect scanRect;
  final ui.Rect nameRect;
  final ui.Rect? footerRect;
  final double frameStrokeWidth;
  final double innerAccentWidth;

  ui.Offset projectPoint(ui.Offset point) => transform.transformPoint(point);

  ui.Path projectRectPath(ui.Rect rect) {
    final points = <ui.Offset>[
      projectPoint(rect.topLeft),
      projectPoint(rect.topRight),
      projectPoint(rect.bottomRight),
      projectPoint(rect.bottomLeft),
    ];
    return ui.Path()
      ..moveTo(points[0].dx, points[0].dy)
      ..lineTo(points[1].dx, points[1].dy)
      ..lineTo(points[2].dx, points[2].dy)
      ..lineTo(points[3].dx, points[3].dy)
      ..close();
  }

  /// Full reveal extent includes enabled footer text below the frame.
  ui.Path get projectedCardPath {
    final footer = footerRect;
    final contentRect =
        footer == null ? frameRect : frameRect.expandToInclude(footer);
    return projectRectPath(contentRect);
  }
}

/// Builds transparent, perspective-projected 1536 x 1536 artwork rasters.
///
/// All JSON reads, image decoding, text layout, avatar masking and projection
/// happen here, before the image is passed to PrinterStageFrame. The Canvas
/// stage only draws the prepared image and may clip it for reveal.
class PrinterArtworkComposer {
  PrinterArtworkComposer(this.archive);

  static const int stageDimension = 1536;
  static const String _mappingPath =
      'layout/mapping/PFP_NewPaper_Layout_Mapping_Revision_v3.json';

  final RuntimeAssetArchive archive;

  static const Set<String> _freeSmallTemplates = {
    '01_free_classic',
    '02_small_rose',
    '03_small_ribbon',
  };

  static const Set<String> _giftTemplates = {
    '04_large_spotlight',
    '05_large_comet',
    '06_very_large_emerald',
    '07_very_large_diamond',
    '08_super_ruby_crown',
    '09_super_ruby_flourish',
  };

  static const Set<String> _dedicationTemplates = {
    '10_dedication_large',
    '11_dedication_very_large',
    '12_dedication_super',
  };

  /// Composes a full T1-T6 sheet as one raster, preserving its global mapping.
  Future<ui.Image> prepareFreeSmallSheet({
    required String sheetTemplateId,
    required List<PrinterCardArtworkInput> cards,
  }) async {
    final prepared = await prepareFreeSmallSheetWithGeometry(
      sheetTemplateId: sheetTemplateId,
      cards: cards,
    );
    return prepared.artwork;
  }

  /// Prepares the same single sheet raster plus the per-slot print geometry.
  /// The sheet raster remains global; slot metadata is only for the reveal mask
  /// and for positioning the printhead over the selected physical slot.
  Future<PreparedFreeSmallSheet> prepareFreeSmallSheetWithGeometry({
    required String sheetTemplateId,
    required List<PrinterCardArtworkInput> cards,
  }) async {
    if (!RegExp(r'^T[1-6]$').hasMatch(sheetTemplateId)) {
      throw ArgumentError.value(sheetTemplateId, 'sheetTemplateId');
    }
    if (cards.isEmpty) {
      throw ArgumentError.value(
        cards,
        'cards',
        'A sheet needs at least one card.',
      );
    }
    if (cards.any((card) => !_freeSmallTemplates.contains(card.templateId))) {
      throw ArgumentError('T1-T6 sheets only accept Free/Small card profiles.');
    }

    final mapping = archive.readJson(_mappingPath);
    final freeSmall = _asMap(mapping['free_small_patterns']);
    final patterns = _asMap(freeSmall['patterns']);
    final pattern = _asMap(patterns[sheetTemplateId]);
    final slots = pattern['slots'] as List<dynamic>;
    if (cards.length > slots.length) {
      throw ArgumentError(
        'More cards were supplied than the selected sheet holds.',
      );
    }

    final sourceFrameValues =
        (freeSmall['frame_source_rect_px'] as List<dynamic>)
            .map((value) => _number(value))
            .toList(growable: false);
    if (sourceFrameValues.length != 4) {
      throw FormatException('Invalid Free/Small source frame rectangle.');
    }
    final sourceFrameRect = ui.Rect.fromLTRB(
      sourceFrameValues[0],
      sourceFrameValues[1],
      sourceFrameValues[2],
      sourceFrameValues[3],
    );

    final layoutCache = <String, Map<String, dynamic>>{};
    final geometries = <PrinterFreeSmallSlotGeometry>[];
    final artwork = await _rasterizeAsync(
      stageDimension,
      stageDimension,
      (canvas) async {
        for (var index = 0; index < cards.length; index++) {
          final card = cards[index];
          final layout = layoutCache.putIfAbsent(
            card.templateId,
            () => archive.readJson(
              'layout/master/' + card.templateId + '.layout.json',
            ),
          );
          final frame = _asMap(layout['frame']);
          final avatar = _asMap(layout['avatar']);
          final displayName = _asMap(layout['display_name']);
          final footer = _asMap(layout['footer']);
          final frameRect = ui.Rect.fromLTWH(
            _number(frame['x']),
            _number(frame['y']),
            _number(frame['width']),
            _number(frame['height']),
          );
          final avatarCenter = ui.Offset(
            _number(avatar['cx']),
            _number(avatar['cy']),
          );
          final avatarRadius = _number(avatar['radius_px']);
          final strokeWidth = _number(frame['stroke_width_px']);
          final accentWidth = _number(frame['inner_accent_width_px']);

          // Match the same text-zone bounds used in _composeMainCard().
          final ringBottom = avatarCenter.dy + avatarRadius + 19;
          final footerTop = footer['enabled'] == true
              ? _number(footer['y'])
              : frameRect.bottom;
          final nameZoneTop = ringBottom + 18;
          final nameZoneBottom =
              math.min(frameRect.bottom, footerTop).toDouble() - 18;
          final frameInset = math
              .max(24.0, 14 + accentWidth / 2 + 3)
              .toDouble();
          final scanRect = ui.Rect.fromLTRB(
            frameRect.left + frameInset,
            frameRect.top + frameInset,
            frameRect.right - frameInset,
            math
                .min(nameZoneTop - 12, frameRect.bottom - frameInset)
                .toDouble(),
          );
          final nameHalfWidth = _number(displayName['max_width']) / 2;
          final nameRect = ui.Rect.fromLTRB(
            _number(displayName['center_x']) - nameHalfWidth,
            nameZoneTop,
            _number(displayName['center_x']) + nameHalfWidth,
            nameZoneBottom,
          ).intersect(frameRect.deflate(2));
          final pageSize = _pageSize(layout, card.templateId);
          final footerRect = footer['enabled'] == true
              ? ui.Rect.fromLTRB(
                  frameRect.left + frameInset,
                  _number(footer['y']) + 18,
                  frameRect.right - frameInset,
                  pageSize.height - 18,
                )
              : null;
          if (frameRect.isEmpty ||
              scanRect.isEmpty ||
              nameRect.isEmpty ||
              (footerRect != null && footerRect.isEmpty) ||
              strokeWidth <= 0 ||
              accentWidth <= 0 ||
              avatarRadius <= 0) {
            throw FormatException(
              'Invalid Free/Small print zones for ' + card.templateId + '.',
            );
          }

          final slot = _asMap(slots[index]);
          final targetQuad = _readQuad(
            slot['target_frame_quad_new_background_px'],
          );
          final transform = PrinterProjectiveTransform.fromRectToQuad(
            sourceFrameRect,
            targetQuad,
          );
          geometries.add(
            PrinterFreeSmallSlotGeometry(
              slotIndex: index,
              transform: transform,
              targetQuad: targetQuad,
              frameRect: frameRect,
              scanRect: scanRect,
              nameRect: nameRect,
              footerRect: footerRect,
              frameStrokeWidth: strokeWidth,
              innerAccentWidth: accentWidth,
            ),
          );

          final page = await _composeMainCard(layout, card);
          try {
            _drawProjectedPage(canvas, page, transform.matrix4);
          } finally {
            page.dispose();
          }
        }
      },
    );
    return PreparedFreeSmallSheet(
      artwork: artwork,
      expectedSlotCount: slots.length,
      slots: geometries,
    );
  }

  /// Composes one Large+/Very Large/Super standalone gift page.
  Future<ui.Image> prepareStandaloneGift(PrinterCardArtworkInput input) async {
    if (!_giftTemplates.contains(input.templateId)) {
      throw ArgumentError.value(input.templateId, 'templateId');
    }
    final mapping = archive.readJson(_mappingPath);
    final profile = _findProfile(
      mapping['large_plus_profiles'] as List<dynamic>,
      input.templateId,
    );
    final layout = archive.readJson(
      'layout/master/' + input.templateId + '.layout.json',
    );
    final page = await _composeMainCard(layout, input);
    try {
      final size = _pageSize(layout, input.templateId);
      final transform = PrinterProjectiveTransform.fromRectToQuad(
        ui.Rect.fromLTWH(0, 0, size.width, size.height),
        _readQuad(profile['target_artboard_quad_px']),
      );
      return await _renderStage([
        _ProjectedArtworkPage(image: page, transform: transform.matrix4),
      ]);
    } finally {
      page.dispose();
    }
  }

  /// Composes one approved Dedication V2 page without a frame or avatar.
  Future<ui.Image> prepareDedication(
    PrinterDedicationArtworkInput input,
  ) async {
    if (!_dedicationTemplates.contains(input.templateId)) {
      throw ArgumentError.value(input.templateId, 'templateId');
    }
    final mapping = archive.readJson(_mappingPath);
    final profile = _findProfile(
      mapping['dedication_profiles'] as List<dynamic>,
      input.templateId,
    );
    final layout = archive.readJson(
      'layout/master/' + input.templateId + '.layout.json',
    );
    final artboard = _asMap(layout['artboard']);
    final width = _integer(artboard['width']);
    final height = _integer(artboard['height']);
    final ornamentLayout = _asMap(layout['ornament']);
    final ornament = await archive.decodeImage(
      'art_layers/dedication/' + input.templateId + '.webp',
    );

    ui.Image? page;
    try {
      final content = _asMap(layout['content']);
      final headline = _asMap(content['headline']);
      final message = _asMap(content['message']);
      final recipient = _asMap(content['recipient_name']);
      final baselineLines = (message['baseline_lines'] as List<dynamic>)
          .map(_number)
          .toList(growable: false);
      if (baselineLines.length != 2 || baselineLines[1] <= baselineLines[0]) {
        throw FormatException(
          'Dedication message requires two increasing approved baseline anchors.',
        );
      }

      final headlineSpec = _textSpec(
        input.headline,
        layout: headline,
        centerX: _number(headline['center_x']),
        baseline: _number(headline['baseline_y']),
        fontFamily: 'Roboto Serif',
        italic: headline['font_style'] == 'italic',
      );
      final messageSpec = _textSpec(
        input.message,
        layout: message,
        centerX: _number(message['center_x']),
        baseline: baselineLines[1],
        singleLineBaseline: (baselineLines[0] + baselineLines[1]) / 2,
        sourceLineSpacing: baselineLines[1] - baselineLines[0],
        fontFamily: 'Roboto Serif',
      );
      final recipientSpec = _textSpec(
        input.recipientName,
        layout: recipient,
        centerX: _number(recipient['center_x']),
        baseline: _number(recipient['baseline_y']),
        fontFamily: 'Roboto Serif',
        italic: recipient['font_style'] == 'italic',
      );

      page = await _rasterize(width, height, (canvas) {
        final destination = ui.Rect.fromLTWH(
          _number(ornamentLayout['x']),
          _number(ornamentLayout['y']),
          _number(ornamentLayout['width']),
          _number(ornamentLayout['height']),
        );
        canvas.drawImageRect(
          ornament,
          _imageRect(ornament),
          destination,
          _imagePaint(),
        );

        // Exact paths and tier colors copied from the approved SVG masters.
        final separator = ui.Path()
          ..moveTo(300, 700)
          ..lineTo(600, 700)
          ..moveTo(1040, 700)
          ..lineTo(1340, 700)
          ..moveTo(330, 1190)
          ..lineTo(640, 1190)
          ..moveTo(1000, 1190)
          ..lineTo(1310, 1190);
        canvas.drawPath(
          separator,
          ui.Paint()
            ..style = ui.PaintingStyle.stroke
            ..strokeWidth = 3
            ..strokeCap = ui.StrokeCap.round
            ..color = _parseColor(headline['color']).withValues(alpha: 0.9),
        );

        final ornamentBottom =
            _number(ornamentLayout['y']) + _number(ornamentLayout['height']);
        _paintTextGroup(
          canvas,
          [headlineSpec],
          zoneTop: ornamentBottom + 22,
          zoneBottom: 700 - 20,
        );
        _paintTextGroup(
          canvas,
          [messageSpec, recipientSpec],
          zoneTop: 700 + 20,
          zoneBottom: 1190 - 20,
        );
      });

      final transform = PrinterProjectiveTransform.fromRectToQuad(
        ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
        _readQuad(profile['target_artboard_quad_px']),
      );
      return await _renderStage([
        _ProjectedArtworkPage(image: page, transform: transform.matrix4),
      ]);
    } finally {
      ornament.dispose();
      page?.dispose();
    }
  }

  Future<ui.Image> _composeMainCard(
    Map<String, dynamic> layout,
    PrinterCardArtworkInput input,
  ) async {
    if (input.avatarBytes.isEmpty) {
      throw ArgumentError('An avatar image is required for a main card.');
    }

    final size = _pageSize(layout, input.templateId);
    final avatar = _asMap(layout['avatar']);
    final frame = _asMap(layout['frame']);
    final displayName = _asMap(layout['display_name']);
    final footer = _asMap(layout['footer']);

    final displayNameSpec = _textSpec(
      input.displayName,
      layout: displayName,
      centerX: _number(displayName['center_x']),
      baseline: _number(displayName['baseline_y']),
      fontFamily: 'Roboto Serif',
      italic: displayName['font_style'] == 'italic',
    );

    final footerSpecs = <_TextBlockSpec>[];
    if (footer['enabled'] == true) {
      final gratitude = _asMap(footer['gratitude']);
      final follow = _asMap(footer['follow']);
      final followBaseline = input.templateId == '04_large_spotlight'
          ? 1436.0
          : _number(follow['baseline_y']);

      footerSpecs
        ..add(
          _textSpec(
            input.gratitudeText.toUpperCase(),
            layout: gratitude,
            centerX: _number(gratitude['center_x'] ?? footer['center_x']),
            baseline: _number(gratitude['baseline_y']),
            fontFamily: 'Roboto Serif',
            italic: gratitude['font_style'] == 'italic',
          ),
        )
        ..add(
          _textSpec(
            input.followText.toUpperCase(),
            layout: follow,
            centerX: _number(follow['center_x'] ?? footer['center_x']),
            baseline: followBaseline,
            fontFamily: 'Roboto',
            italic: follow['font_style'] == 'italic',
          ),
        );
    }

    final avatarImage = await _decodeImage(input.avatarBytes);
    ui.Image? ornament;
    try {
      final decodedOrnament = await archive.decodeImage(
        'art_layers/main/' + input.templateId + '.webp',
      );
      ornament = decodedOrnament;
      return await _rasterize(size.width.toInt(), size.height.toInt(), (
        canvas,
      ) {
        final center = ui.Offset(_number(avatar['cx']), _number(avatar['cy']));
        final radius = _number(avatar['radius_px']);
        _drawCircularAvatar(canvas, avatarImage, center, radius);

        final frameRect = ui.Rect.fromLTWH(
          _number(frame['x']),
          _number(frame['y']),
          _number(frame['width']),
          _number(frame['height']),
        );
        canvas.save();
        canvas.clipRect(frameRect);
        // WebP contains the transparent colored ornament only. Native square
        // frame and portrait rings below are drawn once from the SVG geometry.
        canvas.drawImageRect(
          decodedOrnament,
          _imageRect(decodedOrnament),
          ui.Rect.fromLTWH(
            0,
            0,
            decodedOrnament.width.toDouble(),
            decodedOrnament.height.toDouble(),
          ),
          _imagePaint(),
        );
        canvas.restore();

        _drawOriginalFrameAndRing(canvas, frame, avatar);

        final ringBottom =
            _number(avatar['cy']) +
            _number(avatar['radius_px']) +
            10 +
            9; // outer SVG ring radius 390 plus half its 18 px stroke
        final footerTop = footer['enabled'] == true
            ? _number(footer['y'])
            : _number(frame['y']) + _number(frame['height']);
        final nameZoneTop = ringBottom + 18;
        final nameZoneBottom =
            math
                .min(_number(frame['y']) + _number(frame['height']), footerTop)
                .toDouble() -
            18;

        _paintTextGroup(
          canvas,
          [displayNameSpec],
          zoneTop: nameZoneTop,
          zoneBottom: nameZoneBottom,
        );

        if (footer['enabled'] == true && footerSpecs.isNotEmpty) {
          final footerZoneTop = _number(footer['y']) + 18;
          final footerZoneBottom = size.height - 18;
          _paintTextGroup(
            canvas,
            footerSpecs,
            zoneTop: footerZoneTop,
            zoneBottom: footerZoneBottom,
          );
        }
      });
    } finally {
      avatarImage.dispose();
      ornament?.dispose();
    }
  }

  _TextBlockSpec _textSpec(
    String text, {
    required Map<String, dynamic> layout,
    required double centerX,
    required double baseline,
    required String fontFamily,
    bool italic = false,
    double sourceLineSpacing = 0,
    double? singleLineBaseline,
  }) => _TextBlockSpec(
    text: text,
    centerX: centerX,
    preferredBaseline: baseline,
    singleLineBaseline: singleLineBaseline,
    maxWidth: _number(layout['max_width']),
    preferredFontSize: _number(layout['font_size_px']),
    minimumFontSize: _minimumFontSize(layout),
    fontFamily: fontFamily,
    fontWeight: _integer(layout['font_weight']),
    italic: italic,
    color: _parseColor(layout['color']),
    sourceLineSpacing: sourceLineSpacing,
  );

  void _drawOriginalFrameAndRing(
    ui.Canvas canvas,
    Map<String, dynamic> frame,
    Map<String, dynamic> avatar,
  ) {
    final x = _number(frame['x']);
    final y = _number(frame['y']);
    final width = _number(frame['width']);
    final height = _number(frame['height']);
    final accent = _parseColor(frame['inner_accent_color']);

    canvas.drawRect(
      ui.Rect.fromLTWH(x, y, width, height),
      ui.Paint()
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = _number(frame['stroke_width_px'])
        ..strokeJoin = ui.StrokeJoin.miter
        ..color = _parseColor(frame['stroke_color']),
    );
    // The 14 px inset and both circle paths are read from the approved SVG
    // masters; they are not inferred from a preview or generated as new art.
    canvas.drawRect(
      ui.Rect.fromLTWH(x + 14, y + 14, width - 28, height - 28),
      ui.Paint()
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = _number(frame['inner_accent_width_px'])
        ..strokeJoin = ui.StrokeJoin.miter
        ..color = accent.withValues(alpha: 0.95),
    );

    final center = ui.Offset(_number(avatar['cx']), _number(avatar['cy']));
    canvas.drawCircle(
      center,
      _number(avatar['radius_px']) + 10,
      ui.Paint()
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = 18
        ..color = _parseColor(frame['stroke_color']),
    );
    canvas.drawCircle(
      center,
      _number(avatar['radius_px']) + 1,
      ui.Paint()
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = 3.8
        ..color = accent,
    );
  }

  void _drawCircularAvatar(
    ui.Canvas canvas,
    ui.Image avatar,
    ui.Offset center,
    double radius,
  ) {
    final diameter = radius * 2;
    final target = ui.Rect.fromCircle(center: center, radius: radius);
    final imageWidth = avatar.width.toDouble();
    final imageHeight = avatar.height.toDouble();
    late final ui.Rect source;
    if (imageWidth > imageHeight) {
      final cropWidth = imageHeight;
      source = ui.Rect.fromLTWH(
        (imageWidth - cropWidth) / 2,
        0,
        cropWidth,
        imageHeight,
      );
    } else {
      final cropHeight = imageWidth;
      source = ui.Rect.fromLTWH(
        0,
        (imageHeight - cropHeight) / 2,
        imageWidth,
        cropHeight,
      );
    }
    canvas.save();
    canvas.clipPath(ui.Path()..addOval(target));
    canvas.drawImageRect(
      avatar,
      source,
      ui.Rect.fromLTWH(
        center.dx - diameter / 2,
        center.dy - diameter / 2,
        diameter,
        diameter,
      ),
      _imagePaint(),
    );
    canvas.restore();
  }

  _PreparedTextBlock _prepareTextBlock(
    _TextBlockSpec spec, {
    double? preferredFontSize,
  }) {
    final text = spec.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (text.isEmpty) {
      throw ArgumentError('Empty text must not become a prepared text block.');
    }

    var fontSize = preferredFontSize ?? spec.preferredFontSize;
    List<String>? lines;
    TextStyle styleForSize() => _textStyle(
      fontFamily: spec.fontFamily,
      fontSize: fontSize,
      fontWeight: spec.fontWeight,
      italic: spec.italic,
      color: spec.color,
    );

    while (lines == null) {
      final style = styleForSize();
      final candidate = _wrapAtMostTwoLines(text, spec.maxWidth, style);
      if (candidate != null) {
        lines = candidate;
        break;
      }
      if (fontSize <= spec.minimumFontSize) {
        throw StateError(
          'Teks "' +
              text +
              '" tidak muat dalam dua baris pada ukuran minimum ' +
              spec.minimumFontSize.toStringAsFixed(0) +
              ' px.',
        );
      }
      fontSize = math.max(spec.minimumFontSize, fontSize - 1).toDouble();
    }

    final resolvedLines = lines;
    final style = styleForSize();
    final painters = <TextPainter>[];
    try {
      ui.LineMetrics? metrics;
      for (final line in resolvedLines) {
        final painter = TextPainter(
          text: TextSpan(text: line, style: style),
          textDirection: ui.TextDirection.ltr,
          textAlign: ui.TextAlign.center,
          maxLines: 1,
        );
        painter.layout();
        final lineMetrics = painter.computeLineMetrics();
        if (lineMetrics.length != 1) {
          painter.dispose();
          throw StateError(
            'A prepared artwork text line did not produce one line.',
          );
        }
        metrics ??= lineMetrics.single;
        painters.add(painter);
      }

      final lineMetrics = metrics!;
      final lineSpacing = math
          .max(lineMetrics.height + fontSize * 0.08, spec.sourceLineSpacing)
          .toDouble();
      return _PreparedTextBlock(
        spec: spec,
        painters: painters,
        ascent: lineMetrics.ascent,
        descent: lineMetrics.descent,
        lineSpacing: lineSpacing,
        fontSize: fontSize,
        preferredBaseline: painters.length == 1
            ? spec.singleLineBaseline ?? spec.preferredBaseline
            : spec.preferredBaseline,
      );
    } catch (_) {
      for (final painter in painters) {
        painter.dispose();
      }
      rethrow;
    }
  }

  List<String>? _wrapAtMostTwoLines(
    String text,
    double maxWidth,
    TextStyle style,
  ) {
    final words = text.split(' ').where((word) => word.isNotEmpty);
    final lines = <String>[];
    var current = '';

    for (final word in words) {
      if (_measureLine(word, style) > maxWidth) return null;
      final candidate = current.isEmpty ? word : '$current $word';
      if (current.isEmpty || _measureLine(candidate, style) <= maxWidth) {
        current = candidate;
      } else {
        lines.add(current);
        if (lines.length >= 2) return null;
        current = word;
      }
    }

    if (current.isNotEmpty) lines.add(current);
    if (lines.isEmpty || lines.length > 2) return null;
    return lines;
  }

  void _paintTextGroup(
    ui.Canvas canvas,
    List<_TextBlockSpec> specs, {
    required double zoneTop,
    required double zoneBottom,
  }) {
    final activeSpecs = specs
        .where((spec) => spec.text.trim().isNotEmpty)
        .toList();
    if (activeSpecs.isEmpty) return;

    final blocks = <_PreparedTextBlock>[];
    try {
      for (final spec in activeSpecs) {
        blocks.add(_prepareTextBlock(spec));
      }
      while (true) {
        final baselines = _solveTextGroup(
          blocks,
          zoneTop: zoneTop,
          zoneBottom: zoneBottom,
        );
        if (baselines != null) {
          for (var index = 0; index < blocks.length; index++) {
            blocks[index].paint(canvas, baselines[index]);
          }
          return;
        }

        // Shrink only as much as necessary, and never below the minimum
        // specified by the approved layout. The result is re-measured after
        // each step; no fixed pixel gap is assumed for every font size.
        var shrinkIndex = -1;
        var largestHeight = -1.0;
        for (var index = 0; index < blocks.length; index++) {
          final block = blocks[index];
          if (block.fontSize <= block.spec.minimumFontSize) continue;
          if (block.height > largestHeight) {
            largestHeight = block.height;
            shrinkIndex = index;
          }
        }
        if (shrinkIndex < 0) {
          throw StateError(
            'Teks pada satu area kartu tidak memiliki ruang cukup. ' + 'Komposisi dihentikan agar tulisan tidak dempet atau bertumpuk.',
          );
        }

        final previous = blocks[shrinkIndex];
        final replacement = _prepareTextBlock(
          previous.spec,
          preferredFontSize: previous.fontSize - 1,
        );
        previous.dispose();
        blocks[shrinkIndex] = replacement;
      }
    } finally {
      for (final block in blocks) {
        block.dispose();
      }
    }
  }

  List<double>? _solveTextGroup(
    List<_PreparedTextBlock> blocks, {
    required double zoneTop,
    required double zoneBottom,
  }) {
    if (zoneTop >= zoneBottom) return null;

    final prefix = List<double>.filled(blocks.length, 0);
    for (var index = 1; index < blocks.length; index++) {
      final previous = blocks[index - 1];
      final current = blocks[index];
      final interBlockGap = math
          .max(18.0, math.min(previous.fontSize, current.fontSize) * 0.18)
          .toDouble();
      prefix[index] =
          prefix[index - 1] +
          previous.descent +
          interBlockGap +
          current.leading +
          current.ascent;
    }

    var lowerBound = double.negativeInfinity;
    var upperBound = double.infinity;
    final preferredShiftedBaselines = <double>[];
    for (var index = 0; index < blocks.length; index++) {
      final block = blocks[index];
      lowerBound = math
          .max(
            lowerBound,
            zoneTop + block.leading + block.ascent - prefix[index],
          )
          .toDouble();
      upperBound = math
          .min(upperBound, zoneBottom - block.descent - prefix[index])
          .toDouble();
      preferredShiftedBaselines.add(block.preferredBaseline - prefix[index]);
    }
    if (lowerBound > upperBound) return null;

    // Isotonic regression keeps preferred layout baselines as close as
    // possible while enforcing non-overlap in reading order.
    final fitted = _isotonicRegression(preferredShiftedBaselines)
        .map((value) => value.clamp(lowerBound, upperBound).toDouble())
        .toList(growable: false);

    return List<double>.generate(
      blocks.length,
      (index) => fitted[index] + prefix[index],
    );
  }

  List<double> _isotonicRegression(List<double> values) {
    final buckets = <_IsotonicBucket>[];
    for (final value in values) {
      buckets.add(_IsotonicBucket(value, 1));
      while (buckets.length > 1 &&
          buckets[buckets.length - 2].mean > buckets.last.mean) {
        final right = buckets.removeLast();
        final left = buckets.removeLast();
        buckets.add(
          _IsotonicBucket(left.sum + right.sum, left.count + right.count),
        );
      }
    }

    final fitted = <double>[];
    for (final bucket in buckets) {
      for (var count = 0; count < bucket.count; count++) {
        fitted.add(bucket.mean);
      }
    }
    return fitted;
  }

  TextStyle _textStyle({
    required String fontFamily,
    required double fontSize,
    required int fontWeight,
    required bool italic,
    required ui.Color color,
  }) {
    final safeWeight = fontWeight.clamp(100, 900).toDouble();
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: fontSize,
      fontWeight: FontWeight.w400,
      fontStyle: italic ? FontStyle.italic : FontStyle.normal,
      color: color,
      fontVariations: [ui.FontVariation('wght', safeWeight)],
    );
  }

  double _measureLine(String text, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: ui.TextDirection.ltr,
      maxLines: 1,
    );
    painter.layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  Future<ui.Image> _renderStage(List<_ProjectedArtworkPage> pages) {
    return _rasterize(stageDimension, stageDimension, (canvas) {
      canvas.save();
      canvas.clipRect(
        ui.Rect.fromLTWH(
          0,
          0,
          stageDimension.toDouble(),
          stageDimension.toDouble(),
        ),
      );
      for (final page in pages) {
        _drawProjectedPage(canvas, page.image, page.transform);
      }
      canvas.restore();
    });
  }

  void _drawProjectedPage(
    ui.Canvas canvas,
    ui.Image image,
    Float64List transform,
  ) {
    canvas.save();
    canvas.transform(transform);
    canvas.drawImageRect(
      image,
      _imageRect(image),
      ui.Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      _imagePaint(),
    );
    canvas.restore();
  }

  Future<ui.Image> _rasterize(
    int width,
    int height,
    void Function(ui.Canvas canvas) draw,
  ) => _rasterizeAsync(width, height, (canvas) async => draw(canvas));

  Future<ui.Image> _rasterizeAsync(
    int width,
    int height,
    Future<void> Function(ui.Canvas canvas) draw,
  ) async {
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    try {
      await draw(canvas);
    } catch (_) {
      recorder.endRecording().dispose();
      rethrow;
    }
    final picture = recorder.endRecording();
    try {
      return await picture.toImage(width, height);
    } finally {
      picture.dispose();
    }
  }

  Future<ui.Image> _decodeImage(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(bytes);
    try {
      return (await codec.getNextFrame()).image;
    } finally {
      codec.dispose();
    }
  }

  ui.Rect _imageRect(ui.Image image) =>
      ui.Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());

  ui.Paint _imagePaint() => ui.Paint()
    ..isAntiAlias = true
    ..filterQuality = ui.FilterQuality.high;

  ui.Size _pageSize(Map<String, dynamic> layout, String templateId) {
    final canvas = _asMap(layout['canvas']);
    final width = _integer(canvas['width']);
    // This is the approved V3 correction for 04_large_spotlight. Its source
    // ornament remains at its native 1640 x 1390 size; the artboard extends
    // to 1500 px to preserve the 390 px footer and Follow baseline at 1436.
    final height = templateId == '04_large_spotlight'
        ? 1500
        : _integer(canvas['height']);
    return ui.Size(width.toDouble(), height.toDouble());
  }

  Map<String, dynamic> _findProfile(List<dynamic> profiles, String templateId) {
    for (final value in profiles) {
      final profile = _asMap(value);
      if (profile['template_id'] == templateId) return profile;
    }
    throw StateError('No approved projection profile for $templateId.');
  }

  List<ui.Offset> _readQuad(Object? raw) {
    if (raw is! List || raw.length != 4) {
      throw FormatException('Expected four target-artboard corners.');
    }
    return raw
        .map((point) {
          if (point is! List || point.length != 2) {
            throw FormatException('Invalid target-artboard point.');
          }
          return ui.Offset(_number(point[0]), _number(point[1]));
        })
        .toList(growable: false);
  }

  Map<String, dynamic> _asMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    throw FormatException('Expected a JSON object.');
  }

  double _number(Object? value) {
    if (value is num) return value.toDouble();
    throw FormatException('Expected a numeric layout value.');
  }

  int _integer(Object? value) {
    if (value is int) return value;
    if (value is num) return value.round();
    throw FormatException('Expected an integer layout value.');
  }

  double _minimumFontSize(Map<String, dynamic> value) {
    final numeric = value['min_font_size_px'];
    if (numeric is num) return numeric.toDouble();
    final fit = value['fit'];
    if (fit is String) {
      final match = RegExp(r'min_(\d+)').firstMatch(fit);
      if (match != null) return double.parse(match.group(1)!);
    }
    return _number(value['font_size_px']);
  }

  ui.Color _parseColor(Object? value) {
    if (value is! String || !RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(value)) {
      throw FormatException('Invalid artwork color.');
    }
    return ui.Color(0xFF000000 | int.parse(value.substring(1), radix: 16));
  }
}

class _TextBlockSpec {
  const _TextBlockSpec({
    required this.text,
    required this.centerX,
    required this.preferredBaseline,
    this.singleLineBaseline,
    required this.maxWidth,
    required this.preferredFontSize,
    required this.minimumFontSize,
    required this.fontFamily,
    required this.fontWeight,
    required this.italic,
    required this.color,
    this.sourceLineSpacing = 0,
  });

  final String text;
  final double centerX;
  final double preferredBaseline;
  final double? singleLineBaseline;
  final double maxWidth;
  final double preferredFontSize;
  final double minimumFontSize;
  final String fontFamily;
  final int fontWeight;
  final bool italic;
  final ui.Color color;
  final double sourceLineSpacing;
}

class _PreparedTextBlock {
  _PreparedTextBlock({
    required this.spec,
    required this.painters,
    required this.ascent,
    required this.descent,
    required this.lineSpacing,
    required this.fontSize,
    required this.preferredBaseline,
  });

  final _TextBlockSpec spec;
  final List<TextPainter> painters;
  final double ascent;
  final double descent;
  final double lineSpacing;
  final double fontSize;
  final double preferredBaseline;

  double get leading => (painters.length - 1) * lineSpacing;
  double get height => leading + ascent + descent;

  void paint(ui.Canvas canvas, double lastBaseline) {
    for (var index = 0; index < painters.length; index++) {
      final baseline =
          lastBaseline - (painters.length - 1 - index) * lineSpacing;
      final painter = painters[index];
      final metrics = painter.computeLineMetrics().single;
      painter.paint(
        canvas,
        ui.Offset(
          spec.centerX - painter.width / 2,
          baseline - metrics.baseline,
        ),
      );
    }
  }

  void dispose() {
    for (final painter in painters) {
      painter.dispose();
    }
  }
}

class _IsotonicBucket {
  _IsotonicBucket(this.sum, this.count);

  final double sum;
  final int count;

  double get mean => sum / count;
}

class _ProjectedArtworkPage {
  const _ProjectedArtworkPage({required this.image, required this.transform});

  final ui.Image image;
  final Float64List transform;
}

/// A 2D projective transform from a source rectangle to a target quadrilateral.
/// It is solved once during composition and never touched by the frame painter.
class PrinterProjectiveTransform {
  PrinterProjectiveTransform._(this._values);

  final List<double> _values;

  Float64List get matrix4 => Float64List.fromList([
    _values[0],
    _values[3],
    0,
    _values[6],
    _values[1],
    _values[4],
    0,
    _values[7],
    0,
    0,
    1,
    0,
    _values[2],
    _values[5],
    0,
    1,
  ]);

  ui.Offset transformPoint(ui.Offset point) {
    final denominator = _values[6] * point.dx + _values[7] * point.dy + 1;
    return ui.Offset(
      (_values[0] * point.dx + _values[1] * point.dy + _values[2]) /
          denominator,
      (_values[3] * point.dx + _values[4] * point.dy + _values[5]) /
          denominator,
    );
  }

  factory PrinterProjectiveTransform.fromRectToQuad(
    ui.Rect source,
    List<ui.Offset> target,
  ) {
    if (target.length != 4 || source.width <= 0 || source.height <= 0) {
      throw ArgumentError(
        'A non-empty rectangle and four target corners are required.',
      );
    }
    final points = <ui.Offset>[
      source.topLeft,
      source.topRight,
      source.bottomRight,
      source.bottomLeft,
    ];
    final equations = <List<double>>[];
    for (var index = 0; index < 4; index++) {
      final x = points[index].dx;
      final y = points[index].dy;
      final u = target[index].dx;
      final v = target[index].dy;
      equations.add([x, y, 1, 0, 0, 0, -u * x, -u * y, u]);
      equations.add([0, 0, 0, x, y, 1, -v * x, -v * y, v]);
    }
    return PrinterProjectiveTransform._(_solve(equations));
  }

  static List<double> _solve(List<List<double>> rows) {
    const size = 8;
    for (var column = 0; column < size; column++) {
      var pivot = column;
      for (var row = column + 1; row < size; row++) {
        if (rows[row][column].abs() > rows[pivot][column].abs()) {
          pivot = row;
        }
      }
      if (rows[pivot][column].abs() < 1e-12) {
        throw ArgumentError(
          'The target quadrilateral cannot define a projection.',
        );
      }
      final swap = rows[column];
      rows[column] = rows[pivot];
      rows[pivot] = swap;

      final divisor = rows[column][column];
      for (var entry = column; entry <= size; entry++) {
        rows[column][entry] /= divisor;
      }
      for (var row = 0; row < size; row++) {
        if (row == column) continue;
        final factor = rows[row][column];
        for (var entry = column; entry <= size; entry++) {
          rows[row][entry] -= factor * rows[column][entry];
        }
      }
    }
    return List<double>.generate(size, (index) => rows[index][size]);
  }
}
