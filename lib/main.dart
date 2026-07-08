import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'features/receipts/presentation/pages/maunal_entry_page.dart';
import 'features/receipts/presentation/pages/products_dashboard_page.dart';


void main() {
  runApp(ProviderScope(child: const CamelReceiptsApp()));
}

class CamelReceiptsApp extends StatelessWidget {
  const CamelReceiptsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Camel Receipts',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}

// --- Configuración de Navegación Declarativa ---
final _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const ManualEntryPage(),
    ),
    GoRoute(
      path: '/dashboard/:productId',
      builder: (context, state) {
        // Extraemos el parámetro dinámico de la ruta
        final productId = state.pathParameters['productId']!;
        return ProductsDashboardPage(productId: productId);
      },
    ),
  ],
);

// // lib/main.dart
// import 'package:flutter/material.dart';

// import 'features/receipts/presentation/pages/ehs_native_service.dart';


// void main() {
//   runApp(MyApp());
  
//   // IMPRIMIR DEVICE INFO AL INICIAR LA APP
//   _printDeviceInfoOnStartup();
// }

// Future<void> _printDeviceInfoOnStartup() async {
//   try {
//     print('🚀 Getting device info...');
//     final deviceInfo = await EHSNativeService.getDeviceInfo();
    
//     print('📱 ===== DEVICE INFORMATION =====');
//     deviceInfo.forEach((key, value) {
//       print('📋 $key: $value');
//     });
//     print('📱 ==============================');
    
//   } catch (e) {
//     print('❌ Error getting device info: $e');
//   }
// }

// class MyApp extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'EHS Safety App',
//       home: HomeScreen(),
//     );
//   }
// }

// class HomeScreen extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text('EHS Safety')),
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             ElevatedButton(
//               onPressed: () async {
//                 // BOTÓN PARA IMPRIMIR DEVICE INFO
//                 try {
//                   final info = await EHSNativeService.getDeviceInfo();
//                   print('🔄 ===== DEVICE INFO (Button Press) =====');
//                   info.forEach((key, value) {
//                     print('📱 $key: $value');
//                   });
//                   print('🔄 ====================================');
                  
//                   // Mostrar también en un SnackBar
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(
//                       content: Text(info.entries.map((e) => '${e.key}: ${e.value}').join('\n')),
//                       duration: Duration(seconds: 2),
//                     ),
//                   );
//                 } catch (e) {
//                   print('❌ Error: $e');
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(
//                       content: Text('Error: $e'),
//                       backgroundColor: Colors.red,
//                     ),
//                   );
//                 }
//               },
//               child: Text('Print Device Info'),
//             ),
//             SizedBox(height: 20),
//             ElevatedButton(
//               onPressed: () {
//                 // Navigator.push(
//                 //   context,
//                 //   MaterialPageRoute(builder: (context) => DeviceInfoScreen()),
//                 // );
//               },
//               child: Text('View Device Info Screen'),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }