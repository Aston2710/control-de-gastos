import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../features/ahorro/presentation/ahorro_screen.dart';
import '../features/ajustes/presentation/ajustes_screen.dart';
import '../features/categorias/presentation/categorias_screen.dart';
import '../features/dashboard/presentation/dashboard_screen.dart';
import '../features/estadisticas/presentation/estadisticas_screen.dart';
import '../features/transacciones/domain/transaccion.dart';
import '../features/transacciones/presentation/anadir_screen.dart';
import '../features/transacciones/presentation/detalle_screen.dart';
import '../features/transacciones/presentation/editar_transaccion_screen.dart';
import '../features/transacciones/presentation/movimientos_screen.dart';
import '../features/transacciones/presentation/por_revisar_screen.dart';
import 'widgets/main_shell.dart';

/// Router de la app. En la Fase 1 se añade el `redirect` según el estado de
/// autenticación (login vs home).
final GoRouter appRouter = GoRouter(
  initialLocation: '/inicio',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          MainShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/inicio',
              builder: (context, state) => const DashboardScreen(),
              routes: [
                GoRoute(
                  path: 'ahorro',
                  builder: (context, state) => const AhorroScreen(),
                ),
                GoRoute(
                  path: 'revisar',
                  builder: (context, state) {
                    final abrir = state.uri.queryParameters['abrir'];
                    // La key fuerza un estado nuevo si llega otra notificación.
                    return PorRevisarScreen(
                      key: ValueKey(abrir),
                      abrirId: abrir,
                    );
                  },
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/movimientos',
              builder: (context, state) => const MovimientosScreen(),
              routes: [
                GoRoute(
                  path: 'detalle',
                  builder: (context, state) =>
                      DetalleScreen(transaccion: state.extra! as Transaccion),
                  routes: [
                    GoRoute(
                      path: 'editar',
                      builder: (context, state) => EditarTransaccionScreen(
                        transaccion: state.extra! as Transaccion,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/anadir',
              builder: (context, state) => const AnadirScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/estadisticas',
              builder: (context, state) => const EstadisticasScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/ajustes',
              builder: (context, state) => const AjustesScreen(),
              routes: [
                GoRoute(
                  path: 'categorias',
                  builder: (context, state) => const CategoriasScreen(),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);
