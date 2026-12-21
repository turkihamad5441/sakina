import 'dart:io';
import 'dart:math';
import 'package:path_provider/path_provider.dart';
import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_qiblah/flutter_qiblah.dart';
import 'package:geolocator/geolocator.dart';
import 'package:just_audio/just_audio.dart';
import 'package:quran/quran.dart' as quran;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

final notes = FlutterLocalNotificationsPlugin();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tzdata.initializeTimeZones();
  await notes.initialize(const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings()));
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F5C4A), secondary: const Color(0xFFC9A24B)),
        scaffoldBackgroundColor: const Color(0xFFF7F4EC),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF0F5C4A), foregroundColor: Colors.white, centerTitle: true, toolbarHeight: 72),
        cardTheme: const CardThemeData(color: Colors.white, margin: EdgeInsets.symmetric(horizontal: 16, vertical: 6))),
    home: const Directionality(textDirection: TextDirection.rtl, child: Home()),
  ));
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int tab = 0;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Column(children: [Text('سكينة'), Text('صدقة جارية عني وعن أبي وأمي', style: TextStyle(fontSize: 12))]), actions: [
          IconButton(
              icon: const Icon(Icons.info_outline),
              onPressed: () => showDialog(
                  context: context,
                  builder: (_) => const AlertDialog(
                      title: Text('عن سكينة'),
                      content: Text('تطبيق مجاني للصلاة والقرآن والقبلة والأذكار.\nصدقة جارية عني وعن أبي وأمي.\nاللهم تقبّلها منا، واجعل أجرها لنا ولهم ولكل من نشرها.')))),
        ]),
        body: const [PrayerPage(), QuranPage(), QiblaPage(), AdhkarPage(), StreakPage()][tab],
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (i) => setState(() => tab = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.access_time), label: 'الصلاة'),
            NavigationDestination(icon: Icon(Icons.menu_book), label: 'القرآن'),
            NavigationDestination(icon: Icon(Icons.explore), label: 'القبلة'),
            NavigationDestination(icon: Icon(Icons.favorite), label: 'الأذكار'),
            NavigationDestination(icon: Icon(Icons.local_fire_department), label: 'الاستريك'),
          ],
        ),
      );
}

Future<Position> locate() async {
  var p = await Geolocator.checkPermission();
  if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
  return Geolocator.getCurrentPosition();
}

class PrayerPage extends StatefulWidget {
  const PrayerPage({super.key});
  @override
  State<PrayerPage> createState() => _PrayerState();
}

class _PrayerState extends State<PrayerPage> {
  late final Future<Map<String, DateTime>> times = load();

  Future<Map<String, DateTime>> load() async {
    final pos = await locate();
    final t = PrayerTimes.today(Coordinates(pos.latitude, pos.longitude),
        CalculationMethod.umm_al_qura.getParameters());
    final m = {'الفجر': t.fajr, 'الظهر': t.dhuhr, 'العصر': t.asr, 'المغرب': t.maghrib, 'العشاء': t.isha};
    try {
    await notes.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    await notes.cancelAll();
    var id = 0;
    final now = DateTime.now();
    for (var d = 0; d < 12; d++) {
      final x = PrayerTimes(Coordinates(pos.latitude, pos.longitude),
          DateComponents.from(DateTime(now.year, now.month, now.day + d)),
          CalculationMethod.umm_al_qura.getParameters());
      final day = {'الفجر': x.fajr, 'الظهر': x.dhuhr, 'العصر': x.asr, 'المغرب': x.maghrib, 'العشاء': x.isha};
      for (final e in day.entries) {
        if (e.value.isBefore(now)) continue;
        await notes.zonedSchedule(
          id++, 'حان وقت صلاة ${e.key}', 'حي على الصلاة',
          tz.TZDateTime.from(e.value, tz.UTC),
          const NotificationDetails(
              android: AndroidNotificationDetails('prayer', 'الصلاة'),
              iOS: DarwinNotificationDetails()),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        );
      }
    }
    } catch (e) {
      debugPrint('notifications: $e');
    }
    return m;
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
        future: times,
        builder: (c, s) {
          if (s.hasError) return const Center(child: Text('فعّل الموقع ثم أعد فتح التطبيق'));
          if (!s.hasData) return const Center(child: CircularProgressIndicator());
          return ListView(children: [
            for (final e in s.data!.entries)
              Card(
                  child: ListTile(
                      leading: const Icon(Icons.mosque, color: Color(0xFFC9A24B)),
                      title: Text(e.key, style: const TextStyle(fontSize: 22)),
                      trailing: Text(TimeOfDay.fromDateTime(e.value.toLocal()).format(c),
                          style: const TextStyle(fontSize: 20)))),
          ]);
        },
      );
}

const reciters = {
  'مشاري العفاسي': 'https://server8.mp3quran.net/afs/',
  'عبدالباسط': 'https://server7.mp3quran.net/basit/',
  'المنشاوي': 'https://server10.mp3quran.net/minsh/',
};

class QuranPage extends StatelessWidget {
  const QuranPage({super.key});
  @override
  Widget build(BuildContext context) => ListView.builder(
        itemCount: quran.totalSurahCount,
        itemBuilder: (c, i) => ListTile(
          leading: Text('${i + 1}'),
          title: Text(quran.getSurahNameArabic(i + 1)),
          onTap: () => Navigator.push(c, MaterialPageRoute(
              builder: (_) => Directionality(textDirection: TextDirection.rtl, child: Surah(i + 1)))),
        ),
      );
}

class Surah extends StatefulWidget {
  final int n;
  const Surah(this.n, {super.key});
  @override
  State<Surah> createState() => _SurahState();
}

class _SurahState extends State<Surah> {
  final player = AudioPlayer();
  String reciter = reciters.keys.first;
  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  Future<void> play() async {
    final name = '${'${widget.n}'.padLeft(3, '0')}.mp3';
    final dir = await getApplicationDocumentsDirectory();
    // يُحفظ الملف عند أول استماع ويعمل بعدها بدون إنترنت
    await player.setAudioSource(LockCachingAudioSource(
        Uri.parse('${reciters[reciter]}$name'),
        cacheFile: File('${dir.path}/${reciters.keys.toList().indexOf(reciter)}_$name')));
    player.play();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(quran.getSurahNameArabic(widget.n)), actions: [
          DropdownButton(
            value: reciter,
            items: [for (final r in reciters.keys) DropdownMenuItem(value: r, child: Text(r))],
            onChanged: (v) {
              player.stop();
              setState(() => reciter = v!);
            },
          ),
          IconButton(icon: const Icon(Icons.play_arrow), onPressed: play),
          IconButton(icon: const Icon(Icons.pause), onPressed: player.pause),
        ]),
        body: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: quran.getVerseCount(widget.n),
          itemBuilder: (_, i) => Text(
              quran.getVerse(widget.n, i + 1, verseEndSymbol: true),
              style: const TextStyle(fontSize: 26, height: 2)),
        ),
      );
}

class QiblaPage extends StatelessWidget {
  const QiblaPage({super.key});
  @override
  Widget build(BuildContext context) => FutureBuilder(
        future: locate(),
        builder: (c, p) {
          if (!p.hasData) return const Center(child: Text('بانتظار الموقع...'));
          return StreamBuilder(
            stream: FlutterQiblah.qiblahStream,
            builder: (c, s) {
              if (!s.hasData) return const Center(child: Text('حرّك الجهاز لتشغيل البوصلة'));
              return Center(
                  child: Transform.rotate(
                      angle: -s.data!.qiblah * pi / 180,
                      child: const Icon(Icons.navigation, size: 180, color: Colors.teal)));
            },
          );
        },
      );
}

class StreakPage extends StatefulWidget {
  const StreakPage({super.key});
  @override
  State<StreakPage> createState() => _StreakState();
}

class _StreakState extends State<StreakPage> {
  int count = 0;
  bool done = false;
  String day(int back) {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day - back).toIso8601String();
  }

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final last = p.getString('last');
    if (!mounted) return;
    setState(() {
      done = last == day(0);
      count = done || last == day(1) ? p.getInt('count') ?? 0 : 0;
    });
  }

  Future<void> mark() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('last', day(0));
    await p.setInt('count', count + 1);
    await load();
  }

  @override
  Widget build(BuildContext context) => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('🔥 $count', style: const TextStyle(fontSize: 64)),
          FilledButton(onPressed: done ? null : mark, child: const Text('قرأت وردي اليوم')),
        ]),
      );
}

class AdhkarPage extends StatefulWidget {
  const AdhkarPage({super.key});
  @override
  State<AdhkarPage> createState() => _AdhkarState();
}

class _AdhkarState extends State<AdhkarPage> {
  final items = const ['سبحان الله', 'الحمد لله', 'الله أكبر', 'لا إله إلا الله', 'أستغفر الله', 'سبحان الله وبحمده'];
  final counts = <int, int>{};
  @override
  Widget build(BuildContext context) => ListView(children: [
        for (var i = 0; i < items.length; i++)
          Card(
              child: ListTile(
            title: Text(items[i], style: const TextStyle(fontSize: 24)),
            trailing: Text('${counts[i] ?? 0}', style: const TextStyle(fontSize: 24)),
            onTap: () => setState(() => counts[i] = (counts[i] ?? 0) + 1),
            onLongPress: () => setState(() => counts[i] = 0),
          )),
      ]);
}
