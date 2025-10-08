import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:lottie/lottie.dart';
import 'package:task_manager_app/Pages/Home/task_detail.dart';
import 'package:task_manager_app/util/constants.dart';
import 'package:task_manager_app/util/string_constants.dart';
import 'package:intl/intl.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class CompletedTask extends StatefulWidget {
  const CompletedTask({super.key});

  @override
  State<CompletedTask> createState() => _CompletedTaskState();
}

class _CompletedTaskState extends State<CompletedTask> with SingleTickerProviderStateMixin{
  List<Map<String, dynamic>> completedTasks = [];
  bool isLoading = true;
  late DateTime today;
  String searchQuery = '';
  String selectedPriority = 'all'.tr;
  String selectedTag = 'all'.tr;
  DateTime? selectedDate;
  String selectedFilter = 'none'.tr;
  late stt.SpeechToText _speech;
  bool _isListening = false;

  late AnimationController _animationController;
  late Animation<double> _glowAnimation;

  final List<String> priorities = [
    'all'.tr,
    'low'.tr,
    'medium'.tr,
    'high'.tr
  ];

  final List<String> tags = [
    'all'.tr,
    'work'.tr,
    'home'.tr,
    'education'.tr];

  @override
  void initState() {
    super.initState();
    today = DateTime.now();
    fetchCompletedTasks();
    _speech = stt.SpeechToText();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);

    _glowAnimation = Tween<double>(begin: 0, end: 15).animate(_animationController);

    if (!_isListening) {
      _animationController.stop();
    }
  }

  // Future<void> fetchCompletedTasks() async {
  //   final user = FirebaseAuth.instance.currentUser;
  //
  //   if (user == null) {
  //     setState(() {
  //       isLoading = false;
  //     });
  //     return;
  //   }
  //
  //   final querySnapshot = await FirebaseFirestore.instance
  //       .collection('tasks')
  //       .where('status', isEqualTo: 'completed')
  //       .where('userId', isEqualTo: user.uid)
  //       .get();
  //
  //   final tasks = querySnapshot.docs.map((doc) {
  //     final data = doc.data();
  //     data['id'] = doc.id;
  //     return data;
  //   }).toList();
  //
  //   tasks.sort((a, b) {
  //     final aDate = (a['dueDate'] as Timestamp?)?.toDate() ?? DateTime(2000);
  //     final bDate = (b['dueDate'] as Timestamp?)?.toDate() ?? DateTime(2000);
  //     return bDate.compareTo(aDate);
  //   });
  //
  //   setState(() {
  //     completedTasks = tasks;
  //     isLoading = false;
  //   });
  // }

  Future<void> fetchCompletedTasks() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      setState(() => isLoading = false);
      return;
    }

    final querySnapshot = await FirebaseFirestore.instance
        .collection('tasks')
        .where('status', isEqualTo: 'completed')
        .where('userId', isEqualTo: user.uid)
        .get();

    final tasks = querySnapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return data;
    }).where((task) {
      final dueDate = (task['dueDate'] as Timestamp?)?.toDate();
      final title = (task['title'] ?? '').toString().toLowerCase();
      final priority = task['priority'] ?? 'low'.tr;
      final tag = task['tag'] ?? 'Work';

      final matchesSearch =
          searchQuery.isEmpty || title.contains(searchQuery.toLowerCase());
      final matchesPriority =
          selectedPriority == 'all'.tr || selectedPriority == priority;
      final matchesTag = selectedTag == 'all'.tr || selectedTag == tag;
      final matchesDate = selectedDate == null ||
          (dueDate?.year == selectedDate?.year &&
              dueDate?.month == selectedDate?.month &&
              dueDate?.day == selectedDate?.day);

      return matchesSearch && matchesPriority && matchesTag && matchesDate;
    }).toList();

    tasks.sort((a, b) {
      final aDate = (a['dueDate'] as Timestamp?)?.toDate() ?? DateTime(2000);
      final bDate = (b['dueDate'] as Timestamp?)?.toDate() ?? DateTime(2000);
      return bDate.compareTo(aDate);
    });

    setState(() {
      completedTasks = tasks;
      isLoading = false;
    });
  }

  List<DateTime> getPrevious10Days() {
    final today = DateTime.now();
    return List.generate(
      10,
      (index) => DateTime(today.year, today.month, today.day - index),
    );
  }

  Future<void> deleteTask(String taskId) async {
    await FirebaseFirestore.instance.collection('tasks').doc(taskId).delete();
    fetchCompletedTasks();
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
          fetchCompletedTasks();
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
          padding: const EdgeInsets.only(left: AppDimens.pagePadding2, right: AppDimens.pagePadding1),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: AppDimens.containerHeight,
                      padding: const EdgeInsets.symmetric(horizontal: AppDimens.fieldBorderRadius),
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
                              onChanged: (value) {
                                setState(() {
                                  searchQuery = value;
                                });
                                fetchCompletedTasks();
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
                padding:
                    const EdgeInsets.symmetric(horizontal: AppDimens.buttonPaddingVertical, vertical: AppDimens.containerPaddingVertical2),
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12.0,
                  runSpacing: 8.0,
                  children: [
                    DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedFilter,
                        icon: Icon(Icons.filter_list, color: textColor),
                        style: TextStyle(fontSize: AppDimens.fontBody2, color: textColor),
                        onChanged: (String? value) {
                          setState(() {
                            selectedFilter = value!;
                            selectedPriority = 'all'.tr;
                            selectedTag = 'all'.tr;
                            selectedDate = null;
                          });
                        },
                        items: ['none'.tr,
                          'priority'.tr,
                          'tag'.tr,
                          'date'.tr].map((value) {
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
                        style: TextStyle(fontSize: AppDimens.fontBody2, color: textColor),
                        onChanged: (value) {
                          setState(() {
                            selectedPriority = value!;
                          });
                          fetchCompletedTasks();
                        },
                        items: priorities
                            .map((p) =>
                                DropdownMenuItem(value: p, child: Text(p)))
                            .toList(),
                      ),
                    if (selectedFilter == 'Tag')
                      DropdownButton<String>(
                        value: selectedTag,
                        style: TextStyle(fontSize: AppDimens.fontBody2, color: textColor),
                        onChanged: (value) {
                          setState(() {
                            selectedTag = value!;
                          });
                          fetchCompletedTasks();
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
              height: 60,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppDimens.containerPaddingVertical2),
                children: getPrevious10Days().map((date) {
                  final isSelected = selectedDate != null &&
                      selectedDate!.year == date.year &&
                      selectedDate!.month == date.month &&
                      selectedDate!.day == date.day;
                  return GestureDetector(
                    onTap: () {
                      setState(() => selectedDate = date);
                      fetchCompletedTasks();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppDimens.fieldBorderRadius, vertical: AppDimens.containerPaddingVertical2),
                      margin: const EdgeInsets.symmetric(horizontal: AppDimens.pagePadding3),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.indigo : Colors.grey[200],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          DateFormat('MMM d').format(date),
                          style: TextStyle(
                            color: isSelected ? AppColors.white : AppColors.black,
                            fontWeight: AppDimens.boldWeight,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          isLoading
              // ? const Center(child: CircularProgressIndicator())
              ? Expanded(
                  child: Center(
                    child: Lottie.network(
                      'https://assets4.lottiefiles.com/packages/lf20_usmfx6bp.json',
                      height: AppDimens.imageHeight3,
                    ),
                  ),
                )
              : completedTasks.isEmpty
                  ? Expanded(
                      child: Center(
                        // child: Lottie.network(
                        //   'https://assets1.lottiefiles.com/packages/lf20_t24tpvcu.json',
                        //   height: AppDimens.imageHeight1,
                        // ),
                        child: Lottie.asset('assets/animations/no_data_animation.json',
                          width: 200,
                          height: 200,),
                      ),
                    )

          : Expanded(
                      child: AnimationLimiter(
                        child: ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: completedTasks.length,
                          itemBuilder: (context, index) {
                            final taskData = completedTasks[index];
                            final taskId = taskData['id'];
                            final title =
                                taskData['title'] ?? 'notitle_text'.tr;
                            final description = taskData['description'] ?? '';
                            final tag = taskData['tag'] ?? '';
                            final dueDate =
                                (taskData['dueDate'] as Timestamp).toDate();
                            final isOverdue = dueDate.isBefore(today);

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
                                      child: Card(
                                        color: isDark
                                            ? cardColor
                                            : Colors.green.shade50,
                                        margin:
                                            const EdgeInsets.only(bottom: 12),
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12)),
                                        elevation: 4,
                                        child: ListTile(
                                          contentPadding:
                                              const EdgeInsets.all(16),
                                          title: Text(
                                            title,
                                            style: TextStyle(
                                              fontWeight: AppDimens.boldWeight,
                                            ),
                                          ),
                                          subtitle: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Text(description),
                                                  const SizedBox(width: AppDimens.pagePadding2),
                                                  Icon(Icons.circle,
                                                      size: AppDimens.iconSmall,
                                                      color: AppColors.blue),
                                                  const SizedBox(width: AppDimens.pagePadding3),
                                                  Text("Tag: $tag")
                                                ],
                                              ),
                                              const SizedBox(height: AppDimens.pagePadding4),
                                              Row(
                                                children: [
                                                  Icon(Icons.calendar_today,
                                                      size: AppDimens.iconSmall1,
                                                      color: AppColors.green),
                                                  const SizedBox(width: AppDimens.pagePadding3),
                                                  Text(
                                                      "Due: ${dueDate.toLocal().toString().split(' ')[0]}"),
                                                  const SizedBox(width: AppDimens.pagePadding2),
                                                  const Icon(Icons.check_circle,
                                                      size: AppDimens.iconSmall1,
                                                      color: AppColors.green),
                                                  const SizedBox(width: AppDimens.pagePadding3),
                                                   Text(
                                                      'completed'.tr,
                                                      style: TextStyle(
                                                          color:
                                                              AppColors.green)),
                                                ],
                                              )
                                            ],
                                          ),
                                          trailing: IconButton(
                                            icon: const Icon(Icons.delete,
                                                color: AppColors.red),
                                            onPressed: () {
                                              showDialog(
                                                context: context,
                                                builder: (ctx) => AlertDialog(
                                                  title:  Text(
                                                      'delete_task'.tr),
                                                  content:  Text('task_delete_conf'.tr),
                                                  actions: [
                                                    TextButton(
                                                      onPressed: () =>
                                                          Navigator.of(ctx)
                                                              .pop(),
                                                      child:  Text(
                                                          'cancel'.tr),
                                                    ),
                                                    TextButton(
                                                      onPressed: () {
                                                        deleteTask(
                                                            taskData['id']);
                                                        Navigator.of(ctx).pop();
                                                      },
                                                      child:  Text(
                                                          'delete'.tr,
                                                          style: TextStyle(
                                                              color: AppColors
                                                                  .red)),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            },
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
                    ),
        ],
      ),
    );
  }
}
