import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/invoice.dart';
import '../providers/invoice_provider.dart';
import '../utils/formatters.dart';
import 'invoice_form_screen.dart';

class SavedInvoicesScreen extends StatelessWidget {
  const SavedInvoicesScreen({super.key});

  Future<bool> _confirmDelete(BuildContext context, Invoice invoice) async =>
      await showDialog<bool>(context: context, builder: (dialogContext) => AlertDialog(
            title: const Text('Delete invoice?'),
            content: Text('Delete the invoice for ${invoice.clientName}? This cannot be undone.'),
            actions: [TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Delete'))],
          )) ?? false;

  Future<void> _delete(BuildContext context, Invoice invoice) async {
    if (invoice.id == null || !await _confirmDelete(context, invoice)) return;
    await context.read<InvoiceProvider>().delete(invoice.id!);
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invoice deleted.')));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<InvoiceProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Saved Invoices')),
      body: provider.loading && provider.invoices.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : provider.error != null && provider.invoices.isEmpty
              ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(provider.error!, textAlign: TextAlign.center)))
              : provider.invoices.isEmpty
                  ? Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.receipt_long_outlined, size: 60, color: Theme.of(context).colorScheme.outline), const SizedBox(height: 14), Text('No invoices yet', style: Theme.of(context).textTheme.titleLarge), const SizedBox(height: 6), const Text('Your saved invoices will appear here.')])) )
                  : RefreshIndicator(onRefresh: provider.load, child: ListView.builder(padding: const EdgeInsets.fromLTRB(12, 8, 12, 92), itemCount: provider.invoices.length, itemBuilder: (context, index) {
                      final invoice = provider.invoices[index];
                      return Dismissible(
                        key: ValueKey(invoice.id), direction: DismissDirection.endToStart,
                        confirmDismiss: (_) => _confirmDelete(context, invoice),
                        onDismissed: (_) { if (invoice.id != null) context.read<InvoiceProvider>().delete(invoice.id!); },
                        background: Container(margin: const EdgeInsets.symmetric(vertical: 5), padding: const EdgeInsets.only(right: 22), alignment: Alignment.centerRight, decoration: BoxDecoration(color: Theme.of(context).colorScheme.error, borderRadius: BorderRadius.circular(16)), child: const Icon(Icons.delete_outline, color: Colors.white)),
                        child: Card(child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                          leading: CircleAvatar(child: Text((invoice.clientName.isEmpty ? '?' : invoice.clientName[0]).toUpperCase())),
                          title: Text(invoice.clientName, style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Padding(padding: const EdgeInsets.only(top: 5), child: Text('${invoice.plateNumber}  •  ${formatDate(invoice.invoiceDateTime)}\n${money(invoice.grandTotal)}', maxLines: 2)),
                          isThreeLine: true,
                          trailing: PopupMenuButton<String>(onSelected: (value) { if (value == 'delete') _delete(context, invoice); }, itemBuilder: (_) => const [PopupMenuItem(value: 'delete', child: Text('Delete'))]),
                          onLongPress: () => _delete(context, invoice),
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => InvoiceFormScreen(invoice: invoice))),
                        )),
                      );
                    })),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const InvoiceFormScreen())), icon: const Icon(Icons.add), label: const Text('New invoice')),
    );
  }
}
