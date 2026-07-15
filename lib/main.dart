import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'diary_service.dart';
import 'models.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LangLogApp());
}

class LangLogApp extends StatefulWidget {
  const LangLogApp({super.key, this.store});
  final DiaryStore? store;

  @override
  State<LangLogApp> createState() => _LangLogAppState();
}

class _LangLogAppState extends State<LangLogApp> {
  late final DiaryStore store = widget.store ?? DiaryStore();

  @override
  void initState() {
    super.initState();
    store.load();
  }

  @override
  void dispose() {
    store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF263238);
    const green = Color(0xFF267365);
    final scheme = ColorScheme.fromSeed(
      seedColor: green,
      brightness: Brightness.light,
    );
    return MaterialApp(
      title: 'LangLog',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: const Color(0xFFF7F8F3),
        textTheme: ThemeData.light().textTheme.apply(
          bodyColor: ink,
          displayColor: ink,
        ),
        cardTheme: const CardThemeData(
          elevation: 0,
          color: Colors.white,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(24)),
          ),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(18)),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: AnimatedBuilder(
        animation: store,
        builder: (context, _) =>
            store.isReady ? AppShell(store: store) : const SplashPage(),
      ),
    );
  }
}

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'LangLog',
            style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800),
          ),
          SizedBox(height: 18),
          CircularProgressIndicator(),
        ],
      ),
    ),
  );
}

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.store});
  final DiaryStore store;
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(store: widget.store, onWrite: _openEditor),
      HistoryPage(store: widget.store),
      SettingsPage(store: widget.store),
    ];
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: index, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) => setState(() => index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'ホーム',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: '記録',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune_outlined),
            selectedIcon: Icon(Icons.tune),
            label: '設定',
          ),
        ],
      ),
      floatingActionButton: index == 0
          ? FloatingActionButton.extended(
              onPressed: _openEditor,
              icon: const Icon(Icons.edit_outlined),
              label: const Text('今日の一文'),
            )
          : null,
    );
  }

  Future<void> _openEditor() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => EditorPage(store: widget.store)));
    if (mounted) setState(() => index = 0);
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.store, required this.onWrite});
  final DiaryStore store;
  final VoidCallback onWrite;

  @override
  Widget build(BuildContext context) {
    final todayDone = store.hasEntryOn(DateTime.now());
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 110),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'LangLog',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '${store.language} · ${store.level}',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            CircleAvatar(
              backgroundColor: const Color(0xFFE1F2EB),
              child: Text(
                todayDone ? '✓' : 'L',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Card(
          color: const Color(0xFF267365),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  todayDone ? '今日も書けました！' : '今日は、1文だけでいい。',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  todayDone ? '明日につながる小さな一歩です。' : '完璧な文章より、続けることを大切に。',
                  style: const TextStyle(color: Color(0xFFD5E9E4), height: 1.5),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF267365),
                  ),
                  onPressed: onWrite,
                  icon: Icon(todayDone ? Icons.add : Icons.arrow_forward),
                  label: Text(todayDone ? 'もう一つ書く' : 'お題から書く'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.local_fire_department,
                value: '${store.streak}',
                label: '日ストリーク',
                color: const Color(0xFFE76F51),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: Icons.auto_graph,
                value: '${store.thisWeekCount}/7',
                label: '今週の記録',
                color: const Color(0xFF4D7CFE),
              ),
            ),
          ],
        ),
        const SizedBox(height: 26),
        Text(
          '今日のお題',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: onWrite,
            child: const Padding(
              padding: EdgeInsets.all(20),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Color(0xFFFFE8B4),
                    child: Icon(
                      Icons.lightbulb_outline,
                      color: Color(0xFF9D6515),
                    ),
                  ),
                  SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '今日、心に残った小さな出来事は？',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        SizedBox(height: 5),
                        Text(
                          '1文でもOK · 約2分',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right),
                ],
              ),
            ),
          ),
        ),
        if (store.entries.isNotEmpty) ...[
          const SizedBox(height: 26),
          Text(
            '最近の日記',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          EntryCard(entry: store.entries.first),
        ],
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                label,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class EditorPage extends StatefulWidget {
  const EditorPage({super.key, required this.store});
  final DiaryStore store;
  @override
  State<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends State<EditorPage> {
  final controller = TextEditingController();
  String mood = '🙂';
  String topic = '日常';
  bool loading = false;
  AiFeedback? feedback;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('今日の日記'),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 14),
          child: Center(
            child: Text(
              '1文で達成',
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
      children: [
        Card(
          color: const Color(0xFFFFF1CF),
          child: const Padding(
            padding: EdgeInsets.all(18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.auto_awesome, color: Color(0xFF9D6515)),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '今日のお題',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      SizedBox(height: 5),
                      Text('今日、心に残った小さな出来事は？'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        TextField(
          controller: controller,
          minLines: 5,
          maxLines: 10,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: 'Today, I...\n\n間違えても大丈夫。まずは1文書いてみよう。',
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: ['😊', '🙂', '😌', '😢', '😴']
              .map(
                (e) => ChoiceChip(
                  label: Text(e),
                  selected: mood == e,
                  onSelected: (_) => setState(() => mood = e),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          children: ['日常', '仕事', '学習', '趣味']
              .map(
                (e) => ChoiceChip(
                  label: Text(e),
                  selected: topic == e,
                  onSelected: (_) => setState(() => topic = e),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 18),
        if (feedback == null)
          FilledButton.icon(
            onPressed: loading ? null : _review,
            icon: loading
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.auto_awesome),
            label: Text(loading ? 'やさしく確認中…' : 'AIに見てもらう'),
          ),
        if (feedback case final value?)
          FeedbackCard(feedback: value, onSave: _save),
      ],
    ),
  );

  Future<void> _review() async {
    if (controller.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('まずは1文書いてみましょう。')));
      return;
    }
    setState(() => loading = true);
    final value = await widget.store.feedbackService.review(
      controller.text,
      widget.store.correctionStyle,
    );
    if (mounted) {
      setState(() {
        feedback = value;
        loading = false;
      });
    }
  }

  Future<void> _save() async {
    final value = feedback!;
    await widget.store.addEntry(
      DiaryEntry(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        createdAt: DateTime.now(),
        text: controller.text.trim(),
        correctedText: value.correctedText,
        reason: value.reason,
        nativeExpression: value.nativeExpression,
        reply: value.reply,
        followUpQuestion: value.followUpQuestion,
        mood: mood,
        topic: topic,
      ),
    );
    if (mounted) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          icon: const Icon(Icons.celebration, size: 42),
          title: const Text('今日の一文、達成！'),
          content: Text(value.reply, textAlign: TextAlign.center),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('ホームへ'),
            ),
          ],
        ),
      );
      if (mounted) Navigator.pop(context);
    }
  }
}

class FeedbackCard extends StatefulWidget {
  const FeedbackCard({super.key, required this.feedback, required this.onSave});
  final AiFeedback feedback;
  final VoidCallback onSave;
  @override
  State<FeedbackCard> createState() => _FeedbackCardState();
}

class _FeedbackCardState extends State<FeedbackCard> {
  bool details = false;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.check_circle, color: Color(0xFF267365)),
                  SizedBox(width: 8),
                  Text(
                    'よく書けました！',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Text(
                '自然な表現',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                widget.feedback.correctedText,
                style: const TextStyle(fontSize: 17, height: 1.5),
              ),
              TextButton.icon(
                onPressed: () => setState(() => details = !details),
                icon: Icon(details ? Icons.expand_less : Icons.expand_more),
                label: Text(details ? '理由を閉じる' : 'なぜ？'),
              ),
              if (details)
                Text(
                  widget.feedback.reason,
                  style: TextStyle(color: Colors.grey.shade700, height: 1.5),
                ),
              const Divider(height: 30),
              Text(
                widget.feedback.followUpQuestion,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 14),
      SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: widget.onSave,
          icon: const Icon(Icons.check),
          label: const Text('今日の日記として保存'),
        ),
      ),
    ],
  );
}

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key, required this.store});
  final DiaryStore store;
  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final first = DateTime(now.year, now.month, 1);
    final days = DateUtils.getDaysInMonth(now.year, now.month);
    final leading = first.weekday % 7;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      children: [
        Text(
          '記録',
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Text(
                  '${now.year}年 ${now.month}月',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 14),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Text('日'),
                    Text('月'),
                    Text('火'),
                    Text('水'),
                    Text('木'),
                    Text('金'),
                    Text('土'),
                  ],
                ),
                const SizedBox(height: 8),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                  ),
                  itemCount: leading + days,
                  itemBuilder: (_, i) {
                    if (i < leading) return const SizedBox.shrink();
                    final day = i - leading + 1;
                    final done = store.hasEntryOn(
                      DateTime(now.year, now.month, day),
                    );
                    return Center(
                      child: Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: done ? const Color(0xFF267365) : null,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '$day',
                          style: TextStyle(
                            color: done ? Colors.white : null,
                            fontWeight: done ? FontWeight.bold : null,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          '${store.entries.length}件の日記',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        if (store.entries.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(28),
              child: Center(child: Text('最初の一文を保存すると、ここに並びます。')),
            ),
          )
        else
          ...store.entries.map(
            (e) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: EntryCard(entry: e),
            ),
          ),
      ],
    );
  }
}

class EntryCard extends StatelessWidget {
  const EntryCard({super.key, required this.entry});
  final DiaryEntry entry;
  @override
  Widget build(BuildContext context) => Card(
    child: ExpansionTile(
      shape: const Border(),
      title: Text(
        entry.text,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        '${entry.createdAt.month}/${entry.createdAt.day}  ${entry.mood}  ${entry.topic}',
      ),
      childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('添削後', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              Text(entry.correctedText),
              const SizedBox(height: 12),
              Text(entry.reply, style: TextStyle(color: Colors.grey.shade700)),
            ],
          ),
        ),
      ],
    ),
  );
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, required this.store});
  final DiaryStore store;
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
    children: [
      Text(
        '設定',
        style: Theme.of(
          context,
        ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 18),
      Card(
        child: Column(
          children: [
            _dropdown('学習言語', widget.store.language, [
              '英語',
              'スペイン語',
              'フランス語',
            ], (v) => widget.store.language = v),
            _dropdown('レベル', widget.store.level, [
              '初級',
              '中級',
            ], (v) => widget.store.level = v),
            _dropdown(
              '添削の強さ',
              widget.store.correctionStyle.label,
              CorrectionStyle.values.map((e) => e.label).toList(),
              (v) => widget.store.correctionStyle = CorrectionStyle.values
                  .firstWhere((e) => e.label == v),
            ),
            SwitchListTile(
              title: const Text('休息日を許可'),
              subtitle: const Text('休んだ日があっても戻りやすくします'),
              value: widget.store.restDayEnabled,
              onChanged: (v) {
                setState(() => widget.store.restDayEnabled = v);
                widget.store.saveSettings();
              },
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      Card(
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.notifications_outlined),
              title: const Text('リマインダー'),
              subtitle: Text('毎日 ${widget.store.reminderTime}（通知連携は次期対応）'),
            ),
            ListTile(
              leading: const Icon(Icons.copy_all_outlined),
              title: const Text('日記をJSONでコピー'),
              onTap: () {
                Clipboard.setData(
                  ClipboardData(text: widget.store.exportJson()),
                );
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('日記データをコピーしました')));
              },
            ),
            ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: const Text('プライバシー'),
              subtitle: const Text('日記は端末内に保存。広告利用しません。'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text(
                'すべての日記を削除',
                style: TextStyle(color: Colors.red),
              ),
              onTap: _confirmDelete,
            ),
          ],
        ),
      ),
      const Padding(
        padding: EdgeInsets.all(20),
        child: Text(
          'AI添削は現在デモ動作です。本番ではAPIキーをアプリに置かず、安全なバックエンドを経由します。',
          style: TextStyle(color: Colors.grey, height: 1.5),
          textAlign: TextAlign.center,
        ),
      ),
    ],
  );

  Widget _dropdown(
    String title,
    String value,
    List<String> values,
    ValueChanged<String> onChanged,
  ) => ListTile(
    title: Text(title),
    trailing: DropdownButton<String>(
      value: value,
      underline: const SizedBox.shrink(),
      items: values
          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
          .toList(),
      onChanged: (v) {
        if (v == null) return;
        setState(() => onChanged(v));
        widget.store.saveSettings();
      },
    ),
  );

  Future<void> _confirmDelete() async {
    final approved =
        await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('すべて削除しますか？'),
            content: const Text('この操作は元に戻せません。'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('キャンセル'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('削除'),
              ),
            ],
          ),
        ) ??
        false;
    if (approved) await widget.store.deleteAll();
  }
}
