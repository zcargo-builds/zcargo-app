import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/tokens.dart';
import '../../orders/model/shipment_box.dart';

/// محرّر كراتين الشحنة: كل كرتونة بطولها وعرضها وارتفاعها بالسنتيمتر ووزنها
/// بالكيلو وعددها، و«إضافة كرتونة أخرى» لشحنة فيها مقاسات مختلفة.
/// الحساب النهائي (الوزن الحجمي والمحتسب) بيجي من الخادم، وده بيعرض اللي
/// العميل كتبه: العدد والحجم والوزن الفعلي.
class BoxEditor extends StatefulWidget {
  const BoxEditor({required this.boxes, required this.onChanged, super.key});

  final List<ShipmentBox> boxes;
  final ValueChanged<List<ShipmentBox>> onChanged;

  @override
  State<BoxEditor> createState() => _BoxEditorState();
}

class _BoxEditorState extends State<BoxEditor> {
  void _update(int i, ShipmentBox box) {
    final next = List<ShipmentBox>.of(widget.boxes)..[i] = box;
    widget.onChanged(next);
  }

  void _remove(int i) {
    final next = List<ShipmentBox>.of(widget.boxes)..removeAt(i);
    widget.onChanged(next);
  }

  void _add() {
    // كرتونة جديدة بتبدأ بنفس مقاس الأخيرة: أغلب الشحنات فيها كراتين متشابهة.
    final last = widget.boxes.isEmpty ? null : widget.boxes.last;
    widget.onChanged([
      ...widget.boxes,
      last == null
          ? const ShipmentBox(lengthCm: 0, widthCm: 0, heightCm: 0, weightKg: 0)
          : ShipmentBox(lengthCm: last.lengthCm, widthCm: last.widthCm, heightCm: last.heightCm, weightKg: last.weightKg),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final boxes = widget.boxes;
    final count = boxes.fold<int>(0, (s, b) => s + b.quantity);
    final volume = boxes.fold<double>(0, (s, b) => s + b.volumeM3);
    final weight = boxes.fold<double>(0, (s, b) => s + b.totalWeightKg);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < boxes.length; i++) ...[
          _BoxRow(
            index: i,
            box: boxes[i],
            onChanged: (b) => _update(i, b),
            onRemove: boxes.length > 1 ? () => _remove(i) : null,
          ),
          const SizedBox(height: Tokens.s2),
        ],
        OutlinedButton.icon(
          onPressed: _add,
          icon: const Icon(Icons.add_box_outlined, size: 18),
          label: const Text('إضافة كرتونة أخرى'),
        ),
        if (count > 0) ...[
          const SizedBox(height: Tokens.s3),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(Tokens.s3),
            decoration: BoxDecoration(
              color: Tokens.brandSoft,
              borderRadius: BorderRadius.circular(Tokens.rMd),
            ),
            child: Text(
              '${_boxesLabel(count)} · ${volume.toStringAsFixed(2)} م³ · ${_kg(weight)} كجم وزن فعلي',
              style: Tokens.body.copyWith(color: Tokens.brandDeep, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: Tokens.s1),
          Text(
            'الوزن الحجمي والمحتسب بيظهرا في تفصيل السعر بعد الحساب. '
            'الحد الأقصى للضلع ${kMaxBoxSideCm.toStringAsFixed(0)} سم، ومجموع الأبعاد ${kMaxBoxDimensionsSumCm.toStringAsFixed(0)} سم.',
            style: Tokens.caption.copyWith(color: Tokens.inkFaint),
          ),
        ],
      ],
    );
  }

  static String _kg(double v) => v == v.truncateToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

  /// جمع الكرتونة بالعربي: واحدة، كرتونتين، 3-10 كراتين، وبعدها كرتونة.
  static String _boxesLabel(int n) {
    if (n == 1) return 'كرتونة واحدة';
    if (n == 2) return 'كرتونتين';
    if (n <= 10) return '$n كراتين';
    return '$n كرتونة';
  }
}

class _BoxRow extends StatefulWidget {
  const _BoxRow({required this.index, required this.box, required this.onChanged, this.onRemove});

  final int index;
  final ShipmentBox box;
  final ValueChanged<ShipmentBox> onChanged;
  final VoidCallback? onRemove;

  @override
  State<_BoxRow> createState() => _BoxRowState();
}

class _BoxRowState extends State<_BoxRow> {
  late final _l = TextEditingController(text: _fmt(widget.box.lengthCm));
  late final _w = TextEditingController(text: _fmt(widget.box.widthCm));
  late final _h = TextEditingController(text: _fmt(widget.box.heightCm));
  late final _kg = TextEditingController(text: _fmt(widget.box.weightKg));

  static String _fmt(double v) => v == 0 ? '' : (v == v.truncateToDouble() ? v.toStringAsFixed(0) : v.toString());

  @override
  void dispose() {
    for (final c in [_l, _w, _h, _kg]) {
      c.dispose();
    }
    super.dispose();
  }

  void _push() {
    widget.onChanged(widget.box.copyWith(
      lengthCm: double.tryParse(_l.text.trim()) ?? 0,
      widthCm: double.tryParse(_w.text.trim()) ?? 0,
      heightCm: double.tryParse(_h.text.trim()) ?? 0,
      weightKg: double.tryParse(_kg.text.trim()) ?? 0,
    ));
  }

  /// عنوان ثابت فوق الخانة: أول ما العميل يكتب رقم، اللابل الداخلي بيختفي
  /// ومش بيفضل عارف أنهي ضلع ده.
  Widget _field(TextEditingController c, String label, {String? suffix}) => Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              suffix == null ? label : '$label ($suffix)',
              style: Tokens.caption.copyWith(color: Tokens.inkSoft, fontSize: 11),
            ),
            const SizedBox(height: 2),
            TextField(
              controller: c,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
              onChanged: (_) => _push(),
              decoration: const InputDecoration(isDense: true, hintText: '0'),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final box = widget.box;
    return Container(
      padding: const EdgeInsets.all(Tokens.s3),
      decoration: BoxDecoration(
        color: Tokens.surfaceMuted,
        borderRadius: BorderRadius.circular(Tokens.rMd),
        border: Border.all(color: Tokens.line),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Text('كرتونة ${widget.index + 1}', style: Tokens.h3)),
              if (widget.onRemove != null)
                IconButton(
                  tooltip: 'حذف الكرتونة',
                  onPressed: widget.onRemove,
                  icon: const Icon(Icons.delete_outline, size: 20, color: Tokens.danger),
                ),
            ],
          ),
          Row(children: [
            _field(_l, 'الطول', suffix: 'سم'),
            const SizedBox(width: Tokens.s2),
            _field(_w, 'العرض', suffix: 'سم'),
            const SizedBox(width: Tokens.s2),
            _field(_h, 'الارتفاع', suffix: 'سم'),
          ]),
          const SizedBox(height: Tokens.s2),
          Row(
            children: [
              _field(_kg, 'الوزن', suffix: 'كجم'),
              const SizedBox(width: Tokens.s3),
              _QtyStepper(
                value: box.quantity,
                onChanged: (v) => widget.onChanged(box.copyWith(quantity: v)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QtyStepper extends StatelessWidget {
  const _QtyStepper({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: value > 1 ? () => onChanged(value - 1) : null,
          icon: const Icon(Icons.remove_circle_outline, size: 20),
          tooltip: 'أقل',
          visualDensity: VisualDensity.compact,
        ),
        SizedBox(
          width: 32,
          child: Text('$value', textAlign: TextAlign.center, style: Tokens.h3),
        ),
        IconButton(
          onPressed: value < 500 ? () => onChanged(value + 1) : null,
          icon: const Icon(Icons.add_circle_outline, size: 20),
          tooltip: 'أكثر',
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }
}
