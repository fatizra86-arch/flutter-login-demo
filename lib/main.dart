
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const StudentLoginApp());
}

class StudentLoginApp extends StatelessWidget {
  const StudentLoginApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'سامانه ورود دانشجو',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
        ),
        fontFamily: 'Arial',
      ),
      home: const LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();

  final String apiUrl =
      'https://fatizra86-arch.github.io/flutter-login-demo/student.json';

  bool isLoading = false;
  bool isLoggedIn = false;

  String? errorMessage;
  String studentName = '';
  String studentCode = '';

  Future<void> login() async {
    final enteredName = _nameController.text.trim();
    final enteredCode = _codeController.text.trim();

    if (enteredName.isEmpty || enteredCode.isEmpty) {
      setState(() {
        errorMessage = 'لطفاً نام و کد دانشجویی را وارد کنید.';
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await http
          .get(Uri.parse(apiUrl))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw Exception('خطا در دریافت اطلاعات از سرور');
      }

      final data = jsonDecode(
        utf8.decode(response.bodyBytes),
      );

      if (data is! Map<String, dynamic> ||
          data['name'] is! String ||
          data['studentCode'] is! String) {
        throw const FormatException('پاسخ سرور معتبر نیست');
      }

      final serverName = data['name'] as String;
      final serverCode = data['studentCode'] as String;

      if (enteredName.toLowerCase() == serverName.trim().toLowerCase() &&
          enteredCode == serverCode.trim()) {
        if (!mounted) return;

        setState(() {
          studentName = serverName;
          studentCode = serverCode;
          isLoggedIn = true;
        });
      } else {
        setState(() {
          errorMessage = 'نام یا کد دانشجویی نادرست است.';
        });
      }
    } on TimeoutException {
      if (!mounted) return;

      setState(() {
        errorMessage = 'زمان اتصال به سرور به پایان رسید.';
      });
    } on FormatException {
      if (!mounted) return;

      setState(() {
        errorMessage = 'اطلاعات دریافتی از سرور معتبر نیست.';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage =
            'اتصال به سرور برقرار نشد. اینترنت را بررسی کنید.';
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void logout() {
    setState(() {
      isLoggedIn = false;
      errorMessage = null;
      _nameController.clear();
      _codeController.clear();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F6F9),
        appBar: AppBar(
          title: const Text('سامانه ورود دانشجو'),
          centerTitle: true,
          backgroundColor: Colors.blue.shade800,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: isLoggedIn
                ? buildDashboard()
                : buildLoginForm(),
          ),
        ),
      ),
    );
  }

  Widget buildLoginForm() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.school,
              size: 65,
              color: Colors.blue.shade800,
            ),
            const SizedBox(height: 16),
            const Text(
              'ورود دانشجو',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 28),

            TextField(
              controller: _nameController,
              textAlign: TextAlign.right,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'نام و نام خانوادگی',
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            TextField(
              controller: _codeController,
              textAlign: TextAlign.left,
              keyboardType: TextInputType.number,
              textDirection: TextDirection.ltr,
              decoration: const InputDecoration(
                labelText: 'کد دانشجویی',
                prefixIcon: Icon(Icons.badge),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            if (errorMessage != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  errorMessage!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.red.shade800,
                  ),
                ),
              ),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: isLoading ? null : login,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade800,
                  foregroundColor: Colors.white,
                ),
                child: isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'ورود به سامانه',
                        style: TextStyle(fontSize: 16),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildDashboard() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.verified_user,
              size: 70,
              color: Colors.green.shade700,
            ),
            const SizedBox(height: 16),
            const Text(
              'ورود با موفقیت انجام شد',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 24),

            const Divider(),

            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('نام دانشجو'),
              subtitle: Text(studentName),
            ),

            ListTile(
              leading: const Icon(Icons.badge),
              title: const Text('کد دانشجویی'),
              subtitle: Text(studentCode),
            ),

            const Divider(),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: logout,
                icon: const Icon(Icons.logout),
                label: const Text('خروج از حساب'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
