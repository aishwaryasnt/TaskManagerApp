// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:get/get_utils/src/extensions/internacionalization.dart';
// import 'package:task_manager_app/util/constants.dart';
// import 'package:task_manager_app/util/string_constants.dart';
//
// class ProfilePage extends StatelessWidget {
//   const ProfilePage({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     final User? user = FirebaseAuth.instance.currentUser;
//
//     return Scaffold(
//       appBar: AppBar(
//         flexibleSpace: Container(
//           decoration: BoxDecoration(
//             gradient: LinearGradient(
//               colors: [
//                 AppColors.drawerGradientStart,
//                 AppColors.drawerGradientMiddle,
//               ],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//           ),
//         ),
//         title: Text('profile_text'.tr),
//         backgroundColor: AppColors.appBarColor,
//       ),
//       body: Center(
//         child: user == null
//             ? Text('no_user_found'.tr)
//             : Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             CircleAvatar(
//               radius: 50,
//               backgroundColor: Colors.blueAccent,
//               backgroundImage: user.photoURL != null
//                   ? NetworkImage(user.photoURL!)
//                   : null,
//               child: user.photoURL == null
//                   ? Text(
//                 user.displayName != null && user.displayName!.isNotEmpty
//                     ? user.displayName![0].toUpperCase()
//                     : '?',
//                 style: const TextStyle(
//                   fontSize: AppDimens.fontBody3,
//                   color: AppColors.white,
//                 ),
//               )
//                   : null,
//             ),
//
//             const SizedBox(height: AppDimens.fieldSpacing),
//             Text(
//               "Username: ${user.displayName ?? 'Not set'}",
//               style: const TextStyle(fontSize: AppDimens.fontBody1),
//             ),
//             const SizedBox(height: AppDimens.pagePadding1),
//             Text(
//               "Email: ${user.email}",
//               style: const TextStyle(fontSize: AppDimens.fieldSpacing1),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }



import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:provider/provider.dart';
import 'package:task_manager_app/util/constants.dart';
import 'package:task_manager_app/util/string_constants.dart';
import 'package:task_manager_app/provider/auth_provider.dart' as my_auth;

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final User? user = FirebaseAuth.instance.currentUser;
    final authProvider = Provider.of<my_auth.AuthProvider>(context);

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
        title: Text('profile_text'.tr),
        backgroundColor: AppColors.appBarColor,
        elevation: 0,
      ),
      body: user == null
          ? Center(child: Text('no_user_found'.tr))
          : SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 40),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  // colors: [
                  //   AppColors.drawerGradientStart,
                  //   AppColors.drawerGradientMiddle,
                  // ],
                  colors: [
                    Color(0xFF00B4DB),
                    Color(0xFF0083B0),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.blueAccent,
                    backgroundImage: user.photoURL != null
                        ? NetworkImage(user.photoURL!)
                        : null,
                    child: user.photoURL == null
                        ? Text(
                      user.displayName != null && user.displayName!.isNotEmpty
                          ? user.displayName![0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        fontSize: 48,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                        : null,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    user.displayName ?? 'Not set',
                    style: const TextStyle(
                      fontSize: 24,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.email ?? '',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: Colors.grey.shade300, width: 1),
                ),
                elevation: 8,
                shadowColor: Colors.black.withOpacity(0.15),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      colors: [Colors.white, Colors.blue.shade50.withOpacity(0.3)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'User Details',
                        style: Theme.of(context).textTheme.headline6?.copyWith(
                          color: Colors.blueAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _buildInfoTile(
                        icon: Icons.person,
                        iconBgColor: Colors.blue.shade100,
                        title: 'Username',
                        subtitle: user.displayName ?? 'Not set',
                      ),
                      _buildInfoTile(
                        icon: Icons.email,
                        iconBgColor: Colors.orange.shade100,
                        title: 'Email',
                        subtitle: user.email ?? 'Not set',
                      ),
                      _buildInfoTile(
                        icon: Icons.login,
                        iconBgColor: Colors.green.shade100,
                        title: 'Last Sign In',
                        subtitle: user.metadata.lastSignInTime != null
                            ? user.metadata.lastSignInTime!.toLocal().toString()
                            : 'Not available',
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 50),
              child: ElevatedButton.icon(
                onPressed: () => authProvider.signOut(context),
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
                style: ElevatedButton.styleFrom(
                  // backgroundColor: Colors.redAccent,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
  Widget _buildInfoTile({
    required IconData icon,
    required Color iconBgColor,
    required String title,
    required String subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.all(12),
            child: Icon(
              icon,
              color: iconBgColor.computeLuminance() > 0.5 ? Colors.black87 : Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
