import 'package:go_router/go_router.dart';

import '../features/auth/view/auth_gate.dart';
import '../features/categories/view/categories_screen.dart';
import '../features/debts/view/debts_screen.dart';
import '../features/debts/view/debt_detail_screen.dart';
import '../features/dashboard/view/dashboard_screen.dart';
import '../features/payment_methods/view/payment_methods_screen.dart';
import '../features/transactions/view/transaction_detail_screen.dart';
import '../features/transactions/view/transactions_screen.dart';

GoRouter createRouter() {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const AuthGate()),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/transactions',
        builder: (context, state) => const TransactionsScreen(),
      ),
      GoRoute(
        path: '/transactions/:transactionId',
        builder: (context, state) => TransactionDetailScreen(
          transactionId: state.pathParameters['transactionId']!,
        ),
      ),
      GoRoute(path: '/debts', builder: (context, state) => const DebtsScreen()),
      GoRoute(
        path: '/debts/:debtId',
        builder: (context, state) =>
            DebtDetailScreen(debtId: state.pathParameters['debtId']!),
      ),
      GoRoute(
        path: '/categories',
        builder: (context, state) => const CategoriesScreen(),
      ),
      GoRoute(
        path: '/payment-methods',
        builder: (context, state) => const PaymentMethodsScreen(),
      ),
    ],
  );
}
