import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'services/theme_service.dart';
import 'services/repeat_service.dart';
import 'services/notification_service.dart';
import 'screens/home_screen.dart';
import 'screens/add_task_screen.dart';
import 'screens/edit_task_screen.dart';
import 'screens/task_details_screen.dart';

class CustomColors extends ThemeExtension<CustomColors> {
  final Color success;
  final Color warning;
  final Color info;
  final Color lightPink;
  final Color lightLavender;
  final Color lightMint;
  final Color lightPeach;

  const CustomColors({
    required this.success,
    required this.warning,
    required this.info,
    required this.lightPink,
    required this.lightLavender,
    required this.lightMint,
    required this.lightPeach,
  });

  @override
  ThemeExtension<CustomColors> copyWith({
    Color? success,
    Color? warning,
    Color? info,
    Color? lightPink,
    Color? lightLavender,
    Color? lightMint,
    Color? lightPeach,
  }) {
    return CustomColors(
      success: success ?? this.success,
      warning: warning ?? this.warning,
      info: info ?? this.info,
      lightPink: lightPink ?? this.lightPink,
      lightLavender: lightLavender ?? this.lightLavender,
      lightMint: lightMint ?? this.lightMint,
      lightPeach: lightPeach ?? this.lightPeach,
    );
  }

  @override
  ThemeExtension<CustomColors> lerp(
    ThemeExtension<CustomColors>? other,
    double t,
  ) {
    if (other is! CustomColors) {
      return this;
    }
    return CustomColors(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
      lightPink: Color.lerp(lightPink, other.lightPink, t)!,
      lightLavender: Color.lerp(lightLavender, other.lightLavender, t)!,
      lightMint: Color.lerp(lightMint, other.lightMint, t)!,
      lightPeach: Color.lerp(lightPeach, other.lightPeach, t)!,
    );
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await NotificationService().initialize();

  final repeatService = RepeatService();
  repeatService.checkAndProcessRepeatedTasks().catchError((error) {
    print('Error processing repeated tasks on startup: $error');
  });
  
  runApp(const TaskManagementApp());
}

class TaskManagementApp extends StatefulWidget {
  const TaskManagementApp({super.key});

  @override
  State<TaskManagementApp> createState() => _TaskManagementAppState();
}

class _TaskManagementAppState extends State<TaskManagementApp> {
  final ThemeService _themeService = ThemeService();

  @override
  void initState() {
    super.initState();
    _themeService.addListener(_onThemeChanged);
  }

  @override
  void dispose() {
    _themeService.removeListener(_onThemeChanged);
    _themeService.dispose();
    super.dispose();
  }

  void _onThemeChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Task Management',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.light(
          primary: const Color(0xFF2196F3), // Real Blue (for buttons)
          secondary: const Color(0xFF9C27B0), // Real Purple
          tertiary: const Color(0xFF00BCD4), // Cyan
          surface: const Color(0xFFFFF5F8), // Very Light Pink Background
          background: const Color(0xFFFFFBFE), // Almost White with Pink Tint
          error: const Color(0xFFF44336), // Real Red
          onPrimary: Colors.white, // White text on buttons
          onSecondary: Colors.white, // White text on secondary
          onTertiary: Colors.white, // White text on tertiary
          onSurface: const Color(0xFF212121), // Real Dark Gray for text
          onBackground: const Color(0xFF212121), // Real Dark Gray for text
          onError: Colors.white, // White text on error
          surfaceContainerHighest: const Color(0xFFFFE5EC), // Light Pink Container
          outline: const Color(0xFFBDBDBD), // Light Gray Outline
        ),
        extensions: <ThemeExtension<dynamic>>[

          CustomColors(
            success: const Color(0xFF4CAF50), // Real Green
            warning: const Color(0xFFFF9800), // Real Orange
            info: const Color(0xFF2196F3), // Real Blue
            lightPink: const Color(0xFFFFF5F8), // Light Pink
            lightLavender: const Color(0xFFF3E5F5), // Light Lavender
            lightMint: const Color(0xFFE8F5E9), // Light Mint
            lightPeach: const Color(0xFFFFF3E0), // Light Peach
          ),
        ],
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
        iconTheme: const IconThemeData(
          color: Color(0xFF212121),
          size: 24,
        ),
        primaryIconTheme: const IconThemeData(
          color: Color(0xFF2196F3),
          size: 24,
        ),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          centerTitle: false,
          backgroundColor: Color(0xFFFFF5F8), // Light Pink Background
          foregroundColor: Color(0xFF1C1B1F), // Dark text
          titleTextStyle: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1C1B1F),
          ),
        ),
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1C1B1F),
          ),
          headlineMedium: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1C1B1F),
          ),
          titleLarge: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1C1B1F),
          ),
          bodyLarge: TextStyle(
            fontSize: 16,
            color: Color(0xFF475569),
          ),
          bodyMedium: TextStyle(
            fontSize: 14,
            color: Color(0xFF64748B),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFFFF5F8), // Light Pink Background
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[300]!, width: 1),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[300]!, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF2196F3), width: 2), // Blue for focus
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.dark(
          primary: const Color(0xFF818CF8), // Light Indigo (for buttons)
          secondary: const Color(0xFFA78BFA), // Light Purple
          tertiary: const Color(0xFF90CAF9), // Medium Blue
          surface: const Color(0xFF1C1B1F), // Dark Surface
          background: const Color(0xFF121212), // Very Dark Background
          error: const Color(0xFFF87171), // Standard Red
          onPrimary: Colors.white, // White text on buttons
          onSecondary: Colors.white, // White text on secondary
          onTertiary: const Color(0xFF1C1B1F), // Dark Text on Light
          onSurface: const Color(0xFFF1F5F9), // Light text
          onBackground: const Color(0xFFF1F5F9), // Light text
          onError: Colors.white, // White text on error
          surfaceContainerHighest: const Color(0xFF2D2A2E), // Dark Container
          outline: const Color(0xFF938F99), // Light Gray Outline
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          color: const Color(0xFF1E293B),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
        iconTheme: const IconThemeData(
          color: Color(0xFFF1F5F9),
          size: 24,
        ),
        primaryIconTheme: const IconThemeData(
          color: Color(0xFF818CF8),
          size: 24,
        ),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          centerTitle: false,
          backgroundColor: Color(0xFF1C1B1F),
          foregroundColor: Color(0xFFF1F5F9),
          titleTextStyle: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFFF1F5F9),
          ),
        ),
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Color(0xFFF1F5F9),
          ),
          headlineMedium: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFFF1F5F9),
          ),
          titleLarge: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Color(0xFFF1F5F9),
          ),
          bodyLarge: TextStyle(
            fontSize: 16,
            color: Color(0xFFCBD5E1),
          ),
          bodyMedium: TextStyle(
            fontSize: 14,
            color: Color(0xFF94A3B8),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF1C1B1F),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF334155), width: 1),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF334155), width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF818CF8), width: 2), // Indigo for focus
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      themeMode: _themeService.themeMode,
      home: HomeScreen(themeService: _themeService),
      routes: {
        '/home': (context) => HomeScreen(themeService: _themeService),
        '/add-task': (context) => const AddTaskScreen(),
        '/edit-task': (context) {
          final task = ModalRoute.of(context)!.settings.arguments;
          return EditTaskScreen(task: task as dynamic);
        },
        '/task-details': (context) {
          final task = ModalRoute.of(context)!.settings.arguments;
          return TaskDetailsScreen(task: task as dynamic);
        },
      },
    );
  }
}
