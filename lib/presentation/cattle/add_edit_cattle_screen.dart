import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../domain/entities/cattle.dart' as domain;
import 'cattle_providers.dart';

class AddEditCattleScreen extends ConsumerStatefulWidget {
  final domain.Cattle? initial;
  const AddEditCattleScreen({this.initial, super.key});

  @override
  ConsumerState<AddEditCattleScreen> createState() => _AddEditCattleScreenState();
}

class _AddEditCattleScreenState extends ConsumerState<AddEditCattleScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _codeCtl;
  late TextEditingController _breedCtl;
  late TextEditingController _weightCtl;
  late TextEditingController _loteCtl;
  late TextEditingController _notesCtl;
  String _species = 'bovino';
  String _sex = 'macho';
  String _status = 'activo';
  DateTime _birthDate = DateTime.now();
  File? _photo;

  @override
  void initState() {
    super.initState();
    final i = widget.initial;
    _codeCtl = TextEditingController(text: i?.code ?? '');
    _breedCtl = TextEditingController(text: i?.breed ?? '');
    _weightCtl = TextEditingController(text: i?.weight.toString() ?? '');
    _loteCtl = TextEditingController(text: i?.lote ?? '');
    _notesCtl = TextEditingController(text: i?.notes ?? '');
    if (i != null) {
      _species = i.species;
      _sex = i.sex;
      _status = i.status;
      _birthDate = i.birthDate;
    }
  }

  Future<void> _pickPhoto() async {
    final p = ImagePicker();
    final res = await p.pickImage(source: ImageSource.gallery, imageQuality: 75);
    if (res != null) setState(() => _photo = File(res.path));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final controller = ref.read(cattleControllerProvider);
    final c = domain.Cattle(
      id: widget.initial?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      code: _codeCtl.text.trim(),
      species: _species,
      breed: _breedCtl.text.trim(),
      sex: _sex,
      birthDate: _birthDate,
      weight: double.tryParse(_weightCtl.text) ?? 0.0,
      status: _status,
      lote: _loteCtl.text.trim().isEmpty ? null : _loteCtl.text.trim(),
      photoUrl: widget.initial?.photoUrl,
      notes: _notesCtl.text.trim().isEmpty ? null : _notesCtl.text.trim(),
      createdAt: widget.initial?.createdAt ?? DateTime.now(),
    );

    if (_photo != null) {
      final url = await controller.uploadPhoto(c.id, _photo!);
      if (url != null) {
        final updated = domain.Cattle(id: c.id, code: c.code, species: c.species, breed: c.breed, sex: c.sex, birthDate: c.birthDate, weight: c.weight, status: c.status, lote: c.lote, photoUrl: url, notes: c.notes, createdAt: c.createdAt);
        if (widget.initial == null) await controller.addCattle(updated); else await controller.updateCattle(updated);
      }
    } else {
      if (widget.initial == null) await controller.addCattle(c); else await controller.updateCattle(c);
    }

    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.initial == null ? 'Agregar Animal' : 'Editar Animal')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(children: [
            TextFormField(controller: _codeCtl, decoration: const InputDecoration(labelText: 'Código'), validator: (v) => v==null||v.isEmpty? 'Código obligatorio':null),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(value: _species, items: const [DropdownMenuItem(value: 'bovino', child: Text('Bovino')), DropdownMenuItem(value: 'equino', child: Text('Equino')), DropdownMenuItem(value: 'porcino', child: Text('Porcino')), DropdownMenuItem(value: 'otro', child: Text('Otro'))], onChanged: (v) => setState(()=>_species=v ?? 'bovino'), decoration: const InputDecoration(labelText: 'Especie')),
            const SizedBox(height: 8),
            TextFormField(controller: _breedCtl, decoration: const InputDecoration(labelText: 'Raza')),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(value: _sex, items: const [DropdownMenuItem(value: 'macho', child: Text('Macho')), DropdownMenuItem(value: 'hembra', child: Text('Hembra'))], onChanged: (v)=>setState(()=>_sex=v ?? 'macho'), decoration: const InputDecoration(labelText: 'Sexo')),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: Text('Nacimiento: ${_birthDate.toLocal().toIso8601String().split('T').first}')),
              TextButton(onPressed: () async { final d = await showDatePicker(context: context, initialDate: _birthDate, firstDate: DateTime(1990), lastDate: DateTime.now()); if (d!=null) setState(()=>_birthDate=d); }, child: const Text('Seleccionar'))
            ]),
            const SizedBox(height: 8),
            TextFormField(controller: _weightCtl, decoration: const InputDecoration(labelText: 'Peso (kg)'), keyboardType: TextInputType.number),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(value: _status, items: const [DropdownMenuItem(value: 'activo', child: Text('Activo')), DropdownMenuItem(value: 'vendido', child: Text('Vendido')), DropdownMenuItem(value: 'muerto', child: Text('Muerto'))], onChanged: (v)=>setState(()=>_status=v ?? 'activo'), decoration: const InputDecoration(labelText: 'Estado')),
            const SizedBox(height: 8),
            TextFormField(controller: _loteCtl, decoration: const InputDecoration(labelText: 'Lote')),
            const SizedBox(height: 8),
            TextFormField(controller: _notesCtl, decoration: const InputDecoration(labelText: 'Notas'), maxLines: 3),
            const SizedBox(height: 12),
            Row(children: [
              ElevatedButton.icon(onPressed: _pickPhoto, icon: const Icon(Icons.photo), label: const Text('Foto')),
              const SizedBox(width: 12),
              ElevatedButton(onPressed: _save, child: const Text('Guardar')),
            ])
          ]),
        ),
      ),
    );
  }
}
