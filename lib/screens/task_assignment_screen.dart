import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'package:intl/intl.dart'; // ✅ for date formatting

class TaskAssignmentScreen extends StatefulWidget {
  final String employeeId;
  final String employeeName;
  const TaskAssignmentScreen({super.key, required this.employeeId, required this.employeeName});

  @override
  State<TaskAssignmentScreen> createState() => _TaskAssignmentScreenState();
}

class _TaskAssignmentScreenState extends State<TaskAssignmentScreen> {
  final titleCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  DateTime? startDate;
  DateTime? endDate;

  final dateFormat = DateFormat('dd MMM yyyy');

  // Function to pick a date
  Future<void> pickDate({required bool isStart}) async {
    final now = DateTime.now();
    final initialDate = isStart ? (startDate ?? now) : (endDate ?? now);
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          startDate = picked;
        } else {
          endDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Scaffold(
      appBar: AppBar(title: Text("Assign Task to ${widget.employeeName}")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 70,),
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: "Task Title"),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(labelText: "Description"),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => pickDate(isStart: true),
                    child: Text(startDate == null
                        ? "Pick Start Date"
                        : "Start: ${dateFormat.format(startDate!)}"),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => pickDate(isStart: false),
                    child: Text(endDate == null
                        ? "Pick End Date"
                        : "End: ${dateFormat.format(endDate!)}"),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                onPressed: () async {
                  if (titleCtrl.text.trim().isEmpty || startDate == null || endDate == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Please fill all fields and pick dates")),
                    );
                    return;
                  }

                  await FirebaseFirestore.instance.collection('tasks').add({
                    'title': titleCtrl.text.trim(),
                    'description': descCtrl.text.trim(),
                    'assignedTo': widget.employeeId,
                    'assignedToName': widget.employeeName,
                    'assignedBy': auth.user!.uid,
                    'startDate': Timestamp.fromDate(startDate!), // store as Timestamp
                    'endDate': Timestamp.fromDate(endDate!),
                    'createdAt': FieldValue.serverTimestamp(),
                  });

                  Navigator.pop(context);
                },
                child: const Text("Assign Task",style: TextStyle(
                  color: Colors.white
                ),),
              ),
            )
          ],
        ),
      ),
    );
  }
}
