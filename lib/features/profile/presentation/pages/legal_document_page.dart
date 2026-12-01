import 'package:flutter/material.dart';

import '../../../../app/theme/app_typography.dart';
import '../../../../shared/widgets/app_scaffold.dart';

/// Displays legal documentation such as Privacy Policy or Terms & Conditions.
class LegalDocumentPage extends StatelessWidget {
  const LegalDocumentPage({
    super.key,
    required this.title,
    required this.content,
  });

  final String title;
  final String content;

  static const String privacyPolicyText =
      'StockForge Hardware Management System collects only the business and '
      'account data required to manage inventory, customers, suppliers, orders, '
      'invoices, and role-based user access.\n\n'
      'Authentication is handled through Firebase Authentication and business '
      'records are stored in Cloud Firestore with role-based security rules. '
      'Contact your system administrator to request account updates or removal.';

  static const String termsConditionsText =
      'By using StockForge Hardware Management System, authorized team members '
      'agree to maintain accurate inventory records, safeguard account '
      'credentials, and follow organizational approval workflows for purchase '
      'orders, sales orders, stock adjustments, and invoicing.';

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: title,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFBDCABF)),
          ),
          child: Text(
            content,
            style: const TextStyle(
              fontFamily: AppTypography.primaryFont,
              fontSize: 14,
              height: 1.6,
              color: Color(0xFF181D19),
            ),
          ),
        ),
      ),
    );
  }
}
