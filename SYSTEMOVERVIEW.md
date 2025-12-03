# CourseHub System Overview

A comprehensive guide to understanding how the CourseHub Flutter application is structured and how its components work together.

## 🏗️ Application Architecture

CourseHub follows a **Provider-based architecture** with clear separation of concerns:

```
┌─────────────────────────────────────────────┐
│              User Interface                 │
│         (Screens & Widgets)                 │
├─────────────────────────────────────────────┤
│           State Management                  │
│     (ScheduleProvider, AssignmentProvider)  │
├─────────────────────────────────────────────┤
│          Data Persistence                   │
│        (SharedPreferences)                  │
└─────────────────────────────────────────────┘
```

## 📂 Folder Structure Explained

### `/lib/screens/` - Application Screens

These are the main pages that users navigate between:

- **`splash_screen.dart`** - Initial loading screen with app branding
- **`login_screen.dart`** - Authentication entry point
- **`home_dashboard_screen.dart`** - Central hub showing overview of classes and assignments
- **`class_schedule_screen.dart`** - Weekly class timetable management
- **`assignment_notifications_screen.dart`** - List of all assignments with filtering
- **`course_details_screen.dart`** - Detailed view of a specific course

### `/lib/widgets/` - Reusable Components

These are UI components used across multiple screens:

- **`assignment_card.dart`** - Displays a single assignment with its details
- **`assignment_modal.dart`** - Dialog for adding/editing assignments
- **`schedule_card.dart`** - Displays a single class schedule item
- **`schedule_modal.dart`** - Dialog for adding/editing class schedules
- **`delete_confirm_modal.dart`** - Confirmation dialog before deleting items
- **`bottom_nav.dart`** - Navigation bar displayed on all main screens

### `/lib/providers/` - State Management

These manage the app's data and business logic:

- **`schedule_provider.dart`** - Manages class schedule data (CRUD operations, persistence)
- **`assignment_provider.dart`** - Manages assignment data (CRUD operations, persistence, priority calculation)

Both providers use `ChangeNotifier` from the Provider package to notify UI when data changes.

### `/lib/theme/` - Design System

Centralized styling for consistent UI:

- **`colors.dart`** - All app colors (softPink, deepPlum, pastelPurple, etc.)
- **`text_styles.dart`** - Typography styles (Caveat for headers, Poppins for body)
- **`app_theme.dart`** - Global theme configuration for MaterialApp

### `/lib/utils/` - Utility Functions

Helper functions used across the app:

- **`date_time.dart`** - Date formatting, time parsing, priority calculation based on due dates

### Core Files

- **`main.dart`** - App entry point, sets up providers and theme
- **`router.dart`** - Defines all navigation routes using GoRouter

## 🔄 Application Flow

### 1. App Initialization

```
main.dart
  ↓
Initializes MultiProvider with:
  - ScheduleProvider
  - AssignmentProvider
  ↓
Loads SharedPreferences data
  ↓
Sets up GoRouter
  ↓
Displays SplashScreen
```

### 2. Navigation Flow

```
Splash Screen (/)
  ↓ (Auto-navigates after 3 seconds)
Login Screen (/login)
  ↓ (On submit)
Home Dashboard (/home)
  ↓
├─→ Class Schedule (/schedule)
├─→ Assignments (/assignments)
└─→ Course Details (/course-details)
```

### 3. Data Flow Example: Adding a Class

```
User taps "+" button
  ↓
ClassScheduleScreen shows ScheduleModal
  ↓
User fills form & taps "Add Class"
  ↓
ScheduleModal calls onSave callback
  ↓
scheduleProvider.addSchedule(newSchedule)
  ↓
Provider updates internal list
  ↓
Provider saves to SharedPreferences
  ↓
Provider calls notifyListeners()
  ↓
ClassScheduleScreen rebuilds with new data
  ↓
Modal closes
```

### 4. Data Flow Example: Viewing Assignments

```
User navigates to Assignments screen
  ↓
AssignmentNotificationsScreen builds
  ↓
Reads data from assignmentProvider
  ↓
Groups assignments by completion status
  ↓
Calculates priority for each (Urgent/Upcoming/Planned)
  ↓
Displays AssignmentCard widgets
  ↓
User can toggle completion by tapping card
  ↓
Provider updates data & persists to SharedPreferences
  ↓
UI rebuilds automatically
```

## 🔌 How Components Connect

### Screen → Provider Connection

```dart
// Inside a screen widget
final provider = Provider.of<ScheduleProvider>(context);

// Access data
final schedules = provider.schedules;

// Modify data
provider.addSchedule(newSchedule);
provider.updateSchedule(updatedSchedule);
provider.deleteSchedule(scheduleId);
```

### Screen → Widget Connection

```dart
// Passing data to a widget
AssignmentCard(
  title: assignment.title,
  course: assignment.course,
  dueDate: assignment.dueDate,
  completed: assignment.completed,
  onToggle: () => provider.toggleComplete(assignment.id),
  onEdit: () => showDialog(...),
  onDelete: () => showDialog(...),
)
```

### Widget → Modal Connection

```dart
// Opening a modal with callback
showDialog(
  context: context,
  builder: (context) => AssignmentModal(
    availableSubjects: scheduleProvider.uniqueSubjects,
    onSave: (assignment) {
      assignmentProvider.addAssignment(assignment);
    },
  ),
)
```

## 💾 Data Persistence

### How Data is Saved

1. User performs an action (add, edit, delete)
2. Provider method is called
3. Provider updates in-memory data
4. Provider serializes data to JSON
5. Provider saves to SharedPreferences
6. Provider notifies UI of changes

### Data Format

```dart
// Schedules are stored as:
{
  "schedules": [
    {
      "id": 1733279123456,
      "subject": "Mathematics",
      "startTime": "09:00",
      "endTime": "10:30",
      "room": "Room 204",
      "color": "pink",
      "days": ["Monday", "Wednesday"],
      "category": "Mathematics",
      "instructor": "Dr. Smith"
    }
  ]
}

// Assignments are stored as:
{
  "assignments": [
    {
      "id": 1733279123457,
      "title": "Math Homework Chapter 5",
      "course": "Mathematics",
      "dueDate": "2024-12-10T00:00:00.000",
      "completed": false,
      "category": "Mathematics"
    }
  ]
}
```

## 🎯 Key Features Explained

### 1. Automatic Priority Calculation

Assignments are automatically categorized based on due date:

- **Urgent** (Red) - Due within 2 days
- **Upcoming** (Purple) - Due within 7 days
- **Planned** (Pink) - Due beyond 7 days

### 2. Bottom Navigation

The `BottomNav` widget is present on all main screens:

- Home Dashboard
- Class Schedule
- Assignments

Each item uses `context.go()` from GoRouter for navigation.

### 3. Subject Integration

- Schedules create available subjects
- Assignments dropdown shows subjects from schedules
- Course Details links schedules to related assignments

## 🔍 Important Code Patterns

### 1. Provider Pattern

```dart
// In main.dart
MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => ScheduleProvider()),
    ChangeNotifierProvider(create: (_) => AssignmentProvider()),
  ],
  child: MaterialApp.router(...)
)

// In any screen
final provider = Provider.of<ScheduleProvider>(context);
```

### 2. Navigation Pattern

```dart
// Navigate to a route
context.go('/assignments');

// Navigate with data
context.push('/course-details', extra: schedule);

// Go back
context.pop();
```

### 3. Modal Pattern

```dart
showDialog(
  context: context,
  builder: (context) => SomeModal(
    onSave: (data) {
      // Handle save
      provider.addData(data);
    },
  ),
);
```

## 🚀 Adding New Features

### Adding a New Screen

1. Create file in `/lib/screens/`
2. Add route in `router.dart`
3. Add navigation link from existing screens
4. Update `BottomNav` if needed

### Adding a New Widget

1. Create file in `/lib/widgets/`
2. Import and use in relevant screens
3. Pass required data as parameters

### Adding New Data

1. Update the Provider model
2. Add CRUD methods to Provider
3. Update UI to display/modify new data
4. Update serialization (toJson/fromJson)

## 🎨 Theme Customization

All visual styling is centralized:

- **Colors**: Modify `/lib/theme/colors.dart`
- **Typography**: Modify `/lib/theme/text_styles.dart`
- **Global Theme**: Modify `/lib/theme/app_theme.dart`

Changes automatically apply across the entire app!

## 🐛 Debugging Tips

1. **UI not updating?** - Check if `notifyListeners()` is called in Provider
2. **Navigation not working?** - Verify route is defined in `router.dart`
3. **Data not persisting?** - Check `_saveToPrefs()` is called after modifications
4. **Overflow errors?** - Wrap text in `Flexible` or use `overflow: TextOverflow.ellipsis`

---

**This architecture ensures the app is:**

- ✅ Maintainable - Clear separation of concerns
- ✅ Scalable - Easy to add new features
- ✅ Testable - Logic separated from UI
- ✅ Performant - Efficient state management
