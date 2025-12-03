import 'package:go_router/go_router.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/home_dashboard_screen.dart';
import 'screens/class_schedule_screen.dart';
import 'screens/assignment_notifications_screen.dart';
import 'screens/course_details_screen.dart';
import 'providers/schedule_provider.dart';

final router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomeDashboardScreen(),
    ),
    GoRoute(
      path: '/schedule',
      builder: (context, state) => const ClassScheduleScreen(),
    ),
    GoRoute(
      path: '/assignments',
      builder: (context, state) => const AssignmentNotificationsScreen(),
    ),
    GoRoute(
      path: '/course-details',
      builder: (context, state) {
        final schedule = state.extra as Schedule?;
        return CourseDetailsScreen(schedule: schedule);
      },
    ),
  ],
);
