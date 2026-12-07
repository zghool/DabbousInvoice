import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PartRow extends StatelessWidget {
  const PartRow({super.key, required this.nameController, required this.priceController, required this.onDelete});
  final TextEditingController nameController;
  final TextEditingController priceController;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(flex: 3, child: TextField(controller: nameController, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Part name'))),
          const SizedBox(width: 10),
          Expanded(flex: 2, child: TextField(controller: priceController, keyboardType: const TextInputType.numberWithOptions(decimal: true), inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}'))], decoration: const InputDecoration(labelText: 'Price', prefixText: r'$ '))),
          IconButton(tooltip: 'Remove part', onPressed: onDelete, icon: const Icon(Icons.delete_outline)),
        ]),
      );
}
