import 'package:flutter/material.dart';

/// Validates that a payment URL is an official HTTPS government portal link.
class SecureLinks {
  SecureLinks._();

  static bool isOfficialPaymentUrl(String? raw) {
    if (raw == null || raw.trim().isEmpty) return false;
    final uri = Uri.tryParse(raw.trim());
    if (uri == null || uri.scheme != 'https' || uri.hasFragment) return false;
    final host = uri.host.toLowerCase();
    return host == 'echallan.parivahan.gov.in' ||
        host.endsWith('.parivahan.gov.in') ||
        host.endsWith('.gov.in');
  }

  static String? validateOfficialPaymentUrl(String? raw) {
    return isOfficialPaymentUrl(raw)
        ? null
        : 'Only verified HTTPS official government payment links are allowed.';
  }

  static Color statusColor(ChallanStatusLite status) => switch (status) {
        ChallanStatusLite.pending => const Color(0xFFF57C00),
        ChallanStatusLite.paid => const Color(0xFF2E7D32),
        ChallanStatusLite.overdue => const Color(0xFFD32F2F),
      };
}

enum ChallanStatusLite { pending, paid, overdue }
