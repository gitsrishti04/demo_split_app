// lib/main.dart
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:permission_handler/permission_handler.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Android-specific: enable webview debugging
  if (!kIsWeb) {
    // Platform check: Android only
    try {
      await AndroidInAppWebViewController.setWebContentsDebuggingEnabled(true);
    } catch (e) {
      debugPrint("Android debug mode not available: $e");
    }
  }

  runApp(MyApp());
}

// === CONFIG: replace with your Daily room URL ===
const String ROOM_URL = "https://srishtiii.daily.co/Xzw1eEYy2LhQjQoqReBH";
// =================================================

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Lock orientation only on mobile (not web)
    if (!kIsWeb) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    }

    return MaterialApp(
      title: 'Daily Split Demo',
      theme: ThemeData.dark(),
      home: HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _open = false; // panel closed by default
  final double _dividerWidth = 8.0;
  InAppWebViewController? _webViewController;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) {
      _requestPermissions();
    }
  }

  Future<void> _requestPermissions() async {
    // Ask camera & mic permissions up front (mobile only)
    final statuses = await [Permission.camera, Permission.microphone].request();

    if (statuses[Permission.camera] != PermissionStatus.granted ||
        statuses[Permission.microphone] != PermissionStatus.granted) {
      debugPrint("Camera or microphone permission not granted.");
    }
  }

  void _togglePanel() {
    setState(() => _open = !_open);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenW = constraints.maxWidth;
            final leftPanelTarget = _open ? screenW * 0.40 : 0.0;

            return Stack(
              children: [
                // LEFT PANEL (Animated width)
                AnimatedPositioned(
                  duration: Duration(milliseconds: 420),
                  curve: Curves.easeInOut,
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: leftPanelTarget,
                  child: Container(
                    color: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(height: 6),
                        Text(
                          "Product Recommendations",
                          style: TextStyle(
                            color: Color(0xFF0A6B6B),
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 12),
                        Expanded(
                          child: Center(
                            child: Image.asset(
                              'assets/dummy_products.png',
                              fit: BoxFit.contain,
                              width: double.infinity,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // DIVIDER
                AnimatedPositioned(
                  duration: Duration(milliseconds: 420),
                  curve: Curves.easeInOut,
                  left: leftPanelTarget,
                  top: 0,
                  bottom: 0,
                  width: _dividerWidth,
                  child: Container(color: Colors.blueAccent),
                ),

                // RIGHT PANEL (WebView)
                AnimatedPositioned(
                  duration: Duration(milliseconds: 420),
                  curve: Curves.easeInOut,
                  left: leftPanelTarget + _dividerWidth,
                  right: 0,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    color: Colors.black,
                    child: InAppWebView(
                      initialUrlRequest: URLRequest(url: WebUri(ROOM_URL)),
                      initialOptions: InAppWebViewGroupOptions(
                        crossPlatform: InAppWebViewOptions(
                          mediaPlaybackRequiresUserGesture: false,
                          javaScriptEnabled: true,
                          useShouldOverrideUrlLoading: true,
                        ),
                        android: AndroidInAppWebViewOptions(
                          useHybridComposition: true,
                        ),
                      ),
                      onWebViewCreated: (controller) {
                        _webViewController = controller;
                      },
                      onPermissionRequest: (controller, request) async {
                        return PermissionResponse(
                          resources: request.resources,
                          action: PermissionResponseAction.GRANT,
                        );
                      },
                      onConsoleMessage: (controller, consoleMessage) {
                        debugPrint("WEB: ${consoleMessage.message}");
                      },
                    ),
                  ),
                ),

                // Toggle FAB
                Positioned(
                  right: 18,
                  bottom: 18,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      elevation: 6,
                    ),
                    onPressed: _togglePanel,
                    child: Text(_open ? "Hide products" : "Show products"),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}
