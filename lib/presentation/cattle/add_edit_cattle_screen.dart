import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/widgets/app_button.dart';
import '../../domain/entities/cattle.dart';
import 'cattle_providers.dart';

class AddEditCattleScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic>? initial;

  const AddEditCattleScreen({super.key, this.initial});

  @override
  ConsumerState<AddEditCattleScreen> createState() => _AddEditCattleScreenState();
}

class _AddEditCattleScreenState extends ConsumerState<AddEditCattleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final _breedController = TextEditingController();
  final _weightController = TextEditingController();
  final _notesController = TextEditingController();
  String _species = 'bovino';
  String _sex = 'macho';
  String _status = 'activo';
  String _lot = 'Lote Norte';
  bool _saving = false;

  bool get _isEditing => widget.initial != null;

  @override
  void initState() {
    super.initState();
    if (widget.initial != null) {
      _codeController.text = widget.initial!['code'] ?? '';
      _breedController.text = widget.initial!['breed'] ?? '';
      _weightController.text = (widget.initial!['weight'] ?? '').toString();
      _notesController.text = widget.initial!['notes'] ?? '';
      _species = widget.initial!['species'] ?? 'bovino';
      _sex = widget.initial!['sex'] ?? 'macho';
      _status = widget.initial!['status'] ?? 'activo';
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    _breedController.dispose();
    _weightController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _saving = true);

    final cattle = Cattle(
      id: _isEditing ? widget.initial!['id'] : '',
      code: _codeController.text.trim(),
      species: _species,
      breed: _breedController.text.trim(),
      sex: _sex,
      birthDate: DateTime.now(), // TODO: Agregar selector de fecha
      weight: double.tryParse(_weightController.text) ?? 0.0,
      status: _status,
      lote: _lot,
      notes: _notesController.text.trim(),
      createdAt: DateTime.now(),
    );

    try {
      if (_isEditing) {
        await ref.read(cattleControllerProvider).updateCattle(cattle);
      } else {
        await ref.read(cattleControllerProvider).addCattle(cattle);
      }

      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditing ? 'Animal actualizado' : 'Animal registrado'),
          backgroundColor: AppColors.fieldGreen,
        ),
      );
      
      // Seguridad para evitar el error de pop
      if (Navigator.of(context).canPop()) {
        context.pop();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.danger),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cloudWhite,
      appBar: AppBar(
        backgroundColor: AppColors.sky4,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(TablerIcons.arrow_left, size: 20),
          onPressed: () {
            if (Navigator.of(context).canPop()) context.pop();
          },
        ),
        title: Text(
          _isEditing ? 'Editar animal' : 'Nuevo animal',
          style: AppTextStyles.h3,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ... El resto del UI se mantiene igual
              Center(
                child: Container(
                  width: 100, height: 100,
                  decoration: BoxDecoration(
                    color: AppColors.sky5,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.sky3),
                  ),
                  child: const Icon(TablerIcons.camera, color: AppColors.sky, size: 28),
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _codeController,
                decoration: const InputDecoration(labelText: 'Código', prefixIcon: Icon(TablerIcons.tag)),
                validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _species,
                decoration: const InputDecoration(labelText: 'Especie', prefixIcon: Icon(TablerIcons.paw)),
                items: ['bovino', 'equino', 'porcino'].map((s) => DropdownMenuItem(value: s, child: Text(s.toUpperCase()))).toList(),
                onChanged: (v) => setState(() => _species = v!),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _breedController,
                decoration: const InputDecoration(labelText: 'Raza', prefixIcon: Icon(TablerIcons.dna)),
                validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _sex,
                      items: ['macho', 'hembra'].map((s) => DropdownMenuItem(value: s, child: Text(s.toUpperCase()))).toList(),
                      onChanged: (v) => setState(() => _sex = v!),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _weightController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Peso (kg)', prefixIcon: Icon(TablerIcons.scale)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _status,
                items: ['activo', 'vendido', 'muerto'].map((s) => DropdownMenuItem(value: s, child: Text(s.toUpperCase()))).toList(),
                onChanged: (v) => setState(() => _status = v!),
              ),
              const SizedBox(height: 24),
              AppButton(
                text: _isEditing ? 'Actualizar' : 'Registrar',
                isLoading: _saving,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
