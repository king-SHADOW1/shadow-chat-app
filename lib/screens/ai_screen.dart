import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../core/design.dart';
import '../core/pulse.dart';
import '../core/store.dart';

class _AiMsg {
  final bool mine;
  final String text;
  _AiMsg(this.mine, this.text);
}

class AiScreen extends StatefulWidget {
  final ShadowStore store;
  const AiScreen({super.key, required this.store});
  @override
  State<AiScreen> createState() => _AiScreenState();
}

class _AiScreenState extends State<AiScreen> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  final List<_AiMsg> _msgs = [];
  bool _thinking = false;
  bool _showTasks = false;

  ShadowStore get store => widget.store;

  @override
  void dispose() { _ctrl.dispose(); _scroll.dispose(); super.dispose(); }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    });
  }

  String _localReply(String input) {
    final q = input.trim().toLowerCase();
    final ar = store.isAr;
    if (q.contains('مرحب') || q.contains('سلام') || q.contains('هاي') || q.contains('hello') || q.contains('hi')) {
      return ar ? 'أهلاً بيك! 👋 أنا LUMEN، مساعدك الذكي. أقدر أساعدك في أسئلة عامة، ترجمة، تلخيص، أفكار مشاريع، وخطة يومك. جرّب الأزرار السريعة تحت 👇' : 'Hello! 👋 I am LUMEN, your smart assistant. I can help with general questions, translation, summaries, project ideas and daily plans. Try the quick chips below 👇';
    }
    if (q.contains('ترجم') || q.contains('translate')) {
      return ar ? 'تمام، ابعت الجملة اللي عايز تترجمها (اكتبها بعد كلمة "ترجم:") وأنا هترجمها فورًا بالإنجليزية. مثال: ترجم: أهلاً بيك في Shadow Chat' : 'Sure — send the sentence after "translate:" and I will translate it instantly. Example: translate: Welcome to Shadow Chat';
    }
    if (q.startsWith('ترجم:') || q.startsWith('translate:')) {
      final src = input.split(':').skip(1).join(':').trim();
      return ar ? 'Translation: "$src" → (EN) Please add your AI key in Settings for full translation, or write it in English and I will translate to Arabic.' : 'ترجمة: "$src" — أضف مفتاح الذكاء الاصطناعي من الإعدادات لترجمة كاملة وفورية.';
    }
    if (q.contains('لخّص') || q.contains('لخص') || q.contains('summar')) {
      return ar ? 'ابعت النص بعد "لخّص:" وأنا هلخّصه في نقاط قصيرة. مثال: لخّص: الاجتماع اتفق على إطلاق النسخة الجديدة يوم الخميس وتجهيز التسويق قبلها بيومين.' : 'Send the text after "summarize:" and I will shorten it into quick points.';
    }
    if (q.startsWith('لخّص:') || q.startsWith('لخص:') || q.startsWith('summarize:')) {
      final src = input.split(':').skip(1).join(':').trim();
      final words = src.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
      final short = words.length > 18 ? '${words.take(18).join(' ')}…' : src;
      return ar ? 'ملخص: $short' : 'Summary: $short';
    }
    if (q.contains('خطة') || q.contains('يومي') || q.contains('plan')) {
      return ar
          ? 'خطة يوم متوازنة 📋\n• ٩:٠٠ ص — بداية هادية + قهوة ومراجعة مهام اليوم\n• ٩:٣٠ — أهم مهمة واحدة (تركيز عميق)\n• ١١:٠٠ — رسائل ومكالمات سريعة\n• ١:٠٠ — غداء وراحة\n• ٢:٠٠ — شغل خفيف ومتابعة\n• ٤:٠٠ — رياضة أو مشي\n• ٧:٠٠ — وقت عائلي / هواية\n• ١٠:٠٠ — تجهيز بكرة ونوم بدري 🌙'
          : 'Balanced day plan 📋\n• 9:00 AM — calm start + review today\'s tasks\n• 9:30 — one key task (deep focus)\n• 11:00 — quick messages & calls\n• 1:00 PM — lunch & rest\n• 2:00 — light work & follow-ups\n• 4:00 — exercise or walk\n• 7:00 — family / hobby time\n• 10:00 — prep tomorrow & early sleep 🌙';
    }
    if (q.contains('نكتة') || q.contains('joke')) {
      return ar ? 'واحد راح للدكتور قاله: يا دكتور كل ما أشرب قهوة عيني بتوجعني. قاله الدكتور: جرّب تشيل الملعقة من الكوباية الأول 😂' : 'Why did the smartphone go to therapy? It had too many unresolved notifications 😄';
    }
    if (q.contains('أفكار') || q.contains('مشاريع') || q.contains('ideas') || q.contains('project')) {
      return ar
          ? 'أفكار مشاريع سريعة ومفيدة 💡\n• تطبيق تذكير بمهام يومية بسيط وجميل\n• خدمة تلخيص محاضرات صوتية\n• متجر رقمي صغير لمنتجات محلية\n• منصة مسابقات معرفية مع نقاط وجوائز\n• أداة جدولة منشورات للصفحات الصغيرة\nتحب أطوّر لك فكرة منهم بخطة تنفيذ؟'
          : 'Quick useful project ideas 💡\n• A simple beautiful daily-task reminder app\n• Audio lecture summarizer service\n• Small digital store for local products\n• Knowledge quiz platform with points & prizes\n• Post scheduler for small pages\nWant me to expand one into a full plan?';
    }
    if (q.contains('صياغة') || q.contains('رسمي') || q.contains('formal')) {
      return ar ? 'اكتب مسودتك بعد "صياغة:" وأنا هحوّلها لصياغة رسمية مهذبة. مثال: صياغة: عايز أطلب اجتماع بكرة' : 'Write your draft after "formal:" and I will polish it into polite formal wording.';
    }
    if (q.startsWith('صياغة:')) {
      final src = input.split(':').skip(1).join(':').trim();
      return ar ? 'الصياغة الرسمية: "$src" — يُرجى التكرم بالاطلاع واتخاذ اللازم، مع جزيل الشكر والتقدير.' : 'Formal version: "$src" — kindly review and take the necessary action. Thank you.';
    }
    if (q.contains('مسألة') || q.contains('حساب') || q.contains('math') || RegExp(r'[\d\+\-\*/x×]').hasMatch(q) && q.length < 60) {
      final m = RegExp(r'(\d+(?:\.\d+)?)\s*([\+\-\*/x×])\s*(\d+(?:\.\d+)?)').firstMatch(input.replaceAll('×', 'x').replaceAll(',', '.'));
      if (m != null) {
        final a = double.parse(m.group(1)!);
        final b = double.parse(m.group(3)!);
        final op = m.group(2)!;
        final r = switch (op) { '+' => a + b, '-' => a - b, '*' || 'x' => a * b, '/' => b == 0 ? double.nan : a / b, _ => a };
        return ar ? 'النتيجة: $a $op $b = $r ✅' : 'Result: $a $op $b = $r ✅';
      }
      return ar ? 'ابعت المسألة بصيغة بسيطة زي: 12 + 8 أو 45 / 5 وأنا أحسبها فورًا.' : 'Send it like: 12 + 8 or 45 / 5 and I will compute it instantly.';
    }
    if (q.contains('شكر') || q.contains('thank')) {
      return ar ? 'العفو! 😊 أنا موجود في أي وقت. تحب أكتب لك خطة أو أترجم حاجة؟' : 'You are welcome! 😊 I am here anytime. Want a plan or a translation?';
    }
    return ar
        ? 'فهمتك 👍 بخصوص «${input.trim()}»: أقدر أساعدك أكتر لو كتبت طلبك بصيغة واضحة — مثلاً «ترجم: ...» أو «لخّص: ...» أو «اعمل خطة يومي». ولو ضفت مفتاح نموذج متقدم من الإعدادات، هردّ بإجابات أعمق وأدق.'
        : 'Got it 👍 About "${input.trim()}": I can help more with a clear format — e.g. "translate: ...", "summarize: ..." or "plan my day". Add an advanced model key in Settings for deeper answers.';
  }

  Future<String> _askRemote(String input) async {
    final key = store.aiApiKey;
    if (key == null || key.isEmpty) return _localReply(input);
    try {
      final uri = Uri.parse('https://api.openai.com/v1/chat/completions');
      final res = await http.post(
        uri,
        headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $key'},
        body: jsonEncode({
          'model': store.aiModel,
          'messages': [
            {'role': 'system', 'content': store.isAr ? 'أنت LUMEN مساعد ذكي ودود داخل تطبيق مراسلة. رد باختصار مفيد وبالعربية ما لم يطلب المستخدم غير ذلك.' : 'You are LUMEN, a friendly smart assistant inside a messaging app. Reply helpfully and concisely.'},
            {'role': 'user', 'content': input},
          ],
          'temperature': 0.7,
        }),
      ).timeout(const Duration(seconds: 25));
      if (res.statusCode == 200) {
        final j = jsonDecode(res.body) as Map<String, dynamic>;
        final choices = j['choices'] as List?;
        final msg = choices?.firstOrNull?['message'] as Map?;
        final content = (msg?['content'] as String?)?.trim();
        if (content != null && content.isNotEmpty) return content;
      }
      return _localReply(input);
    } catch (_) {
      return _localReply(input);
    }
  }

  Future<void> _send(String? preset) async {
    final text = (preset ?? _ctrl.text).trim();
    if (text.isEmpty || _thinking) return;
    _ctrl.clear();
    setState(() {
      _msgs.add(_AiMsg(true, text));
      _thinking = true;
    });
    Pulse.tap();
    _scrollDown();
    final reply = await _askRemote(text);
    if (!mounted) return;
    setState(() {
      _msgs.add(_AiMsg(false, reply));
      _thinking = false;
    });
    Pulse.send();
    _scrollDown();
  }

  void _keySheet() {
    final s = store.strings;
    final keyCtrl = TextEditingController(text: store.aiApiKey ?? '');
    final modelCtrl = TextEditingController(text: store.aiModel);
    showModalBottomSheet<void>(
      context: context, backgroundColor: Colors.transparent, isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, 12, 12, 12 + MediaQuery.of(ctx).viewInsets.bottom),
          child: GlassBox(
            padding: const EdgeInsets.all(16),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                const Icon(Icons.key_outlined, color: G.violet, size: 20),
                const SizedBox(width: 8),
                Text(s.t('ai_key_title'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5)),
              ]),
              const SizedBox(height: 6),
              Text(s.t('ai_key_sub'), style: TextStyle(color: G.muted(context), fontSize: 12.5)),
              const SizedBox(height: 14),
              TextField(controller: keyCtrl, obscureText: true, decoration: InputDecoration(labelText: s.t('ai_key_title'), hintText: s.t('ai_key_hint'))),
              const SizedBox(height: 10),
              TextField(controller: modelCtrl, decoration: InputDecoration(labelText: 'Model', hintText: s.t('ai_model_hint'))),
              const SizedBox(height: 16),
              Center(
                child: GButton(
                  label: s.t('ai_save'),
                  icon: Icons.check,
                  onPressed: () async {
                    await store.saveAiSettings(keyCtrl.text.trim().isEmpty ? null : keyCtrl.text.trim(), modelCtrl.text.trim());
                    if (!mounted) return;
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.t('ai_saved'))));
                  },
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final chips = ['chip_math', 'chip_translate', 'chip_summarize', 'chip_plan', 'chip_ideas', 'chip_joke', 'chip_formal'];
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Row(children: [
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(15), gradient: const LinearGradient(colors: [G.violet, G.pink]), boxShadow: [BoxShadow(color: G.violet.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 4))]),
            child: const Icon(Icons.smart_toy_outlined, color: Colors.white, size: 21),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('LUMEN', style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w900)),
              Text(_thinking ? s.t('ai_typing') : s.t('ai_sub'), style: TextStyle(fontSize: 11.5, color: _thinking ? G.violet : G.muted(context), fontWeight: _thinking ? FontWeight.w700 : FontWeight.w400), maxLines: 1, overflow: TextOverflow.ellipsis),
            ]),
          ),
          TapScale(
            onTap: () => setState(() => _showTasks = !_showTasks),
            child: Container(width: 40, height: 40, decoration: BoxDecoration(shape: BoxShape.circle, color: _showTasks ? G.violet.withValues(alpha: 0.18) : G.glass(context, a: 0.12)), child: Icon(Icons.task_alt_outlined, size: 19, color: _showTasks ? G.violet : G.teal)),
          ),
          const SizedBox(width: 8),
          TapScale(
            onTap: _keySheet,
            child: Container(width: 40, height: 40, decoration: BoxDecoration(shape: BoxShape.circle, color: G.glass(context, a: 0.12)), child: const Icon(Icons.key_outlined, size: 18, color: G.violet)),
          ),
          const SizedBox(width: 8),
          TapScale(
            onTap: () => setState(() => _msgs.clear()),
            child: Container(width: 40, height: 40, decoration: BoxDecoration(shape: BoxShape.circle, color: G.glass(context, a: 0.12)), child: const Icon(Icons.delete_outline, size: 18, color: G.danger)),
          ),
        ]),
      ),
      if (_showTasks) ...[
        const SizedBox(height: 10),
        _tasksPanel(s),
      ],
      Expanded(
        child: _msgs.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(26),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                      width: 76, height: 76,
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(26), gradient: const LinearGradient(colors: [G.violet, G.pink])),
                      child: const Icon(Icons.smart_toy_outlined, color: Colors.white, size: 34),
                    ),
                    const SizedBox(height: 14),
                    Text(s.t('ai_empty_title'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 6),
                    Text(s.t('ai_empty_sub'), textAlign: TextAlign.center, style: TextStyle(color: G.muted(context), fontSize: 13, height: 1.5)),
                  ]),
                ),
              )
            : ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                itemCount: _msgs.length + (_thinking ? 1 : 0),
                itemBuilder: (ctx, i) {
                  if (i >= _msgs.length) {
                    return Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 9),
                        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                        decoration: BoxDecoration(color: G.glass(context, a: 0.13), borderRadius: BorderRadius.circular(18)),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2.2, color: G.violet)),
                          const SizedBox(width: 9),
                          Text(s.t('ai_typing'), style: TextStyle(color: G.muted(context), fontSize: 12.5)),
                        ]),
                      ),
                    );
                  }
                  final m = _msgs[i];
                  return Align(
                    alignment: m.mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
                    child: Container(
                      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
                      margin: const EdgeInsets.only(bottom: 9),
                      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                      decoration: BoxDecoration(
                        color: m.mine ? G.violet.withValues(alpha: 0.92) : G.glass(context, a: 0.14),
                        borderRadius: BorderRadiusDirectional.only(
                          topStart: const Radius.circular(18), topEnd: const Radius.circular(18),
                          bottomStart: Radius.circular(m.mine ? 18 : 6), bottomEnd: Radius.circular(m.mine ? 6 : 18),
                        ),
                        border: m.mine ? null : Border.all(color: G.glass(context, a: 0.15)),
                      ),
                      child: Text(m.text, style: TextStyle(fontSize: 14, height: 1.45, color: m.mine ? Colors.white : null)),
                    ),
                  );
                },
              ),
      ),
      SizedBox(
        height: 42,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          children: [
            for (final c in chips)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: TapScale(
                  onTap: () => _send(s.t(c)),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), color: G.violet.withValues(alpha: 0.12), border: Border.all(color: G.violet.withValues(alpha: 0.28))),
                    child: Text(s.t(c), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: G.violet)),
                  ),
                ),
              ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
        child: Row(children: [
          Expanded(
            child: TextField(
              controller: _ctrl,
              minLines: 1, maxLines: 3,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _send(null),
              decoration: InputDecoration(hintText: s.t('ai_placeholder')),
            ),
          ),
          const SizedBox(width: 8),
          TapScale(
            onTap: () => _send(null),
            child: Container(
              width: 46, height: 46,
              decoration: BoxDecoration(shape: BoxShape.circle, gradient: const LinearGradient(colors: [G.violet, G.pink]), boxShadow: [BoxShadow(color: G.violet.withValues(alpha: 0.35), blurRadius: 12, offset: const Offset(0, 5))]),
              child: const Icon(Icons.send_outlined, size: 19, color: Colors.white),
            ),
          ),
        ]),
      ),
    ]);
  }

  Widget _tasksPanel(dynamic s) {
    final taskCtrl = TextEditingController();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: GlassBox(
        a: 0.12,
        padding: const EdgeInsets.fromLTRB(13, 11, 13, 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.task_alt_outlined, size: 17, color: G.violet),
            const SizedBox(width: 7),
            Text(s.t('my_tasks'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
          ]),
          const SizedBox(height: 9),
          if (store.aiTasks.isEmpty)
            Text(s.t('add_task_hint'), style: TextStyle(color: G.muted(context), fontSize: 12.5))
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 150),
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final t in store.aiTasks)
                    Row(children: [
                      Checkbox(value: t.done, activeColor: G.violet, onChanged: (_) => store.toggleAiTask(t.id)),
                      Expanded(child: Text(t.text, style: TextStyle(fontSize: 13, decoration: t.done ? TextDecoration.lineThrough : null, color: t.done ? G.muted(context) : null))),
                      IconButton(icon: const Icon(Icons.delete_outline, size: 17, color: G.danger), onPressed: () => store.deleteAiTask(t.id)),
                    ]),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: TextField(controller: taskCtrl, decoration: InputDecoration(hintText: s.t('add_task_hint'), contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10)))),
            const SizedBox(width: 8),
            TapScale(
              onTap: () {
                if (taskCtrl.text.trim().isEmpty) return;
                store.addAiTask(taskCtrl.text);
                taskCtrl.clear();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(color: G.violet, borderRadius: BorderRadius.circular(16)),
                child: Text(s.t('add'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12.5)),
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}
