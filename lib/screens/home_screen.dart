import 'package:flutter/material.dart';

import '../db/database_helper.dart';
import '../models/task.dart';
import 'add_edit_task.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Task> _tasks = [];

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future _loadTasks() async {
    final tasks = await DatabaseHelper.instance.getAllTasks();
    setState(() => _tasks = tasks);
  }

  Future _deleteTask(int id) async {
    await DatabaseHelper.instance.deleteTask(id);
    _loadTasks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lista de Tarefas'), actions: [
        IconButton(
            icon: const Icon(Icons.search),
            onPressed: () async {
              await _searchByIdDialog();
            })
      ]),
      body: _tasks.isEmpty
          ? const Center(child: Text('Nenhuma tarefa encontrada'))
          : ListView.builder(
              itemCount: _tasks.length,
              itemBuilder: (context, index) {
                final t = _tasks[index];
                return ListTile(
                  title: Text(t.title),
                  subtitle: t.description != null ? Text(t.description!) : null,
                  leading: Checkbox(
                    value: t.isDone,
                    onChanged: (v) async {
                      t.isDone = v ?? false;
                      await DatabaseHelper.instance.updateTask(t);
                      _loadTasks();
                    },
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () async {
                          await Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => AddEditTask(task: t)));
                          _loadTasks();
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () async {
                          final ok = await showDialog<bool>(
                              context: context,
                              builder: (_) => AlertDialog(
                                    title: const Text('Confirmar'),
                                    content: const Text('Excluir esta tarefa?'),
                                    actions: [
                                      TextButton(
                                          onPressed: () => Navigator.pop(context, false), child: const Text('Não')),
                                      TextButton(
                                          onPressed: () => Navigator.pop(context, true), child: const Text('Sim')),
                                    ],
                                  ));
                          if (ok == true) {
                            await _deleteTask(t.id!);
                          }
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AddEditTask()));
          _loadTasks();
        },
      ),
    );
  }

  Future _searchByIdDialog() async {
    final controller = TextEditingController();
    final id = await showDialog<int?>(
        context: context,
        builder: (_) => AlertDialog(
              title: const Text('Buscar por ID'),
              content: TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: 'Digite o ID'),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context, null), child: const Text('Cancelar')),
                TextButton(
                    onPressed: () => Navigator.pop(context, int.tryParse(controller.text)), child: const Text('Buscar')),
              ],
            ));

    if (id != null) {
      final task = await DatabaseHelper.instance.getTask(id);
      await showDialog(
          context: context,
          builder: (_) => AlertDialog(
                title: const Text('Resultado'),
                content: task == null
                    ? const Text('Tarefa não encontrada')
                    : Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('ID: ${task.id}'),
                        Text('Título: ${task.title}'),
                        if (task.description != null) Text('Descrição: ${task.description}'),
                        Text('Concluída: ${task.isDone ? 'Sim' : 'Não'}'),
                      ]),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
                ],
              ));
    }
  }
}
