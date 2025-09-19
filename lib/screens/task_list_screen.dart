import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'package:intl/intl.dart';

class TaskListScreen extends StatelessWidget {
  const TaskListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final dateFormat = DateFormat("dd MMM yyyy, hh:mm a");

    DateTime? parseDate(dynamic date) {
      if (date == null) return null;
      if (date is Timestamp) return date.toDate();
      if (date is String) return DateTime.tryParse(date);
      return null;
    }

    // Decide the query based on role
    Stream<QuerySnapshot> taskStream;
    if (auth.role == 'admin') {
      taskStream = FirebaseFirestore.instance
          .collection('tasks')
          .where('assignedBy', isEqualTo: auth.user!.uid)
          .orderBy('createdAt', descending: true)
          .snapshots();
    } else {
      taskStream = FirebaseFirestore.instance
          .collection('tasks')
          .where('assignedTo', isEqualTo: auth.user!.uid)
          .orderBy('createdAt', descending: true)
          .snapshots();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(auth.role == 'admin' ? "Assigned Tasks" : "My Tasks"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => auth.logout(context),
          )
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: taskStream,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text("Error: ${snap.error}"));
          }
          if (!snap.hasData || snap.data!.docs.isEmpty) {
            return const Center(child: Text("No tasks found"));
          }

          final docs = snap.data!.docs;

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final d = docs[i].data() as Map<String, dynamic>;
              final startDate = parseDate(d['startDate']);
              final endDate = parseDate(d['endDate']);

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  title: Text(d['title'] ?? ''),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(d['description'] ?? ''),
                      if (startDate != null)
                        Text("Start: ${dateFormat.format(startDate)}"),
                      if (endDate != null)
                        Text("End:   ${dateFormat.format(endDate)}"),
                      if (auth.role == 'admin')
                        Text(
                          "Assigned To: ${d['assignedTo'] ?? 'Unknown'}",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
