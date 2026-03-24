/**
 * @typedef {Object} Todo
 * @property {number} id
 * @property {string} title
 * @property {boolean} completed
 * @property {string} createdAt
 */

/** @type {Todo[]} */
const todos = [];
let nextId = 1;

/**
 * Creates a typed application error object.
 * @param {number} status HTTP status code.
 * @param {string} message Error message.
 * @returns {Error & {status: number}}
 */
function createAppError(status, message) {
    const error = new Error(message);
    error.status = status;
    return error;
}

/**
 * Validates and normalizes a todo title.
 * @param {unknown} titleInput Title value from caller.
 * @param {string} emptyMessage Message used when title is empty or invalid.
 * @returns {string}
 */
function normalizeTitle(titleInput, emptyMessage) {
    if (typeof titleInput !== 'string') {
        throw createAppError(400, emptyMessage);
    }

    const title = titleInput.trim();
    if (!title) {
        throw createAppError(400, emptyMessage);
    }

    return title;
}

/**
 * Gets all todos.
 * @returns {Todo[]}
 */
function getAll() {
    return todos;
}

/**
 * Gets one todo by id.
 * @param {number} id Todo id.
 * @returns {Todo | null}
 */
function getById(id) {
    return todos.find((item) => item.id === id) || null;
}

/**
 * Creates a new todo.
 * @param {{ title: unknown }} payload Request payload.
 * @returns {Todo}
 */
function create(payload) {
    const title = normalizeTitle(payload && payload.title, 'Title is required');

    const todo = {
        id: nextId++,
        title,
        completed: false,
        createdAt: new Date().toISOString()
    };

    todos.push(todo);
    return todo;
}

/**
 * Updates an existing todo.
 * @param {number} id Todo id.
 * @param {{ title?: unknown, completed?: unknown }} payload Request payload.
 * @returns {Todo}
 */
function update(id, payload) {
    const todo = getById(id);
    if (!todo) {
        throw createAppError(404, 'Todo not found');
    }

    const updates = {};

    if (Object.prototype.hasOwnProperty.call(payload || {}, 'title')) {
        updates.title = normalizeTitle(payload.title, 'Title cannot be empty');
    }

    if (Object.prototype.hasOwnProperty.call(payload || {}, 'completed')) {
        if (typeof payload.completed !== 'boolean') {
            throw createAppError(400, 'Completed must be a boolean');
        }
        updates.completed = payload.completed;
    }

    Object.assign(todo, updates);
    return todo;
}

/**
 * Deletes a todo by id.
 * @param {number} id Todo id.
 * @returns {boolean} True when deleted.
 */
function deleteTodo(id) {
    const index = todos.findIndex((item) => item.id === id);
    if (index === -1) {
        return false;
    }

    todos.splice(index, 1);
    return true;
}

module.exports = {
    getAll,
    getById,
    create,
    update,
    delete: deleteTodo
};
