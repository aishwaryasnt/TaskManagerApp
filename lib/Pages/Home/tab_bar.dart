import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:provider/provider.dart';
import 'package:task_manager_app/Pages/Home/completed_task.dart';
import 'package:task_manager_app/Pages/Home/create_task.dart';
import 'package:task_manager_app/Pages/Home/pending_task.dart';
import 'package:task_manager_app/Pages/Home/profile_page.dart';
import 'package:task_manager_app/Pages/Home/today_task.dart';
import 'package:task_manager_app/provider/auth_provider.dart' as my_auth;
import 'package:task_manager_app/provider/theme_provider.dart';
import 'package:task_manager_app/util/constants.dart';
import 'package:task_manager_app/util/string_constants.dart';

class TabBarPage extends StatefulWidget {
  final int selectedIndex;

  const TabBarPage({super.key, required this.selectedIndex});

  @override
  State<TabBarPage> createState() => _TabBarPageState();
}

class _TabBarPageState extends State<TabBarPage> {
  late int _selectedIndex;
  late PageController _pageController;

  final List<String> tabs = [
    'today_task'.tr,
    'pending_task'.tr,
    'complete_task'.tr
  ];
  final List<Widget> _tabViews = const [
    TodayTask(),
    PendingTask(),
    CompletedTask(),
  ];

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.selectedIndex;
    _pageController = PageController(initialPage: _selectedIndex);
  }

  // void _onTabSelected(int index) {
  //   setState(() => _selectedIndex = index);
  // }

  void _onTabSelected(int index) {
    setState(() => _selectedIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }


  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<my_auth.AuthProvider>(context);
    return WillPopScope(
      onWillPop: () async {
        SystemNavigator.pop();
        return false;
      },
      child: Scaffold(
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
          title: Text('home_title'.tr),
          backgroundColor: AppColors.appBarColor,
          leading: Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.person),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfilePage()),
                );
              },
            ),
          ],
        ),

        drawer: Drawer(
          child: Container(
            color: Theme.of(context).scaffoldBackgroundColor,
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                 DrawerHeader(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.drawerGradientStart, AppColors.drawerGradientMiddle],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'home_title'.tr,
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: AppDimens.fontSubtitle2,
                        fontWeight: AppDimens.boldWeight,
                      ),
                    ),
                  ),
                ),
                _buildDrawerItem(context, Icons.today, 'today_task'.tr, AppColors.deepPurple, TodayTask()),
                _buildDrawerItem(context, Icons.pending_actions, 'pending_task'.tr, AppColors.orange, PendingTask()),
                _buildDrawerItem(context, Icons.check_circle,'complete_task'.tr, AppColors.green, CompletedTask()),
                _buildDrawerItem(context, Icons.add_circle_outline, 'create_task'.tr, AppColors.teal, CreateTask()),
                _buildDrawerItem(context, Icons.person, 'profile_text'.tr, AppColors.blue, ProfilePage()),

                const Divider(thickness: 1, indent: 16, endIndent: 16),

                Consumer<ThemeProvider>(
                  builder: (context, themeProvider, _) {
                    final textColor = Theme.of(context).brightness == Brightness.dark
                        ? AppColors.white
                        : AppColors.black;

                    return SwitchListTile(
                      secondary: const Icon(Icons.dark_mode, color: AppColors.deepPurple),
                      title: Text(
                        'dark_mode'.tr,
                        style: TextStyle(color: textColor),
                      ),
                      value: themeProvider.isDarkMode,
                      onChanged: (value) {
                        themeProvider.toggleTheme(value);
                      },
                    );
                  },
                ),

                ListTile(
                  leading: const Icon(Icons.logout, color: AppColors.red),
                  title: Text(
                    'logout_text'.tr,
                    style: TextStyle(
                      color: Theme.of(context).brightness == Brightness.dark ? AppColors.white : AppColors.black,
                    ),
                  ),
                  onTap: () => authProvider.signOut(context),
                ),
              ],
            ),
          ),
        )
        ,

        body: Column(
          children: [
            Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.tabBarColor,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                children: List.generate(tabs.length, (index) {
                  final isSelected = _selectedIndex == index;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => _onTabSelected(index),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: AppDimens.containerPaddingVertical),
                        decoration: BoxDecoration(
                          color: isSelected ?  AppColors.tabColor : AppColors.transparent,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Center(
                          child: Text(
                            tabs[index],
                            style: TextStyle(
                              color: isSelected ? AppColors.white : AppColors.black ,
                              fontWeight: AppDimens.mediumWeight,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            // Expanded(child: _tabViews[_selectedIndex]),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() => _selectedIndex = index);
                },
                children: _tabViews,
              ),
            )


          ],
        ),
        floatingActionButton: SizedBox(
          height: AppDimens.flottingSize,
          width: AppDimens.flottingSize,
          child: FloatingActionButton(
            // onPressed: () {
            //   Navigator.push(
            //     context,
            //     MaterialPageRoute(builder: (_) => const CreateTask()),
            //   );
            // },
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CreateTask()),
              );
            },

            backgroundColor: AppColors.tabColor,
            shape: const CircleBorder(),
            elevation: 6,
            child: const Icon(Icons.add, size: AppDimens.iconMedium, color: AppColors.white),
          ),
        ),

      ),
    );
  }
  Widget _buildDrawerItem(BuildContext context, IconData icon, String title, Color iconColor, Widget page) {
    final textColor = Theme.of(context).brightness == Brightness.dark ? AppColors.white : AppColors.black;
    return ListTile(
      leading: Icon(icon, color: iconColor),
      title: Text(title, style: TextStyle(color: textColor)),
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => page));
      },
    );
  }

}



