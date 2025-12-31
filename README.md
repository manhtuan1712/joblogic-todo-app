# Joblogic Todo App

A professional-grade, scalable, testable, and maintainable Flutter mobile application following Clean Architecture principles.

## 📱 Features

### Home Screen
- Four module cards: To Call, To Buy, To Sell, Sync
- Real-time counters for each module
- Beautiful gradient UI with animations

### To-Call Module (Remote API)
- List of persons to call with pagination
- Filter by priority (High, Medium, Low)
- Search functionality
- Retry logic for failed requests
- Last-synced timestamp display

### To-Buy Module (Remote API)
- List of items to buy with pagination
- Sort by name, price, rating, or date
- Filter by category
- Detail page for each item
- Local wishlist stored in SQLite

### To-Sell Module (Local Database)
- Full CRUD operations for items
- Form validation
- Bulk delete with selection mode
- Undo delete functionality
- SQLite table named `ItemToSell`

### Sync Module (Hybrid)
- Offline-first architecture
- Manual sync button
- Auto-sync when coming online
- Pending sync count indicator
- Connection status display

## 🏗 Architecture

This app follows **Clean Architecture** with three layers:

```
┌─────────────────────────────────────────┐
│           Presentation Layer            │
│    (BLoC, Pages, Widgets)              │
├─────────────────────────────────────────┤
│             Domain Layer                │
│  (Entities, Use Cases, Repo Interfaces)│
├─────────────────────────────────────────┤
│              Data Layer                 │
│  (Models, Data Sources, Repo Impl)     │
└─────────────────────────────────────────┘
```

### Key Patterns
- **Repository Pattern**: Abstraction over data sources
- **Use Case Pattern**: Encapsulated business logic
- **BLoC Pattern**: Reactive state management
- **Dependency Injection**: GetIt service locator

## 📁 Project Structure

```
lib/
├── core/
│   ├── constants/       # API, App, DB constants
│   ├── database/        # SQLite helper
│   ├── di/              # Dependency injection
│   ├── errors/          # Exceptions & Failures
│   ├── network/         # API client, Network info
│   ├── theme/           # App theming
│   ├── usecases/        # Base use case
│   └── utils/           # Utilities
├── features/
│   ├── home/
│   ├── to_call/
│   ├── to_buy/
│   ├── to_sell/
│   └── sync/
└── main.dart
```

## 🚀 Getting Started

### Prerequisites
- Flutter 3.10+ installed
- Node.js installed (for mock API)
- iOS Simulator or Android Emulator

### Setup

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd joblogic_todo_app
   ```

2. **Install Flutter dependencies**
   ```bash
   flutter pub get
   ```

3. **Start the Mock API Server**
   ```bash
   # Install json-server globally (if not already installed)
   npm install -g json-server
   
   # Start the server
   cd mock_server
   json-server --watch db.json --port 3000
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

## 📱 Testing on Different Devices

### API URL Configuration

Update `lib/core/constants/api_constants.dart` based on your target device:

| Device Type | Base URL | Notes |
|-------------|----------|-------|
| iOS Simulator | `http://localhost:3000` | Default, works out of the box |
| Android Emulator | `http://10.0.2.2:3000` | `10.0.2.2` maps to host machine |
| Real Android/iOS Device | `http://<YOUR_MAC_IP>:3000` | Use your Mac's local IP |

### Testing on Real Device

1. **Find your Mac's IP address**
   ```bash
   ipconfig getifaddr en0
   ```

2. **Update API URL** in `lib/core/constants/api_constants.dart`:
   ```dart
   static const String baseUrl = 'http://192.168.x.x:3000'; // Your Mac's IP
   ```

3. **Restart mock server** to accept network connections:
   ```bash
   cd mock_server
   json-server --watch db.json --port 3000 --host 0.0.0.0
   ```

4. **Ensure same network** - Your phone and Mac must be on the same WiFi network

5. **Run on device**
   ```bash
   # List connected devices
   flutter devices
   
   # Run on specific device
   flutter run -d <device_id>
   ```

> ⚠️ **Note**: Your Mac's IP may change when reconnecting to WiFi. Run `ipconfig getifaddr en0` again if the app can't connect.

## 🧪 Running Tests

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage
```

## 📚 Documentation

- [Architecture Decision Records (ADR)](docs/ADR.md)
- [Sequence Diagrams](docs/SEQUENCE_DIAGRAMS.md)
- [Folder Structure Justification](docs/FOLDER_STRUCTURE.md)

## 🛠 Tech Stack

| Category | Technology |
|----------|------------|
| Framework | Flutter 3.10+ |
| State Management | flutter_bloc |
| Dependency Injection | get_it |
| HTTP Client | dio |
| Local Database | sqflite |
| Functional Programming | dartz |
| Connectivity | connectivity_plus |

## 📦 Dependencies

```yaml
dependencies:
  flutter_bloc: ^9.1.1        # State management
  get_it: ^8.0.3              # Dependency injection
  dio: ^5.8.0                 # HTTP client
  sqflite: ^2.4.2             # SQLite database
  dartz: ^0.10.1              # Functional programming
  connectivity_plus: ^6.1.4   # Network status
  equatable: ^2.0.7           # Value equality
  uuid: ^4.5.1                # UUID generation
  intl: ^0.20.2               # Date formatting
  google_fonts: ^6.2.1        # Typography

dev_dependencies:
  flutter_test: sdk
  mockito: ^5.4.6             # Mocking
  bloc_test: ^10.0.0          # BLoC testing
```

## ✅ Requirements Checklist

### Application Features
- [x] Home Screen with four modules
- [x] Real-time counters
- [x] To-Call: Pagination, Filtering, Retry logic, Last-synced
- [x] To-Buy: Sorting, Filtering, Detail page, Local wishlist
- [x] To-Sell: Full CRUD, Validation, Bulk delete, Undo delete
- [x] Sync: Offline-first, Manual + background sync

### Architecture Requirements
- [x] Presentation, Domain, Data layers
- [x] Repository + Use Case structure
- [x] Dependency Injection

### AI-Resistant Requirements
- [x] ADR (Architectural Decision Record)
- [x] Sequence diagrams
- [x] Folder structure justification
- [x] Unit tests (at least two)

## 📄 License

This project is created for the Joblogic Technical Test.

---
