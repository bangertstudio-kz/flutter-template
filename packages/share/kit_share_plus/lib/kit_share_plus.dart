import 'package:flutter/services.dart';
import 'package:kit_share/kit_share.dart';
import 'package:share_plus/share_plus.dart';

/// [ShareService] over share_plus.
final class SharePlusShareService implements ShareService {
  /// Creates the provider.
  const SharePlusShareService();

  @override
  Future<ShareOutcome> shareLink(Uri link, {Rect? origin}) =>
      // `uri`, not `text`: the sheet then offers apps that take a link.
      _share(ShareParams(uri: link, sharePositionOrigin: origin));

  @override
  Future<ShareOutcome> shareText(String text, {Rect? origin}) =>
      _share(ShareParams(text: text, sharePositionOrigin: origin));

  @override
  Future<ShareOutcome> shareFile(
    Uint8List bytes, {
    required String name,
    required String mimeType,
    String? text,
    Rect? origin,
  }) => _share(
    ShareParams(
      files: [XFile.fromData(bytes, name: name, mimeType: mimeType)],
      fileNameOverrides: [name],
      text: text,
      sharePositionOrigin: origin,
    ),
  );

  Future<ShareOutcome> _share(ShareParams params) async {
    try {
      final result = await SharePlus.instance.share(params);
      return result.status == ShareResultStatus.unavailable
          ? ShareOutcome.unsupported
          : ShareOutcome.shared;
    } on PlatformException {
      return ShareOutcome.unsupported;
    }
  }
}
