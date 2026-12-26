import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../core/design.dart';
import '../core/pulse.dart';
import '../core/services.dart';
import '../core/store.dart';
import '../widgets/common.dart';

class _AiMsg {
  final bool mine;
  final String text;
  const _AiMsg(this.mine, this.text);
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

  ShadowStore get store => widget.store;

  @override
  void dispose() { _ctrl.dispose(); _scroll.dispose(); super.dispose(); }

  void _scrollBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 260), curve: Curves.easeOut);
    });
  }

  String _localReply(String input) {
    final q = input.toLowerCase();
    if (q.contains('ترجم') || q.contains('translate')) {
      return store.isAr
          ? 'تمام، ابعت الجملة اللي عايز تترجمها وسأترجمها فورًا. مثال: "مرحبا" → "Hello".'
          : 'Sure — send the sentence you want translated and I will translate it instantly.';
    }
    if (q.contains('لخص') || q.contains('summarize') || q.contains('summary')) {
      return store.isAr
          ? 'ابعت النص هنا وسألخصه لك في نقاط قصيرة وواضحة.'
          : 'Paste the text here and I will summarize it into short clear bullets.';
    }
    if (q.contains('خطة') || q.contains('plan') || q.contains('يومي')) {
      return store.isAr
          ? 'خطة يومية مقترحة:\n• ٩ صباحًا: أهم مهمة واحدة\n• ١١: رد على الرسائل المهمة\n• ١ ظهرًا: اجتماع/تركيز عميق\n• ٤ عصرًا: مراجعة وإغلاق المهام\n• ٩ مساءً: تخطيط بكرة + راحة'
          : 'Suggested day plan:\n• 9 AM: one top priority\n• 11 AM: important messages\n• 1 PM: deep work\n• 4 PM: review & wrap up\n• 9 PM: plan tomorrow + rest';
    }
    if (q.contains('نكتة') || q.contains('joke')) {
      return store.isAr
          ? 'مرة واحد راح للدكتور قاله: "يا دكتور كل ما أشرب قهوة بتوجعني عيني" الدكتور قاله: "جرّب تشيل الملعقة من الكوباية" 😄'
          : 'Why did the developer go broke? Because he used up all his cache.';
    }
    if (q.contains('أفكار') || q.contains('مشاريع') || q.contains('ideas') || q.contains('project')) {
      return store.isAr
          ? 'أفكار مشاريع سريعة:\n• تطبيق حجز خدمات محلي\n• متجر صغير على إنستجرام بمنتجات رقمية\n• خدمة تلخيص محتوى بالذكاء الاصطناعي\n• قناة محتوى تعليمي قصير\n• أداة إدارة مهام للأسر'
          : 'Quick project ideas:\n• Local services booking app\n• Small digital-products store\n• AI content summarizer\n• Short educational channel\n• Family task manager';
    }
    if (q.contains('صياغة') || q.contains('رسمية') || q.contains('formal')) {
      return store.isAr
          ? 'الصياغة الرسمية: "تحية طيبة وبعد، نرجو من سيادتكم التكرم بالموافقة على الطلب المذكور، وتفضلوا بقبول فائق الاحترام." ابعت نصك وسأصيغه رسميًا.'
          : 'Formal phrasing: "Dear Sir/Madam, kindly approve the above request. Thank you for your cooperation." Send your text and I will formalize it.';
    }
    if (q.contains('مسألة') || q.contains('رياضيات') || q.contains('math') || RegExp(r'^\s*[\d\s+\-*/().%]+$').hasMatch(q)) {
      final expr = RegExp(r'[\d+\-*/().\s%]+').firstMatch(input)?.group(0)?.trim() ?? '';
      if (expr.isNotEmpty) {
        try {
          final cleaned = expr.replaceAll('%', '/100');
          final value = _evalExpr(cleaned);
          if (value != null) return '${store.isAr ? 'النتيجة' : 'Result'}: $expr = $value';
        } catch (_) {}
      }
      return store.isAr ? 'ابعت المسألة بالأرقام مثل: 12 * (3 + 4) وسأحلها لك خطوة بخطوة.' : 'Send the numbers like: 12 * (3 + 4) and I will solve it step by step.';
    }
    if (q.contains('مرحبا') || q.contains('سلام') || q.contains('hello') || q.contains('hi')) {
      return store.isAr ? 'أهلاً بيك! 👋 اسألني عن أي حاجة: ترجمة، تلخيص، حسابات، أفكار، أو صياغة رسمية.' : 'Hello! 👋 Ask me anything: translation, summaries, math, ideas, or formal writing.';
    }
    if (q.contains('shadow') || q.contains('التطبيق') || q.contains('app')) {
      return store.isAr
          ? 'Shadow Chat هو تطبيق مراسلة يجمع محادثات وقنوات وحالات واستطلاعات ومسابقات ومساعد ذكي في مكان واحد.'
          : 'Shadow Chat is a messenger combining chats, channels, stories, polls, quizzes and an AI assistant in one place.';
    }
    return store.isAr
        ? 'فهمتك 👍 تقدر تسألني عن: ترجمة، تلخيص، حل مسائل، خطة يومية، أفكار مشاريع، نكتة، أو صياغة رسمية. جرّب الأزرار السريعة تحت.'
        : 'Got it 👍 I can help with translation, summaries, math, daily plans, project ideas, jokes, or formal writing. Try the quick chips below.';
  }

  double? _evalExpr(String expr) {
    // tiny safe evaluator: tokenize numbers/operators/parens
    final tokens = <dynamic>[];
    var i = 0;
    while (i < expr.length) {
      final c = expr[i];
      if (c == ' ') { i++; continue; }
      if ('+-*/()'.contains(c)) { tokens.add(c); i++; continue; }
      if (RegExp(r'\d').hasMatch(c) || c == '.') {
        var j = i;
        while (j < expr.length && RegExp(r'[\d.]').hasMatch(expr[j])) j++;
        tokens.add(double.parse(expr.substring(i, j)));
        i = j;
        continue;
      }
      return null;
    }
    var pos = 0;
    late double Function() parseExpr;
    late double Function() parseTerm;
    late double Function() parseFactor;
    parseExpr = () {
      var v = parseTerm();
      while (pos < tokens.length && (tokens[pos] == '+' || tokens[pos] == '-')) {
        final op = tokens[pos++];
        final r = parseTerm();
        v = op == '+' ? v + r : v - r;
      }
      return v;
    };
    parseTerm = () {
      var v = parseFactor();
      while (pos < tokens.length && (tokens[pos] == '*' || tokens[pos] == '/')) {
        final op = tokens[pos++];
        final r = parseFactor();
        v = op == '*' ? v * r : v / r;
      }
      return v;
    };
    parseFactor = () {
      if (pos >= tokens.length) throw const FormatException('eof');
      final t = tokens[pos++];
      if (t == '(') { final v = parseExpr(); if (pos < tokens.length && tokens[pos] == ')') pos++; return v; }
      if (t == '-') return -parseFactor();
      if (t is double) return t;
      throw const FormatException('bad');
    };
    final result = parseExpr();
    if (pos != tokens.length) return null;
    if (result == result.roundToDouble() && result.abs() < 1e15) return result.roundToDouble();
    return double.parse(result.toStringAsFixed(6));
  }

  Future<String> _remoteReply(String input) async {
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
            {'role': 'system', 'content': store.isAr ? 'أنت LUMEN مساعد ذكي داخل تطبيق Shadow Chat. رد بالعربية بشكل مختصر وواضح.' : 'You are LUMEN, a smart assistant inside Shadow Chat. Reply concisely and clearly.'},
            {'role': 'user', 'content': input},
          ],
        }),
      ).timeout(const Duration(seconds: 25));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final choices = data['choices'] as List?;
        final msg = choices?.firstOrNull?['message'] as Map<String, dynamic>?;
        final content = msg?['content']?.toString().trim();
        if (content != null && content.isNotEmpty) return content;
      }
    } catch (_) {}
    return _localReply(input);
  }

  Future<void> _ask(String text) async {
    final q = text.trim();
    if (q.isEmpty || _thinking) return;
    Pulse.send();
    setState(() { _msgs.add(_AiMsg(true, q)); _thinking = true; _ctrl.clear(); });
    _scrollBottom();
    final reply = await _remoteReply(q);
    if (!mounted) return;
    setState(() { _msgs.add(_AiMsg(false, reply)); _thinking = false; });
    _scrollBottom();
  }

  void _openKeySheet() {
    final s = store.strings;
    final keyCtrl = TextEditingController(text: store.aiApiKey ?? '');
    final modelCtrl = TextEditingController(text: store.aiModel);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(color: G.surface(context), borderRadius: const BorderRadius.vertical(top: Radius.circular(26))),
        padding: EdgeInsets.fromLTRB(18, 12, 18, 18 + MediaQuery.of(ctx).viewInsets.bottom),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Center(child: Container(width: 42, height: 4, decoration: BoxDecoration(color: G.muted(context).withValues(alpha: 0.4), borderRadius: BorderRadius.circular(4)))),
          const SizedBox(height: 12),
          Text(s.t('ai_key_title'), style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(s.t('ai_key_sub'), style: TextStyle(color: G.muted(context), fontSize: 13)),
          const SizedBox(height: 14),
          TextField(controller: keyCtrl, obscureText: true, decoration: InputDecoration(labelText: s.t('ai_key_title'), hintText: s.t('ai_key_hint'))),
          const SizedBox(height: 10),
          TextField(controller: modelCtrl, decoration: InputDecoration(labelText: s.t('ai_model_hint'), hintText: 'gpt-4o-mini')),
          const SizedBox(height: 16),
          GButton(
            label: s.t('ai_save'),
            icon: Icons.save_outlined,
            onPressed: () async {
              await store.saveAiSettings(keyCtrl.text.trim().isEmpty ? null : keyCtrl.text.trim(), modelCtrl.text);
              if (ctx.mounted) Navigator.pop(ctx);
              if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.t('ai_saved'))));
            },
          ),
        ]),
      ),
    );
  }

  void _tasksSheet() {
    final s = store.strings;
    final c = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.8),
        decoration: BoxDecoration(color: G.surface(context), borderRadius: const BorderRadius.vertical(top: Radius.circular(26))),
        padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + MediaQuery.of(ctx).viewInsets.bottom),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Center(child: Container(width: 42, height: 4, decoration: BoxDecoration(color: G.muted(context).withValues(alpha: 0.4), borderRadius: BorderRadius.circular(4)))),
          const SizedBox(height: 12),
          Row(children: [
            Text(s.t('my_tasks'), style: Theme.of(context).textTheme.titleLarge),
            const Spacer(),
            Text('${store.aiTasks.where((t) => t.done).length}/${store.aiTasks.length}', style: TextStyle(color: G.muted(context), fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: TextField(controller: c, decoration: InputDecoration(hintText: s.t('add_task_hint')))),
            const SizedBox(width: 8),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: G.teal, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
              onPressed: () async {
                if (c.text.trim().isEmpty) return;
                await store.addAiTask(c.text);
                c.clear();
                if (ctx.mounted) (ctx as Element).markNeedsBuild();
                setState(() {});
              },
              child: Text(s.t('add')),
            ),
          ]),
          const SizedBox(height: 8),
          Flexible(
            child: store.aiTasks.isEmpty
                ? Padding(padding: const EdgeInsets.all(20), child: Text(s.t('add_task_hint'), style: TextStyle(color: G.muted(context))))
                : ListView.builder(
                    shrinkWrap: true,
                    itemCount: store.aiTasks.length,
                    itemBuilder: (_, i) {
                      final t = store.aiTasks[i];
                      return ListTile(
                        leading: Checkbox(value: t.done, activeColor: G.teal, onChanged: (_) => store.toggleAiTask(t.id)),
                        title: Text(t.text, style: TextStyle(decoration: t.done ? TextDecoration.lineThrough : null, color: t.done ? G.muted(context) : null)),
                        subtitle: Text(TimeFmt.ago(t.createdAt, isAr: store.isAr)),
                        trailing: IconButton(icon: const Icon(Icons.delete_outline, color: G.danger), onPressed: () => store.deleteAiTask(t.id)),
                      );
                    },
                  ),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final chips = ['chip_math', 'chip_translate', 'chip_summarize', 'chip_plan', 'chip_ideas', 'chip_joke', 'chip_formal'];
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          Container(width: 38, height: 38, decoration: BoxDecoration(borderRadius: BorderRadius.circular(13), gradient: const LinearGradient(colors: [G.violet, G.teal])), child: const Icon(Icons.auto_awesome, color: Colors.white, size: 20)),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(s.t('ask_lumen'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
            Text(s.t('ask_lumen_sub'), style: TextStyle(fontSize: 12, color: G.muted(context))),
          ])),
        ]),
        actions: [
          IconButton(icon: const Icon(Icons.task_alt_outlined), tooltip: s.t('my_tasks'), onPressed: _tasksSheet),
          IconButton(icon: const Icon(Icons.vpn_key_outlined), tooltip: s.t('ai_key_title'), onPressed: _openKeySheet),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: s.t('clear_ai_chat'),
            onPressed: () => setState(() => _msgs.clear()),
          ),
        ],
      ),
      body: ChatBackdrop(
        child: Column(children: [
          Expanded(
            child: _msgs.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(26),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Container(width: 84, height: 84, decoration: BoxDecoration(borderRadius: BorderRadius.circular(26), gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [G.violet, G.teal, G.telegram])), child: const Icon(Icons.auto_awesome, color: Colors.white, size: 40)),
                        const SizedBox(height: 16),
                        Text(s.t('ai_empty_title'), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
                        const SizedBox(height: 6),
                        Text(s.t('ai_empty_sub'), textAlign: TextAlign.center, style: TextStyle(color: G.muted(context), height: 1.5)),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(color: G.teal.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(16)),
                          child: Text(store.aiApiKey != null && store.aiApiKey!.isNotEmpty ? store.aiModel : s.t('ai_sub'), style: const TextStyle(color: G.teal, fontWeight: FontWeight.w700, fontSize: 12.5)),
                        ),
                      ]),
                    ),
                  )
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
                    itemCount: _msgs.length + (_thinking ? 1 : 0),
                    itemBuilder: (_, i) {
                      if (i == _msgs.length) {
                        return Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                            decoration: BoxDecoration(color: G.receivedBubble(context), borderRadius: BorderRadius.circular(18)),
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: G.teal)),
                              const SizedBox(width: 9),
                              Text(s.t('ai_typing'), style: TextStyle(color: G.muted(context))),
                            ]),
                          ),
                        );
                      }
                      final m = _msgs[i];
                      return Align(
                        alignment: m.mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
                        child: Container(
                          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.82),
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                          decoration: BoxDecoration(
                            color: m.mine ? G.sentBubble(context) : G.receivedBubble(context),
                            borderRadius: BorderRadiusDirectional.only(topStart: const Radius.circular(16), topEnd: const Radius.circular(16), bottomStart: Radius.circular(m.mine ? 16 : 4), bottomEnd: Radius.circular(m.mine ? 4 : 16)),
                          ),
                          child: LinkText(m.text, style: TextStyle(fontSize: 15, height: 1.4, color: m.mine ? (G.isDark(context) ? Colors.white : const Color(0xFF111B21)) : G.ink(context))),
                        ),
                      );
                    },
                  ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              children: [
                for (final key in chips)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: TapScale(
                      onTap: () => _ask(s.t(key)),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                        decoration: BoxDecoration(color: G.surface(context), borderRadius: BorderRadius.circular(18), border: Border.all(color: G.divider(context))),
                        child: Text(s.t(key), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 10),
            child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(color: G.surface(context), borderRadius: BorderRadius.circular(26)),
                  child: TextField(
                    controller: _ctrl,
                    maxLines: 4, minLines: 1,
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) => _ask(_ctrl.text),
                    decoration: InputDecoration(hintText: s.t('ai_placeholder'), border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none, filled: false, contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              TapScale(
                onTap: () => _ask(_ctrl.text),
                child: Container(width: 50, height: 50, decoration: BoxDecoration(shape: BoxShape.circle, color: _ctrl.text.trim().isEmpty ? G.muted(context).withValues(alpha: 0.5) : G.teal), child: const Icon(Icons.send, color: Colors.white, size: 22)),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}
