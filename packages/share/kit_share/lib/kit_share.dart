/// Sharing links, text and files behind [ShareService], with
/// [ClipboardShareService] for web, where no share sheet exists. Providers
/// live in `kit_share_<provider>`.
library;

import 'package:flutter/services.dart';

/// What happened to a share.
enum ShareOutcome {
  /// The system share sheet was shown (whether or not the user picked an app).
  shared,

  /// The text was copied to the clipboard instead.
  copied,

  /// This platform cannot share it.
  unsupported,
}

/// Sharing links, text and files. No method throws: a platform that cannot
/// share returns [ShareOutcome.unsupported].
///
/// `origin` is the anchor rect on iPad and macOS, where the sheet is a
/// popover.
abstract interface class ShareService {
  /// Shares [link], so the sheet offers apps that take a link.
  Future<ShareOutcome> shareLink(Uri link, {Rect? origin});

  /// Shares plain [text].
  Future<ShareOutcome> shareText(String text, {Rect? origin});

  /// Shares [bytes] as a file called [name], with an optional [text].
  Future<ShareOutcome> shareFile(
    Uint8List bytes, {
    required String name,
    required String mimeType,
    String? text,
    Rect? origin,
  });
}

/// [ShareService] that copies links and text to the clipboard: for web,
/// where no sheet exists. Files are unsupported.
final class ClipboardShareService implements ShareService {
  /// Creates the clipboard fallback.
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
