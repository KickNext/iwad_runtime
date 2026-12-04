import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:iwad_runtime/iwad_runtime.dart';
import 'package:path_provider/path_provider.dart';
import 'package:window_manager/window_manager.dart';

import 'browser_fullscreen.dart';

const String _smokeIwadUrl = String.fromEnvironment(
  'IWAD_RUNTIME_SMOKE_IWAD_URL',
);
const String _smokeIwadDocument = String.fromEnvironment(
  'IWAD_RUNTIME_SMOKE_IWAD_DOCUMENT',
);
const String _smokeSaveMode = String.fromEnvironment(
  'IWAD_RUNTIME_SMOKE_SAVE_MODE',
);

const Color _bgColor = Color(0xFF0B0A09);
const Color _surfaceColor = Color(0xFF161412);
const Color _borderColor = Color(0xFF2D2823);
const Color _accentColor = Color(0xFFD6A15C);
const Color _accentTextColor = Color(0xFF140F0A);
const Color _textColor = Color(0xFFF3EFE8);
const Color _mutedTextColor = Color(0xFFA79E92);
const Color _errorColor = Color(0xFFEF5350);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (_isDesktopPlatform) {
    await windowManager.ensureInitialized();
  }
  runApp(const IwadExampleApp());
}

class IwadExampleApp extends StatelessWidget {
  const IwadExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      debugShowCheckedModeBanner: false,
      title: 'iwad_runtime',
      color: _bgColor,
      textStyle: const TextStyle(
        color: _textColor,
        fontSize: 15,
        height: 1.4,
        decoration: TextDecoration.none,
      ),
      pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
          PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (BuildContext context, _, _) => builder(context),
          ),
      home: const EntryScreen(),
    );
  }
}

class EntryScreen extends StatefulWidget {
  const EntryScreen({super.key});

  @override
  State<EntryScreen> createState() => _EntryScreenState();
}

class _EntryScreenState extends State<EntryScreen> {
  final TextEditingController _pathController = TextEditingController();
  final FocusNode _pathFocusNode = FocusNode();
  bool _pathFocused = false;
  bool _buttonHovered = false;
  bool _buttonPressed = false;

  @override
  void initState() {
    super.initState();
    _pathFocusNode.addListener(_onFocusChanged);
    if (_smokeIwadUrl.isNotEmpty) {
      _pathController.text = _smokeIwadUrl;
      WidgetsBinding.instance.addPostFrameCallback((_) => _start(context));
    } else if (_smokeIwadDocument.isNotEmpty) {
      unawaited(_startDocumentSmoke());
    }
  }

  void _onFocusChanged() {
    if (mounted) {
      setState(() => _pathFocused = _pathFocusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    _pathFocusNode
      ..removeListener(_onFocusChanged)
      ..dispose();
    _pathController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: _bgColor,
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: _surfaceColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _borderColor),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      const Text(
                        'IWAD RUNTIME',
                        style: TextStyle(
                          color: _accentColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.8,
                          decoration: TextDecoration.none,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Launch app-supplied IWAD data',
                        style: TextStyle(
                          color: _textColor,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.none,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Enter a local file path on native platforms or a CORS-enabled HTTPS URL on web.',
                        style: TextStyle(
                          color: _mutedTextColor,
                          fontSize: 13,
                          height: 1.45,
                          decoration: TextDecoration.none,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'IWAD path or web URL',
                        style: TextStyle(
                          color: _mutedTextColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.none,
                        ),
                      ),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: _pathFocusNode.requestFocus,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: _bgColor,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: _pathFocused ? _accentColor : _borderColor,
                              width: _pathFocused ? 1.5 : 1,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 13,
                            ),
                            child: Stack(
                              alignment: Alignment.centerLeft,
                              children: <Widget>[
                                ValueListenableBuilder<TextEditingValue>(
                                  valueListenable: _pathController,
                                  builder:
                                      (
                                        BuildContext context,
                                        TextEditingValue value,
                                        _,
                                      ) {
                                        if (value.text.isNotEmpty) {
                                          return const SizedBox.shrink();
                                        }
                                        return const Text(
                                          'https://example.com/freedoom1.wad',
                                          style: TextStyle(
                                            color: Color(0xFF5D564E),
                                            fontSize: 15,
                                            decoration: TextDecoration.none,
                                          ),
                                        );
                                      },
                                ),
                                EditableText(
                                  controller: _pathController,
                                  focusNode: _pathFocusNode,
                                  style: const TextStyle(
                                    color: _textColor,
                                    fontSize: 15,
                                    height: 1.3,
                                    decoration: TextDecoration.none,
                                  ),
                                  cursorColor: _accentColor,
                                  backgroundCursorColor: _borderColor,
                                  selectionColor: _accentColor.withValues(
                                    alpha: 0.28,
                                  ),
                                  onSubmitted: (_) => _start(context),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      MouseRegion(
                        cursor: SystemMouseCursors.click,
                        onEnter: (_) => setState(() => _buttonHovered = true),
                        onExit: (_) => setState(() => _buttonHovered = false),
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTapDown: (_) =>
                              setState(() => _buttonPressed = true),
                          onTapUp: (_) {
                            setState(() => _buttonPressed = false);
                            _start(context);
                          },
                          onTapCancel: () =>
                              setState(() => _buttonPressed = false),
                          child: AnimatedScale(
                            duration: const Duration(milliseconds: 80),
                            scale: _buttonPressed ? 0.985 : 1,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: _buttonHovered
                                    ? const Color(0xFFE3B16E)
                                    : _accentColor,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 13,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: <Widget>[
                                    CustomPaint(
                                      size: Size.square(12),
                                      painter: _PlayTrianglePainter(
                                        color: _accentTextColor,
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'Start runtime',
                                      style: TextStyle(
                                        color: _accentTextColor,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        decoration: TextDecoration.none,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _start(BuildContext context) {
    final String path = _pathController.text.trim();
    if (path.isEmpty) {
      return;
    }
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        fullscreenDialog: true,
        pageBuilder: (BuildContext context, _, _) => GameScreen(iwadPath: path),
      ),
    );
  }

  Future<void> _startDocumentSmoke() async {
    _pathController.text = await _documentPath(_smokeIwadDocument);
    if (mounted) {
      _start(context);
    }
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({required this.iwadPath, super.key});

  final String iwadPath;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final IwadController _controller;
  bool _allowPop = false;
  bool _hotkeyNoticeShown = false;
  Object? _startError;
  IwadDesktopControlScheme _desktopControlScheme =
      IwadDesktopControlScheme.modern;

  @override
  void initState() {
    super.initState();
    _controller = IwadController();
    unawaited(_startRuntime());
    if (_isMobilePlatform) {
      SystemChrome.setPreferredOrientations(<DeviceOrientation>[
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    }
    if (_usesDesktopHotkeys) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(_showDesktopHotkeyNotice());
      });
    }
  }

  Future<void> _startRuntime() async {
    try {
      final Uri? uri = Uri.tryParse(widget.iwadPath);
      if (!kIsWeb &&
          uri != null &&
          (uri.scheme == 'http' || uri.scheme == 'https')) {
        final ByteData data = await NetworkAssetBundle(
          uri,
        ).load(widget.iwadPath);
        await _controller.startBytes(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
          fileName: _fileNameFromUri(uri),
        );
      } else {
        await _controller.start(widget.iwadPath);
      }
      if (_isSmokeMode) {
        if (_smokeSaveMode == 'save') {
          await _controller.startNewGame();
          await _controller.tick();
          await _controller.saveGame(0, description: 'IWAD Runtime Smoke');
          await _writeNativeSmokeMarker('saved');
          debugPrint('iwad_runtime_save_smoke mode=save saved=true');
        } else if (_smokeSaveMode == 'load') {
          await _controller.loadGame(0);
          await _writeNativeSmokeMarker('loaded');
          debugPrint('iwad_runtime_save_smoke mode=load loaded=true');
        } else if (_smokeSaveMode == 'roundtrip') {
          try {
            await _controller.loadGame(0);
            await _writeNativeSmokeMarker('loaded');
            debugPrint('iwad_runtime_save_smoke mode=roundtrip loaded=true');
          } on Object {
            await _controller.startNewGame();
            await _controller.tick();
            await _controller.saveGame(0, description: 'IWAD Runtime Smoke');
            await _writeNativeSmokeMarker('saved');
            debugPrint('iwad_runtime_save_smoke mode=roundtrip saved=true');
          }
        }
        await _controller.tick();
        debugPrint(
          'iwad_runtime_smoke started=${_controller.isStarted} '
          'hasImage=${_controller.image != null} error=${_controller.error}',
        );
      }
      if (mounted) {
        setState(() => _startError = null);
      }
    } on Object catch (error) {
      if (_isSmokeMode) {
        debugPrint('iwad_runtime_smoke error=$error');
      }
      if (mounted) {
        setState(() => _startError = error);
      }
    }
  }

  @override
  void dispose() {
    if (_isMobilePlatform) {
      SystemChrome.setPreferredOrientations(DeviceOrientation.values);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _allowPop,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop || _allowPop) {
          return;
        }
        unawaited(_controller.tapKey(IwadInputKey.escape));
      },
      child: ColoredBox(
        color: const Color(0xFF000000),
        child: IwadView(
          controller: _controller,
          desktopControlScheme: _desktopControlScheme,
          fullscreenController: _usesDesktopHotkeys
              ? IwadCallbackFullscreenController(_setPlatformFullscreen)
              : null,
          onDesktopControlSchemeChanged:
              (IwadDesktopControlScheme controlScheme) {
                setState(() => _desktopControlScheme = controlScheme);
              },
          onExitRequested: _leaveAfterRuntimeQuit,
          placeholder: _startError == null
              ? const Text(
                  'Loading IWAD runtime...',
                  style: TextStyle(
                    color: _mutedTextColor,
                    fontSize: 14,
                    decoration: TextDecoration.none,
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    _startError.toString(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: _errorColor,
                      fontSize: 14,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Future<void> _setPlatformFullscreen(bool enabled) async {
    if (kIsWeb) {
      await setBrowserFullscreen(enabled);
      return;
    }
    if (_isDesktopPlatform) {
      await windowManager.setFullScreen(enabled);
    }
  }

  Future<void> _showDesktopHotkeyNotice() async {
    if (!mounted || _hotkeyNoticeShown) {
      return;
    }
    _hotkeyNoticeShown = true;
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: const Color(0xB3000000),
      pageBuilder: (BuildContext dialogContext, _, _) {
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: _surfaceColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _borderColor),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const Text(
                      'Desktop controls',
                      style: TextStyle(
                        color: _textColor,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        decoration: TextDecoration.none,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Modern controls are enabled by default.',
                      style: TextStyle(
                        color: _mutedTextColor,
                        fontSize: 14,
                        decoration: TextDecoration.none,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'F11: fullscreen\n'
                      'M or F12: switch Modern / Original controls\n'
                      'Left mouse: fire\n'
                      'Right mouse: use',
                      style: TextStyle(
                        color: _textColor,
                        fontSize: 14,
                        height: 1.6,
                        decoration: TextDecoration.none,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Align(
                      alignment: Alignment.centerRight,
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: () => Navigator.of(dialogContext).pop(),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: _accentColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 10,
                              ),
                              child: Text(
                                'OK',
                                style: TextStyle(
                                  color: _accentTextColor,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _leaveAfterRuntimeQuit() {
    if (!mounted || _allowPop) {
      return;
    }
    setState(() => _allowPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final NavigatorState navigator = Navigator.of(context);
      if (navigator.canPop()) {
        navigator.pop();
      } else {
        navigator.pushReplacement(
          PageRouteBuilder<void>(
            pageBuilder: (BuildContext context, _, _) => const EntryScreen(),
          ),
        );
      }
    });
  }

  bool get _isMobilePlatform {
    if (kIsWeb) {
      return false;
    }
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  bool get _usesDesktopHotkeys => kIsWeb || _isDesktopPlatform;
}

bool get _isSmokeMode =>
    _smokeIwadUrl.isNotEmpty || _smokeIwadDocument.isNotEmpty;

bool get _isDesktopPlatform {
  if (kIsWeb) {
    return false;
  }
  return defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.linux ||
      defaultTargetPlatform == TargetPlatform.macOS;
}

String _fileNameFromUri(Uri uri) {
  final String lastSegment = uri.pathSegments.isEmpty
      ? ''
      : uri.pathSegments.last;
  return lastSegment.isEmpty ? 'game.wad' : lastSegment;
}

Future<String> _documentPath(String fileName) async {
  if (!kIsWeb) {
    final Directory documentsDirectory =
        await getApplicationDocumentsDirectory();
    return '${documentsDirectory.path}/$fileName';
  }
  return fileName;
}

Future<void> _writeNativeSmokeMarker(String value) async {
  if (kIsWeb) {
    return;
  }
  final Directory documentsDirectory = await getApplicationDocumentsDirectory();
  final File marker = File(
    '${documentsDirectory.path}/iwad_runtime_save_smoke.txt',
  );
  await marker.writeAsString(value, flush: true);
}

final class _PlayTrianglePainter extends CustomPainter {
  const _PlayTrianglePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Path path = Path()
      ..moveTo(size.width * 0.15, size.height * 0.08)
      ..lineTo(size.width * 0.92, size.height * 0.50)
      ..lineTo(size.width * 0.15, size.height * 0.92)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_PlayTrianglePainter oldDelegate) =>
      color != oldDelegate.color;
}
