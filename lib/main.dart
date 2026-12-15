import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';

const navy = Color(0xFF163D78),
    gold = Color(0xFFCE9B32),
    cream = Color(0xFFF7F3E8),
    ink = Color(0xFF192A40);
String norm(String s) =>
    s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9а-яөүё]'), '');
String todayKey() => DateTime.now()
    .toUtc()
    .add(const Duration(hours: 8))
    .toIso8601String()
    .substring(0, 10);

class Brand {
  final String id, name, category, hint;
  Brand(Map<String, dynamic> j)
    : id = j['id'],
      name = j['name'],
      category = j['category'],
      hint = j['hint'];
  String get asset => 'assets/logos/$id.svg';
  bool accepts(String text) =>
      norm(text) == norm(name) ||
      (id == 'mcdonalds' && norm(text) == 'mcdonalds') ||
      (id == 'cocacola' && norm(text) == 'coke');
}

class Progress {
  final Map<String, int> solved;
  final int coins, attempts, games, wins;
  final String daily;
  const Progress({
    this.solved = const {},
    this.coins = 100,
    this.attempts = 0,
    this.games = 0,
    this.wins = 0,
    this.daily = '',
  });
  Map<String, dynamic> json() => {
    'solved': solved,
    'coins': coins,
    'attempts': attempts,
    'games': games,
    'wins': wins,
    'daily': daily,
  };
  factory Progress.from(Map<String, dynamic> j) => Progress(
    solved: Map<String, int>.from(j['solved'] ?? {}),
    coins: j['coins'] ?? 100,
    attempts: j['attempts'] ?? 0,
    games: j['games'] ?? 0,
    wins: j['wins'] ?? 0,
    daily: j['daily'] ?? '',
  );
  Progress copy({
    Map<String, int>? solved,
    int? coins,
    int? attempts,
    int? games,
    int? wins,
    String? daily,
  }) => Progress(
    solved: solved ?? this.solved,
    coins: coins ?? this.coins,
    attempts: attempts ?? this.attempts,
    games: games ?? this.games,
    wins: wins ?? this.wins,
    daily: daily ?? this.daily,
  );
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SemanticsBinding.instance.ensureSemantics();
  runApp(const LogoQuiz());
}

class LogoQuiz extends StatefulWidget {
  const LogoQuiz({super.key});
  @override
  State<LogoQuiz> createState() => _LogoQuizState();
}

class _LogoQuizState extends State<LogoQuiz> {
  List<Brand> brands = [];
  Progress progress = const Progress();
  SharedPreferences? prefs;
  int tab = 0;
  Brand? game;
  List<String> wrong = [];
  bool dailyMode = false, hint = false, letter = false, done = false;
  String feedback = '';
  final input = TextEditingController();
  final navKey = GlobalKey<NavigatorState>();
  final messengerKey = GlobalKey<ScaffoldMessengerState>();
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final raw = await rootBundle.loadString('assets/brands.json');
    final p = await SharedPreferences.getInstance();
    Progress saved = const Progress();
    try {
      final x = p.getString('logoQuizTengesV1');
      if (x != null) saved = Progress.from(jsonDecode(x));
    } catch (_) {}
    if (mounted) {
      setState(() {
        brands = (jsonDecode(raw) as List).map((j) => Brand(j)).toList();
        prefs = p;
        progress = saved;
      });
    }
  }

  Future<void> save(Progress p) async {
    setState(() => progress = p);
    await prefs?.setString('logoQuizTengesV1', jsonEncode(p.json()));
  }

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  Brand get dailyBrand =>
      brands[DateTime.now()
              .toUtc()
              .add(const Duration(hours: 8))
              .difference(DateTime.utc(2026))
              .inDays %
          brands.length];
  void start(Brand b, {bool daily = false}) {
    setState(() {
      game = b;
      dailyMode = daily;
      wrong = [];
      done = false;
      hint = false;
      letter = false;
      feedback = '';
      input.clear();
      tab = 0;
    });
  }

  void snack(String text) => messengerKey.currentState!.showSnackBar(
    SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
  );
  Future<void> guess() async {
    final b = game;
    if (b == null || done) return;
    final value = input.text.trim();
    if (value.isEmpty) {
      snack('Брэндийн нэрийг бичээрэй.');
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    if (wrong.any((w) => norm(w) == norm(value))) {
      snack('Энэ хариултыг өмнө нь оруулсан байна.');
      return;
    }
    final correct = b.accepts(value), last = wrong.length == 5;
    final isNew = !progress.solved.containsKey(b.id);
    final reward = correct && isNew ? 30 + (6 - wrong.length) * 5 : 0;
    final next = progress.copy(
      attempts: progress.attempts + 1,
      coins: progress.coins + reward,
      games: progress.games + ((correct || last) ? 1 : 0),
      wins: progress.wins + (correct ? 1 : 0),
      solved: correct ? {...progress.solved, b.id: wrong.length + 1} : null,
      daily: (dailyMode && (correct || last)) ? todayKey() : null,
    );
    setState(() {
      if (!correct) wrong.add(value);
      done = correct || last;
      feedback = correct
          ? 'Зөв хариуллаа!'
          : last
          ? 'Дараагийн удаа илүү сайн чадна!'
          : 'Арай өөр байна. Лого илүү тодорлоо.';
      input.clear();
    });
    await save(next);
    if (done && mounted) {
      await showDialog(
        context: navKey.currentContext!,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          icon: Icon(
            correct ? Icons.emoji_events_rounded : Icons.lightbulb_outline,
            color: gold,
            size: 52,
          ),
          title: Text(correct ? 'Маш сайн!' : 'Зөв хариулт'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(b.asset, width: 80, height: 70),
              const SizedBox(height: 18),
              Text(
                b.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 25,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                correct
                    ? '${wrong.length + 1} оролдлого · +$reward зоос'
                    : b.hint,
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Үргэлжлүүлэх'),
            ),
          ],
        ),
      );
    }
  }

  Future<void> useHint(bool firstLetter) async {
    if (game == null || done) return;
    if (firstLetter ? letter : hint) return;
    final cost = firstLetter ? 20 : 10;
    if (progress.coins < cost) {
      snack('Зоос хүрэлцэхгүй байна. Лого тааж зоос цуглуулаарай.');
      return;
    }
    setState(() {
      if (firstLetter) {
        letter = true;
      } else {
        hint = true;
      }
    });
    await save(progress.copy(coins: progress.coins - cost));
  }

  Widget heading(String over, String title, {Widget? trailing}) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              over.toUpperCase(),
              style: const TextStyle(
                color: gold,
                fontWeight: FontWeight.w800,
                fontSize: 11,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              title,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: navy,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
      ?trailing,
    ],
  );
  Widget panel(
    Widget child, {
    Color color = Colors.white,
    EdgeInsets padding = const EdgeInsets.all(22),
  }) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: navy.withValues(alpha: .07)),
    ),
    child: child,
  );
  Widget metric(String n, String label, IconData icon) => Expanded(
    child: panel(
      Column(
        children: [
          Icon(icon, color: gold, size: 23),
          const SizedBox(height: 10),
          Text(
            n,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w900,
              color: navy,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: Colors.black54),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 4),
    ),
  );
  void nextGame() {
    final remaining = brands
        .where((b) => !progress.solved.containsKey(b.id))
        .toList();
    start(remaining.isNotEmpty ? remaining.first : brands.first);
  }

  Widget home() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      heading(
        'ТАНИХ ТУСАМ СОНИРХОЛТОЙ',
        'Лого таавар',
        trailing: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: gold.withValues(alpha: .15),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text(
            '◈ ${progress.coins}',
            style: const TextStyle(color: navy, fontWeight: FontWeight.w800),
          ),
        ),
      ),
      const SizedBox(height: 24),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(26),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [navy, Color(0xFF285CA0)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ӨДРИЙН СОРИЛ',
              style: TextStyle(
                color: Color(0xFFFFD982),
                letterSpacing: 2,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 15),
            const Text(
              'Энэ логог\nтаних уу?',
              style: TextStyle(
                color: Colors.white,
                fontSize: 33,
                fontWeight: FontWeight.w900,
                height: 1.18,
              ),
            ),
            const SizedBox(height: 13),
            const Text(
              'Нэг лого. Зургаан оролдлого.\nӨдөр бүр шинэ сорил.',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 13,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: gold,
                foregroundColor: navy,
              ),
              onPressed: progress.daily == todayKey()
                  ? null
                  : () => start(dailyBrand, daily: true),
              icon: Icon(
                progress.daily == todayKey()
                    ? Icons.check_circle
                    : Icons.play_arrow_rounded,
              ),
              label: Text(
                progress.daily == todayKey()
                    ? 'Өнөөдрийн сорил дууссан'
                    : 'Тоглож эхлэх',
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      Row(
        children: [
          metric(
            '${progress.solved.length}/${brands.length}',
            'Таасан лого',
            Icons.grid_view_rounded,
          ),
          const SizedBox(width: 10),
          metric(
            '${progress.games == 0 ? 0 : (progress.wins / progress.games * 100).round()}%',
            'Ялалтын хувь',
            Icons.insights_rounded,
          ),
          const SizedBox(width: 10),
          metric('${progress.wins}', 'Нийт ялалт', Icons.star_rounded),
        ],
      ),
      const SizedBox(height: 26),
      heading('ӨӨРИЙН ХЭМНЭЛЭЭР', 'Чөлөөт тоглолт'),
      const SizedBox(height: 14),
      panel(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Алдартай брэндүүдийг тань',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: navy,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Технологи, спорт, машин, хоол болон худалдааны дэлхийн брэндүүд.',
              style: TextStyle(
                color: Colors.black54,
                height: 1.6,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: nextGame,
                icon: const Icon(Icons.arrow_forward_rounded),
                label: const Text('Лого таах'),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 22),
      const Text(
        'ТАНИЛ БРЭНДҮҮД',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.6,
          color: Colors.black45,
        ),
      ),
      const SizedBox(height: 15),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: brands
            .take(5)
            .map((b) => SvgPicture.asset(b.asset, width: 30, height: 30))
            .toList(),
      ),
      const SizedBox(height: 20),
    ],
  );
  Widget play() {
    final b = game!;
    final sigma = done
        ? 0.0
        : [12.0, 8.0, 5.0, 3.0, 1.5, 0.0][wrong.length.clamp(0, 5)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () => setState(() => game = null),
              icon: const Icon(Icons.arrow_back_rounded),
              tooltip: 'Буцах',
            ),
            Expanded(
              child: Text(
                dailyMode ? 'Өдрийн сорил' : 'Лого таах',
                style: const TextStyle(
                  color: navy,
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                ),
              ),
            ),
            Text(
              '◈ ${progress.coins}',
              style: const TextStyle(color: navy, fontWeight: FontWeight.w800),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              b.category.toUpperCase(),
              style: const TextStyle(
                fontSize: 11,
                color: gold,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
              ),
            ),
            Text(
              '${(6 - wrong.length).clamp(0, 6)} оролдлого үлдлээ',
              style: const TextStyle(color: Colors.black54, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 14),
        panel(
          Column(
            children: [
              const Text(
                'АЛЬ КОМПАНИЙН ЛОГО ВЭ?',
                style: TextStyle(
                  color: Colors.black45,
                  letterSpacing: 1.5,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 35),
              ClipRect(
                child: ImageFiltered(
                  imageFilter: ui.ImageFilter.blur(
                    sigmaX: sigma,
                    sigmaY: sigma,
                  ),
                  child: SvgPicture.asset(b.asset, width: 155, height: 155),
                ),
              ),
              const SizedBox(height: 35),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  6,
                  (i) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Icon(
                      i < wrong.length ? Icons.close_rounded : Icons.circle,
                      size: 14,
                      color: i < wrong.length
                          ? Colors.redAccent
                          : gold.withValues(alpha: .5),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
        const SizedBox(height: 18),
        if (feedback.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Text(
              feedback,
              style: TextStyle(
                color: done ? navy : Colors.red.shade700,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
        if (!done) ...[
          TextField(
            controller: input,
            onSubmitted: (_) => guess(),
            textCapitalization: TextCapitalization.words,
            autocorrect: false,
            decoration: const InputDecoration(
              labelText: 'Брэндийн нэр',
              hintText: 'Англи нэрийг бичээрэй',
              prefixIcon: Icon(Icons.edit_outlined),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: guess,
              child: const Padding(
                padding: EdgeInsets.all(5),
                child: Text('Хариултаа шалгах'),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: hint ? null : () => useHint(false),
                  icon: const Icon(Icons.lightbulb_outline, size: 18),
                  label: const Text('Hint · 10 ◈'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: letter ? null : () => useHint(true),
                  icon: const Icon(Icons.abc_rounded, size: 20),
                  label: const Text('Үсэг · 20 ◈'),
                ),
              ),
            ],
          ),
          if (hint || letter)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: panel(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (hint)
                      Text(
                        '💡 ${b.hint}',
                        style: const TextStyle(
                          color: navy,
                          height: 1.5,
                          fontSize: 13,
                        ),
                      ),
                    if (letter)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          'Эхний үсэг: ${b.name[0]}',
                          style: const TextStyle(
                            color: navy,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                  ],
                ),
                color: const Color(0xFFFFF4D5),
              ),
            ),
        ] else ...[
          Text(
            'Зөв хариулт: ${b.name}',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: navy,
            ),
          ),
          const SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: nextGame,
              icon: const Icon(Icons.arrow_forward),
              label: const Text('Дараагийн лого'),
            ),
          ),
        ],
        if (wrong.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 18),
            child: Wrap(
              spacing: 7,
              runSpacing: 7,
              children: wrong
                  .map(
                    (w) => Chip(
                      label: Text(w, style: const TextStyle(fontSize: 11)),
                      backgroundColor: const Color(0xFFFFE7E4),
                      side: BorderSide.none,
                    ),
                  )
                  .toList(),
            ),
          ),
        const SizedBox(height: 20),
      ],
    );
  }

  IconData categoryIcon(String c) => switch (c) {
    'Технологи' => Icons.devices_rounded,
    'Спорт' => Icons.sports_basketball_rounded,
    'Автомашин' => Icons.directions_car_rounded,
    'Хоол, ундаа' => Icons.local_cafe_rounded,
    _ => Icons.shopping_bag_rounded,
  };
  Widget categories() {
    final cats = brands.map((b) => b.category).toSet().toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        heading('СОНИРХЛООРОО СОНГО', 'Ангиллууд'),
        const SizedBox(height: 12),
        const Text(
          'Дуртай салбарынхаа логог таагаарай.',
          style: TextStyle(color: Colors.black54, fontSize: 13),
        ),
        const SizedBox(height: 24),
        ...cats.map((c) {
          final pool = brands.where((b) => b.category == c).toList(),
              count = pool
                  .where((b) => progress.solved.containsKey(b.id))
                  .length;
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () {
                final remain = pool
                    .where((b) => !progress.solved.containsKey(b.id))
                    .toList();
                start(remain.isNotEmpty ? remain.first : pool.first);
              },
              child: panel(
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: cream,
                        borderRadius: BorderRadius.circular(17),
                      ),
                      child: Icon(categoryIcon(c), color: navy, size: 26),
                    ),
                    const SizedBox(width: 17),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c,
                            style: const TextStyle(
                              color: navy,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                            value: count / pool.length,
                            color: gold,
                            backgroundColor: cream,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '$count / ${pool.length} лого таасан',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                      color: gold,
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: 14),
        heading('БҮХ СОРИЛ', 'Логоны жагсаалт'),
        const SizedBox(height: 15),
        Wrap(
          spacing: 9,
          runSpacing: 9,
          children: List.generate(brands.length, (i) {
            final solved = progress.solved.containsKey(brands[i].id);
            return SizedBox(
              width: 52,
              height: 52,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.zero,
                  backgroundColor: solved ? navy : Colors.white,
                  foregroundColor: solved ? Colors.white : navy,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => start(brands[i]),
                child: solved ? const Icon(Icons.check) : Text('${i + 1}'),
              ),
            );
          }),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget stats() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      heading('ӨДӨР БҮР АХИЦ ГАРГА', 'Миний амжилт'),
      const SizedBox(height: 24),
      panel(
        Column(
          children: [
            const Icon(Icons.emoji_events_rounded, size: 65, color: gold),
            const SizedBox(height: 12),
            Text(
              '${progress.solved.length} лого таалаа',
              style: const TextStyle(
                color: navy,
                fontWeight: FontWeight.w900,
                fontSize: 25,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Нийт ${brands.length} брэндээс',
              style: const TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 20),
            LinearProgressIndicator(
              value: progress.solved.length / brands.length,
              color: gold,
              backgroundColor: cream,
              minHeight: 8,
              borderRadius: BorderRadius.circular(5),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          metric('${progress.coins}', 'Зоос', Icons.paid_outlined),
          const SizedBox(width: 10),
          metric(
            '${progress.attempts}',
            'Нийт таалт',
            Icons.touch_app_outlined,
          ),
        ],
      ),
      const SizedBox(height: 24),
      const Text(
        'ТАНЫ ТААСАН БРЭНДҮҮД',
        style: TextStyle(
          color: navy,
          fontWeight: FontWeight.w800,
          letterSpacing: 1,
          fontSize: 12,
        ),
      ),
      const SizedBox(height: 14),
      if (progress.solved.isEmpty)
        panel(
          const Text(
            'Анхны логогоо таагаад энд амжилтаа хараарай.',
            style: TextStyle(color: Colors.black54, height: 1.6),
          ),
        )
      else
        ...brands
            .where((b) => progress.solved.containsKey(b.id))
            .map(
              (b) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: panel(
                  Row(
                    children: [
                      SvgPicture.asset(b.asset, width: 35, height: 35),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Text(
                          b.name,
                          style: const TextStyle(
                            color: navy,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        '${progress.solved[b.id]} таалт',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.check_circle, color: gold, size: 20),
                    ],
                  ),
                  padding: const EdgeInsets.all(16),
                ),
              ),
            ),
      const SizedBox(height: 28),
      const Text(
        'М.Тэнгэс · B232660141\nF.CSM317 — Мобайл программчлал',
        style: TextStyle(fontSize: 11, color: Colors.black45, height: 1.7),
      ),
      const SizedBox(height: 10),
      const Text(
        'Лого, барааны тэмдэг нь тухайн компаниудын өмч. Сургалтын зориулалттай төсөл.',
        style: TextStyle(color: Colors.black38, fontSize: 10, height: 1.5),
      ),
      const SizedBox(height: 20),
    ],
  );
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    navigatorKey: navKey,
    scaffoldMessengerKey: messengerKey,
    title: 'Logo Quiz — Лого Таавар',
    theme: ThemeData(
      useMaterial3: true,
      fontFamily: 'NotoSans',
      colorScheme: ColorScheme.fromSeed(
        seedColor: navy,
        primary: navy,
        secondary: gold,
        surface: cream,
      ),
      scaffoldBackgroundColor: cream,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 50),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w800,
            fontFamily: 'NotoSans',
            fontSize: 13,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE2DDCF)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE2DDCF)),
        ),
      ),
    ),
    home: Builder(
      builder: (context) => Scaffold(
        body: SafeArea(
          child: brands.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(22, 26, 22, 16),
                      child: tab == 1
                          ? categories()
                          : tab == 2
                          ? stats()
                          : game == null
                          ? home()
                          : play(),
                    ),
                  ),
                ),
        ),
        bottomNavigationBar: NavigationBar(
          backgroundColor: Colors.white,
          indicatorColor: gold.withValues(alpha: .2),
          selectedIndex: tab,
          onDestinationSelected: (i) => setState(() => tab = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.play_circle_outline_rounded),
              selectedIcon: Icon(Icons.play_circle_rounded),
              label: 'Тоглох',
            ),
            NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view_rounded),
              label: 'Ангилал',
            ),
            NavigationDestination(
              icon: Icon(Icons.bar_chart_rounded),
              label: 'Амжилт',
            ),
          ],
        ),
      ),
    ),
  );
}
