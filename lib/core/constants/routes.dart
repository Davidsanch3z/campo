/// Rutas nombradas de la aplicación para usar con GoRouter y guards.
class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String login = '/login';
  static const String admin = '/admin';
  static const String worker = '/worker';
  // Rutas de módulos (se irán agregando conforme se implementen)
  static const String cattleList = '/cattle';
  static const String cattleDetail = '/cattle/:id';
  static const String palmLots = '/palm';
}
