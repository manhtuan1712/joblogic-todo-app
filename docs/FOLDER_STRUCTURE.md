# Folder Structure Justification

## Overview

This project follows **Clean Architecture** with a **feature-based folder structure**. This organization provides clear boundaries, scalability, and testability.

## Root Structure

```
joblogic_todo_app/
├── lib/                    # Main application code
│   ├── core/              # Shared utilities and infrastructure
│   └── features/          # Feature modules
├── test/                  # Unit and widget tests
├── docs/                  # Documentation (ADR, diagrams)
├── mock_server/           # Mock API server configuration
└── assets/                # Static assets
```

## Core Module (`lib/core/`)

Contains shared code used across all features.

```
core/
├── constants/             # App-wide constants
│   ├── api_constants.dart    # API URLs, timeouts
│   ├── app_constants.dart    # App strings, keys
│   └── db_constants.dart     # Database table/column names
├── database/              # Database infrastructure
│   └── database_helper.dart  # SQLite setup and migrations
├── di/                    # Dependency Injection
│   └── injection_container.dart  # GetIt service locator
├── errors/                # Error handling
│   ├── exceptions.dart       # Exception classes
│   └── failures.dart         # Failure classes for Either
├── network/               # Network infrastructure
│   ├── api_client.dart       # Dio HTTP client with retry
│   └── network_info.dart     # Connectivity checker
├── theme/                 # UI theming
│   └── app_theme.dart        # Colors, typography, themes
├── usecases/              # Base use case class
│   └── usecase.dart
└── utils/                 # Utility classes
    └── date_formatter.dart
```

### Justification

- **Separation of Concerns**: Each subdirectory has a single responsibility
- **Reusability**: Core code is shared across all features
- **Infrastructure Isolation**: External dependencies (network, database) are centralized
- **Testing**: Easy to mock core dependencies

## Feature Module Structure

Each feature follows the same structure, promoting consistency.

```
features/
├── home/
├── to_call/
├── to_buy/
├── to_sell/
└── sync/
```

### Individual Feature Structure

```
feature_name/
├── domain/                # Business logic (innermost layer)
│   ├── entities/             # Business objects
│   │   └── entity.dart
│   ├── repositories/         # Repository interfaces (contracts)
│   │   └── repository.dart
│   └── usecases/             # Business use cases
│       └── use_case.dart
├── data/                  # Data handling (middle layer)
│   ├── models/               # Data transfer objects
│   │   └── model.dart
│   ├── datasources/          # Data sources (API, DB)
│   │   ├── remote_datasource.dart
│   │   └── local_datasource.dart
│   └── repositories/         # Repository implementations
│       └── repository_impl.dart
└── presentation/          # UI layer (outermost layer)
    ├── bloc/                 # State management
    │   └── bloc.dart
    ├── pages/                # Screen widgets
    │   └── page.dart
    └── widgets/              # Reusable UI components
        └── widget.dart
```

### Justification for Three Layers

#### Domain Layer (Inner)
- **Purpose**: Contains pure business logic
- **Dependencies**: None (most independent)
- **Contents**: Entities, Repository interfaces, Use Cases
- **Why**: Ensures business rules are isolated from frameworks and external changes

#### Data Layer (Middle)
- **Purpose**: Implements data operations
- **Dependencies**: Domain layer only
- **Contents**: Models (DTOs), Data Sources, Repository Implementations
- **Why**: Handles all data transformation and persistence logic

#### Presentation Layer (Outer)
- **Purpose**: Handles UI and user interaction
- **Dependencies**: Domain layer only (not Data layer directly)
- **Contents**: BLoCs, Pages, Widgets
- **Why**: UI changes don't affect business logic

## Feature Details

### 1. Home Feature
```
home/
└── presentation/
    ├── bloc/home_bloc.dart       # Aggregates counts from other features
    ├── pages/home_page.dart      # Main dashboard
    └── widgets/module_card.dart  # Reusable card component
```
**Purpose**: Entry point and navigation hub

### 2. To-Call Feature (Remote API)
```
to_call/
├── domain/
│   ├── entities/person_to_call.dart
│   ├── repositories/to_call_repository.dart
│   └── usecases/get_persons_to_call.dart
├── data/
│   ├── models/person_to_call_model.dart
│   ├── datasources/to_call_remote_datasource.dart
│   └── repositories/to_call_repository_impl.dart
└── presentation/
    ├── bloc/to_call_bloc.dart
    ├── pages/to_call_page.dart
    └── widgets/
        ├── person_card.dart
        └── filter_chip_row.dart
```
**Key Features**: Pagination, Filtering, Retry Logic, Last-synced timestamp

### 3. To-Buy Feature (Remote API + Local Wishlist)
```
to_buy/
├── domain/
│   ├── entities/
│   │   ├── item_to_buy.dart
│   │   └── wishlist_item.dart
│   ├── repositories/to_buy_repository.dart
│   └── usecases/
│       ├── get_items_to_buy.dart
│       ├── add_to_wishlist.dart
│       ├── remove_from_wishlist.dart
│       └── get_wishlist.dart
├── data/
│   ├── models/
│   │   ├── item_to_buy_model.dart
│   │   └── wishlist_item_model.dart
│   ├── datasources/
│   │   ├── to_buy_remote_datasource.dart
│   │   └── to_buy_local_datasource.dart
│   └── repositories/to_buy_repository_impl.dart
└── presentation/
    ├── bloc/to_buy_bloc.dart
    ├── pages/
    │   ├── to_buy_page.dart
    │   ├── item_detail_page.dart
    │   └── wishlist_page.dart
    └── widgets/item_to_buy_card.dart
```
**Key Features**: Sorting, Filtering, Detail page, Local Wishlist

### 4. To-Sell Feature (Local Database)
```
to_sell/
├── domain/
│   ├── entities/item_to_sell.dart
│   ├── repositories/to_sell_repository.dart
│   └── usecases/
│       ├── get_items_to_sell.dart
│       ├── add_item_to_sell.dart
│       ├── update_item_to_sell.dart
│       ├── delete_item_to_sell.dart
│       └── bulk_delete_items.dart
├── data/
│   ├── models/item_to_sell_model.dart
│   ├── datasources/to_sell_local_datasource.dart
│   └── repositories/to_sell_repository_impl.dart
└── presentation/
    ├── bloc/to_sell_bloc.dart
    ├── pages/
    │   ├── to_sell_page.dart
    │   └── add_edit_item_page.dart
    └── widgets/item_to_sell_card.dart
```
**Key Features**: Full CRUD, Validation, Bulk delete, Undo delete

### 5. Sync Feature (Hybrid)
```
sync/
├── domain/
│   ├── entities/sync_item.dart
│   ├── repositories/sync_repository.dart
│   └── usecases/
│       ├── sync_items.dart
│       ├── get_pending_sync_count.dart
│       └── sell_item_offline.dart
├── data/
│   ├── models/sync_item_model.dart
│   ├── datasources/
│   │   ├── sync_local_datasource.dart
│   │   └── sync_remote_datasource.dart
│   └── repositories/sync_repository_impl.dart
└── presentation/
    ├── bloc/sync_bloc.dart
    └── pages/sync_page.dart
```
**Key Features**: Offline-first, Manual + background sync

## Benefits of This Structure

1. **Scalability**: Each feature is self-contained and can grow independently
2. **Testability**: Clear boundaries make unit testing straightforward
3. **Maintainability**: Changes in one feature don't affect others
4. **Team Collaboration**: Different developers can work on different features
5. **Code Navigation**: Predictable structure makes finding code easy
6. **Dependency Rule**: Dependencies flow inward (Presentation → Domain ← Data)

