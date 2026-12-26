import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:image/image.dart' as img;

import '../core/design.dart';
import 'package:path_provider/path_provider.dart';
import '../core/store.dart';

/// Photo editor used BEFORE sending or setting a profile picture:
/// crop ratios, rotate/flip, color filters, brightness/contrast,
/// freehand drawing, and caption text — with live preview + confirm.
class PhotoEditorScreen extends StatefulWidget {
  final ShadowStore store;
  final String imagePath;
  const PhotoEditorScreen({super.key, required this.store, required this.imagePath});

  @override
  State<PhotoEditorScreen> createState() => _PhotoEditorScreenState();
}

class _Stroke {
  final List<Offset> pts;
  final Color color;
  final double width;
  _Stroke(this.pts, this.color, this.width);
}

class _PhotoEditorScreenState extends State<PhotoEditorScreen> {
  double _turns = 0; // quarter turns
  bool _flip = false;
  int _filter = 0; // 0 none, 1 warm, 2 cool, 3 mono, 4 vivid
  double _bright = 0; // -0.4..0.4
  double _contrast = 1; // 0.6..1.5
  String _ratio = 'free'; // free | 1:1 | 4:5 | 16:9
  final List<_Stroke> _strokes = [];
  _Stroke? _current;
  Color _drawColor = G.teal;
  String _caption = '';
  final _captionCtrl = TextEditingController();
  final _boundaryKey = GlobalKey();
  bool _saving = false;

  ShadowStore get store => widget.store;

  static const _filters = <List<double>?>[
    null,
    [1.12, 1.02, 0.82, 0, 0, 0, 0, 0.98, 0.88, 0, 0, 0, 0.92, 0.95, 0.78, 0, 0, 0, 1, 10, 6, 4],
    [0.88, 0.98, 1.14, 0, 0, 0, 1.0, 1.06, 0, 0, 0, 0.95, 1.05, 0, 0, 0, 0.86, 1.08, 1, -6, 6, 10],
    [0.55, 0.55, 0.55, 0, 12, 0.55, 0.55, 0.55, 0, 12, 0.55, 0.55, 0.55, 0, 12, 0, 0, 0, 1, 0, 0, 0],
    [1.18, 0, 0, 0, -12, 0, 1.14, 0, 0, -8, 0, 0, 1.10, 0, 0, -6, 0, 0, 0, 1, 18, 10, 6],
  ];

  Widget _applyFilters(Widget child) {
    Widget w = child;
    if (_filter != 0) w = ColorFiltered(colorFilter: ColorFilter.matrix(_filters[_filter]!), child: w);
    if (_contrast != 1) {
      final c = _contrast;
      w = ColorFiltered(
        colorFilter: ColorFilter.matrix([
          c, 0, 0, 0, (1 - c) * 127.5,
          0, c, 0, 0, (1 - c) * 127.5,
          0, 0, c, 0, (1 - c) * 127.5,
          0, 0, 0, 1, 0,
        ]),
        child: w,
      );
    }
    if (_bright != 0) {
      final b = _bright * 255;
      w = ColorFiltered(
        colorFilter: ColorFilter.matrix([
          1, 0, 0, 0, b,
          0, 1, 0, 0, b,
          0, 0, 1, 0, b,
          0, 0, 0, 1, 0,
        ]),
        child: w,
      );
    }
    return w;
  }

  double get _aspect {
    return switch (_ratio) {
      '1:1' => 1.0,
      '4:5' => 4 / 5,
      '16:9' => 16 / 9,
      _ => 4 / 5,
    };
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final boundary = _boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      final pixelRatio = 2.0;
      final image = await boundary.toImage(pixelRatio: pixelRatio);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;
      final bytes = byteData.buffer.asUint8List();
      final decoded = img.decodeImage(bytes);
      if (decoded == null) return;
      // apply quarter turns + flip baked already by transforms; re-encode as jpg
      final jpg = img.encodeJpg(decoded, quality: 88);
      final docs = await getApplicationDocumentsDirectory();
      final dir = await Directory('${docs.path}/edited').create(recursive: true);
      final path = '${dir.path}/edited_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await File(path).writeAsBytes(jpg);
      if (!mounted) return;
      Navigator.of(context).pop(path);
    } catch (_) {
      if (mounted) Navigator.of(context).pop(widget.imagePath);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _captionCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final size = MediaQuery.of(context).size;
    final boxW = size.width - 32;
    final boxH = _ratio == 'free' ? size.height * 0.52 : boxW / _aspect;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('photo_editor_title')),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.2, color: G.teal))
                : Text(s.t('use_photo'), style: const TextStyle(color: G.teal, fontWeight: FontWeight.w900, fontSize: 15)),
          ),
        ],
      ),
      body: MeshBackground(
        child: SafeArea(
          child: Column(children: [
            const SizedBox(height: 10),
            // Preview with drawing overlay
            Center(
              child: RepaintBoundary(
                key: _boundaryKey,
                child: Container(
                  width: boxW, height: boxH.clamp(220, size.height * 0.55),
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), color: Colors.black12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Stack(fit: StackFit.expand, children: [
                      Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.rotationZ(_turns * 1.5708) * ( _flip ? Matrix4.diagonal3Values(-1, 1, 1) : Matrix4.identity()),
                        child: _applyFilters(
                          Image.file(File(widget.imagePath), fit: BoxFit.cover, width: double.infinity, height: double.infinity),
                        ),
                      ),
                      // drawing layer
                      GestureDetector(
                        onPanStart: (d) {
                          setState(() => _current = _Stroke([d.localPosition], _drawColor, 4));
                        },
                        onPanUpdate: (d) {
                          setState(() => _current?.pts.add(d.localPosition));
                        },
                        onPanEnd: (_) {
                          if (_current != null) setState(() { _strokes.add(_current!); _current = null; });
                        },
                        child: CustomPaint(
                          painter: _DrawPainter([..._strokes, if (_current != null) _current!]),
                          size: Size.infinite,
                        ),
                      ),
                      if (_caption.isNotEmpty)
                        Positioned(
                          bottom: 14, left: 14, right: 14,
                          child: Text(_caption, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900, shadows: [Shadow(color: Colors.black54, blurRadius: 10)])),
                        ),
                    ]),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            // Tools row
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                children: [
                  _tool(Icons.crop, s.t('crop'), () => _ratioMenu(s)),
                  _tool(Icons.rotate_right, s.t('rotate'), () => setState(() => _turns = (_turns + 1) % 4)),
                  _tool(Icons.flip, s.t('flip'), () => setState(() => _flip = !_flip)),
                  _tool(Icons.brightness_6_outlined, s.t('brightness'), () => _brightMenu(s)),
                  _tool(Icons.contrast_outlined, s.t('contrast'), () => _contrastMenu(s)),
                  _tool(Icons.auto_awesome_outlined, s.t('filter'), () => _filterMenu(s)),
                  _tool(Icons.brush_outlined, s.t('draw'), () => _drawMenu(s)),
                  _tool(Icons.text_fields, s.t('text_on_photo'), () => _captionMenu(s)),
                ],
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
              child: GButton(label: s.t('use_photo'), icon: Icons.check, onPressed: _save, loading: _saving),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _tool(IconData icon, String label, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: TapScale(
        onTap: onTap,
        child: GlassBox(
          a: 0.16,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 17, color: G.teal),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
          ]),
        ),
      ),
    );
  }

  void _ratioMenu(dynamic s) {
    showModalBottomSheet<void>(
      context: context, backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: GlassBox(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              for (final r in ['free', '1:1', '4:5', '16:9'])
                ListTile(
                  leading: Icon(r == _ratio ? Icons.check_circle : Icons.circle_outlined, color: G.teal, size: 20),
                  title: Text(r == 'free' ? s.t('crop') : r, textDirection: TextDirection.ltr),
                  onTap: () { Navigator.pop(ctx); setState(() => _ratio = r); },
                ),
            ]),
          ),
        ),
      ),
    );
  }

  void _brightMenu(dynamic s) => _sliderSheet(s.t('brightness'), _bright, -0.4, 0.4, (v) => setState(() => _bright = v));
  void _contrastMenu(dynamic s) => _sliderSheet(s.t('contrast'), _contrast, 0.6, 1.5, (v) => setState(() => _contrast = v));

  void _sliderSheet(String title, double value, double min, double max, ValueChanged<double> onChanged) {
    var v = value;
    showModalBottomSheet<void>(
      context: context, backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: GlassBox(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
            child: StatefulBuilder(
              builder: (ctx2, setLocal) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
                Slider(value: v, min: min, max: max, activeColor: G.teal, onChanged: (nv) { setLocal(() => v = nv); onChanged(nv); }),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  void _filterMenu(dynamic s) {
    final names = [s.t('filter'), 'Warm', 'Cool', 'Mono', 'Vivid'];
    showModalBottomSheet<void>(
      context: context, backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: GlassBox(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              for (var i = 0; i < 5; i++)
                ListTile(
                  leading: Icon(i == _filter ? Icons.check_circle : Icons.circle_outlined, color: G.teal, size: 20),
                  title: Text(names[i]),
                  onTap: () { Navigator.pop(ctx); setState(() => _filter = i); },
                ),
            ]),
          ),
        ),
      ),
    );
  }

  void _drawMenu(dynamic s) {
    showModalBottomSheet<void>(
      context: context, backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: GlassBox(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.t('draw'), style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              Row(children: [
                for (final c in [G.teal, G.pink, G.violet, G.gold, Colors.white, Colors.black])
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 10),
                    child: TapScale(
                      onTap: () { Navigator.pop(ctx); setState(() => _drawColor = c); },
                      child: Container(width: 34, height: 34, decoration: BoxDecoration(shape: BoxShape.circle, color: c, border: Border.all(color: Colors.white, width: 2))),
                    ),
                  ),
              ]),
              const SizedBox(height: 8),
              TextButton(onPressed: () { Navigator.pop(ctx); setState(() => _strokes.clear()); }, child: Text(s.t('clear_draw'))),
            ]),
          ),
        ),
      ),
    );
  }

  void _captionMenu(dynamic s) {
    showModalBottomSheet<void>(
      context: context, backgroundColor: Colors.transparent, isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, 12, 12, 12 + MediaQuery.of(ctx).viewInsets.bottom),
          child: GlassBox(
            padding: const EdgeInsets.all(16),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(
                controller: _captionCtrl,
                autofocus: true,
                decoration: InputDecoration(labelText: s.t('text_on_photo')),
                onSubmitted: (v) { Navigator.pop(ctx); setState(() => _caption = v); },
              ),
              const SizedBox(height: 10),
              GButton(label: s.t('apply'), onPressed: () { Navigator.pop(ctx); setState(() => _caption = _captionCtrl.text); }),
            ]),
          ),
        ),
      ),
    );
  }
}

class _DrawPainter extends CustomPainter {
  final List<_Stroke> strokes;
  _DrawPainter(this.strokes);
  @override
  void paint(Canvas canvas, Size size) {
    for (final st in strokes) {
      if (st.pts.length < 2) continue;
      final paint = Paint()..color = st.color..strokeWidth = st.width..strokeCap = StrokeCap.round..style = PaintingStyle.stroke;
      final path = Path()..moveTo(st.pts.first.dx, st.pts.first.dy);
      for (final p in st.pts.skip(1)) { path.lineTo(p.dx, p.dy); }
      canvas.drawPath(path, paint);
    }
  }
  @override
  bool shouldRepaint(covariant _DrawPainter old) => old.strokes != strokes;
}

