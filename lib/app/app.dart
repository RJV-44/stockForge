import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_constants.dart';
import '../core/services/currency_service.dart';
import '../core/services/firestore_service.dart';
import '../core/services/navigation_service.dart';
import '../core/services/rbac_service.dart';
import '../features/customers/data/repositories/customer_repository_impl.dart';
import '../features/customers/domain/repositories/customer_repository.dart';
import '../features/dashboard/data/repositories/dashboard_repository_impl.dart';
import '../features/dashboard/domain/repositories/dashboard_repository.dart';
import '../features/inventory/data/repositories/inventory_repository_impl.dart';
import '../features/inventory/domain/repositories/inventory_repository.dart';
import '../features/orders/data/repositories/order_repository_impl.dart';
import '../features/orders/domain/repositories/order_repository.dart';
import '../features/products/data/repositories/product_repository_impl.dart';
import '../features/products/domain/repositories/product_repository.dart';
import '../features/profile/data/repositories/profile_repository_impl.dart';
import '../features/profile/domain/repositories/profile_repository.dart';
import '../features/reports/data/repositories/report_repository_impl.dart';
import '../features/reports/domain/repositories/report_repository.dart';
import '../features/stock_adjustment/data/repositories/stock_adjustment_repository_impl.dart';
import '../features/stock_adjustment/domain/repositories/stock_adjustment_repository.dart';
import '../features/suppliers/data/repositories/supplier_repository_impl.dart';
import '../features/suppliers/domain/repositories/supplier_repository.dart';
import 'app_session.dart';
import 'router/app_router.dart';
import 'router/route_names.dart';
import 'theme/app_theme.dart';

class HardwareManagementApp extends StatelessWidget {
  const HardwareManagementApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AppSession>(create: (_) => AppSession()),
        Provider<FirestoreService>(create: (_) => FirestoreService()),
        ChangeNotifierProvider<CurrencyService>(
          create: (_) => CurrencyService()..load(),
        ),
        ChangeNotifierProvider<RbacService>(
          create: (context) => RbacService(
            firestoreService: context.read<FirestoreService>(),
          ),
        ),
        Provider<DashboardRepository>(
          create: (context) => DashboardRepositoryImpl(
            firestoreService: context.read<FirestoreService>(),
          ),
        ),
        Provider<ProductRepository>(
          create: (context) => ProductRepositoryImpl(
            firestoreService: context.read<FirestoreService>(),
          ),
        ),
        Provider<CustomerRepository>(
          create: (context) => CustomerRepositoryImpl(
            firestoreService: context.read<FirestoreService>(),
          ),
        ),
        Provider<SupplierRepository>(
          create: (context) => SupplierRepositoryImpl(
            firestoreService: context.read<FirestoreService>(),
          ),
        ),
        Provider<InventoryRepository>(
          create: (context) => InventoryRepositoryImpl(
            firestoreService: context.read<FirestoreService>(),
          ),
        ),
        Provider<StockAdjustmentRepository>(
          create: (context) => StockAdjustmentRepositoryImpl(
            firestoreService: context.read<FirestoreService>(),
          ),
        ),
        Provider<OrderRepository>(
          create: (context) => OrderRepositoryImpl(
            firestoreService: context.read<FirestoreService>(),
          ),
        ),
        Provider<ReportRepository>(
          create: (context) => ReportRepositoryImpl(
            firestoreService: context.read<FirestoreService>(),
          ),
        ),
        Provider<ProfileRepository>(
          create: (context) => ProfileRepositoryImpl(
            firestoreService: context.read<FirestoreService>(),
          ),
        ),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        navigatorKey: NavigationService.navigatorKey,
        initialRoute: RouteNames.initial,
        onGenerateRoute: AppRouter.generateRoute,
      ),
    );
  }
}
