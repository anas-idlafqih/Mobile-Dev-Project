import 'package:flutter/material.dart';
import '../../data/services/payment_service.dart';
import '../../data/models/payment_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/date_formatter.dart';

class AdminTransactionsScreen extends StatefulWidget {
  const AdminTransactionsScreen({super.key});

  @override
  State<AdminTransactionsScreen> createState() => _AdminTransactionsScreenState();
}

class _AdminTransactionsScreenState extends State<AdminTransactionsScreen> {
  final PaymentService _paymentService = PaymentService();
  List<PaymentModel> _payments = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPayments();
  }

  Future<void> _loadPayments() async {
    setState(() => _isLoading = true);
    try {
      final payments = await _paymentService.getAllPayments();
      if (mounted) {
        setState(() {
          // Trie du plus récent au plus ancien par ID comme fallback si date parsing échoue
          payments.sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
          _payments = payments;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'COMPLETED':
      case 'PAID':
        return AppColors.success;
      case 'PENDING':
        return AppColors.warning;
      case 'CANCELLED':
      case 'FAILED':
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transactions Systèmes')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _payments.isEmpty
              ? const Center(child: Text('Aucune transaction trouvée'))
              : RefreshIndicator(
                  onRefresh: _loadPayments,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _payments.length,
                    itemBuilder: (context, index) {
                      final p = _payments[index];
                      final statusColor = _getStatusColor(p.status);
                      
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(4.0),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: statusColor.withOpacity(0.15),
                              child: Icon(Icons.receipt_long, color: statusColor),
                            ),
                            title: Text(
                              'Ticket #${p.ticketId} - Transaction #${p.id ?? "N/A"}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text('Date: ${p.createdAt != null ? DateFormatter.formatDateTime(DateFormatter.parseDate(p.createdAt!)) : "N/A"}'),
                                Row(
                                  children: [
                                    const Text('Statut: '),
                                    Text(
                                      p.status,
                                      style: TextStyle(color: statusColor, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            isThreeLine: true,
                            trailing: Text(
                              DateFormatter.formatMAD(p.amount),
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primary),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
