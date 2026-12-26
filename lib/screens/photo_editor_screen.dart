import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

import '../core/design.dart';
import '../core/services.dart';
import '../core/store.dart';

class PhotoEditorScreen extends StatefulWidget {
  final ShadowStore store;
  final String imagePath;
  const PhotoEditorScreen({super.key, required this.store, required this.imagePath});
  @override
  State<PhotoEditorScreen> createState() => _PhotoEditorScreenState();
}

class _Filter {
  final String name;
  final ColorFilter? matrix;
  const _Filter(this.name, this.matrix);
}

class _Stroke {
  final List<Offset> points;
  final Color color;
  final double width;
  const _Stroke(this.points, this.color, this.width);
}

class _PhotoEditorScreenState extends State<PhotoEditorScreen> {
  double _rotation = 0;
  bool _flipped = false;
  double _brightness = 0;
  double _contrast = 1;
  int _filterIndex = 0;
  Color _drawColor = G.teal;
  double _drawWidth = 4;
  bool _drawMode = false;
  final List<_Stroke> _strokes = [];
  _Stroke? _current;
  final _textCtrl = TextEditingController();
  String? _overlayText;
  Offset _textPos = const Offset(0.5, 0.5);
  final _captureKey = GlobalKey();

  ShadowStore get store => widget.store;

  static const _filters = <_Filter>[
    _Filter('None', null),
    _Filter('Warm', ColorFilter.matrix([1.08, 0, 0, 0, 8, 0, 0.98, 0, 0, 2, 0, 0, 0.9, 0, -6, 0, 0, 0, 1, 0])),
    _Filter('Cool', ColorFilter.matrix([0.92, 0, 0.08, 0, -4, 0, 0.98, 0.06, 0, 2, 0.08, 0, 1.1, 0, 10, 0, 0, 0, 1, 0])),
    _Filter('Mono', ColorFilter.matrix([0.299, 0.587, 0.114, 0, 0, 0.299, 0.587, 0.114, 0, 0, 0.299, 0.587, 0.114, 0, 0, 0, 0, 0, 1, 0])),
    _Filter('Vivid', ColorFilter.matrix([1.25, -0.1, 0, 0, 0, -0.08, 1.18, 0, 0, 0, 0, 0, 1.05, 0, 0, 0, 0, 0, 1, 0])),
    _Filter('Sepia', ColorFilter.matrix([0.393, 0.769, 0.189, 0, 0, 0.349, 0.686, 0.168, 0, 0, 0.272, 0.534, 0.131, 0, 0, 0, 0, 0, 1, 0])),
  ];

  Widget _applyImage(Widget child) {
    Widget w = child;
    final f = _filters[_filterIndex].matrix;
    if (f != null) w = ColorFiltered(colorFilter: f, child: w);
    if (_brightness != 0 || _contrast != 1) {
      final c = _contrast;
      final t = (1 - c) / 2;
      w = ColorFiltered(
        colorFilter: ColorFilter.matrix([
          c, 0, 0, 0, _brightness * 255 + t * 255,
          0, c, 0, 0, _brightness * 255 + t * 255,
          0, 0, c, 0, _brightness * 255 + t * 255,
          0, 0, 0, 1, 0,
        ]),
        child: w,
      );
    }
    return w;
  }

  Future<void> _apply() async {
    final s = store.strings;
    try {
      final bytes = await File(widget.imagePath).readAsBytes();
      var decoded = img.decodeImage(bytes);
      if (decoded == null) {
        if (mounted) Navigator.pop(context, widget.imagePath);
        return;
      }
      // rotation / flip
      final quarter = (_rotation.round() % 360);
      if (quarter == 90) decoded = img.copyRotate(decoded, angle: 90);
      if (quarter == 180) decoded = img.copyRotate(decoded, angle: 180);
      if (quarter == 270) decoded = img.copyRotate(decoded, angle: 270);
      if (_flipped) decoded = img.flipHorizontal(decoded);
      // brightness/contrast/filter approximations
      if (_brightness != 0 || _contrast != 1) {
        decoded = img.adjustColor(decoded, brightness: (1 + _brightness), contrast: _contrast, saturation: _filterIndex == 3 ? 0 : (_filterIndex == 4 ? 1.25 : 1.0));
      } else if (_filterIndex != 0) {
        decoded = img.adjustColor(decoded, saturation: _filterIndex == 3 ? 0 : (_filterIndex == 4 ? 1.25 : 1.0));
      }
      // draw strokes (map normalized coords)
      if (_strokes.isNotEmpty) {
        final w = decoded.width;
        final h = decoded.height;
        for (final st in _strokes) {
          for (var i = 0; i < st.points.length - 1; i++) {
            final a = st.points[i];
            final b = st.points[i + 1];
            img.drawLine(decoded,
                x1: (a.dx * w).round(), y1: (a.dy * h).round(),
                x2: (b.dx * w).round(), y2: (b.dy * h).round(),
                color: img.ColorRgb8(st.color.r.toInt(), st.color.g.toInt(), st.color.b.toInt()),
                thickness: st.width.round());
          }
        }
      }
      // text overlay (simple: baked via image lib font)
      if (_overlayText != null && _overlayText!.trim().isNotEmpty) {
        final w = decoded.width;
        final h = decoded.height;
        final font = img.arial24;
        final tw = _overlayText!.length * 14;
        final th = 28;
        final x = ((_textPos.dx * w) - tw / 2).clamp(0, w - tw).toInt();
        final y = ((_textPos.dy * h) - th / 2).clamp(0, h - th).toInt();
        img.drawString(decoded, _overlayText!, font: font, x: x, y: y, color: img.ColorRgb8(255, 255, 255));
      }
      final outBytes = img.encodeJpg(decoded, quality: 90);
      final dir = await MediaTools.docsDir();
      final outDir = Directory('${dir.path}/edited');
      if (!await outDir.exists()) await outDir.create(recursive: true);
      final outPath = '${outDir.path}/edited_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await File(outPath).writeAsBytes(outBytes);
      if (mounted) Navigator.pop(context, outPath);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.t('network_error'))));
        Navigator.pop(context, widget.imagePath);
      }
    }
  }

  void _addText() {
    final s = store.strings;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(color: G.surface(context), borderRadius: const BorderRadius.vertical(top: Radius.circular(26))),
        padding: EdgeInsets.fromLTRB(18, 12, 18, 18 + MediaQuery.of(ctx).viewInsets.bottom),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          TextField(controller: _textCtrl, decoration: InputDecoration(hintText: s.t('text_on_photo')), autofocus: true),
          const SizedBox(height: 12),
          GButton(
            label: s.t('apply'),
            onPressed: () {
              setState(() => _overlayText = _textCtrl.text.trim().isEmpty ? null : _textCtrl.text.trim());
              Navigator.pop(ctx);
            },
          ),
        ]),
      ),
    );
  }

  @override
  void dispose() { _textCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final s = store.strings;
    final size = MediaQuery.of(context).size;
    final boxSize = math.min(size.width - 32, size.height * 0.52);
    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('photo_editor_title')),
        actions: [
          TextButton(onPressed: _apply, child: Text(s.t('use_photo'), style: const TextStyle(color: G.teal, fontWeight: FontWeight.w900))),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          Container(
            width: boxSize, height: boxSize,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: G.surface(context)),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: RepaintBoundary(
                key: _captureKey,
                child: Stack(fit: StackFit.expand, children: [
                  Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.rotationZ(_rotation * math.pi / 180) * Matrix4.diagonal3Values(_flipped ? -1 : 1, 1, 1),
                    child: _applyImage(Image.file(File(widget.imagePath), fit: BoxFit.cover, width: double.infinity, height: double.infinity)),
                  ),
                  if (_overlayText != null && _overlayText!.isNotEmpty)
                    PositionedDirectional(
                      start: _textPos.dx * boxSize - 60,
                      top: _textPos.dy * boxSize - 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.45), borderRadius: BorderRadius.circular(10)),
                        child: Text(_overlayText!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
                      ),
                    ),
                  GestureDetector(
                    onPanStart: _drawMode
                        ? (d) {
                            final box = context.findRenderObject() as RenderBox?;
                            final local = box != null ? box.globalToLocal(d.globalPosition) : d.localPosition;
                            final norm = Offset((local.dx / boxSize).clamp(0, 1), (local.dy / boxSize).clamp(0, 1));
                            setState(() => _current = _Stroke([norm], _drawColor, _drawWidth));
                          }
                        : null,
                    onPanUpdate: _drawMode
                        ? (d) {
                            if (_current == null) return;
                            // approximate with local position relative to editor box via render box of this detector parent
                            final render = _captureKey.currentContext?.findRenderObject() as RenderBox?;
                            final local = render?.globalToLocal(d.globalPosition) ?? d.localPosition;
                            final norm = Offset((local.dx / boxSize).clamp(0, 1), (local.dy / boxSize).clamp(0, 1));
                            setState(() => _current = _Stroke([..._current!.points, norm], _current!.color, _current!.width));
                          }
                        : null,
                    onPanEnd: _drawMode
                        ? (_) {
                            if (_current != null && _current!.points.length > 1) {
                              setState(() { _strokes.add(_current!); _current = null; });
                            } else {
                              setState(() => _current = null);
                            }
                          }
                        : null,
                    onTapUp: _drawMode
                        ? null
                        : (d) {
                            if (_overlayText == null) return;
                            final render = _captureKey.currentContext?.findRenderObject() as RenderBox?;
                            final local = render?.globalToLocal(d.globalPosition) ?? d.localPosition;
                            setState(() => _textPos = Offset((local.dx / boxSize).clamp(0.08, 0.92), (local.dy / boxSize).clamp(0.08, 0.92)));
                          },
                    child: CustomPaint(
                      painter: _DrawPainter([..._strokes, if (_current != null) _current!]),
                      child: Container(color: Colors.transparent),
                    ),
                  ),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 14),
          // tools row
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            _tool(Icons.rotate_90_degrees_cw_outlined, s.t('rotate'), () => setState(() => _rotation = (_rotation + 90) % 360)),
            _tool(Icons.flip_outlined, s.t('flip'), () => setState(() => _flipped = !_flipped)),
            _tool(Icons.brush_outlined, s.t('draw'), () => setState(() => _drawMode = !_drawMode), active: _drawMode),
            _tool(Icons.text_fields, s.t('text_on_photo'), _addText),
            _tool(Icons.undo_outlined, s.t('clear_draw'), () => setState(() { _strokes.clear(); _current = null; })),
          ]),
          if (_drawMode) ...[
            const SizedBox(height: 12),
            Row(children: [
              for (final c in [G.teal, G.telegram, G.danger, G.gold, Colors.white, Colors.black])
                TapScale(
                  onTap: () => setState(() => _drawColor = c),
                  child: Container(
                    width: 34, height: 34,
                    margin: const EdgeInsetsDirectional.only(end: 8),
                    decoration: BoxDecoration(shape: BoxShape.circle, color: c, border: Border.all(color: _drawColor == c ? G.teal : G.divider(context), width: _drawColor == c ? 3 : 1)),
                  ),
                ),
              Expanded(child: Slider(value: _drawWidth, min: 2, max: 14, activeColor: G.teal, onChanged: (v) => setState(() => _drawWidth = v))),
            ]),
          ],
          const SizedBox(height: 14),
          _sliderRow(s.t('brightness'), _brightness, -0.6, 0.6, (v) => setState(() => _brightness = v)),
          _sliderRow(s.t('contrast'), _contrast, 0.5, 1.8, (v) => setState(() => _contrast = v)),
          const SizedBox(height: 8),
          Align(alignment: AlignmentDirectional.centerStart, child: Text(s.t('filter'), style: const TextStyle(fontWeight: FontWeight.w800))),
          const SizedBox(height: 8),
          SizedBox(
            height: 78,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              itemBuilder: (_, i) {
                final f = _filters[i];
                final active = i == _filterIndex;
                Widget preview = ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(width: 62, height: 62, child: Image.file(File(widget.imagePath), fit: BoxFit.cover)),
                );
                if (f.matrix != null) preview = ColorFiltered(colorFilter: f.matrix!, child: preview);
                return TapScale(
                  onTap: () => setState(() => _filterIndex = i),
                  child: Container(
                    width: 70,
                    margin: const EdgeInsetsDirectional.only(end: 10),
                    child: Column(children: [
                      Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: active ? G.teal : Colors.transparent, width: 2.5)),
                        child: preview,
                      ),
                      const SizedBox(height: 3),
                      Text(f.name, style: TextStyle(fontSize: 11.5, fontWeight: active ? FontWeight.w900 : FontWeight.w600, color: active ? G.teal : G.muted(context))),
                    ]),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          GButton(label: s.t('use_photo'), icon: Icons.check, onPressed: _apply),
          const SizedBox(height: 8),
          Text(s.t('crop'), style: TextStyle(color: G.muted(context), fontSize: 12)),
        ]),
      ),
    );
  }

  Widget _tool(IconData icon, String label, VoidCallback onTap, {bool active = false}) {
    return TapScale(
      onTap: onTap,
      child: Column(children: [
        Container(
          width: 52, height: 52,
          decoration: BoxDecoration(shape: BoxShape.circle, color: active ? G.teal : G.inputFill(context)),
          child: Icon(icon, color: active ? Colors.white : G.teal, size: 23),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
      ]),
    );
  }

  Widget _sliderRow(String label, double value, double min, double max, ValueChanged<double> onChanged) {
    return Row(children: [
      SizedBox(width: 76, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
      Expanded(child: Slider(value: value.clamp(min, max), min: min, max: max, activeColor: G.teal, onChanged: onChanged)),
      SizedBox(width: 44, child: Text(value.toStringAsFixed(2), textAlign: TextAlign.end, style: TextStyle(color: G.muted(context), fontSize: 12.5))),
    ]);
  }
}

class _DrawPainter extends CustomPainter {
  final List<_Stroke> strokes;
  const _DrawPainter(this.strokes);
  @override
  void paint(Canvas canvas, Size size) {
    for (final st in strokes) {
      if (st.points.length < 2) continue;
      final path = Path();
      path.moveTo(st.points.first.dx * size.width, st.points.first.dy * size.height);
      for (var i = 1; i < st.points.length; i++) {
        path.lineTo(st.points[i].dx * size.width, st.points[i].dy * size.height);
      }
      final paint = Paint()
        ..color = st.color
        ..strokeWidth = st.width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      canvas.drawPath(path, paint);
    }
  }
  @override
  bool shouldRepaint(covariant _DrawPainter old) => old.strokes != strokes;
}
