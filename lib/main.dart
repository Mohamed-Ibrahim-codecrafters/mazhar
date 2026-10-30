import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:su_hesapey25/firebase_options.dart';
import 'package:su_hesapey25/splash.dart';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:window_manager/window_manager.dart' as wm;
import 'package:flutter/services.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb && Platform.isWindows) {
    await wm.windowManager.ensureInitialized();
    wm.windowManager.setPreventClose(true);
    wm.windowManager.addListener(MyWindowListener());
  }

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  if (!kIsWeb && Platform.isWindows) {
    await _setLargeWindow();
  }

  runApp(const Hesapey());
}

Future<void> _setLargeWindow() async {
  try {
    await wm.windowManager.setFullScreen(false);
    await wm.windowManager.setResizable(true);
    await wm.windowManager.maximize();
  } catch (e) {
    print('تعذر ضبط وضع الشاشة الكبيرة: $e');
  }
}

class Hesapey extends StatelessWidget {
  const Hesapey({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      locale: const Locale('ar', 'AE'),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('ar', 'AE')],
      debugShowCheckedModeBanner: false,
      title: 'حسابى',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Tajawal',
        textTheme: const TextTheme().apply(
          bodyColor: Colors.black,
          displayColor: Colors.black,
          fontFamily: 'Tajawal',
        ),
        appBarTheme: const AppBarTheme(
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      builder: (context, child) {
        return FocusableActionDetector(
          autofocus: true,
          shortcuts: <LogicalKeySet, Intent>{
            LogicalKeySet(LogicalKeyboardKey.arrowUp): const ScrollIntent(
              direction: AxisDirection.up,
            ),
            LogicalKeySet(LogicalKeyboardKey.arrowDown): const ScrollIntent(
              direction: AxisDirection.down,
            ),
            LogicalKeySet(LogicalKeyboardKey.arrowLeft): const ScrollIntent(
              direction: AxisDirection.left,
            ),
            LogicalKeySet(LogicalKeyboardKey.arrowRight): const ScrollIntent(
              direction: AxisDirection.right,
            ),
            LogicalKeySet(LogicalKeyboardKey.escape): const DismissIntent(),
            LogicalKeySet(LogicalKeyboardKey.enter): const ConfirmIntent(),
            LogicalKeySet(LogicalKeyboardKey.f5): const RefreshIntent(),
          },
          actions: <Type, Action<Intent>>{
            ScrollIntent: _ScrollAction(),
            DismissIntent: _DismissAction(),
            ConfirmIntent: _ConfirmAction(),
            RefreshIntent: _RefreshAction(),
          },
          child: child ?? const SizedBox(),
        );
      },
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: Splash(),
      ),
    );
  }
}

class MyWindowListener extends wm.WindowListener {
  bool _isClosing = false;

  // @override
  // void onWindowClose() async {
  //   bool shouldClose = await showExitConfirmationDialog();
  //   if (shouldClose) {
  //     await wm.windowManager.destroy();
  //   }
  // }
  @override
  void onWindowClose() async {
    if (_isClosing) return;

    final shouldClose = await showExitConfirmationDialog();
    if (shouldClose) {
      _isClosing = true;
      await wm.windowManager.setPreventClose(false);
      await wm.windowManager.close();
    }
  }

  Future<bool> showExitConfirmationDialog() async {
    BuildContext? context = navigatorKey.currentContext;

    if (context == null) return false;

    return await showDialog<bool>(
          context: context,
          builder:
              (ctx) => AlertDialog(
                title: const Center(
                  child: Text(
                    "تأكيد الخروج من التطبيق",
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Amiri',
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                content: const Text(
                  "هل أنت متأكد أنك تريد الخروج من التطبيق؟",
                  style: TextStyle(fontSize: 14, fontFamily: 'Amiri'),
                ),
                actions: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    textDirection: TextDirection.rtl,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(false),
                        child: const Text(
                          "إلغاء",
                          style: TextStyle(
                            fontSize: 12,
                            fontFamily: 'Amiri',
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(true),
                        child: const Text(
                          "خروج",
                          style: TextStyle(
                            fontSize: 12,
                            fontFamily: 'Amiri',
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
        ) ??
        false;
  }
}

// ===== الأحداث (Intents) =====
class ScrollIntent extends Intent {
  final AxisDirection direction;
  const ScrollIntent({required this.direction});
}

class DismissIntent extends Intent {
  const DismissIntent();
}

class ConfirmIntent extends Intent {
  const ConfirmIntent();
}

class RefreshIntent extends Intent {
  const RefreshIntent();
}

// ===== الإجراءات (Actions) =====
class _ScrollAction extends Action<ScrollIntent> {
  @override
  void invoke(ScrollIntent intent) {
    final context = FocusManager.instance.primaryFocus?.context;
    if (context == null) return;

    final scrollController = PrimaryScrollController.of(context);
    if (scrollController.hasClients) {
      final offset = switch (intent.direction) {
        AxisDirection.up => -100.0,
        AxisDirection.down => 100.0,
        AxisDirection.left => -100.0,
        AxisDirection.right => 100.0,
      };

      scrollController.animateTo(
        scrollController.position.pixels + offset,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );

      _showScrollFeedback(context, intent.direction);
    }
  }

  void _showScrollFeedback(BuildContext context, AxisDirection direction) {
    final icon = switch (direction) {
      AxisDirection.up => Icons.keyboard_arrow_up,
      AxisDirection.down => Icons.keyboard_arrow_down,
      AxisDirection.left => Icons.keyboard_arrow_left,
      AxisDirection.right => Icons.keyboard_arrow_right,
    };

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Icon(icon, color: Colors.white),
        duration: const Duration(milliseconds: 100),
        backgroundColor: Colors.transparent,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.zero,
        padding: EdgeInsets.zero,
      ),
    );
  }
}

class _DismissAction extends Action<DismissIntent> {
  @override
  void invoke(DismissIntent intent) {
    final context = FocusManager.instance.primaryFocus?.context;
    if (context != null &&
        Navigator.of(context, rootNavigator: true).canPop()) {
      Navigator.of(context, rootNavigator: true).pop();
    }
  }
}

class _ConfirmAction extends Action<ConfirmIntent> {
  @override
  void invoke(ConfirmIntent intent) {
    final focusNode = FocusManager.instance.primaryFocus;
    if (focusNode != null) {
      final context = focusNode.context;
      if (context != null) {
        // 1. حاول تنفيذ الإجراء على العنصر الحالي الذي له التركيز
        final focusedElement = Focus.of(context).context?.widget;
        if (focusedElement is TextField) {
          (focusedElement as TextField).onSubmitted?.call('');
          return;
        }

        // 2. أو ابحث عن أي زر له التركيز
        final focusedButton = _findFocusedButton(context);
        if (focusedButton != null) {
          focusedButton.onPressed?.call();
          return;
        }

        // 3. أو تنفيذ الإجراء الافتراضي
        _defaultEnterAction(context);
      }
    }
  }

  ButtonStyleButton? _findFocusedButton(BuildContext context) {
    ButtonStyleButton? focusedButton;
    void visitor(Element element) {
      if (element.widget is ButtonStyleButton) {
        final button = element.widget as ButtonStyleButton;
        if ((button.focusNode?.hasFocus ?? false) && button.onPressed != null) {
          focusedButton = button;
        }
      }
      element.visitChildren(visitor);
    }

    context.visitChildElements(visitor);
    return focusedButton;
  }

  void _defaultEnterAction(BuildContext context) {
    // يمكنك تغيير هذا الإجراء حسب احتياجاتك
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم الضغط على Enter'),
        duration: Duration(seconds: 1),
      ),
    );
  }
}

class _RefreshAction extends Action<RefreshIntent> {
  @override
  void invoke(RefreshIntent intent) {
    final context = FocusManager.instance.primaryFocus?.context;
    if (context != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('جاري التحديث...'),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }
}
