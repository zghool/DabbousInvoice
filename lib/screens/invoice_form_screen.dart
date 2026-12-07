import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/invoice.dart';
import '../models/part.dart';
import '../providers/invoice_provider.dart';
import '../services/pdf_service.dart';
import '../services/validation.dart';
import '../utils/car_data.dart';
import '../utils/formatters.dart';
import '../widgets/part_row.dart';
import '../widgets/section_card.dart';
import '../widgets/totals_card.dart';

class InvoiceFormScreen extends StatefulWidget {
  const InvoiceFormScreen({super.key, this.invoice});
  final Invoice? invoice;

  @override
  State<InvoiceFormScreen> createState() => _InvoiceFormScreenState();
}

class _PartFields {
  _PartFields({String name = '', String price = ''})
      : name = TextEditingController(text: name),
        price = TextEditingController(text: price);
  final TextEditingController name;
  final TextEditingController price;
  void dispose() { name.dispose(); price.dispose(); }
}

class _InvoiceFormScreenState extends State<InvoiceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _make;
  late final TextEditingController _model;
  late final TextEditingController _year;
  late final TextEditingController _client;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  late final TextEditingController _plate;
  late final TextEditingController _labor;
  late final TextEditingController _tax;
  late final List<_PartFields> _parts;
  late String _carType;
  late DateTime _invoiceDate;
  Invoice? _savedInvoice;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final invoice = widget.invoice;
    _savedInvoice = invoice;
    _carType = invoice?.carType ?? 'Sedan';
    _invoiceDate = invoice?.invoiceDateTime ?? DateTime.now();

    final modelStr = invoice?.carModel ?? '';
    String initialMake = '';
    String initialModel = '';
    if (modelStr.isNotEmpty) {
      final parts = modelStr.split(' ');
      if (parts.length > 1 && carData.containsKey(parts[0])) {
        initialMake = parts[0];
        initialModel = parts.sublist(1).join(' ');
      } else {
        initialModel = modelStr;
      }
    }

    _make = TextEditingController(text: initialMake);
    _model = TextEditingController(text: initialModel);
    _year = TextEditingController(text: invoice?.carYear.toString() ?? '');
    _client = TextEditingController(text: invoice?.clientName ?? '');
    _email = TextEditingController(text: invoice?.clientEmail ?? '');
    _phone = TextEditingController(text: invoice?.customerPhone ?? '');
    _plate = TextEditingController(text: invoice?.plateNumber ?? '');
    _labor = TextEditingController(text: invoice?.laborPrice.toString() ?? '0');
    _tax = TextEditingController(text: invoice?.taxPercent.toString() ?? '0');
    _parts = invoice == null || invoice.parts.isEmpty
        ? [_PartFields()]
        : invoice.parts.map((part) => _PartFields(name: part.name, price: part.price.toString())).toList();
    
    for (final controller in [_make, _model, _year, _client, _email, _phone, _plate, _labor, _tax]) {
      controller.addListener(_refresh);
    }
    for (final part in _parts) {
      part.name.addListener(_refresh);
      part.price.addListener(_refresh);
    }
  }

  void _refresh() { if (mounted) setState(() {}); }

  @override
  void dispose() {
    for (final controller in [_make, _model, _year, _client, _email, _phone, _plate, _labor, _tax]) { controller.dispose(); }
    for (final part in _parts) { part.dispose(); }
    super.dispose();
  }

  double _value(TextEditingController controller) => double.tryParse(controller.text) ?? 0;
  double get _partsTotal => _parts.fold(0, (sum, row) => sum + _value(row.price));

  Invoice _readInvoice() => Invoice(
        id: _savedInvoice?.id,
        carType: _carType,
        carModel: '${_make.text.trim()} ${_model.text.trim()}'.trim(),
        carYear: int.tryParse(_year.text.trim()) ?? DateTime.now().year,
        clientName: _client.text.trim(),
        invoiceDateTime: _invoiceDate,
        clientEmail: _email.text.trim(),
        customerPhone: _phone.text.trim(),
        plateNumber: _plate.text.trim(),
        taxPercent: _value(_tax),
        parts: _parts.where((row) => row.name.text.trim().isNotEmpty).map((row) => Part(name: row.name.text.trim(), price: _value(row.price))).toList(),
        laborPrice: _value(_labor),
        createdAt: _savedInvoice?.createdAt ?? DateTime.now(),
      );

  Future<Invoice?> _commit({required bool close}) async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fix the highlighted fields.')));
      return null;
    }
    setState(() => _busy = true);
    try {
      final provider = context.read<InvoiceProvider>();
      final value = _readInvoice();
      final saved = value.id == null ? await provider.save(value) : await provider.update(value);
      _savedInvoice = saved;
      if (close && mounted) Navigator.pop(context, saved);
      if (mounted && !close) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invoice saved.')));
      return saved;
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not save invoice: $error')));
      return null;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<Uint8List?> _pdfBytes() async {
    final invoice = await _commit(close: false);
    if (invoice == null) return null;
    return PdfService.build(invoice);
  }

  Future<void> _printPdf() async {
    final bytes = await _pdfBytes();
    if (bytes == null || !mounted) return;
    await Printing.layoutPdf(onLayout: (_) async => bytes, name: _fileName(_savedInvoice!));
  }

  String _fileName(Invoice invoice) => 'Dabbous-${invoice.id ?? 'draft'}-${invoice.invoiceDateTime.year}.pdf';

  Future<void> _saveToDevice() async {
    final bytes = await _pdfBytes();
    if (bytes == null) return;
    final directory = await getApplicationDocumentsDirectory();
    final folder = Directory('${directory.path}${Platform.pathSeparator}invoices');
    await folder.create(recursive: true);
    final file = File('${folder.path}${Platform.pathSeparator}${_fileName(_savedInvoice!)}');
    await file.writeAsBytes(bytes, flush: true);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('PDF saved to ${file.path}')));
  }

  Future<void> _sharePdf() async {
    final bytes = await _pdfBytes();
    if (bytes == null) return;
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}${Platform.pathSeparator}${_fileName(_savedInvoice!)}');
    await file.writeAsBytes(bytes, flush: true);
    await SharePlus.instance.share(ShareParams(files: [XFile(file.path)], text: 'Dabbous invoice for ${_client.text.trim()}'));
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(context: context, initialDate: _invoiceDate, firstDate: DateTime(1990), lastDate: DateTime(2100));
    if (date == null || !mounted) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_invoiceDate));
    if (time == null) return;
    setState(() => _invoiceDate = DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }

  @override
  Widget build(BuildContext context) {
    final makes = carData.keys.toList()..sort();
    final models = (carData[_make.text] ?? []).toList()..sort();

    return Scaffold(
      appBar: AppBar(title: Text(_savedInvoice == null ? 'New invoice' : 'Edit invoice')),
      body: Form(key: _formKey, child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 28), children: [
        SectionCard(title: 'Vehicle', icon: Icons.directions_car_outlined, child: Column(children: [
          DropdownButtonFormField<String>(value: _carType, decoration: const InputDecoration(labelText: 'Vehicle type'), items: const ['Sedan', 'SUV', 'Truck', 'Van', 'Motorcycle', 'Other'].map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(), onChanged: (value) => setState(() => _carType = value ?? _carType)),
          const SizedBox(height: 12),
          Autocomplete<String>(
            optionsBuilder: (TextEditingValue textEditingValue) {
              if (textEditingValue.text == '') return const Iterable<String>.empty();
              return makes.where((String option) => option.toLowerCase().contains(textEditingValue.text.toLowerCase()));
            },
            onSelected: (String selection) {
              setState(() {
                _make.text = selection;
                _model.clear();
              });
            },
            initialValue: TextEditingValue(text: _make.text),
            fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
              return TextFormField(
                controller: controller,
                focusNode: focusNode,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Car Make (e.g. Toyota)', hintText: 'Search or type make'),
                onChanged: (val) => _make.text = val,
                validator: (v) => Validation.requiredText(v, 'Make'),
              );
            },
          ),
          const SizedBox(height: 12),
          Autocomplete<String>(
            optionsBuilder: (TextEditingValue textEditingValue) {
              final options = models.isNotEmpty ? models : <String>[];
              if (textEditingValue.text == '') return options;
              return options.where((String option) => option.toLowerCase().contains(textEditingValue.text.toLowerCase()));
            },
            onSelected: (String selection) {
              _model.text = selection;
            },
            initialValue: TextEditingValue(text: _model.text),
            fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
              return TextFormField(
                controller: controller,
                focusNode: focusNode,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Car Model (e.g. Camry)', hintText: 'Search or type model'),
                onChanged: (val) => _model.text = val,
                validator: (v) => Validation.requiredText(v, 'Model'),
              );
            },
          ),
          const SizedBox(height: 12),
          TextFormField(controller: _year, keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly], decoration: const InputDecoration(labelText: 'Year'), validator: (v) => Validation.year(v, DateTime.now().year)),
        ])),
        SectionCard(title: 'Customer', icon: Icons.person_outline, child: Column(children: [
          TextFormField(controller: _client, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Customer name'), validator: (v) => Validation.requiredText(v, 'Name')),
          const SizedBox(height: 12),
          TextFormField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email (optional)'), validator: Validation.email),
          const SizedBox(height: 12),
          TextFormField(controller: _phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Phone'), validator: Validation.phone),
          const SizedBox(height: 12),
          TextFormField(controller: _plate, textCapitalization: TextCapitalization.characters, decoration: const InputDecoration(labelText: 'Plate number'), validator: (v) => Validation.requiredText(v, 'Plate number')),
        ])),
        SectionCard(title: 'Date & time', icon: Icons.calendar_month_outlined, child: SizedBox(width: double.infinity, child: OutlinedButton.icon(onPressed: _pickDateTime, icon: const Icon(Icons.edit_calendar_outlined), label: Text(formatDateTime(_invoiceDate))))),
        SectionCard(title: 'Parts', icon: Icons.build_outlined, child: Column(children: [
          ..._parts.asMap().entries.map((entry) => PartRow(key: ValueKey(entry.key), nameController: entry.value.name, priceController: entry.value.price, onDelete: () { if (_parts.length == 1) { entry.value.name.clear(); entry.value.price.clear(); } else { setState(() { _parts.removeAt(entry.key).dispose(); }); } })),
          Align(alignment: Alignment.centerLeft, child: TextButton.icon(onPressed: () => setState(() { final row = _PartFields(); row.name.addListener(_refresh); row.price.addListener(_refresh); _parts.add(row); }), icon: const Icon(Icons.add), label: const Text('Add part'))),
        ])),
        SectionCard(title: 'Pricing', icon: Icons.payments_outlined, child: Column(children: [
          TextFormField(controller: _labor, keyboardType: const TextInputType.numberWithOptions(decimal: true), inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}'))], decoration: const InputDecoration(labelText: 'Labor price', prefixText: r'$ '), validator: (v) => Validation.nonNegativeAmount(v, 'labor price')),
          const SizedBox(height: 12),
          TextFormField(controller: _tax, keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true), inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^-?\d*\.?\d{0,3}'))], decoration: const InputDecoration(labelText: 'Tax', suffixText: '%'), validator: (v) => double.tryParse(v ?? '') == null ? 'Enter a valid tax percentage' : null),
        ])),
        TotalsCard(parts: _partsTotal, labor: _value(_labor), taxPercent: _value(_tax)),
      ])),
      bottomNavigationBar: SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(16, 10, 16, 12), child: Row(children: [
        Expanded(child: OutlinedButton.icon(onPressed: _busy ? null : () => _commit(close: true), icon: const Icon(Icons.save_outlined), label: const Text('Save'))),
        const SizedBox(width: 10),
        Expanded(flex: 2, child: FilledButton.icon(onPressed: _busy ? null : _printPdf, icon: const Icon(Icons.picture_as_pdf_outlined), label: const Text('Export PDF'))),
        PopupMenuButton<String>(tooltip: 'More PDF actions', onSelected: (value) { if (value == 'save') _saveToDevice(); if (value == 'share') _sharePdf(); }, itemBuilder: (_) => const [PopupMenuItem(value: 'save', child: ListTile(leading: Icon(Icons.download_outlined), title: Text('Save to device'))), PopupMenuItem(value: 'share', child: ListTile(leading: Icon(Icons.share_outlined), title: Text('Share PDF')))], icon: const Icon(Icons.more_vert)),
      ]))),
    );
  }
}
