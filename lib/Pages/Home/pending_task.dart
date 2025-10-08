import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:task_manager_app/Pages/Home/create_task.dart';
import 'package:task_manager_app/Pages/Home/task_detail.dart';
import 'package:task_manager_app/util/constants.dart';
import 'package:task_manager_app/util/string_constants.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class PendingTask extends StatefulWidget {
  const PendingTask({super.key});

  @override
  State<PendingTask> createState() => _PendingTaskState();
}

class _PendingTaskState extends State<PendingTask> with SingleTickerProviderStateMixin{
  late DateTime today;
  String searchQuery = '';
  String selectedPriority = 'all'.tr;
  User? user;
  String selectedTag = 'all'.tr;
  DateTime? selectedDate;
  String selectedFilter = 'none'.tr;
  late stt.SpeechToText _speech;
  bool _isListening = false;

  late AnimationController _animationController;
  late Animation<double> _glowAnimation;

  final List<String> priorities = ['all'.tr, 'low'.tr, 'medium'.tr, 'high'.tr];
  final List<String> tags = ['all'.tr, 'work'.tr, 'home'.tr, 'education'.tr];

  @override
  void initState() {
    super.initState();
    today = DateTime.now();
    user = FirebaseAuth.instance.currentUser;
    _speech = stt.SpeechToText();
    // fetchTasks();
    loadTasks();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);

    _glowAnimation = Tween<double>(begin: 0, end: 15).animate(_animationController);

    if (!_isListening) {
      _animationController.stop();
    }

  }

  List<DateTime> getPrevious10Days() {
    final today = DateTime.now();
    return List.generate(
      10,
      (index) => DateTime(today.year, today.month, today.day - 1 - (6 - index)),
    );
  }

  bool isToday(DateTime date) {
    return date.year == today.year &&
        date.month == today.month &&
        date.day == today.day;
  }

  // void _startListening() async {
  //   bool available = await _speech.initialize(
  //     onStatus: (val) => print('Status: $val'),
  //     onError: (val) => print('Error: $val'),
  //   );
  //   if (available) {
  //     setState(() => _isListening = true);
  //     _speech.listen(
  //       onResult: (val) {
  //         setState(() {
  //           searchQuery = val.recognizedWords;
  //         });
  //       },
  //     );
  //   }
  // }
  //
  // void _stopListening() {
  //   _speech.stop();
  //   setState(() => _isListening = false);
  // }

  void _startListening() async {
    bool available = await _speech.initialize(
      onStatus: (val) => print('Status: $val'),
      onError: (val) => print('Error: $val'),
    );
    if (available) {
      setState(() {
        _isListening = true;
        _animationController.repeat(reverse: true);
      });
      _speech.listen(
        onResult: (val) {
          setState(() {
            searchQuery = val.recognizedWords;
          });
          loadTasks();
        },
      );
    }
  }

  void _stopListening() {
    _speech.stop();
    setState(() {
      _isListening = false;
      _animationController.stop();
    });
  }

  List<QueryDocumentSnapshot> tasks = [];
  bool isLoading = true;
  List<QueryDocumentSnapshot> taskList = [];

  Future<void> loadTasks() async {
    setState(() {
      isLoading = false;
    });

    final results = await fetchTasks();

    setState(() {
      tasks = results;
      isLoading = false;
    });
  }

  Future<List<QueryDocumentSnapshot>> fetchTasks() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('tasks')
          .where('userId', isEqualTo: user?.uid)
          .get();

      final allDocs = snapshot.docs;

      final filteredTasks = allDocs.where((doc) {
        final data = doc.data() as Map<String, dynamic>;
        final status = data['status'];
        final title = (data['title'] ?? '').toString().toLowerCase();
        final dueDate = (data['dueDate'] as Timestamp?)?.toDate();
        final priority = data['priority']?.toString() ?? 'low'.tr;
        final tag = data['tag']?.toString() ?? 'Work';

        final matchesSearch =
            searchQuery.isEmpty || title.contains(searchQuery.toLowerCase());
        final matchesPriority = selectedPriority == 'all'.tr ||
            selectedPriority == '' ||
            selectedPriority == priority;
        final matchesTag = selectedTag == 'all'.tr || selectedTag == tag;
        final matchesDate = selectedDate == null ||
            (dueDate?.year == selectedDate!.year &&
                dueDate?.month == selectedDate!.month &&
                dueDate?.day == selectedDate!.day);

        return dueDate != null &&
            dueDate.isBefore(DateTime(today.year, today.month, today.day)) &&
            matchesSearch &&
            matchesPriority &&
            matchesTag &&
            matchesDate &&
            (status == null || status != 'completed');
      }).toList();

      filteredTasks.sort((a, b) {
        final aDate = (a['dueDate'] as Timestamp).toDate();
        final bDate = (b['dueDate'] as Timestamp).toDate();
        return bDate.compareTo(aDate);
      });

      return filteredTasks;
    } catch (e) {
      print("Error fetching tasks: $e");
      return [];
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = theme.colorScheme.onSurface;
    final cardColor = theme.cardColor;
    final surfaceColor = theme.colorScheme.surface;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: isDark ? Colors.grey[800] : AppColors.white,
        // elevation: 4,
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(
              left: AppDimens.pagePadding2, right: AppDimens.pagePadding1),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: AppDimens.containerHeight,
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppDimens.pagePadding2),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.grey[800] : Colors.grey[200],
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.search, color: theme.iconTheme.color),
                          const SizedBox(width: AppDimens.pagePadding1),
                          Expanded(
                            child: TextField(
                              // onChanged: (value) =>
                              //     setState(() => searchQuery = value),
                              onChanged: (value) {
                                setState(() {
                                  searchQuery = value;
                                });
                                loadTasks();
                              },
                              style: TextStyle(color: textColor),
                              decoration: InputDecoration(
                                hintText: 'search_tasks'.tr,
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                          // IconButton(
                          //   icon: Icon(_isListening ? Icons.mic : Icons.mic_none),
                          //   onPressed: () {
                          //     if (_isListening) {
                          //       _stopListening();
                          //     } else {
                          //       _startListening();
                          //     }
                          //   },
                          // )
                          AnimatedBuilder(
                            animation: _glowAnimation,
                            builder: (context, child) {
                              return Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  boxShadow: _isListening
                                      ? [
                                    BoxShadow(
                                      color: Colors.redAccent.withOpacity(0.6),
                                      blurRadius: _glowAnimation.value,
                                      spreadRadius: _glowAnimation.value / 2,
                                    )
                                  ]
                                      : [],
                                ),
                                child: IconButton(
                                  icon: Icon(_isListening ? Icons.mic : Icons.mic_none),
                                  color: _isListening ? Colors.redAccent : Colors.grey[700],
                                  onPressed: () {
                                    if (_isListening) {
                                      _stopListening();
                                    } else {
                                      _startListening();
                                    }
                                  },
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    if (_isListening)
                      Padding(
                        padding: const EdgeInsets.only(left: 8, top: 4),
                        child: Text(
                          'Listening...',
                          style: TextStyle(
                            color: Colors.redAccent,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppDimens.pagePadding1),
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.fieldSpacing,
                    vertical: AppDimens.pagePadding1),
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12.0,
                  runSpacing: 8.0,
                  children: [
                    DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedFilter,
                        icon: Icon(Icons.filter_list, color: textColor),
                        style: TextStyle(
                            fontSize: AppDimens.fontBody2, color: textColor),
                        onChanged: (String? value) {
                          setState(() {
                            selectedFilter = value!;
                            selectedPriority = 'all'.tr;
                            selectedTag = 'all'.tr;
                            selectedDate = null;
                          });
                          if (selectedFilter == 'none'.tr) {
                            loadTasks();
                          }
                        },
                        items: ['none'.tr, 'priority'.tr, 'tag'.tr, 'date'.tr]
                            .map((value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(
                              value,
                              textAlign: TextAlign.center,
                              style: TextStyle(color: textColor),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    if (selectedFilter == 'Priority')
                      DropdownButton<String>(
                        value: selectedPriority,
                        style: TextStyle(
                            fontSize: AppDimens.fontBody2, color: textColor),
                        // onChanged: (value) =>
                        //     setState(() => selectedPriority = value!),
                        onChanged: (String? value) {
                          setState(() {
                            selectedPriority = value!;
                          });
                          loadTasks();
                        },

                        items: priorities
                            .map((p) =>
                                DropdownMenuItem(value: p, child: Text(p)))
                            .toList(),
                      ),
                    if (selectedFilter == 'Tag')
                      DropdownButton<String>(
                        value: selectedTag,
                        style: TextStyle(
                            fontSize: AppDimens.fontBody2, color: textColor),
                        // onChanged: (value) =>
                        //     setState(() => selectedTag = value!),
                        onChanged: (String? value) {
                          setState(() {
                            selectedTag = value!;
                          });
                          loadTasks();
                        },

                        items: tags
                            .map((t) =>
                                DropdownMenuItem(value: t, child: Text(t)))
                            .toList(),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          if (selectedFilter == 'Date')
            SizedBox(
              height: AppDimens.containerHeight2,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.pagePadding1),
                children: getPrevious10Days().map((date) {
                  final isSelected = selectedDate != null &&
                      selectedDate!.year == date.year &&
                      selectedDate!.month == date.month &&
                      selectedDate!.day == date.day;
                  return GestureDetector(
                    // onTap: () => setState(() => selectedDate = date),
                    onTap: () {
                      setState(() => selectedDate = date);
                      loadTasks();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppDimens.pagePadding2,
                          vertical: AppDimens.pagePadding1),
                      margin: const EdgeInsets.symmetric(
                          horizontal: AppDimens.pagePadding3),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.indigo : Colors.grey[200],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          DateFormat('MMM d').format(date),
                          style: TextStyle(
                            color:
                                isSelected ? AppColors.white : AppColors.black,
                            fontWeight: AppDimens.boldWeight,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          Expanded(
            child: isLoading
                ? Center(
                    child: Lottie.network(
                      'https://assets4.lottiefiles.com/packages/lf20_usmfx6bp.json',
                      height: AppDimens.imageHeight3,
                    ),
                  )
                : tasks.isEmpty
                    ? Center(
                        child: Lottie.asset(
                          'assets/animations/no_data_animation.json',
                          width: 200,
                          height: 200,
                        ),
                      )
                    : AnimationLimiter(
                        child: ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: tasks.length,
                          itemBuilder: (context, index) {
                            final task = tasks[index];
                            final taskId = task.id;
                            final taskData =
                                task.data() as Map<String, dynamic>;
                            final title =
                                taskData['title'] ?? 'notitle_text'.tr;
                            final description = taskData['description'] ?? '';
                            final dueDate =
                                (taskData['dueDate'] as Timestamp).toDate();
                            final reminder =
                                (taskData['reminder'] as Timestamp?)?.toDate();
                            final status = taskData.containsKey('status')
                                ? taskData['status']
                                : 'pending'.tr;
                            final priority = taskData['priority'] ?? 'low'.tr;
                            final tag = taskData['tag'] ?? 'Work';

                            return AnimationConfiguration.staggeredList(
                              position: index,
                              duration: const Duration(milliseconds: 375),
                              child: SlideAnimation(
                                verticalOffset: 50.0,
                                child: FadeInAnimation(
                                  child: GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => TaskDetailPage(
                                            taskData: taskData,
                                            taskId: taskId,
                                          ),
                                        ),
                                      );
                                    },
                                    child: Hero(
                                      tag: taskData['title'],
                                      child: Slidable(
                                        key: ValueKey(taskId),
                                        endActionPane: ActionPane(
                                          motion: const ScrollMotion(),
                                          extentRatio: 0.9,
                                          children: [
                                            // Edit
                                            SlidableAction(
                                              onPressed: (_) {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (_) => CreateTask(
                                                      taskId: taskId,
                                                      existingTask: taskData,
                                                    ),
                                                  ),
                                                );
                                              },
                                              backgroundColor: Colors.lightBlue,
                                              foregroundColor: Colors.white,
                                              icon: Icons.edit,
                                              label: 'edit'.tr,
                                            ),
                                            // Delete
                                            SlidableAction(
                                              onPressed: (_) {
                                                showDialog(
                                                  context: context,
                                                  builder: (ctx) => AlertDialog(
                                                    title: Text('delete_task'.tr),
                                                    content: Text('task_delete_conf'.tr),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () =>
                                                            Navigator.of(ctx).pop(),
                                                        child: Text('cancel'.tr),
                                                      ),
                                                      TextButton(
                                                        onPressed: () async {
                                                          await FirebaseFirestore.instance
                                                              .collection('tasks')
                                                              .doc(taskId)
                                                              .delete();
                                                          setState(() {
                                                            tasks.removeWhere((t) => t.id == taskId);
                                                          });

                                                          Navigator.of(ctx).pop();

                                                          ScaffoldMessenger.of(context).showSnackBar(
                                                            SnackBar(content: Text('taskdeleted'.tr)),
                                                          );

                                                          // Optional: re-sync from server (keeps UI and DB in lockstep)
                                                          await loadTasks();
                                                        },
                                                        child: Text(
                                                          'delete'.tr,
                                                          style: TextStyle(color: AppColors.red),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                              },
                                              backgroundColor: Colors.amber,
                                              foregroundColor: Colors.black,
                                              icon: Icons.delete,
                                              label: 'delete'.tr,
                                            ),
                                            // Complete
                                            SlidableAction(
                                              onPressed: (_) async {
                                                final docSnapshot = await FirebaseFirestore.instance
                                                    .collection('tasks')
                                                    .doc(taskId)
                                                    .get();

                                                final taskData = docSnapshot.data();
                                                if (taskData == null) {
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    SnackBar(
                                                      content: Text('Task not found.'),
                                                      backgroundColor: Colors.red,
                                                    ),
                                                  );
                                                  return;
                                                }

                                                final subtasks =
                                                taskData['subtasks'] as List<dynamic>?;
                                                final hasIncompleteSubtasks = subtasks != null &&
                                                    subtasks.any((subtask) {
                                                      if (subtask is Map &&
                                                          subtask.containsKey('isDone')) {
                                                        return subtask['isDone'] != true;
                                                      }
                                                      return true;
                                                    });

                                                if (hasIncompleteSubtasks) {
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                          'Please complete all subtasks before marking the task as complete.'),
                                                      backgroundColor: Colors.red,
                                                      behavior: SnackBarBehavior.floating,
                                                      shape: RoundedRectangleBorder(
                                                          borderRadius: BorderRadius.circular(10)),
                                                      margin: const EdgeInsets.all(16),
                                                    ),
                                                  );
                                                  return;
                                                }

                                                await FirebaseFirestore.instance
                                                    .collection('tasks')
                                                    .doc(taskId)
                                                    .update({'status': 'completed'});

                                                setState(() {
                                                  tasks.removeWhere((t) => t.id == taskId);
                                                });

                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  SnackBar(content: Text('mark_as_complete'.tr)),
                                                );

                                                // Optional: re-sync
                                                await loadTasks();
                                              },
                                              backgroundColor: Colors.blueGrey,
                                              foregroundColor: Colors.white,
                                              icon: Icons.check_circle,
                                              label: 'mark_as_complete'.tr,
                                            ),
                                            // Close
                                            SlidableAction(
                                              onPressed: (_) {
                                                Slidable.of(context)?.close();
                                              },
                                              backgroundColor: Colors.white,
                                              foregroundColor: Colors.black,
                                              icon: Icons.close,
                                              label: 'close'.tr,
                                            ),
                                          ],
                                        ),
                                        child: Card(
                                          margin:
                                              const EdgeInsets.only(bottom: 12),
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12)),
                                          elevation: 4,
                                          color: isDark
                                              ? cardColor
                                              : Colors.orange.shade50,
                                          child: ListTile(
                                            contentPadding:
                                                const EdgeInsets.all(16),
                                            title: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.spaceBetween,
                                              children: [
                                                Expanded(
                                                  child: Text(title,
                                                      style: const TextStyle(
                                                          fontWeight: AppDimens
                                                              .boldWeight)),
                                                ),
                                                PopupMenuButton<String>(
                                                  onSelected: (value) async {
                                                    if (value == 'edit') {
                                                      // ✅ Wait for the edit screen to finish, THEN reload.
                                                      await Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder: (_) => CreateTask(
                                                            taskId: taskId,
                                                            existingTask: taskData,
                                                          ),
                                                        ),
                                                      );
                                                      await loadTasks();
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
                                                                    .doc(taskId)
                                                                    .delete();

                                                                // ✅ Instant UI update (remove from local list)
                                                                setState(() {
                                                                  tasks.removeWhere((t) => t.id == taskId);
                                                                });

                                                                Navigator.of(ctx).pop();

                                                                ScaffoldMessenger.of(context).showSnackBar(
                                                                  SnackBar(content: Text('taskdeleted'.tr)),
                                                                );

                                                                // Optional: re-sync from server (keeps UI and DB in lockstep)
                                                                await loadTasks();
                                                              },
                                                              child: Text('delete'.tr, style: TextStyle(color: AppColors.red)),
                                                            ),
                                                          ],
                                                        ),
                                                      );
                                                    }

                                                    else if (value == 'complete') {
                                                      final docSnapshot = await FirebaseFirestore.instance
                                                          .collection('tasks')
                                                          .doc(taskId)
                                                          .get();

                                                      final td = docSnapshot.data();
                                                      if (td == null) {
                                                        ScaffoldMessenger.of(context).showSnackBar(
                                                          const SnackBar(content: Text('Task not found.'), backgroundColor: Colors.red),
                                                        );
                                                        await loadTasks();
                                                        return;
                                                      }

                                                      final subtasks = td['subtasks'] as List<dynamic>?;
                                                      final hasIncompleteSubtasks = subtasks != null && subtasks.any((s) {
                                                        if (s is Map && s.containsKey('isDone')) return s['isDone'] != true;
                                                        return true;
                                                      });

                                                      if (hasIncompleteSubtasks) {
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
                                                          .doc(taskId)
                                                          .update({'status': 'completed'});

                                                      // ✅ Instant UI update (remove from local list since your fetch hides completed)
                                                      setState(() {
                                                        tasks.removeWhere((t) => t.id == taskId);
                                                      });

                                                      ScaffoldMessenger.of(context).showSnackBar(
                                                        SnackBar(content: Text('mark_as_complete'.tr)),
                                                      );

                                                      // Optional: re-sync
                                                      await loadTasks();
                                                    }
                                                  },

                                                  itemBuilder: (context) => [
                                                    PopupMenuItem(
                                                        value: 'edit',
                                                        child: Text(
                                                          // AppStrings.edit
                                                            'edit'.tr)),
                                                    PopupMenuItem(
                                                        value: 'delete',
                                                        child: Text(
                                                          // AppStrings.delete
                                                            'delete'.tr)),
                                                    PopupMenuItem(
                                                        value: 'complete',
                                                        child: Text(
                                                          // AppStrings.markAsComplete
                                                            'mark_as_complete'
                                                                .tr)),
                                                  ],
                                                ),
                                              ],
                                            ),
                                            subtitle: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Text(description),
                                                    const SizedBox(
                                                        width: AppDimens
                                                            .pagePadding2),
                                                    Icon(Icons.circle,
                                                        size: AppDimens.iconSmall,
                                                        color: AppColors.blue),
                                                    const SizedBox(
                                                        width: AppDimens
                                                            .pagePadding3),
                                                    Text("Tag: $tag")
                                                  ],
                                                ),
                                                const SizedBox(
                                                    height:
                                                        AppDimens.pagePadding4),
                                                Row(
                                                  children: [
                                                    const Icon(
                                                        Icons.calendar_today,
                                                        size:
                                                            AppDimens.iconSmall1,
                                                        color: AppColors.orange),
                                                    const SizedBox(
                                                        width: AppDimens
                                                            .pagePadding3),
                                                    Text(
                                                        "Due: ${dueDate.toLocal().toString().split(' ')[0]}"),
                                                    const SizedBox(
                                                        width: AppDimens
                                                            .pagePadding2),
                                                    Icon(Icons.circle,
                                                        size: AppDimens.iconSmall,
                                                        color: AppColors.orange),
                                                    const SizedBox(
                                                        width: AppDimens
                                                            .pagePadding3),
                                                    Text("Priority: $priority"),
                                                    const SizedBox(
                                                        width: AppDimens
                                                            .pagePadding2),
                                                    if (status == 'completed'.tr)
                                                      const Icon(
                                                          Icons.check_circle,
                                                          size: AppDimens
                                                              .iconSmall1,
                                                          color: AppColors.green),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          )
        ],
      ),
    );
  }
}
