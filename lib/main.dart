import 'package:flutter/material.dart';

void main() {
  runApp(const SakeenaApp());
}

class SakeenaApp extends StatelessWidget {
  const SakeenaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'سكينة',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F766E),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const SakeenaHomePage(),
    );
  }
}

class SakeenaHomePage extends StatefulWidget {
  const SakeenaHomePage({super.key});

  @override
  State<SakeenaHomePage> createState() => _SakeenaHomePageState();
}

class _SakeenaHomePageState extends State<SakeenaHomePage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _duaController = TextEditingController();

  bool _isLoggedIn = false;
  String _userLabel = 'زائر';
  String _sadaqaTitle = 'الصدقة الجارية';
  String _sadaqaBody = 'اكتب هنا نص الصدقة الجارية أو اسم المتوفى والدعاء.';
  int _counter = 0;

  void _login() {
    final email = _emailController.text.trim();
    setState(() {
      _isLoggedIn = true;
      _userLabel = email.isEmpty ? 'حساب مسجل' : email;
    });
  }

  void _logout() {
    setState(() {
      _isLoggedIn = false;
      _userLabel = 'زائر';
    });
  }

  void _saveSadaqa() {
    setState(() {
      final name = _nameController.text.trim();
      final dua = _duaController.text.trim();
      if (name.isNotEmpty) _sadaqaTitle = name;
      if (dua.isNotEmpty) _sadaqaBody = dua;
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _nameController.dispose();
    _duaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('سكينة'),
          centerTitle: true,
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('تسجيل الدخول', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        Chip(label: Text(_isLoggedIn ? 'مسجل: $_userLabel' : 'زائر')),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _emailController,
                      decoration: const InputDecoration(
                        labelText: 'البريد الإلكتروني أو اسم الحساب',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        FilledButton(
                          onPressed: _login,
                          child: const Text('دخول'),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: _logout,
                          child: const Text('خروج'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('صفحة الصدقة الجارية', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_sadaqaTitle, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          Text(_sadaqaBody),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'الاسم أو العنوان',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _duaController,
                      decoration: const InputDecoration(
                        labelText: 'النص أو الدعاء',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    FilledButton(
                      onPressed: _saveSadaqa,
                      child: const Text('تحديث الصفحة'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text('العداد', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('$_counter', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FilledButton(
                          onPressed: () => setState(() => _counter++),
                          child: const Text('+1'),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton(
                          onPressed: () => setState(() => _counter = 0),
                          child: const Text('تصفير'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
