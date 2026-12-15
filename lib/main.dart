  void backgroundPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.card,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (_) => SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('خلفية المحادثة',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: context.fg)),
              const SizedBox(height: 16),
              Wrap(spacing: 12, runSpacing: 12, children: [
                for (int i = 0; i < chatBackgrounds.length; i++)
                  GestureDetector(
                    onTap: () {
                      setState(() => widget.item.bgIndex = i);
                      Navigator.pop(context);
                    },
                    child: Column(children: [
                      Container(
                        width: 62, height: 88,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                              begin: Alignment.topCenter, end: Alignment.bottomCenter,
                              colors: chatBackgrounds[i].$2),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: widget.item.bgIndex == i ? primary : context.line, width: 2),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(chatBackgrounds[i].$1, style: TextStyle(fontSize: 11, color: context.sub)),
                    ]),
                  ),
              ]),
              const SizedBox(height: 14),
              ghostButton(context, 'اختيار من المعرض', () {
                Navigator.pop(context);
                toast(context, 'اختر صورة من المعرض');
              }),
            ]),
          ),
        ),
      ),
    );
  }

  String get subtitle {
    final c = widget.item;
    if (c.ai) return 'مساعد ذكي رسمي';
    if (c.blocked) return 'محظور';
    if (c.type != ChatType.direct) return c.members;
    return c.online ? 'متصل الآن' : 'آخر ظهور قريبًا';
  }

  Widget _bubble(Msg m) {
    if (m.system) {
      return Center(
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
          decoration: BoxDecoration(
            color: context.fill,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(m.text, style: TextStyle(fontSize: 12, color: context.sub)),
        ),
      );
    }
    if (m.sticker && !m.deletedForAll) {
      return GestureDetector(
        onLongPress: () => messageOptions(m),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
            if (m.text.length <= 2)
              Text(m.text, style: const TextStyle(fontSize: 62))
            else
              Container(
                width: 130, height: 130,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF2A3F45), Color(0xFF3D6B72)]),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(m.icon, size: 48, color: Colors.white70),
              ),
            if (m.stickerWithSound) ...[
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () => setState(() => m.soundOn = !m.soundOn),
                child: Container(
                  width: 28, height: 28,
                  decoration: BoxDecoration(
                    color: context.card.withValues(alpha: 0.85),
                    shape: BoxShape.circle,
                    border: Border.all(color: context.line),
                  ),
                  child: Icon(
                      m.soundOn ? Icons.volume_up_outlined : Icons.volume_off_outlined,
                      size: 15, color: primary),
                ),
              ),
            ],
          ]),
        ),
      );
    }
    return GestureDetector(
      onLongPress: () => messageOptions(m),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 7),
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.74),
            decoration: BoxDecoration(
              color: m.mine ? primaryDeep : context.card,
              border: Border.all(color: m.mine ? Colors.transparent : context.line),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(18),
                topRight: const Radius.circular(18),
                bottomLeft: Radius.circular(m.mine ? 18 : 4),
                bottomRight: Radius.circular(m.mine ? 4 : 18),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (m.replyTo != null && !m.deletedForAll)
                  Container(
                    margin: const EdgeInsets.only(bottom: 7),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(10),
                      border: const Border(right: BorderSide(color: primary, width: 3)),
                    ),
                    child: Text(m.replyTo!, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, color: Colors.white70)),
                  ),
                if (m.icon != null && !m.deletedForAll) ...[
                  Container(
                    width: 190, height: 130,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [Color(0xFF2A3F45), Color(0xFF3D6B72)]),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(m.icon, size: 44, color: Colors.white70),
                  ),
                  const SizedBox(height: 6),
                ],
                if (m.voice && !m.deletedForAll)
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.play_arrow_rounded,
                        color: m.mine ? Colors.white : context.fg, size: 28),
                    const SizedBox(width: 8),
                    for (final h in [10.0, 18.0, 26.0, 14.0, 22.0, 12.0, 20.0, 16.0])
                      Container(
                        width: 3, height: h,
                        margin: const EdgeInsets.symmetric(horizontal: 1.5),
                        decoration: BoxDecoration(
                            color: m.mine ? Colors.white70 : context.sub,
                            borderRadius: BorderRadius.circular(2)),
                      ),
                    const SizedBox(width: 8),
                    Text('0:${m.voiceSeconds.toString().padLeft(2, '0')}',
                        style: TextStyle(fontSize: 12, color: m.mine ? Colors.white70 : context.sub)),
                  ])
                else
                  Text(
                    m.deletedForAll ? 'حُذفت هذه الرسالة' : m.text,
                    style: TextStyle(
                        fontSize: 15,
                        fontStyle: m.deletedForAll ? FontStyle.italic : FontStyle.normal,
                        color: m.deletedForAll
                            ? context.sub
                            : m.mine
                                ? Colors.white
                                : context.fg),
                  ),
                const SizedBox(height: 3),
                Row(mainAxisSize: MainAxisSize.min, children: [
                  if (m.saved) ...[
                    Icon(Icons.bookmark_rounded, size: 12,
                        color: m.mine ? Colors.white54 : context.sub),
                    const SizedBox(width: 4),
                  ],
                  Text(m.time,
                      style: TextStyle(fontSize: 10, color: m.mine ? Colors.white54 : context.sub)),
                  if (m.mine && !m.deletedForAll) ...[
                    const SizedBox(width: 4),
                    const Icon(Icons.done_all_rounded, size: 14, color: Colors.white70),
                  ],
                ]),
              ],
            ),
          ),
          if (m.reaction != null)
            Positioned(
              bottom: 2,
              left: m.mine ? null : -6,
              right: m.mine ? -6 : null,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: context.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: context.line),
                ),
                child: Text(m.reaction ?? '', style: const TextStyle(fontSize: 13)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _panel() {
    return Container(
      height: 270,
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
      child: Column(children: [
        Row(children: [
          for (final entry in [(0, 'ملصقات'), (1, 'إيموجي')])
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: GestureDetector(
                onTap: () => setState(() => panelTab = entry.$1),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                  decoration: BoxDecoration(
                    color: panelTab == entry.$1 ? primaryDeep : context.fill,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(entry.$2,
                      style: TextStyle(
                          fontSize: 13, color: panelTab == entry.$1 ? Colors.white : context.sub)),
                ),
              ),
            ),
          const Spacer(),
          if (panelTab == 0)
            TextButton.icon(
              onPressed: createSticker,
              icon: const Icon(Icons.add_rounded, size: 18, color: primary),
              label: const Text('ملصق جديد', style: TextStyle(color: primary, fontSize: 13)),
            ),
        ]),
        const SizedBox(height: 8),
        if (panelTab == 1) ...[
          SizedBox(
            height: 34,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: emojiCategories.keys.length,
              separatorBuilder: (_, __) => const SizedBox(width: 7),
              itemBuilder: (_, i) {
                final cat = emojiCategories.keys.elementAt(i);
                final selected = emojiCategory == cat;
                return GestureDetector(
                  onTap: () => setState(() => emojiCategory = cat),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: selected ? primary.withValues(alpha: 0.18) : context.fill,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(cat,
                        style: TextStyle(fontSize: 12, color: selected ? primary : context.sub)),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
        ],
        Expanded(
          child: panelTab == 0
              ? GridView.count(
                  crossAxisCount: 4,
                  children: [
                    for (final s in myStickers)
                      GestureDetector(
                        onTap: () => sendSticker(s),
                        onLongPress: () {
                          setState(() => myStickers.remove(s));
                          toast(context, 'تم حذف الملصق');
                        },
                        child: Center(
                          child: s.label.length <= 2
                              ? Text(s.label, style: const TextStyle(fontSize: 42))
                              : Container(
                                  width: 64, height: 64,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                        colors: [Color(0xFF2A3F45), Color(0xFF3D6B72)]),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Icon(s.icon, color: Colors.white70, size: 28),
                                ),
                        ),
                      ),
                  ],
                )
              : GridView.count(
                  crossAxisCount: 8,
                  children: [
                    for (final e in (emojiCategories[emojiCategory] ?? '').split(' '))
                      GestureDetector(
                        onTap: () => setState(() => input.text = '${input.text}$e'),
                        child: Center(child: Text(e, style: const TextStyle(fontSize: 26))),
                      ),
                  ],
                ),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.item;
    final pinned = pinnedMessage;
    final canWrite = c.type != ChatType.channel && c.joined && !c.blocked;
    return Scaffold(
      body: Stack(children: [
        Positioned.fill(
          child: context.isDark
              ? DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter, end: Alignment.bottomCenter,
                      colors: chatBackgrounds[c.bgIndex].$2,
                    ),
                  ),
                  child: const SizedBox.expand(),
                )
              : const Bg(),
        ),
        SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(children: [
                IconButton(onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.arrow_back_rounded, color: context.fg)),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => Navigator.of(context)
                        .push(MaterialPageRoute(builder: (_) => InfoScreen(item: c)))
                        .then((_) => setState(() {})),
                    child: Row(children: [
                      roundAvatar(context, size: 42,
                          child: c.ai
                              ? const Icon(Icons.auto_awesome_outlined, color: primary, size: 21)
                              : c.type == ChatType.direct
                                  ? Text(initialOf(c.name),
                                      style: const TextStyle(color: primary, fontWeight: FontWeight.bold))
                                  : Icon(
                                      c.type == ChatType.group
                                          ? Icons.groups_2_outlined
                                          : Icons.campaign_outlined,
                                      color: primary, size: 21)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Flexible(
                              child: Text(c.name, overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold, color: context.fg)),
                            ),
                            if (c.verified || c.owner) ...[
                              const SizedBox(width: 5),
                              verifiedBadge(owner: c.owner, size: 15),
                            ],
                          ]),
                          Text(subtitle,
                              style: TextStyle(
                                  color: c.online && c.type == ChatType.direct ? green : context.sub,
                                  fontSize: 12)),
                        ]),
                      ),
                    ]),
                  ),
                ),
                IconButton(
                  onPressed: backgroundPicker,
                  icon: Icon(Icons.wallpaper_outlined, color: context.fg),
                ),
                IconButton(
                  onPressed: () {
                    setState(() => c.muted = !c.muted);
                    toast(context, c.muted ? 'تم الكتم' : 'تم إلغاء الكتم');
                  },
                  icon: Icon(
                      c.muted ? Icons.notifications_off_outlined : Icons.notifications_none_rounded,
                      color: context.fg),
                ),
                if (c.type == ChatType.direct && !c.blocked && !c.ai)
                  IconButton(onPressed: () {}, icon: Icon(Icons.call_outlined, color: context.fg)),
              ]),
            ),
            Divider(color: context.line, height: 1),
            if (pinned != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                color: primary.withValues(alpha: 0.10),
                child: Row(children: [
                  const Icon(Icons.push_pin_outlined, size: 15, color: primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(pinned.text, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 13, color: context.sub)),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => pinnedMessage = null),
                    child: Icon(Icons.close_rounded, size: 17, color: context.sub),
                  ),
                ]),
              ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: messages.length,
                itemBuilder: (_, i) {
                  final m = messages[i];
                  return m.system
                      ? _bubble(m)
                      : Align(
                          alignment: m.mine
                              ? AlignmentDirectional.centerEnd
                              : AlignmentDirectional.centerStart,
                          child: _bubble(m),
                        );
                },
              ),
            ),
            if (replyingTo != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
                child: Glass(
                  radius: 16,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  child: Row(children: [
                    const Icon(Icons.reply_rounded, size: 17, color: primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(replyingTo?.text ?? '', maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 13, color: context.sub)),
                    ),
                    GestureDetector(
                      onTap: () => setState(() => replyingTo = null),
                      child: Icon(Icons.close_rounded, size: 17, color: context.sub),
                    ),
                  ]),
                ),
              ),
            if (c.blocked)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                child: ghostButton(context, 'إلغاء الحظر', () {
                  setState(() => c.blocked = false);
                  toast(context, 'تم إلغاء الحظر');
                }),
              )
            else if (!c.joined)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                child: primaryButton(
                  c.type == ChatType.channel ? 'اشتراك' : 'انضمام إلى المجموعة',
                  () {
                    setState(() {
                      c.joined = true;
                      messages.add(Msg('انضممت إلى ${c.name}', false, '', system: true));
                    });
                    toast(context, 'تم الانضمام');
                  },
                ),
              )
            else if (c.type == ChatType.channel)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                child: ghostButton(context, 'إلغاء الاشتراك', () {
                  setState(() => c.joined = false);
                  toast(context, 'تم إلغاء الاشتراك');
                }),
              )
            else if (canWrite) ...[
              if (recording)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
                  child: Glass(
                    radius: 27,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    child: Row(children: [
                      Container(width: 10, height: 10,
                          decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle)),
                      const SizedBox(width: 10),
                      Text('جارٍ التسجيل 0:${recordSeconds.toString().padLeft(2, '0')}',
                          style: TextStyle(fontSize: 14, color: context.fg)),
                      const Spacer(),
                      Text('ارفع إصبعك للإرسال',
                          style: TextStyle(fontSize: 12, color: context.sub)),
                    ]),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
                  child: Row(children: [
                    GestureDetector(
                      onTap: attach,
                      child: Container(
                        width: 46, height: 46,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: context.fill,
                          border: Border.all(color: primary.withValues(alpha: 0.35)),
                        ),
                        child: const Icon(Icons.add_rounded, color: primary, size: 24),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: input,
                        style: TextStyle(color: context.fg),
                        decoration: fieldDec(context, 'اكتب رسالة').copyWith(
                          suffixIcon: IconButton(
                            onPressed: () => setState(() => showPanel = !showPanel),
                            icon: Icon(
                                showPanel ? Icons.keyboard_outlined : Icons.emoji_emotions_outlined,
                                color: primary, size: 23),
                          ),
                        ),
                        onSubmitted: (_) => send(),
                        onTap: () => setState(() => showPanel = false),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (input.text.trim().isEmpty)
                      GestureDetector(
                        onLongPressStart: (_) => startRecording(),
                        onLongPressEnd: (_) => stopRecording(true),
                        onTap: () => toast(context, 'اضغط مطولًا للتسجيل'),
                        child: Container(
                          width: 52, height: 52,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            gradient: const LinearGradient(colors: [primary, primaryDeep]),
                          ),
                          child: const Icon(Icons.mic_none_rounded, color: Colors.white, size: 24),
                        ),
                      )
                    else
                      GestureDetector(
                        onTap: send,
                        child: Container(
                          width: 52, height: 52,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            gradient: const LinearGradient(colors: [primary, primaryDeep]),
                          ),
                          child: const Icon(Icons.send_rounded, color: Colors.white, size: 22),
                        ),
                      ),
                  ]),
                ),
              if (showPanel) _panel(),
            ],
          ]),
        ),
      ]),
    );
  }
}
