# FlavorVerse 🍽️

A complete Flutter Recipe Book Application with industrial architecture, MobX state management, Hive local database, flutter_local_notifications, and Lottie animations.

## ✨ Features

### 🔐 Authentication
- Email/password login and signup with validation
- Password strength indicator with real-time feedback
- Animated transitions between forms
- Local user data storage with Hive

### 🍳 Recipe Management
- Load recipes from local JSON or TheMealDB API
- Rich recipe details: images, ingredients, instructions, nutrition info
- Recipe categories and cuisine filtering
- Difficulty levels and dietary preferences

### ❤️ Favorites System
- Mark recipes as favorites with animated feedback
- Persistent local storage
- Real-time updates using MobX observables
- Favorite statistics and analytics

### 🔍 Search & Filter
- Smart search with live filtering
- Filter by cuisine, difficulty, dietary preferences
- Sort by rating, time, name, or newest
- Animated search results

### 📱 Recipe Details
- Hero animations for smooth transitions
- Collapsible ingredient lists with serving adjustments
- Step-by-step cooking mode with timers
- Nutritional information display

### 🔔 Live Notifications
- Real-time local notifications using flutter_local_notifications
- Cooking reminders and favorite notifications
- Background notifications even when app is closed
- Customizable notification preferences

### 📤 Sharing
- Share recipes via WhatsApp or any platform
- Formatted recipe details with ingredients and instructions
- Social sharing integration with share_plus

### 🎨 Animations & UI
- Lottie animations for loading, success, and cooking completion
- Smooth page transitions and parallax scrolling
- Neumorphism + glassmorphism design style
- Modern gradient backgrounds and rounded corners

### 🌙 Theme Support
- Light and dark themes with smooth transitions
- Consistent color palettes
- System theme detection

## 🏗️ Architecture

### 📁 Folder Structure
```
lib/
├── main.dart                    # App entry point
├── models/
│   └── recipe_model.dart       # Recipe data model with Hive annotations
├── stores/
│   └── recipe_store.dart       # MobX store for state management
├── services/
│   ├── api_service.dart        # API and data fetching
│   ├── notification_service.dart # Local notifications
│   └── auth_service.dart       # Authentication logic
├── views/
│   ├── splash_screen.dart      # Animated splash screen
│   ├── login_screen.dart       # Login with animations
│   ├── signup_screen.dart      # Signup with password strength
│   ├── home_screen.dart        # Main dashboard
│   ├── recipe_detail_screen.dart # Recipe details with cooking mode
│   ├── favorites_screen.dart   # Favorites management
│   ├── search_screen.dart      # Search and filtering
│   ├── filter_screen.dart      # Advanced filtering
│   ├── profile_screen.dart     # User profile
│   └── settings_screen.dart    # App settings
├── widgets/
│   ├── recipe_card.dart        # Recipe display card
│   ├── ingredient_list.dart    # Interactive ingredient list
│   ├── step_by_step_view.dart  # Cooking instructions
│   ├── cuisine_tag.dart        # Cuisine category tags
│   ├── rating_widget.dart      # Star rating display
│   ├── search_bar.dart         # Custom search bar
│   ├── custom_dialog.dart      # Reusable dialogs
│   └── favorite_button.dart    # Animated favorite button
└── theme/
    └── app_theme.dart          # Theme configuration
```

### 🔧 Technology Stack
- **Framework**: Flutter 3.8+
- **State Management**: MobX with flutter_mobx
- **Local Database**: Hive with code generation
- **Networking**: Dio for HTTP requests
- **Notifications**: flutter_local_notifications
- **Animations**: Lottie animations
- **Fonts**: Google Fonts (Poppins, Nunito)
- **Navigation**: Material navigation with custom transitions
- **Testing**: Unit tests and widget tests

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.8.0 or higher
- Dart SDK 3.0.0 or higher
- Android Studio / VS Code
- iOS Simulator / Android Emulator

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd recipe_book_flutter
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run code generation**
   ```bash
   flutter packages pub run build_runner build
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

### 🧪 Testing

Run unit and widget tests:
```bash
flutter test
```

Run specific test files:
```bash
flutter test test/recipe_store_test.dart
flutter test test/widget/recipe_card_test.dart
```

## 📱 App Flow

1. **Splash Screen** - Animated loading with Lottie
2. **Authentication** - Login/Signup with validation
3. **Home Screen** - Recipe dashboard with categories
4. **Search & Filter** - Find recipes with advanced filtering
5. **Recipe Details** - Detailed view with cooking mode
6. **Favorites** - Manage saved recipes
7. **Profile & Settings** - User preferences and app settings

## 🎨 Design System

### Color Palette
- **Primary**: #FF7043 (Deep Orange Accent)
- **Secondary**: #4DD0E1 (Aqua Cyan)
- **Accent**: #FFAB40 (Orange Accent)
- **Light Background**: Gradient from #FFF3E0 to #FFE0B2
- **Dark Background**: Gradient from #1E1E2C to #3A3A5A

### Typography
- **Headers**: Poppins (600-700 weight)
- **Body**: Nunito (400-500 weight)
- **UI Elements**: Poppins (500-600 weight)

## 🔔 Notifications

The app implements comprehensive local notifications:
- **Favorite Notifications**: When recipes are added to favorites
- **Cooking Reminders**: Daily reminders to try new recipes
- **Timer Notifications**: Cooking step timers
- **Completion Notifications**: When cooking is finished

## 🧪 Testing Coverage

- **Unit Tests**: Recipe store logic, filtering, sorting
- **Widget Tests**: Recipe cards, search bar, UI components
- **Integration Tests**: User flows and navigation

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙏 Acknowledgments

- **TheMealDB** for recipe data API
- **Lottie** for beautiful animations
- **Flutter Community** for excellent packages
- **Google Fonts** for typography

---

**FlavorVerse** - Where culinary dreams come to life! 👨‍🍳✨
