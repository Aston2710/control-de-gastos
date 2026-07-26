import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tasas oficiales BCV (Bs por unidad de moneda). Mismo origen que el backend:
/// ve.dolarapi.com. Null si la consulta falla.
class Tasas {
  const Tasas({this.usd, this.eur});
  final double? usd;
  final double? eur;
}

class TasaService {
  TasaService(this._dio);

  final Dio _dio;

  static const _usdUrl = 'https://ve.dolarapi.com/v1/dolares/oficial';
  static const _eurUrl = 'https://ve.dolarapi.com/v1/euros/oficial';

  Future<Tasas> obtener() async {
    return Tasas(usd: await _uno(_usdUrl), eur: await _uno(_eurUrl));
  }

  Future<double?> _uno(String url) async {
    try {
      final r = await _dio.get<dynamic>(url);
      final data = r.data;
      final v = data is Map
          ? (data['promedio'] ?? data['price'] ?? data['valor'])
          : null;
      if (v is num) return v.toDouble();
      if (v is String) return double.tryParse(v);
      return null;
    } catch (_) {
      return null;
    }
  }
}

final tasaServiceProvider = Provider<TasaService>((ref) => TasaService(Dio()));
