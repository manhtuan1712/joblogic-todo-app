# Architectural Decision Records (ADR)

## ADR-001: Clean Architecture

### Context
We need to build a professional-grade, scalable, testable, and maintainable mobile application.

### Decision
Adopt Clean Architecture with three main layers:
1. **Presentation Layer** - UI components, BLoCs, and state management
2. **Domain Layer** - Business logic, entities, and use cases
3. **Data Layer** - Repositories implementations, data sources, and models

### Consequences
- **Positive**: Clear separation of concerns, testability, independence from frameworks
- **Negative**: More boilerplate code, steeper learning curve

### Status
Accepted

---

## ADR-002: State Management with BLoC

### Context
Need a state management solution that is scalable, testable, and follows reactive programming principles.

### Decision
Use Flutter BLoC (Business Logic Component) pattern with the `flutter_bloc` package.

### Rationale
- Enforces separation between UI and business logic
- Excellent testing support with `bloc_test`
- Event-driven architecture aligns well with Clean Architecture
- Strong community support and documentation

### Consequences
- **Positive**: Predictable state changes, easy to test, good for complex UIs
- **Negative**: Verbose for simple use cases

### Status
Accepted

---

## ADR-003: Dependency Injection with GetIt

### Context
Need a dependency injection solution that is lightweight and easy to configure.

### Decision
Use `get_it` package as service locator for dependency injection.

### Rationale
- Simple API with lazy singleton support
- No code generation required
- Works well with Clean Architecture
- Easy to mock for testing

### Consequences
- **Positive**: Simple setup, flexible, performant
- **Negative**: Runtime errors if not properly configured

### Status
Accepted

---

## ADR-004: Local Database with SQLite

### Context
To-Sell module requires local storage with full CRUD operations.

### Decision
Use SQLite via `sqflite` package.

### Rationale
- Mature and stable solution
- SQL-based, allowing complex queries
- Offline-first support
- Good performance for local data

### Consequences
- **Positive**: Reliable, powerful queries, good offline support
- **Negative**: Manual schema management, more setup than NoSQL

### Status
Accepted

---

## ADR-005: Network Layer with Dio

### Context
Need a robust HTTP client for API communication.

### Decision
Use `dio` package for HTTP requests.

### Rationale
- Built-in interceptors for logging and error handling
- Retry logic support
- Request/response transformation
- Better error handling than http package

### Consequences
- **Positive**: Feature-rich, extensible, good error handling
- **Negative**: Larger package size

### Status
Accepted

---

## ADR-006: Offline-First Architecture for Sync Module

### Context
The Sync module needs to support offline operations with eventual consistency.

### Decision
Implement an offline-first architecture with a local sync queue.

### Implementation
1. All sell operations are first stored locally
2. A sync queue tracks pending operations
3. Background sync when connectivity is available
4. Manual sync option for user control

### Consequences
- **Positive**: Works without internet, data integrity, better UX
- **Negative**: Complexity in conflict resolution, more storage usage

### Status
Accepted

---

## ADR-007: Error Handling with Either Type

### Context
Need a consistent way to handle errors across the application.

### Decision
Use `dartz` package's `Either` type for functional error handling.

### Rationale
- Explicit error handling at compile time
- No exceptions for expected errors
- Clean, functional approach
- Type-safe error propagation

### Consequences
- **Positive**: Safer code, explicit error paths
- **Negative**: Steeper learning curve, verbose

### Status
Accepted

---

## ADR-008: Feature-Based Folder Structure

### Context
Need an organized folder structure that scales with the application.

### Decision
Organize code by features, with each feature containing its own domain, data, and presentation layers.

### Structure
```
lib/
├── core/           # Shared utilities, themes, DI
├── features/
│   ├── home/
│   ├── to_call/
│   ├── to_buy/
│   ├── to_sell/
│   └── sync/
```

### Consequences
- **Positive**: Easy navigation, scalable, clear boundaries
- **Negative**: Potential code duplication

### Status
Accepted

