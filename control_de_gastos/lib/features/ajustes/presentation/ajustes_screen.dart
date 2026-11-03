import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_dimens.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/formato/moneda.dart';
import '../../../core/notificaciones/notificaciones_nativas.dart';
import '../../../core/widgets/estado_cargando.dart';
import '../../../core/widgets/estado_error.dart';
import '../../categorias/presentation/categorias_providers.dart';
import '../../dashboard/presentation/dashboard_providers.dart';
import '../data/configuracion_repository.dart';
import '../domain/configuracion.dart';
import 'widgets/editar_numero_dialog.dart';

class AjustesScreen extends ConsumerWidget {
  const AjustesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final moneda = ref.watch(monedaProvider);
    final async = ref.watch(configuracionProvider);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppDimens.padScreen,
          24,
          AppDimens.padScreen,
          24,
        ),
        children: [
          const Text(
            'Ajustes',
            style: TextStyle(
              color: AppColors.textoPrimario,
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 20),
          _Seccion(
            titulo: 'Moneda predeterminada',
            detalle: 'Cómo ves los montos al abrir la app.',
            child: Row(
              children: [
                for (final m in MonedaApp.values)
                  Expanded(
                    child: GestureDetector(
                      onTap: () => cambiarMoneda(ref, m),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: m == moneda
                              ? AppColors.acento
                              : AppColors.fondoPantalla,
                          borderRadius: BorderRadius.circular(
                            AppDimens.radioPill,
                          ),
                          border: Border.all(color: AppColors.bordeTarjeta),
                        ),
                        child: Text(
                          simboloMoneda(m),
                          style: TextStyle(
                            color: m == moneda
                                ? AppColors.fondoApp
                                : AppColors.textoSecundario,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          async.when(
            loading: () => const Padding(
              padding: EdgeInsets.only(top: 20),
              child: EstadoCargando(),
            ),
            error: (e, _) => Padding(
              padding: const EdgeInsets.only(top: 20),
              child: EstadoError(
                mensaje: e is ApiException
                    ? e.mensaje
                    : 'No se pudo cargar la configuración.',
                onReintentar: () => ref.invalidate(configuracionProvider),
              ),
            ),
            data: (config) => config == null
                ? const SizedBox.shrink()
                : _Preferencias(config: config),
          ),
          const SizedBox(height: 14),
          const _SeccionNotificaciones(),
          const SizedBox(height: 14),
          _Seccion(
            titulo: 'Categorías',
            detalle: 'Crea y organiza tus categorías de gasto.',
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => context.push('/ajustes/categorias'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textoAzulado,
                  side: const BorderSide(color: AppColors.bordeTarjeta),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text('Gestionar categorías'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Preferencias extends ConsumerWidget {
  const _Preferencias({required this.config});

  final Configuracion config;

  Future<void> _editarLimite(
    BuildContext context,
    WidgetRef ref, {
    required bool esBs,
  }) async {
    final actual = esBs ? config.limiteMensualBs : config.limiteMensualUsd;
    final nuevo = await editarNumeroDialog(
      context,
      titulo: esBs ? 'Límite mensual (Bs)' : 'Límite mensual (\$)',
      prefijo: esBs ? 'Bs. ' : '\$ ',
      inicial: actual,
    );
    if (nuevo == null || !context.mounted) return;
    await _guardar(
      context,
      ref,
      limiteMensualBs: esBs ? nuevo : null,
      limiteMensualUsd: esBs ? null : nuevo,
    );
  }

  Future<void> _guardar(
    BuildContext context,
    WidgetRef ref, {
    double? limiteMensualBs,
    double? limiteMensualUsd,
    int? alertaPorcentaje,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(configuracionRepositoryProvider)
          .actualizarPreferencias(
            config.id,
            limiteMensualBs: limiteMensualBs,
            limiteMensualUsd: limiteMensualUsd,
            alertaPorcentaje: alertaPorcentaje,
          );
      ref.invalidate(configuracionProvider);
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(e is ApiException ? e.mensaje : 'No se pudo guardar.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        _Seccion(
          titulo: 'Presupuesto mensual',
          detalle: 'Se refleja en la barra de presupuesto del inicio.',
          child: Column(
            children: [
              _FilaValor(
                etiqueta: 'Límite en Bs',
                valor: config.limiteMensualBs != null
                    ? formatearBs(config.limiteMensualBs!)
                    : 'Sin definir',
                onEditar: () => _editarLimite(context, ref, esBs: true),
              ),
              const Divider(color: AppColors.bordeTarjeta, height: 20),
              _FilaValor(
                etiqueta: 'Límite en \$',
                valor: config.limiteMensualUsd != null
                    ? formatearUsd(config.limiteMensualUsd!)
                    : 'Sin definir',
                onEditar: () => _editarLimite(context, ref, esBs: false),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _Seccion(
          titulo: 'Umbral de alerta',
          detalle: 'Te avisamos al llegar a este % del presupuesto.',
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${config.alertaPorcentaje}%',
                  style: AppTheme.numero(size: 18, weight: FontWeight.w700),
                ),
              ),
              _Stepper(
                onMenos: config.alertaPorcentaje <= 50
                    ? null
                    : () => _guardar(
                        context,
                        ref,
                        alertaPorcentaje: config.alertaPorcentaje - 5,
                      ),
                onMas: config.alertaPorcentaje >= 100
                    ? null
                    : () => _guardar(
                        context,
                        ref,
                        alertaPorcentaje: config.alertaPorcentaje + 5,
                      ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _SeccionAhorroBase(config: config),
        const SizedBox(height: 14),
        _SeccionMeta(config: config),
      ],
    );
  }
}

/// Ancla del contador de ahorro total: los euros que ya tenías guardados antes
/// de que la app tuviera historial de movimientos.
class _SeccionAhorroBase extends ConsumerWidget {
  const _SeccionAhorroBase({required this.config});

  final Configuracion config;

  Future<void> _editar(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final nuevo = await editarNumeroDialog(
      context,
      titulo: 'Ahorro previo (€)',
      prefijo: '€ ',
      inicial: config.ahorroBaseEur,
    );
    if (nuevo == null || !context.mounted) return;
    try {
      // Sin fecha: la base es anterior a todo el historial, así que se suma a
      // todos los aportes y la trazabilidad por mes se conserva.
      await ref
          .read(configuracionRepositoryProvider)
          .actualizarAhorroBase(config.id, nuevo);
      ref.invalidate(configuracionProvider);
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(e is ApiException ? e.mensaje : 'No se pudo guardar.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final base = config.ahorroBaseEur;

    return _Seccion(
      titulo: 'Ahorro previo',
      detalle:
          'Los euros que ya tenías guardados antes del primer movimiento '
          'registrado. Se suman al contador de ahorro total del inicio.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FilaValor(
            etiqueta: 'Ahorro previo en €',
            valor: (base != null && base > 0)
                ? formatearEur(base)
                : 'Sin definir',
            onEditar: () => _editar(context, ref),
          ),
          const SizedBox(height: 8),
          const Text(
            'Déjalo sin definir si quieres contar solo desde lo que la app '
            'registra. Esta parte no entra en el cálculo de cuánto ganaste '
            'frente al bolívar, porque no sabemos a qué precio la compraste.',
            style: TextStyle(color: AppColors.textoTenue, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _SeccionMeta extends ConsumerWidget {
  const _SeccionMeta({required this.config});

  final Configuracion config;

  Future<void> _guardarMeta(
    BuildContext context,
    WidgetRef ref, {
    required double? monto,
    required String? moneda,
    required String? categoria,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(configuracionRepositoryProvider)
          .actualizarMetaAhorro(
            config.id,
            monto: monto,
            moneda: moneda,
            categoria: categoria,
          );
      ref.invalidate(configuracionProvider);
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(e is ApiException ? e.mensaje : 'No se pudo guardar.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cats = ref.watch(categoriasProvider).value ?? const [];
    final moneda = monedaDesde(config.metaAhorroMoneda);
    final monto = config.metaAhorro;
    final catSel = config.metaAhorroCategoria;

    return _Seccion(
      titulo: 'Meta de ahorro',
      detalle: 'Cuánto quieres ahorrar al mes y qué categoría suma.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Moneda de la meta
          Row(
            children: [
              for (final m in MonedaApp.values)
                Expanded(
                  child: GestureDetector(
                    onTap: () => _guardarMeta(
                      context,
                      ref,
                      monto: monto,
                      moneda: m.name,
                      categoria: catSel,
                    ),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: m == moneda
                            ? AppColors.acento
                            : AppColors.fondoPantalla,
                        borderRadius: BorderRadius.circular(
                          AppDimens.radioPill,
                        ),
                        border: Border.all(color: AppColors.bordeTarjeta),
                      ),
                      child: Text(
                        simboloMoneda(m),
                        style: TextStyle(
                          color: m == moneda
                              ? AppColors.fondoApp
                              : AppColors.textoSecundario,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          _FilaValor(
            etiqueta: 'Monto objetivo',
            valor: monto != null
                ? formatearEnMoneda(monto, moneda)
                : 'Sin definir',
            onEditar: () async {
              final nuevo = await editarNumeroDialog(
                context,
                titulo: 'Meta de ahorro (${simboloMoneda(moneda)})',
                prefijo: '${simboloMoneda(moneda)} ',
                inicial: monto,
              );
              if (nuevo == null || !context.mounted) return;
              await _guardarMeta(
                context,
                ref,
                monto: nuevo,
                moneda: moneda.name,
                categoria: catSel,
              );
            },
          ),
          const Divider(color: AppColors.bordeTarjeta, height: 20),
          const Text(
            'Categoría que cuenta como ahorro',
            style: TextStyle(
              color: AppColors.textoSecundario,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          if (cats.isEmpty)
            const Text(
              'Crea primero una categoría (p. ej. "Ahorro") en la sección de categorías.',
              style: TextStyle(color: AppColors.textoTenue, fontSize: 12),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in cats)
                  GestureDetector(
                    onTap: () => _guardarMeta(
                      context,
                      ref,
                      monto: monto,
                      moneda: moneda.name,
                      categoria: c.nombre,
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: catSel == c.nombre
                            ? Color(c.colorHex).withValues(alpha: 0.18)
                            : AppColors.fondoPantalla,
                        borderRadius: BorderRadius.circular(
                          AppDimens.radioPill,
                        ),
                        border: Border.all(
                          color: catSel == c.nombre
                              ? Color(c.colorHex)
                              : AppColors.bordeTarjeta,
                        ),
                      ),
                      child: Text(
                        c.nombre,
                        style: TextStyle(
                          color: catSel == c.nombre
                              ? AppColors.textoPrimario
                              : AppColors.textoSecundario,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          if (monto != null) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => _guardarMeta(
                  context,
                  ref,
                  monto: null,
                  moneda: null,
                  categoria: null,
                ),
                child: const Text(
                  'Quitar meta',
                  style: TextStyle(color: AppColors.salida),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Permisos y pruebas de los avisos de pagos nuevos. Se vuelve a consultar
/// el estado al regresar de los ajustes del sistema.
class _SeccionNotificaciones extends StatefulWidget {
  const _SeccionNotificaciones();

  @override
  State<_SeccionNotificaciones> createState() => _SeccionNotificacionesState();
}

class _SeccionNotificacionesState extends State<_SeccionNotificaciones>
    with WidgetsBindingObserver {
  EstadoNotificaciones? _estado;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _consultar();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _consultar();
  }

  Future<void> _consultar() async {
    final e = await NotificacionesNativas.estado();
    if (mounted) setState(() => _estado = e);
  }

  @override
  Widget build(BuildContext context) {
    final estado = _estado;
    return _Seccion(
      titulo: 'Notificaciones',
      detalle:
          'Aviso de cada pago nuevo sin categoría (cada ~15 min) y '
          'recordatorio a las 9 pm si quedan pendientes.',
      child: estado == null
          ? const Text(
              'No disponible en este dispositivo.',
              style: TextStyle(color: AppColors.textoTenue, fontSize: 12),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _FilaPermiso(
                  etiqueta: 'Permitir notificaciones',
                  activo: estado.notificaciones,
                  onActivar: NotificacionesNativas.pedirPermiso,
                ),
                _FilaPermiso(
                  etiqueta: 'Batería sin restricciones',
                  activo: estado.bateria,
                  onActivar: NotificacionesNativas.pedirExencionBateria,
                ),
                _FilaPermiso(
                  etiqueta: 'Inicio automático (HyperOS)',
                  activo: estado.inicioAutomatico,
                  onActivar: NotificacionesNativas.abrirInicioAutomatico,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _BotonSecundario(
                        texto: 'Probar aviso',
                        onTap: NotificacionesNativas.probar,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _BotonSecundario(
                        texto: 'Buscar pagos ahora',
                        onTap: () {
                          NotificacionesNativas.revisarAhora();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Buscando pagos nuevos en segundo plano…',
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}

/// Fila con el estado de un permiso. `activo == null`: el sistema no permite
/// saberlo (inicio automático de HyperOS), solo se ofrece abrir el ajuste.
class _FilaPermiso extends StatelessWidget {
  const _FilaPermiso({
    required this.etiqueta,
    required this.activo,
    required this.onActivar,
  });

  final String etiqueta;
  final bool? activo;
  final VoidCallback onActivar;

  @override
  Widget build(BuildContext context) {
    final ok = activo == true;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(
            activo == null
                ? Icons.help_outline_rounded
                : ok
                ? Icons.check_circle_rounded
                : Icons.error_outline_rounded,
            size: 18,
            color: activo == null
                ? AppColors.textoTenue
                : ok
                ? AppColors.entrada
                : AppColors.advertencia,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              etiqueta,
              style: const TextStyle(
                color: AppColors.textoPrimario,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (!ok)
            TextButton(
              onPressed: onActivar,
              child: Text(
                activo == null ? 'Abrir' : 'Activar',
                style: const TextStyle(
                  color: AppColors.acento,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BotonSecundario extends StatelessWidget {
  const _BotonSecundario({required this.texto, required this.onTap});

  final String texto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textoAzulado,
        side: const BorderSide(color: AppColors.bordeTarjeta),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: Text(texto, textAlign: TextAlign.center),
    );
  }
}

class _Seccion extends StatelessWidget {
  const _Seccion({
    required this.titulo,
    required this.detalle,
    required this.child,
  });

  final String titulo;
  final String detalle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.tarjeta,
        borderRadius: BorderRadius.circular(AppDimens.radioTarjetaSm),
        border: Border.all(color: AppColors.bordeTarjeta),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              color: AppColors.textoPrimario,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            detalle,
            style: const TextStyle(color: AppColors.textoTenue, fontSize: 11),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _FilaValor extends StatelessWidget {
  const _FilaValor({
    required this.etiqueta,
    required this.valor,
    required this.onEditar,
  });

  final String etiqueta;
  final String valor;
  final VoidCallback onEditar;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            etiqueta,
            style: const TextStyle(
              color: AppColors.textoSecundario,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Text(valor, style: AppTheme.numero(size: 14, weight: FontWeight.w700)),
        IconButton(
          onPressed: onEditar,
          icon: const Icon(
            Icons.edit_outlined,
            color: AppColors.textoTenue,
            size: 18,
          ),
        ),
      ],
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.onMenos, required this.onMas});

  final VoidCallback? onMenos;
  final VoidCallback? onMas;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _boton('−', onMenos),
        const SizedBox(width: 10),
        _boton('+', onMas),
      ],
    );
  }

  Widget _boton(String texto, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.superficieElevada,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: AppColors.bordeTarjeta),
        ),
        child: Text(
          texto,
          style: TextStyle(
            color: onTap == null
                ? AppColors.textoTenue
                : AppColors.textoAzulado,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
