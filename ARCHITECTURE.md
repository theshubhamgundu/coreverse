# SaveUp Flutter - Architecture Documentation

## 🏗️ Application Architecture

### Architecture Pattern: MVVM (Model-View-ViewModel)

```
┌─────────────────────────────────────────────────────────┐
│                         View Layer                       │
│                    (Flutter Widgets)                     │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌─────────┐│
│  │ Screens  │  │ Widgets  │  │  Forms   │  │ Dialogs ││
│  └──────────┘  └──────────┘  └──────────┘  └─────────┘│
└─────────────────────────────────────────────────────────┘
                            ↕
┌─────────────────────────────────────────────────────────┐
│                     ViewModel Layer                      │
│                   (State Management)                     │
│  ┌────────────────────┐  ┌──────────────────────────┐  │
│  │ UserDataProvider   │  │   ThemeProvider          │  │
│  │ - Investments      │  │   - Theme Mode           │  │
│  │ - Savings          │  │   - Dark/Light Toggle    │  │
│  │ - Social           │  │                          │  │
│  └────────────────────┘  └──────────────────────────┘  │
└─────────────────────────────────────────────────────────┘
                            ↕
┌─────────────────────────────────────────────────────────┐
│                      Model Layer                         │
│                    (Data Models)                         │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐             │
│  │Investment│  │ Savings  │  │  Social  │             │
│  │  Models  │  │  Models  │  │  Models  │             │
│  └──────────┘  └──────────┘  └──────────┘             │
└─────────────────────────────────────────────────────────┘
                            ↕
┌─────────────────────────────────────────────────────────┐
│                   Persistence Layer                      │
│                  (Local Storage)                         │
│              ┌──────────────────────┐                   │
│              │  SharedPreferences   │                   │
│              │  - JSON Serialization│                   │
│              └──────────────────────┘                   │
└─────────────────────────────────────────────────────────┘
```

---

## 📊 Data Flow

### Read Operation
```
User Action → Widget → Provider.getter → Model → Return Data → Update UI
```

### Write Operation
```
User Input → Form → Provider.method → Model → SharedPreferences → Notify Listeners → Update UI
```

### Example: Adding Investment
```
1. User fills AddInvestmentScreen form
2. Form validates input
3. Creates Investment model
4. Calls provider.addInvestment()
5. Provider adds to list
6. Provider saves to SharedPreferences
7. Provider calls notifyListeners()
8. UI rebuilds with new data
9. User sees updated portfolio
```

---

## 🗂️ Directory Structure Explained

```
lib/
│
├── main.dart                          # App initialization
│   ├── MultiProvider setup
│   ├── Theme configuration
│   └── Initial route
│
├── models/                            # Data structures
│   ├── investment.dart
│   │   ├── Investment class
│   │   ├── InvestmentGoal class
│   │   └── AssetType enum
│   │
│   ├── savings.dart
│   │   ├── SavingsPot class
│   │   ├── SavingsChallenge class
│   │   ├── RoundUpSettings class
│   │   └── Enums (PotIcon, ChallengeType)
│   │
│   └── social.dart
│       ├── SavingsGroup class
│       ├── FriendChallenge class
│       ├── LeaderboardEntry class
│       └── Enums (GroupPrivacy, ChallengeCategory)
│
├── providers/                         # State management
│   ├── user_data_provider.dart
│   │   ├── All data lists
│   │   ├── CRUD methods
│   │   ├── Computed properties
│   │   └── Persistence logic
│   │
│   └── theme_provider.dart
│       ├── Theme mode state
│       ├── Toggle methods
│       └── Persistence
│
├── screens/                           # UI screens
│   ├── auth/
│   │   └── login_screen.dart         # Authentication
│   │
│   ├── home/
│   │   └── home_screen.dart          # Main navigation
│   │
│   ├── investments/
│   │   ├── investments_screen.dart   # Portfolio, Goals, Analytics
│   │   ├── add_investment_screen.dart
│   │   └── add_goal_screen.dart
│   │
│   ├── savings/
│   │   ├── savings_screen.dart       # Pots, Challenges, Round-up
│   │   └── add_pot_screen.dart
│   │
│   ├── social/
│   │   ├── social_screen.dart        # Groups, Challenges, Leaderboard
│   │   ├── create_group_screen.dart
│   │   └── create_challenge_screen.dart
│   │
│   ├── profile/
│   │   └── profile_screen.dart       # Settings, Theme, Logout
│   │
│   └── splash_screen.dart            # Initial loading
│
└── widgets/                           # Reusable components
    ├── investment_card.dart          # Display investment
    ├── goal_card.dart                # Display goal
    ├── savings_pot_card.dart         # Display pot
    ├── challenge_card.dart           # Display challenge
    ├── group_card.dart               # Display group
    └── friend_challenge_card.dart    # Display friend challenge
```

---

## 🔄 State Management Flow

### Provider Pattern Implementation

```dart
// 1. Provider Setup (main.dart)
MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => ThemeProvider()),
    ChangeNotifierProvider(create: (_) => UserDataProvider()),
  ],
  child: MaterialApp(...)
)

// 2. Consuming in Widgets
Consumer<UserDataProvider>(
  builder: (context, provider, child) {
    return ListView(
      children: provider.investments.map((inv) => 
        InvestmentCard(investment: inv)
      ).toList(),
    );
  },
)

// 3. Updating State
final provider = Provider.of<UserDataProvider>(context, listen: false);
await provider.addInvestment(investment);
// Automatically triggers UI rebuild
```

---

## 💾 Data Persistence Strategy

### Storage Structure
```
SharedPreferences
├── is_authenticated: bool
├── username: String
├── investments: JSON String
├── investment_goals: JSON String
├── savings_pots: JSON String
├── savings_challenges: JSON String
├── savings_groups: JSON String
├── friend_challenges: JSON String
├── round_up_settings: JSON String
└── theme_mode: String
```

### Serialization Flow
```
Model Object → toJson() → JSON String → SharedPreferences
SharedPreferences → JSON String → fromJson() → Model Object
```

### Example
```dart
// Save
final json = investment.toJson();
final jsonString = jsonEncode(json);
await prefs.setString('investments', jsonString);

// Load
final jsonString = prefs.getString('investments');
final json = jsonDecode(jsonString);
final investment = Investment.fromJson(json);
```

---

## 🎨 UI Component Hierarchy

### Screen Structure
```
Scaffold
├── AppBar
│   ├── Title
│   └── Actions
├── Body
│   ├── TabBarView (if tabs)
│   │   ├── Tab 1 Content
│   │   ├── Tab 2 Content
│   │   └── Tab 3 Content
│   └── SingleChildScrollView
│       └── Column
│           ├── Summary Cards
│           ├── Action Buttons
│           └── List of Items
└── BottomNavigationBar (home only)
```

### Card Component Pattern
```
Card
└── Padding
    └── Column
        ├── Header Row
        │   ├── Title & Subtitle
        │   └── Status Badge
        ├── Content Section
        │   ├── Values
        │   └── Progress Bar
        └── Footer Row
            ├── Additional Info
            └── Action Buttons
```

---

## 🔐 Authentication Flow

```
App Start
    ↓
Splash Screen (2 seconds)
    ↓
Check isAuthenticated
    ↓
    ├─→ true  → Home Screen
    └─→ false → Login Screen
                    ↓
                Login Success
                    ↓
                Set isAuthenticated = true
                    ↓
                Save to SharedPreferences
                    ↓
                Navigate to Home Screen
```

---

## 🎯 Navigation Structure

```
Root
├── Splash Screen
│   └── → Login Screen (if not authenticated)
│       └── → Home Screen (after login)
│
└── Home Screen (Bottom Navigation)
    ├── Dashboard Tab
    │   └── Quick Actions → Various Screens
    │
    ├── Investments Tab (TabBar)
    │   ├── Portfolio Tab
    │   │   └── Add Investment → AddInvestmentScreen
    │   ├── Goals Tab
    │   │   └── Add Goal → AddGoalScreen
    │   └── Analytics Tab
    │
    ├── Savings Tab (TabBar)
    │   ├── Pots Tab
    │   │   └── Add Pot → AddPotScreen
    │   ├── Challenges Tab
    │   └── Round-Up Tab
    │
    ├── Social Tab (TabBar)
    │   ├── Groups Tab
    │   │   └── Create Group → CreateGroupScreen
    │   ├── Challenges Tab
    │   │   └── Create Challenge → CreateChallengeScreen
    │   └── Leaderboard Tab (4 sub-tabs)
    │
    └── Profile Tab
        └── Logout → Login Screen
```

---

## 🧩 Component Relationships

### Investment Feature
```
InvestmentsScreen (Parent)
├── Portfolio Tab
│   ├── Portfolio Summary Card
│   └── List of InvestmentCard
│       └── Investment Model
│
├── Goals Tab
│   └── List of GoalCard
│       └── InvestmentGoal Model
│
└── Analytics Tab
    ├── Asset Distribution
    └── Risk Assessment
```

### Savings Feature
```
SavingsScreen (Parent)
├── Pots Tab
│   ├── Total Savings Card
│   └── List of SavingsPotCard
│       └── SavingsPot Model
│
├── Challenges Tab
│   ├── Challenge Options
│   └── List of ChallengeCard
│       └── SavingsChallenge Model
│
└── Round-Up Tab
    ├── Toggle Switch
    └── Statistics Cards
        └── RoundUpSettings Model
```

### Social Feature
```
SocialScreen (Parent)
├── Groups Tab
│   └── List of GroupCard
│       └── SavingsGroup Model
│
├── Challenges Tab
│   └── List of FriendChallengeCard
│       └── FriendChallenge Model
│
└── Leaderboard Tab
    └── 4 Sub-tabs
        └── List of LeaderboardEntry
            └── LeaderboardEntry Model
```

---

## 🎨 Theme Architecture

### Theme Provider
```
ThemeProvider
├── ThemeMode state
├── Load from SharedPreferences
├── Toggle method
└── Save to SharedPreferences
```

### Theme Application
```
MaterialApp
├── theme: ThemeData (light)
├── darkTheme: ThemeData (dark)
└── themeMode: from ThemeProvider
```

### Color Scheme
```
Light Theme
├── Primary: Purple (#6C63FF)
├── Secondary: Dynamic
├── Surface: White
└── Background: Light Gray

Dark Theme
├── Primary: Purple (#6C63FF)
├── Secondary: Dynamic
├── Surface: Dark Gray
└── Background: Black
```

---

## 🔧 Build Configuration

### Dependencies Flow
```
pubspec.yaml
    ↓
flutter pub get
    ↓
.dart_tool/package_config.json
    ↓
Import in Dart files
    ↓
Use in application
```

### Build Process
```
Source Code (.dart)
    ↓
Dart Compiler
    ↓
Platform-specific code
    ├─→ Android (Kotlin/Java)
    ├─→ iOS (Swift/Objective-C)
    └─→ Web (JavaScript)
    ↓
Platform Build Tools
    ├─→ Gradle (Android)
    ├─→ Xcode (iOS)
    └─→ Webpack (Web)
    ↓
Final App Package
    ├─→ APK/AAB (Android)
    ├─→ IPA (iOS)
    └─→ Web Bundle
```

---

## 📱 Screen Lifecycle

### Typical Screen Flow
```
1. initState()
   - Initialize controllers
   - Load initial data

2. build()
   - Render UI
   - Setup listeners

3. User Interaction
   - Handle input
   - Validate data
   - Call provider methods

4. Provider Updates
   - Modify data
   - Save to storage
   - Notify listeners

5. rebuild()
   - Update UI with new data

6. dispose()
   - Clean up controllers
   - Remove listeners
```

---

## 🚀 Performance Considerations

### Optimization Strategies
1. **Lazy Loading** - Load data only when needed
2. **Efficient Rebuilds** - Use Consumer for targeted updates
3. **Cached Data** - Keep data in memory
4. **Minimal Serialization** - Only save when data changes
5. **Optimized Lists** - Use ListView.builder for long lists

### Memory Management
```
Provider (Singleton)
├── Holds all data in memory
├── Persists to disk on changes
└── Loads from disk on app start
```

---

## 🔒 Security Architecture

### Current Implementation
- Local storage only (SharedPreferences)
- No sensitive data encryption
- Demo authentication mode

### Future Enhancements
- Secure storage for sensitive data
- Token-based authentication
- Biometric authentication
- API key management
- SSL/TLS for network calls

---

## 📊 Testing Strategy

### Test Pyramid
```
        /\
       /  \
      / E2E\
     /______\
    /        \
   /Integration\
  /____________\
 /              \
/  Unit Tests    \
/________________\
```

### Test Coverage Plan
- **Unit Tests**: Models, Providers
- **Widget Tests**: Individual widgets
- **Integration Tests**: Screen flows
- **E2E Tests**: Complete user journeys

---

## 🎯 Design Patterns Used

1. **MVVM** - Separation of concerns
2. **Provider** - State management
3. **Factory** - Model creation
4. **Repository** - Data access (implicit)
5. **Observer** - ChangeNotifier pattern
6. **Singleton** - Provider instances

---

## 📚 Code Organization Principles

### SOLID Principles
- **S**ingle Responsibility - Each class has one purpose
- **O**pen/Closed - Open for extension, closed for modification
- **L**iskov Substitution - Models are interchangeable
- **I**nterface Segregation - Small, focused interfaces
- **D**ependency Inversion - Depend on abstractions

### Clean Code Practices
- Meaningful names
- Small functions
- Clear comments
- Consistent formatting
- DRY (Don't Repeat Yourself)

---

**This architecture provides a solid foundation for scaling the app to 100% completion!**
