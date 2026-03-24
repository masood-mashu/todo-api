# Todo API

Minimal production-ready Todo REST API built with Node.js and Express.

## Requirements

- Node.js 18+

## Setup

```bash
npm install
```

## Run

```bash
npm run dev
```

Production mode:

```bash
npm start
```

## Health Check

- `GET /health` - Service status

## API Endpoints

- `GET /api/todos` - Get all todos
- `GET /api/todos/:id` - Get single todo
- `POST /api/todos` - Create todo
- `PUT /api/todos/:id` - Update todo
- `DELETE /api/todos/:id` - Delete todo

## Request/Response Example

Create todo:

```bash
curl -X POST http://localhost:3000/api/todos \
  -H "Content-Type: application/json" \
  -d '{"title":"Learn Git workflow"}'
```

Todo object:

```json
{
  "id": 1,
  "title": "Learn Git workflow",
  "completed": false,
  "createdAt": "2026-03-24T10:00:00.000Z"
}
```

## Notes

- Data is stored in memory and resets when the process restarts.
