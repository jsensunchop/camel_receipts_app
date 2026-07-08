import '../../data/datasources/local/analytics_dao.dart';
import '../../data/datasources/local/app_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/receipt_repository.dart';
import '../../data/repositories/receipt_repository_impl.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  // Nos aseguramos de cerrar la conexión si el provider se destruye
  //para evitar fugas de memoria. Esto es especialmente importante en aplicaciones 
  //que pueden crear múltiples instancias de la base de datos (aunque en este caso probablemente solo tengamos una).
  ref.onDispose(() => db.close());
  return db;
});

//provider para el DAO de Analytics
final analyticsDaoProvider = Provider<AnalyticsDao>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return AnalyticsDao(db);
});

//provider para el repositorio de recibos, capa de dominio 
final receiptRepositoryProvider = Provider<ReceiptRepository>((ref) {
  final dao = ref.watch(analyticsDaoProvider);
  return ReceiptRepositoryImpl(dao);
});