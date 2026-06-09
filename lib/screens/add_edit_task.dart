import 'package:flutter/material.dart';

import '../db/database_helper.dart';
import '../models/task.dart';

class AddEditTask extends StatefulWidget {
  final Task? task;
  const AddEditTask({Key? key, this.task}) : super(key: key);

  @override
  State<AddEditTask> createState() => _AddEditTaskState();
}

class _AddEditTaskState extends State<AddEditTask> {
  final _formKey = GlobalKey<FormState>();
  late String _title;
  String? _description;

  @override
  void initState() {
    super.initState();
    _title = widget.task?.title ?? '';
    _description = widget.task?.description;
  }

  Future _save() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    final task = Task(
      id: widget.task?.id,
      title: _title,
      description: _description,
      isDone: widget.task?.isDone ?? false,
    );

    if (widget.task == null) {
      await DatabaseHelper.instance.createTask(task);
    } else {
      await DatabaseHelper.instance.updateTask(task);
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.task != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Editar Tarefa' : 'Nova Tarefa')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                initialValue: _title,
                decoration: const InputDecoration(labelText: 'Título'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Título obrigatório' : null,
                onSaved: (v) => _title = v!.trim(),
              ),
              TextFormField(
                initialValue: _description,
                decoration: const InputDecoration(labelText: 'Descrição'),
                onSaved: (v) => _description = v?.trim(),
              ),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: _save, child: const Text('Salvar')),
            ],
          ),
        ),
      ),
    );
  }
}
