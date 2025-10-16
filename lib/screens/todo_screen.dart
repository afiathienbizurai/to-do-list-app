import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';

class TodoScreen extends StatelessWidget {
  TodoScreen({super.key});

  final TextEditingController _taskController = TextEditingController();

  void _addTask(BuildContext context) {
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    final title = _taskController.text;

    if (title.length >= 3) {
      taskProvider.addTask(title);
      _taskController.clear();
      FocusScope.of(context).unfocus();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Judul tugas minimal harus 3 karakter.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Menggunakan watch di sini agar AppBar bisa rebuild saat filter berubah (opsional)
    final taskProvider = context.watch<TaskProvider>();

    return Scaffold(
      backgroundColor: Colors.grey[100], // Memberi sedikit warna background
      appBar: AppBar(
        title: const Text('To-Do List Modern'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 2,
        actions: [
          PopupMenuButton<FilterType>(
            onSelected: (filter) {
              // Menggunakan read di dalam callback karena hanya untuk memanggil fungsi
              context.read<TaskProvider>().setFilter(filter);
            },
            icon: const Icon(Icons.filter_list),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: FilterType.all,
                child: Text('Semua Tugas'),
              ),
              const PopupMenuItem(
                value: FilterType.active,
                child: Text('Sedang Dikerjakan'),
              ),
              const PopupMenuItem(
                value: FilterType.done,
                child: Text('Selesai'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // 1. Area Input di dalam Card
          Card(
            margin: const EdgeInsets.all(12.0),
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _taskController,
                      decoration: const InputDecoration(
                        hintText: 'Apa rencanamu hari ini?',
                        border: InputBorder.none, // Menghilangkan garis bawah
                      ),
                      onSubmitted: (_) => _addTask(context),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton(
                    icon: const Icon(Icons.add_circle, size: 30),
                    onPressed: () => _addTask(context),
                    color: Colors.deepPurple,
                    tooltip: 'Tambah Tugas',
                  ),
                ],
              ),
            ),
          ),

          // 2. Header untuk jumlah tugas aktif
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Daftar Tugas",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Colors.black87,
                  ),
                ),
                Chip(
                  label: Text(
                    'Aktif: ${taskProvider.activeTaskCount}',
                    style: const TextStyle(color: Colors.white),
                  ),
                  backgroundColor: Colors.orange,
                ),
              ],
            ),
          ),

          // 3. Daftar Tugas
          Expanded(
            child: Consumer<TaskProvider>(
              builder: (context, provider, child) {
                // 4. Tampilan saat tidak ada tugas
                if (provider.tasks.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          size: 80,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Tidak ada tugas.',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                        Text(
                          'Tambahkan tugas baru untuk memulai!',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }
                // 5. Tampilan ListView dengan Card
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  itemCount: provider.tasks.length,
                  itemBuilder: (context, index) {
                    final task = provider.tasks[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          vertical: 6.0, horizontal: 4.0),
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                        leading: Checkbox(
                          value: task.isDone,
                          onChanged: (_) {
                            provider.toggleTaskStatus(task);
                          },
                          activeColor: Colors.deepPurple,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4)),
                        ),
                        title: Text(
                          task.title,
                          style: TextStyle(
                            decoration: task.isDone
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                            color: task.isDone ? Colors.grey : Colors.black87,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: Colors.redAccent),
                          onPressed: () {
                            provider.deleteTask(task);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text('Tugas dihapus'),
                                action: SnackBarAction(
                                  label: 'BATAL',
                                  onPressed: () {
                                    provider.undoDelete();
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}