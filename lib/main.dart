import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/verify_email_screen.dart';
import 'features/customer/customer_home.dart';
import 'features/admin/admin_dashboard.dart';
import 'features/employee/employee_dashboard.dart';
import 'package:provider/provider.dart';
import 'services/repair_service.dart';
import 'services/store_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  
  runApp(
    MultiProvider(
      providers: [
        Provider<RepairService>(create: (_) => RepairService()),
        Provider<StoreService>(create: (_) => StoreService()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Rainedutech',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF2563EB),
      ),
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // 1. If NOT logged in -> Login Screen
        if (!snapshot.hasData) {
          return const LoginScreen();
        }

        final user = snapshot.data!;

        // 2. If logged in but NOT verified -> Verify Screen
        if (!user.emailVerified) {
          return const VerifyEmailScreen();
        }

        // 3. If verified -> Fetch Role and Route
        return FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get(),
          builder: (context, userSnapshot) {
            if (userSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            if (userSnapshot.hasData && userSnapshot.data!.exists) {
              final data = userSnapshot.data!.data() as Map<String, dynamic>;
              final role = data['role'] ?? 'customer';

              if (role == 'admin') return const AdminDashboard();
              if (role == 'employee') return const EmployeeDashboard();


              return const CustomerHome();
            }

            // Fallback if document doesn't exist yet
            return const Scaffold(
              body: Center(child: Text("Setting up your profile...")),
            );
          },
        );
      },
    );
  }
}
