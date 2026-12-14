import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

/// What happened to a share: the system sheet was shown, the text was copied
/// to the clipboard instead, or this platform cannot share it at all.
enum ShareOutcome { shared, copied, unsupported }

/// Sharing links, text and files.
abstract interface class ShareService {
  /// The system sheet on phones and desktop, the clipboard on web.
  factory ShareService.forPlatform() =>
      kIsWeb ? const ClipboardShareService() : const SystemShareService();

  /// [origin]: the anchor rect on iPad / macOS, where the sheet is a popover.
  Future<ShareOutcome> shareLink(Uri link, {Rect? origin});
  Future<ShareOutcome> shareText(String text, {Rect? origin});
  Future<ShareOutcome> shareFile(
    Uint8List bytes, {
    required String name,
    required String mimeType,
    String? text,
    Rect? origin,
  });
}

/// [ShareService] over share_plus.
class SystemShareService implements ShareService {
  const SystemShareService();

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

/// Copies links and text to the clipboard: for web, where no sheet exists.
class ClipboardShareService implements ShareService {
  const ClipboardShareService();

  @override
  Future<ShareOutcome> shareLink(Uri link, {Rect? origin}) =>
      shareText(link.toString());

  @override
  Future<ShareOutcome> shareText(String text, {Rect? origin}) async {
    await Clipboard.setData(ClipboardData(text: text));
    return ShareOutcome.copied;
  }

  @override
  Future<ShareOutcome> shareFile(
    Uint8List bytes, {
    required String name,
    required String mimeType,
    String? text,
    Rect? origin,
  }) async => ShareOutcome.unsupported;
}
