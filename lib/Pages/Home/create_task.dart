import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:task_manager_app/Pages/Home/tab_bar.dart';
import 'package:task_manager_app/Pages/Home/today_task.dart';
import 'package:task_manager_app/model/task_model.dart';
import 'package:task_manager_app/notification.dart';
import 'package:task_manager_app/util/constants.dart';
import 'package:task_manager_app/util/string_constants.dart';
import 'package:uuid/uuid.dart';
import 'dart:io';
import 'package:android_intent_plus/android_intent.dart';
import 'package:android_intent_plus/flag.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:speech_to_text/speech_to_text.dart' as stt;
// import 'package:flutter_gen/gen_l10n/app_localizations.dart';


class CreateTask extends StatefulWidget {
  final String? taskId;
  final Map<String, dynamic>? existingTask;

  const CreateTask({Key? key, this.taskId, this.existingTask}) : super(key: key);

  @override
  State<CreateTask> createState() => _CreateTaskState();
}

class _CreateTaskState extends State<CreateTask> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _subtaskController = TextEditingController();

  String _priority = 'low'.tr;
  DateTime _dueDate = DateTime.now();
  DateTime? _reminder;
  List<String> _subtasks = [];
  bool _isEditing = false;
  late stt.SpeechToText _speech;
  bool _isListening = false;
  String _spokenText = '';
  TextEditingController? _activeController;

  String _tag = 'work'.tr;
  final List<String> _tagOptions = [
    'all'.tr,
    'work'.tr,
    'home'.tr,
    'education'.tr];

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    if (widget.existingTask != null) {
      _isEditing = true;
      _titleController.text = widget.existingTask!['title'] ?? '';
      _descriptionController.text = widget.existingTask!['description'] ?? '';
      _priority = widget.existingTask!['priority'] ?? 'Low';
      _dueDate = (widget.existingTask!['dueDate'] as Timestamp).toDate();
      _reminder = widget.existingTask!['reminder'] != null
          ? (widget.existingTask!['reminder'] as Timestamp).toDate()
          : null;
      // _subtasks = List<String>.from(widget.existingTask!['subtasks'] ?? []);
      final rawSubtasks = widget.existingTask!['subtasks'] ?? [];
      _subtasks = List<String>.from(
          rawSubtasks.map((item) => item is Map<String, dynamic> ? item['title'] ?? '' : item.toString())
      );
      _tag = widget.existingTask?['tag'] ?? 'work'.tr;
    }

  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(content: Text('user_not_logged_in'.tr)),
      );
      return;
    }

    final newTask = TaskModel(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      priority: _priority,
      dueDate: _dueDate,
      reminder: _reminder,
      subtasks: _subtasks,
      tag: _tag,
      isSynced: false,
      userId: user.uid,
    );


    final connectivity = await Connectivity().checkConnectivity();
    final isOnline = connectivity != ConnectivityResult.none;

    if (isOnline) {
      try {
        if (_isEditing && widget.taskId != null) {
          await FirebaseFirestore.instance
              .collection('tasks')
              .doc(widget.taskId)
              .update(newTask.toMap());
        } else {
          final newId = const Uuid().v4();
          await FirebaseFirestore.instance
              .collection('tasks')
              .doc(newId)
              .set(newTask.toMap());
        }

        // ScaffoldMessenger.of(context).showSnackBar(
        //   SnackBar(content: Text(_isEditing ? 'Task updated online.' : 'Task created online.')),
        // );

        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) {
            Future.delayed(const Duration(seconds: 2), () {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
            });

            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              backgroundColor: Colors.white.withOpacity(0.9),
              elevation: 10,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                width: AppDimens.imageHeight3,
                padding: const EdgeInsets.symmetric(horizontal: AppDimens.containerPaddingHorizontal, vertical: AppDimens.containerPaddingVertical1),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/images/thumb.gif',
                      height: AppDimens.imageHeight,
                      width: AppDimens.imageWidth1,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: AppDimens.pagePadding5),
                    Text(
                      _isEditing ? 'task_updated'.tr : 'task_created'.tr,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: AppDimens.fontBody1,
                        fontWeight: AppDimens.boldWeight,
                        color: AppColors.black,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );

        if (context.mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const TabBarPage(selectedIndex: 0)),
          );
          // Navigator.pop(context, 'online'); // Pass an optional result
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save online: $e')),
        );
      }
    }
    else {
      try {
        final box = await Hive.openBox<TaskModel>('tasks');
        await box.add(newTask);
        await box.close();

        // final box = await Hive.openBox<TaskModel>('tasks');
        // final user = FirebaseAuth.instance.currentUser;
        //
        // final userTasks = box.values.where((task) => task.userId == user?.uid).toList();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task saved offline to Hive.')),
        );

        if (context.mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const TabBarPage(selectedIndex: 0)),
          );
          // Navigator.pop(context, 'offline');
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save offline: $e')),
        );
      }
    }
  }


  // Future<void> openExactAlarmSettings() async {
  //   if (Platform.isAndroid) {

  void _startListening(TextEditingController controller) async {
    _activeController = controller;

    bool available = await _speech.initialize(
      onStatus: (status) => print('Speech status: $status'),
      onError: (error) => print('Speech error: $error'),
    );

    if (available) {
      setState(() => _isListening = true);
      _speech.listen(
        onResult: (result) {
          setState(() {
            final spokenText = result.recognizedWords;
            _activeController?.text += spokenText;
          });
        },
      );
    }
  }

  void _stopListening() async {
    await _speech.stop();
    setState(() => _isListening = false);
  }


  Future<void> openExactAlarmSettings() async {
    if (!Platform.isAndroid) return;

    final prefs = await SharedPreferences.getInstance();
    final alreadyOpened = prefs.getBool('exact_alarm_permission_prompted') ?? false;

    if (!alreadyOpened) {
       final intent = AndroidIntent(
        action: 'android.settings.REQUEST_SCHEDULE_EXACT_ALARM',
        flags: <int>[Flag.FLAG_ACTIVITY_NEW_TASK],
      );
      await intent.launch();

      await prefs.setBool('exact_alarm_permission_prompted', true);
    }
  }

  void _pickDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  void _pickReminder() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _reminder ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _reminder = picked);
    }
  }

  void _addSubtask() {
    final text = _subtaskController.text.trim();
    if (text.isNotEmpty) {
      setState(() {
        _subtasks.add(text);
        _subtaskController.clear();
      });
    }
  }

  void _removeSubtask(int index) {
    setState(() => _subtasks.removeAt(index));
  }

  Future<void> syncOfflineTasksToFirebase() async {
    final box = await Hive.openBox<TaskModel>('tasks');
    final tasks = box.values.where((task) => task.isSynced == false).toList();

    for (final task in tasks) {
      final newId = const Uuid().v4();
      await FirebaseFirestore.instance.collection('tasks').doc(newId).set(task.toMap());

      task.isSynced = true;
      await task.save();
    }
  }




  InputDecoration _inputDecoration(String label) {
    final theme = Theme.of(context);
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: theme.cardColor.withOpacity(0.05),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      focusedBorder: OutlineInputBorder(
        borderSide:  BorderSide(color: theme.colorScheme.primary),
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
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
          title: Text(_isEditing ? 'edit_task'.tr : 'create_task'.tr)),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionHeader('task_details'.tr),
                _glassCard(
                  child: Column(
                    children: [
                      _buildTextField(_titleController, 'task_title'.tr, 'enter_title'.tr, isRequired: true, enableVoice: true),
                      const SizedBox(height: AppDimens.pagePadding2),
                      _buildTextField(_descriptionController, 'description'.tr, 'enter_details'.tr, maxLines: 3, enableVoice: true),
                    ],
                  ),
                ),

                const SizedBox(height: AppDimens.pagePadding6),
                _sectionHeader('schedule'.tr),
                _glassCard(
                  child: Column(
                    children: [
                      _dateTile(
                        label: _dueDate != null ? "Due: ${_dueDate!.toLocal().toString().split(' ')[0]}" : "Select Due Date",
                        icon: Icons.calendar_today,
                        color: AppColors.indigo,
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) setState(() => _dueDate = picked);
                        },
                      ),
                      const SizedBox(height: AppDimens.pagePadding5),

                      _dateTile(
                        label: _reminder != null
                            ? "Reminder: ${DateFormat('yyyy-MM-dd HH:mm').format(_reminder!.toLocal())}"
                            : 'set_reminder'.tr,
                        icon: Icons.alarm,
                        color: AppColors.deepPurple,
                        onTap: () async {
                          if (_dueDate == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                               SnackBar(content: Text('please_select_due_date'.tr)),
                            );
                            return;
                          }

                          final pickedDate = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate: _dueDate!,
                          );

                          if (pickedDate != null) {
                            final pickedTime = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay.now(),
                            );

                            if (pickedTime != null) {
                              final combinedDateTime = DateTime(
                                pickedDate.year,
                                pickedDate.month,
                                pickedDate.day,
                                pickedTime.hour,
                                pickedTime.minute,
                              );

                              if (combinedDateTime.isAfter(_dueDate!)) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Reminder must be before due date')),
                                );
                                return;
                              }

                              setState(() {
                                _reminder = combinedDateTime;
                              });

                              print("Reminder set to: $_reminder");

                              // await NotificationService.scheduleNotification(
                              //   scheduledTime: _reminder!,
                              //   title: 'Task Reminder',
                              //   body: 'Your task "${_titleController.text}" is due soon.',
                              // );
                              if (Platform.isAndroid) {
                                final androidInfo = await DeviceInfoPlugin().androidInfo;
                                if (androidInfo.version.sdkInt >= 31) {
                                  await openExactAlarmSettings();
                                }
                              }
                              await NotificationService().showScheduledNotification(
                                // id: _titleController.text.hashCode,
                                id: 1,
                                  title: 'task_reminder'.tr,
                                  body: "Don't forget: your task ${_titleController.text} is due soon!",
                                  scheduledDateTime: _reminder!,
                              );


                            }
                          }
                        },
                      )

                    ],
                  ),
                ),

                const SizedBox(height: AppDimens.pagePadding6),
                _sectionHeader('priority'.tr),
                _glassCard(
                  child: DropdownButtonFormField<String>(
                    value: _priority,
                    decoration: _inputDecoration('select_priority'.tr),
                    items: ['low'.tr, 'medium'.tr, 'high'.tr]
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (val) => setState(() => _priority = val!),
                  ),
                ),
                const SizedBox(height: AppDimens.pagePadding6),
                _sectionHeader('tag'.tr),
                _glassCard(
                  child: DropdownButtonFormField<String>(
                    value: _tag,
                    decoration: _inputDecoration('select_tag'.tr),
                    items: _tagOptions
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (val) => setState(() => _tag = val!),
                  ),
                ),


                const SizedBox(height: AppDimens.pagePadding6),
                _sectionHeader('subtasks'.tr),
                _glassCard(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(_subtaskController, 'subtasks'.tr, 'enter_subtasks'.tr, enableVoice: true),
                          ),
                          const SizedBox(width: AppDimens.pagePadding1),
                          // IconButton(
                          //   icon: const Icon(Icons.add_circle, color: Colors.indigo, size: 32),
                          //   onPressed: () {
                          //     final text = _subtaskController.text.trim();
                          //     if (text.isNotEmpty) {
                          //       setState(() {
                          //         _subtasks.add(text);
                          //         _subtaskController.clear();
                          //       });
                          //     }
                          //   },
                          // ),
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [AppColors.drawerGradientStart, AppColors.drawerGradientMiddle],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: AppDimens.containerPaddingHorizontal1, vertical: AppDimens.containerPaddingVertical2),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () {
                                final text = _subtaskController.text.trim();
                                if (text.isNotEmpty) {
                                  setState(() {
                                    _subtasks.add(text);
                                    _subtaskController.clear();
                                  });
                                }
                              },
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Icon(Icons.add_circle, color: Colors.white, size: 28),
                                  // SizedBox(width: 8),
                                  Text(
                                    'add_text'.tr,
                                    style: TextStyle(
                                      color: AppColors.white,
                                      fontSize: AppDimens.fontBody,
                                      fontWeight: AppDimens.boldWeight,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                        ],
                      ),
                      const SizedBox(height: AppDimens.pagePadding5),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _subtasks.map(
                              (s) => Chip(
                            label: ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.5),
                              child: Text(
                                s,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 2,
                                softWrap: true,
                              ),
                            ),
                            backgroundColor: Colors.indigo.shade100,
                            deleteIcon: const Icon(Icons.close),
                            onDeleted: () => setState(() => _subtasks.remove(s)),
                          ),
                        ).toList(),
                      ),

                    ],
                  ),
                ),

                const SizedBox(height: AppDimens.sectionSpacing),
                Center(
                  child: Material(
                    borderRadius: BorderRadius.circular(12),
                    elevation: 2,
                    child: Ink(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.drawerGradientStart,
                            AppColors.drawerGradientMiddle,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: _saveTask,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: AppDimens.buttonPaddingHorizontal, vertical: AppDimens.buttonPaddingVertical),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.save, color: AppColors.white),
                              SizedBox(width: AppDimens.pagePadding1),
                              Text(
                                'save_task'.tr,
                                style: TextStyle(
                                  color: AppColors.white,
                                  fontSize: AppDimens.fontBody,
                                  fontWeight: AppDimens.boldWeight,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

              ],
            ),
          ),
        )
    );
  }


  // Widget _buildTextField(TextEditingController controller, String label, String hint, {int maxLines = 1, bool isRequired = false}) {
  //   return TextFormField(
  //     controller: controller,
  //     maxLines: maxLines,
  //     decoration: _inputDecoration(label).copyWith(hintText: hint),
  //     validator: isRequired
  //         ? (val) => val == null || val.trim().isEmpty ? 'Required field' : null
  //         : null,
  //
  //   );
  // }

  Widget _buildTextField(
      TextEditingController controller,
      String label,
      String hint, {
        int maxLines = 1,
        bool isRequired = false,
        bool enableVoice = false,
      }) {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: controller,
            maxLines: maxLines,
            decoration: _inputDecoration(label).copyWith(hintText: hint),
            validator: isRequired
                ? (val) => val == null || val.trim().isEmpty ? 'Required field' : null
                : null,
          ),
        ),
        if (enableVoice)
          IconButton(
            icon: Icon(_isListening ? Icons.mic : Icons.mic_none, color: AppColors.indigo),
            onPressed: () {
              if (_isListening) {
                _speech.stop();
                setState(() => _isListening = false);
              } else {
                _startListening(controller);
              }
            },
          ),
      ],
    );
  }



  Widget _glassCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,

        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: AppColors.black12, blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: child,
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        title, style: const TextStyle(fontSize: AppDimens.fontBody1, fontWeight: AppDimens.boldWeight, ),
      ),
    );
  }

  Widget _dateTile({required String label, required IconData icon, required Color color, required VoidCallback onTap}) {
    return ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      tileColor: color.withOpacity(0.08),
      title: Text(label),
      trailing: Icon(icon, color: color),
      onTap: onTap,
    );
  }
}






