// Formato de fechas en español (es-VE), relativo cuando aplica.

const List<String> _mesesCorto = [
  'ene',
  'feb',
  'mar',
  'abr',
  'may',
  'jun',
  'jul',
  'ago',
  'sep',
  'oct',
  'nov',
  'dic',
];

const List<String> _mesesLargo = [
  'Enero',
  'Febrero',
  'Marzo',
  'Abril',
  'Mayo',
  'Junio',
  'Julio',
  'Agosto',
  'Septiembre',
  'Octubre',
  'Noviembre',
  'Diciembre',
];

String _hhmm(DateTime f) =>
    '${f.hour.toString().padLeft(2, '0')}:${f.minute.toString().padLeft(2, '0')}';

/// "Hoy · 10:24", "Ayer · 09:00", "16 jul · 18:14".
String formatearFechaRelativa(DateTime fecha) {
  final ahora = DateTime.now();
  final hoy = DateTime(ahora.year, ahora.month, ahora.day);
  final dia = DateTime(fecha.year, fecha.month, fecha.day);
  final difDias = hoy.difference(dia).inDays;

  if (difDias == 0) return 'Hoy · ${_hhmm(fecha)}';
  if (difDias == 1) return 'Ayer · ${_hhmm(fecha)}';
  return '${fecha.day} ${_mesesCorto[fecha.month - 1]} · ${_hhmm(fecha)}';
}

/// "16 jul 2026". Para pastillas y selectores donde no cabe la fecha larga.
String formatearFechaCorta(DateTime fecha) =>
    '${fecha.day} ${_mesesCorto[fecha.month - 1]} ${fecha.year}';

/// "18:14".
String formatearHora(DateTime fecha) => _hhmm(fecha);

/// "16 de julio de 2026, 18:14".
String formatearFechaLarga(DateTime fecha) {
  return '${fecha.day} de ${_mesesLargo[fecha.month - 1].toLowerCase()} '
      'de ${fecha.year}, ${_hhmm(fecha)}';
}

/// Etiqueta corta de un mes `2026-07` → "jul". Para ejes y barras estrechas.
String etiquetaMesCorta(String mesCorte) {
  final partes = mesCorte.split('-');
  if (partes.length != 2) return mesCorte;
  final mes = int.tryParse(partes[1]);
  if (mes == null || mes < 1 || mes > 12) return mesCorte;
  return _mesesCorto[mes - 1];
}

/// Etiqueta de un mes `2026-07` → "Julio 2026".
String etiquetaMes(String mesCorte) {
  final partes = mesCorte.split('-');
  if (partes.length != 2) return mesCorte;
  final anio = partes[0];
  final mes = int.tryParse(partes[1]);
  if (mes == null || mes < 1 || mes > 12) return mesCorte;
  return '${_mesesLargo[mes - 1]} $anio';
}
