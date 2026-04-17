// Wasm-compat stub of the web QR scanner.
//
// The upstream web implementation relies on `dart:html` + `package:js`
// (bound to the global `jsQR` JS library). Neither survives dart2wasm
// compilation. Rather than migrate the full ~370 lines of DOM +
// getUserMedia + canvas pipeline to `package:web`, this fork stubs out
// the web-side scanner: `WebQrView` renders a "Camera scanner not
// supported on web" placeholder, and `QRViewControllerWeb` throws on
// any method.
//
// Mobile builds still use native camera via the method-channel
// implementation — unaffected. Projects that actually need QR scanning
// on web should use `mobile_scanner` (actively maintained, wasm-compat)
// instead of this plugin.

import 'dart:async';

import 'package:flutter/material.dart';

import '../../qr_code_scanner.dart';

class WebQrView extends StatefulWidget {
  final QRViewCreatedCallback onPlatformViewCreated;
  final PermissionSetCallback? onPermissionSet;
  final CameraFacing? cameraFacing;

  const WebQrView({
    Key? key,
    required this.onPlatformViewCreated,
    this.onPermissionSet,
    this.cameraFacing = CameraFacing.front,
  }) : super(key: key);

  @override
  State<WebQrView> createState() => _WebQrViewState();

  /// Web camera enumeration — always reports false here because this stub
  /// doesn't touch getUserMedia. Callers should handle the false case.
  static Future<bool> cameraAvailable() async => false;
}

class _WebQrViewState extends State<WebQrView> {
  @override
  void initState() {
    super.initState();
    widget.onPermissionSet?.call(QRViewController._controllerFromWeb(), false);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(24),
      child: const Text(
        'QR scanner not supported on web.',
        style: TextStyle(color: Colors.white70),
        textAlign: TextAlign.center,
      ),
    );
  }
}

// Small shim so we can hand a QRViewController back to consumers without
// having to construct a real one (the class is abstract / private-ctor).
// In practice callers check `!= null` and then try to call methods —
// we throw a descriptive UnsupportedError to surface what's happening.
extension on QRViewController {
  static QRViewController _controllerFromWeb() => _WebController();
}

class _WebController implements QRViewController {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnsupportedError(
      'QRViewController.${invocation.memberName} is not supported on web '
      '(this is the wasm-compat stub of qr_code_scanner).');
}

class QRViewControllerWeb implements QRViewController {
  QRViewControllerWeb([Object? state]);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnsupportedError(
      'QRViewControllerWeb.${invocation.memberName} is not supported on web '
      '(this is the wasm-compat stub of qr_code_scanner).');
}
