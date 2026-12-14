import 'dart:ui' show Rect;

import 'package:flutter/foundation.dart' show Uint8List;
import 'package:kit_share/kit_share.dart';
import 'package:share_plus/share_plus.dart';

/// [ShareService] over share_plus.
class SharePlusShareService implements ShareService {
  const SharePlusShareService();

  @override
  Future<ShareOutcome> shareLink(Uri link, {Rect? origin}) async {
    // `uri`, not `text`: the sheet then offers apps that take a link.
    await SharePlus.instance.share(
      ShareParams(uri: link, sharePositionOrigin: origin),
    );
    return ShareOutcome.shared;
  }

  @override
  Future<ShareOutcome> shareText(String text, {Rect? origin}) async {
    await SharePlus.instance.share(
      ShareParams(text: text, sharePositionOrigin: origin),
    );
    return ShareOutcome.shared;
  }

  @override
  Future<ShareOutcome> shareFile(
    Uint8List bytes, {
    required String name,
    required String mimeType,
    String? text,
    Rect? origin,
  }) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, name: name, mimeType: mimeType)],
        fileNameOverrides: [name],
        text: text,
        sharePositionOrigin: origin,
      ),
    );
    return ShareOutcome.shared;
  }
}
