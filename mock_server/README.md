# Mock API Server

This folder contains the mock API server configuration for the Joblogic Todo App.

## Prerequisites

You need to have Node.js installed. Then install json-server globally:

```bash
npm install -g json-server
```

## Running the Server

From this directory, run:

```bash
json-server --watch db.json --port 3000
```

Or from the project root:

```bash
cd mock_server && json-server --watch db.json --port 3000
```

## Available Endpoints

### To Call (Persons)
- `GET /persons` - Get all persons to call
- `GET /persons?_page=1&_limit=10` - Paginated results
- `GET /persons?priority=high` - Filter by priority
- `GET /persons?q=john` - Search by name
- `PUT /persons/:id` - Update a person

### To Buy (Items)
- `GET /items-to-buy` - Get all items to buy
- `GET /items-to-buy?_page=1&_limit=10` - Paginated results
- `GET /items-to-buy?category=Electronics` - Filter by category
- `GET /items-to-buy?_sort=price&_order=asc` - Sort by field
- `GET /items-to-buy/:id` - Get item details

### Sync
- `POST /sync` - Sync a single item
- `POST /sync/batch` - Sync multiple items

## Notes

- The server runs on `http://localhost:3000` by default
- For iOS simulator, use `localhost` or `127.0.0.1`
- For Android emulator, use `10.0.2.2` instead of `localhost`
- Update `lib/core/constants/api_constants.dart` accordingly

