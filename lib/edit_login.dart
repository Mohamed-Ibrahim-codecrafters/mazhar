import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:su_hesapey25/login.dart';

class UpdatePasswordScreen extends StatefulWidget {
  const UpdatePasswordScreen({Key? key}) : super(key: key);

  @override
  State<UpdatePasswordScreen> createState() => _UpdatePasswordScreenState();
}

class _UpdatePasswordScreenState extends State<UpdatePasswordScreen> {
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  final FocusNode _newPasswordFocus = FocusNode();
  final FocusNode _confirmPasswordFocus = FocusNode();

  String? _error;
  bool _isUpdating = false;

  Future<void> _updatePassword() async {
    final newPassword = _newPasswordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    setState(() {
      _error = null;
      _isUpdating = true;
    });

    if (newPassword.isEmpty || confirmPassword.isEmpty) {
      setState(() {
        _error = "جميع الحقول مطلوبة";
        _isUpdating = false;
      });
      return;
    }

    if (newPassword != confirmPassword) {
      setState(() {
        _error = "كلمة المرور غير متطابقة";
        _isUpdating = false;
      });
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('login').doc('data').set({
        'word': newPassword,
      });

      setState(() {
        _isUpdating = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ تم تحديث كلمة المرور بنجاح'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    } catch (e) {
      setState(() {
        _error = "❌ حدث خطأ أثناء التحديث: ${e.toString()}";
        _isUpdating = false;
      });
    }
  }

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    _newPasswordFocus.dispose();
    _confirmPasswordFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Shortcuts(
      shortcuts: <LogicalKeySet, Intent>{
        LogicalKeySet(LogicalKeyboardKey.enter): const ActivateIntent(),
        LogicalKeySet(
          LogicalKeyboardKey.arrowDown,
        ): const DirectionalFocusIntent(TraversalDirection.down),
        LogicalKeySet(LogicalKeyboardKey.arrowUp): const DirectionalFocusIntent(
          TraversalDirection.up,
        ),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<Intent>(
            onInvoke: (_) {
              _updatePassword();
              return null;
            },
          ),
        },
        child: FocusTraversalGroup(
          child: Focus(
            autofocus: true,
            child: Scaffold(
              appBar: AppBar(
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_ios, color: Colors.yellow),
                  onPressed: () => Navigator.pop(context),
                ),
                title: const Text(
                  "تحديث كلمة المرور",
                  style: TextStyle(
                    color: Colors.yellow,
                    fontSize: 26,
                    fontFamily: 'Amiri',
                  ),
                ),
                centerTitle: true,
                backgroundColor: Colors.transparent,
                elevation: 0,
                flexibleSpace: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [Colors.black, Color.fromARGB(255, 17, 35, 83)],
                    ),
                  ),
                ),
              ),
              backgroundColor: Colors.black,
              body: Container(
                width: double.infinity,
                height: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.black, Color.fromARGB(255, 17, 35, 83)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 400),
                      child: Column(
                        children: [
                          const SizedBox(height: 30),
                          const Text(
                            "أدخل كلمة مرور جديدة",
                            style: TextStyle(
                              fontSize: 20,
                              fontFamily: 'Amiri',
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 20),
                          if (_error != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 15),
                              child: Text(
                                _error!,
                                style: const TextStyle(
                                  color: Colors.orange,
                                  fontSize: 16,
                                  fontFamily: 'Amiri',
                                ),
                              ),
                            ),
                          TextField(
                            controller: _newPasswordController,
                            focusNode: _newPasswordFocus,
                            obscureText: true,
                            style: const TextStyle(
                              fontSize: 18,
                              color: Colors.white,
                              fontFamily: 'Amiri',
                            ),
                            decoration: InputDecoration(
                              labelText: "كلمة المرور الجديدة",
                              labelStyle: TextStyle(
                                fontFamily: 'Amiri',
                                color: Colors.white.withOpacity(0.8),
                              ),
                              border: const OutlineInputBorder(),
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: Colors.white.withOpacity(0.5),
                                ),
                              ),
                              focusedBorder: const OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.white),
                              ),
                            ),
                            textInputAction: TextInputAction.next,
                            onSubmitted:
                                (_) => FocusScope.of(
                                  context,
                                ).requestFocus(_confirmPasswordFocus),
                          ),
                          const SizedBox(height: 15),
                          TextField(
                            controller: _confirmPasswordController,
                            focusNode: _confirmPasswordFocus,
                            obscureText: true,
                            style: const TextStyle(
                              fontSize: 18,
                              color: Colors.white,
                              fontFamily: 'Amiri',
                            ),
                            decoration: InputDecoration(
                              labelText: "تأكيد كلمة المرور",
                              labelStyle: TextStyle(
                                fontFamily: 'Amiri',
                                color: Colors.white.withOpacity(0.8),
                              ),
                              border: const OutlineInputBorder(),
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: Colors.white.withOpacity(0.5),
                                ),
                              ),
                              focusedBorder: const OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.white),
                              ),
                            ),
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _updatePassword(),
                          ),
                          const SizedBox(height: 25),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _isUpdating ? null : _updatePassword,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),
                              child:
                                  _isUpdating
                                      ? const CircularProgressIndicator(
                                        color: Colors.white,
                                      )
                                      : const Text(
                                        "تحديث كلمة المرور",
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontFamily: 'Amiri',
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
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
        ),
      ),
    );
  }
}
