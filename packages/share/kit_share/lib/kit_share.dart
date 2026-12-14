import 'package:flutter/services.dart';

/// What happened to a share: the system sheet was shown, the text was copied
/// to the clipboard instead, or this platform cannot share it at all.
enum ShareOutcome { shared, copied, unsupported }

/// Sharing links, text and files.
abstract interface class ShareService {
  // Providers live in kit_share_<provider>; ClipboardShareService is the
  // fallback for web, where no sheet exists.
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
