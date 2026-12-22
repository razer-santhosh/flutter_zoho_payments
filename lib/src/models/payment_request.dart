import '../models/zoho_domain.dart';
import '../models/zoho_environment.dart';

/// Represents a payment request to be processed by Zoho Payments
class PaymentRequest {
  /// Unique session ID for the payment transaction
  final String paymentSessionId;

  /// Amount to be charged
  final double amount;

  /// Currency code (default: INR)
  final String currency;

  /// Description of the payment
  final String? description;

  /// Customer's full name
  final String? customerName;

  /// Customer's email address
  final String? customerEmail;

  /// Customer's phone number
  final String? customerPhone;

  /// Preferred payment method
  final PaymentMethod? paymentMethod;

  /// Payment environment (default: sandbox)
  final ZohoEnvironment environment;

  /// Your invoice number for this payment, shown on Zoho's records
  /// (max 50 characters).
  final String? invoiceNumber;

  /// Your own reference for this payment, such as an order number.
  final String? referenceNumber;

  /// The Zoho Payments data centre your account is on (default: india).
  final ZohoDomain domain;

  PaymentRequest({
    required this.paymentSessionId,
    required this.amount,
    this.currency = 'INR',
    this.description,
    this.customerName,
    this.customerEmail,
    this.customerPhone,
    this.paymentMethod,
    this.environment = ZohoEnvironment.sandbox,
    this.invoiceNumber,
    this.referenceNumber,
    this.domain = ZohoDomain.india,
  });

  /// Converts the payment request to a map for method channel communication
  Map<String, dynamic> toMap() {
    return {
      'paymentSessionId': paymentSessionId,
      'amount': amount,
      'currency': currency,
      'description': description,
      'customerName': customerName,
      'customerEmail': customerEmail,
      'customerPhone': customerPhone,
      'paymentMethod': paymentMethod?.toString().split('.').last,
      'environment': environment.toString().split('.').last,
      'invoiceNumber': invoiceNumber,
      'referenceNumber': referenceNumber,
      'domain': domain.name,
    };
  }
}

/// Available payment methods in Zoho Payments
enum PaymentMethod {
  /// Card payment (Credit/Debit)
  card,

  /// Internet banking
  netBanking,

  /// UPI payment
  upi,
}
