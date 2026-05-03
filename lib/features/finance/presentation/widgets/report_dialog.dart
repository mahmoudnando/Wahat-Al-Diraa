import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/finance_cubit.dart';

class ReportDialog extends StatefulWidget {
  const ReportDialog({super.key});

  @override
  State<ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<ReportDialog> {
  final _formKey = GlobalKey<FormState>();
  int _month = DateTime.now().month;
  int _year = DateTime.now().year;

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<FinanceCubit>().generateReport(_month, _year);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'توليد تقرير شهري',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 24),
              DropdownButtonFormField<int>(
                value: _month,
                decoration: const InputDecoration(labelText: 'الشهر'),
                items: List.generate(12, (i) => i + 1)
                    .map(
                      (m) =>
                          DropdownMenuItem(value: m, child: Text(m.toString())),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _month = value ?? _month),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: _year,
                decoration: const InputDecoration(labelText: 'السنة'),
                items: List.generate(5, (i) => DateTime.now().year - 2 + i)
                    .map(
                      (y) =>
                          DropdownMenuItem(value: y, child: Text(y.toString())),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _year = value ?? _year),
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('إلغاء'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _submit,
                      child: const Text('توليد التقرير'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
