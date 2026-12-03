/// مرجع مقروء مختصر مشتق من معرّف (UUID) عند غياب مرجع العميل.
/// يُستخدم للعرض فقط؛ المعرّف الكامل يبقى هو المعتمد في النداءات.
String shortRef(String id) {
  final clean = id.replaceAll('-', '').trim();
  if (clean.length < 8) return id;
  return 'ZC-${clean.substring(0, 8).toUpperCase()}';
}
