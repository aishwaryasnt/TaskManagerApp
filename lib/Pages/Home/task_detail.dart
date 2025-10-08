
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:task_manager_app/util/constants.dart';
import 'package:task_manager_app/util/string_constants.dart';
import 'create_task.dart';

class TaskDetailPage extends StatefulWidget {
  final Map<String, dynamic> taskData;
  final String taskId;

  const TaskDetailPage({Key? key, required this.taskData, required this.taskId}) : super(key: key);

  @override
  State<TaskDetailPage> createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends State<TaskDetailPage> {
  late List<Map<String, dynamic>> subtasks;

  @override
  void initState() {
    super.initState();
    _loadLatestTaskData();
    subtasks = (widget.taskData['subtasks'] as List<dynamic>? ?? []).map<Map<String, dynamic>>((item) {
      if (item is Map<String, dynamic>) {
        return {
          'title': item['title'] ?? 'Untitled',
          'isDone': item['isDone'] ?? false,
        };
      } else {
        return {'title': item.toString(), 'isDone': false};
      }
    }).toList();
  }

  Future<void> _loadLatestTaskData() async {
    final doc = await FirebaseFirestore.instance.collection('tasks').doc(widget.taskId).get();
    final data = doc.data();
    if (data != null) {
      setState(() {
        subtasks = (data['subtasks'] as List<dynamic>? ?? []).map<Map<String, dynamic>>((item) {
          if (item is Map<String, dynamic>) {
            return {
              'title': item['title'] ?? 'Untitled',
              'isDone': item['isDone'] ?? false,
            };
          } else {
            return {'title': item.toString(), 'isDone': false};
          }
        }).toList();
      });
    }
  }

  void _toggleSubtaskDone(int index) async {
    setState(() {

      subtasks[index]['isDone'] = !(subtasks[index]['isDone'] ?? false);
    });

    await FirebaseFirestore.instance
        .collection('tasks')
        .doc(widget.taskId)
        .update({'subtasks': subtasks});
  }


  void _deleteSubtask(int index) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('delete_task'.tr),
        content:  Text('subtask_delete_conf'.tr),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(), // Cancel
            child: Text('cancel'.tr),
          ),
          TextButton(
            onPressed: () async {
              // Remove subtask from list
              setState(() {
                subtasks.removeAt(index);
              });

              // Update Firestore
              await FirebaseFirestore.instance
                  .collection('tasks')
                  .doc(widget.taskId)
                  .update({'subtasks': subtasks});

              Navigator.of(ctx).pop(); // Close dialog

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('subtaskdeleted'.tr)),
              );
            },
            child: Text(
              'delete'.tr,
              style: TextStyle(color: AppColors.red),
            ),
          ),
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
        final theme = Theme.of(context);
    final title = widget.taskData['title'] ?? 'notitle_text'.tr;
    final description = widget.taskData['description'] ?? 'nodescription_text'.tr;
    final dueDate = (widget.taskData['dueDate'] as Timestamp).toDate();
    final reminder = (widget.taskData['reminder'] as Timestamp?)?.toDate();
    final status = widget.taskData['status'] ?? 'today';
    final priority = widget.taskData['priority'] ?? 'low'.tr;
    final titleStyle = theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold);

    final dateFormat = DateFormat('MMM dd, yyyy');
    // final titleStyle = const TextStyle(fontSize: 20, fontWeight: FontWeight.bold);

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      // backgroundColor: const Color(0xFFF5F9FF),
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.drawerGradientStart,
                AppColors.drawerGradientMiddle,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: Text('task_details'.tr),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          // PopupMenuButton<String>(
          //   onSelected: (value) async {
          //     if (value == 'edit') {
          //       Navigator.push(
          //         context,
          //         MaterialPageRoute(
          //           builder: (_) => CreateTask(
          //             taskId: widget.taskId,
          //             existingTask: widget.taskData,
          //           ),
          //         ),
          //       );
          //     }
          //     else if (value == 'delete') {
          //       showDialog(
          //         context: context,
          //         builder: (ctx) => AlertDialog(
          //           title: Text('delete_task'.tr),
          //           content: Text('task_delete_conf'.tr),
          //           actions: [
          //             TextButton(
          //               onPressed: () => Navigator.of(ctx).pop(), // Cancel
          //               child: Text('cancel'.tr),
          //             ),
          //             TextButton(
          //               onPressed: () async {
          //                 await FirebaseFirestore.instance.collection('tasks').doc(widget.taskId).delete();
          //
          //                 Navigator.of(ctx).pop();
          //
          //                 ScaffoldMessenger.of(context).showSnackBar(
          //                   SnackBar(content: Text('taskdeleted'.tr)),
          //                 );
          //               },
          //               child: Text(
          //                 'delete'.tr,
          //                 style: TextStyle(color: AppColors.red),
          //               ),
          //             ),
          //           ],
          //         ),
          //       );
          //     }
          //
          //
          //     else if (value == 'complete') {
          //       final isAllSubtasksDone = subtasks.every((subtask) => subtask['isDone'] == true);
          //
          //       if (!isAllSubtasksDone) {
          //         ScaffoldMessenger.of(context).showSnackBar(
          //           SnackBar(
          //             content: Text('Please complete all subtasks before marking the task as complete.'),
          //             backgroundColor: Colors.red,
          //             behavior: SnackBarBehavior.floating,
          //             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          //             margin: const EdgeInsets.all(16),
          //           ),
          //         );
          //         return;
          //       }
          //
          //       await FirebaseFirestore.instance
          //           .collection('tasks')
          //           .doc(widget.taskId)
          //           .update({'status': 'completed'});
          //
          //       await showDialog(
          //         context: context,
          //         barrierDismissible: false,
          //         builder: (context) {
          //           Future.delayed(const Duration(seconds: 2), () {
          //             if (Navigator.of(context).canPop()) Navigator.of(context).pop();
          //           });
          //
          //           return Dialog(
          //             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          //             backgroundColor: AppColors.transparent,
          //             elevation: 8,
          //             child: Container(
          //               padding: const EdgeInsets.all(24),
          //               decoration: BoxDecoration(
          //                 color: Colors.white.withOpacity(0.95),
          //                 borderRadius: BorderRadius.circular(24),
          //               ),
          //               child: Column(
          //                 mainAxisSize: MainAxisSize.min,
          //                 children: [
          //                   Lottie.network(
          //                     'https://assets10.lottiefiles.com/packages/lf20_jbrw3hcz.json',
          //                     height: AppDimens.imageHeight3,
          //                     repeat: false,
          //                   ),
          //                   const SizedBox(height: AppDimens.pagePadding2),
          //                   Text(
          //                     'taskcompleted'.tr,
          //                     textAlign: TextAlign.center,
          //                     style: TextStyle(
          //                       fontSize: AppDimens.fontBody1,
          //                       fontWeight: AppDimens.boldWeight,
          //                       color: AppColors.green,
          //                     ),
          //                   ),
          //                 ],
          //               ),
          //             ),
          //           );
          //         },
          //       );
          //     }
          //
          //   },
          //   itemBuilder: (context) =>  [
          //     PopupMenuItem(value: 'edit', child: Text('edit'.tr)),
          //     PopupMenuItem(value: 'delete', child: Text('delete'.tr)),
          //     PopupMenuItem(value: 'complete', child: Text('mark_as_complete'.tr)),
          //   ],
          // )


          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'edit') {
                // ✅ Wait for the edit screen to finish, THEN reload
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CreateTask(
                      taskId: widget.taskId,
                      existingTask: widget.taskData,
                    ),
                  ),
                );
                await _loadLatestTaskData();
              }

              else if (value == 'delete') {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text('delete_task'.tr),
                    content: Text('task_delete_conf'.tr),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: Text('cancel'.tr),
                      ),
                      TextButton(
                        onPressed: () async {
                          await FirebaseFirestore.instance
                              .collection('tasks')
                              .doc(widget.taskId)
                              .delete();

                          // ✅ Local UI update
                          if (mounted) Navigator.of(context).pop(); // close TaskDetailPage
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('taskdeleted'.tr)),
                          );
                        },
                        child: Text('delete'.tr, style: TextStyle(color: AppColors.red)),
                      ),
                    ],
                  ),
                );
              }

              else if (value == 'complete') {
                final isAllSubtasksDone = subtasks.every((subtask) => subtask['isDone'] == true);

                if (!isAllSubtasksDone) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Please complete all subtasks before marking the task as complete.'),
                      backgroundColor: Colors.red,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      margin: const EdgeInsets.all(16),
                    ),
                  );
                  return;
                }

                await FirebaseFirestore.instance
                    .collection('tasks')
                    .doc(widget.taskId)
                    .update({'status': 'completed'});

                // ✅ Local UI update
                if (mounted) Navigator.of(context).pop(); // close TaskDetailPage
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('mark_as_complete'.tr)),
                );
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: 'edit', child: Text('edit'.tr)),
              PopupMenuItem(value: 'delete', child: Text('delete'.tr)),
              PopupMenuItem(value: 'complete', child: Text('mark_as_complete'.tr)),
            ],
          )


        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Hero(
          tag: widget.taskData['title'],
          child: Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 8,
            // color: Colors.white,
            color: theme.cardColor,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [Icon(Icons.title, color: theme.colorScheme.primary),
                      const SizedBox(width: AppDimens.pagePadding5),
                      Expanded(child: Text(title, style: titleStyle))]),
                    const SizedBox(height: AppDimens.fieldSpacing),
                    Row(children: [Icon(Icons.description, color :theme.colorScheme.secondary),
                      const SizedBox(width: AppDimens.pagePadding5),
                      Expanded(child: Text(description,style: theme.textTheme.bodyMedium))]),
                    const SizedBox(height: AppDimens.fieldSpacing),
                    Row(children: [Icon(Icons.event, color: AppColors.green),
                      const SizedBox(width: AppDimens.pagePadding5),
                      Text("Due: ${dateFormat.format(dueDate)}", style: theme.textTheme.bodyMedium)]),
                    if (reminder != null) ...[
                      const SizedBox(height: AppDimens.fieldSpacing),
                      Row(children: [Icon(Icons.alarm, color: AppColors.redAccent),
                        const SizedBox(width: AppDimens.pagePadding5), Text("Reminder: ${dateFormat.format(reminder)}",style: theme.textTheme.bodyMedium)]),
                    ],
                    const SizedBox(height: AppDimens.fieldSpacing),
                    Row(children: [
                       Icon(Icons.flag, color: theme.colorScheme.tertiary),
                      const SizedBox(width: AppDimens.pagePadding5),
                      Text("Status: ${status.toString().toUpperCase()}",
                          style: TextStyle(
                            color: status == 'completed'
                                ? AppColors.green
                                : status == 'pending'
                                ? AppColors.orange
                                : theme.colorScheme.error,
                            fontWeight: AppDimens.boldWeight,
                          )),
                    ]),
                    const SizedBox(height: AppDimens.fieldSpacing),
                    Row(children: [
                      const Icon(Icons.priority_high, color: AppColors.teal),
                      const SizedBox(width: AppDimens.pagePadding5),
                      Text("Priority: ${priority.toString().toUpperCase()}",
                          style: TextStyle(color: theme.colorScheme.primary, fontWeight: AppDimens.boldWeight)),
                    ]),
                    const SizedBox(height: AppDimens.pagePadding6),

                    if (subtasks.isNotEmpty) ...[
                      const Divider(height: AppDimens.pagePadding),
                      Row(
                        children: [
                          Icon(Icons.list_alt,  color: theme.colorScheme.secondary),
                          SizedBox(width: AppDimens.pagePadding5),
                          Text('subtasks'.tr,
                          style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: AppDimens.boldWeight,
                              color: theme.colorScheme.secondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppDimens.pagePadding2),
                      ...List.generate(subtasks.length, (index) {
                        final subtask = subtasks[index];
                        final isDone = subtask['isDone'] ?? false;

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              GestureDetector(
                                // onTap: () => _toggleSubtaskDone(index),
                                onTap: () async {
                                  setState(() {
                                    subtasks[index]['isDone'] = !subtasks[index]['isDone'];
                                  });

                                  await FirebaseFirestore.instance
                                      .collection('tasks')
                                      .doc(widget.taskId)
                                      .update({'subtasks': subtasks});
                                },
                                child: Icon(
                                  isDone ? Icons.check_circle : Icons.radio_button_unchecked,
                                  color: isDone ? AppColors.green : theme.disabledColor,
                                ),
                              ),
                              const SizedBox(width: AppDimens.pagePadding1),
                              Expanded(
                                child: Text(
                                  subtask['title'],
                                  style: TextStyle(
                                    color: theme.textTheme.bodyMedium?.color,
                                    decoration: isDone ? TextDecoration.lineThrough : TextDecoration.none,
                                  ),
                                ),
                              ),
                              if (isDone)
                                 Text('completed'.tr,
                                    style: TextStyle(color: AppColors.green, fontWeight: AppDimens.boldWeight)),
                              if (!isDone)
                              IconButton(
                                icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
                                onPressed: () => _deleteSubtask(index),
                              ),
                            ],
                          ),
                        );
                      }),
                    ]
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}


