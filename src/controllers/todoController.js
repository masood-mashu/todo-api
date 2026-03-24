const todoModel = require('../models/todo');

/**
 * Parses and validates a numeric id route param.
 * @param {string} rawId Raw route param.
 * @returns {number}
 */
function parseId(rawId) {
    const id = Number(rawId);
    if (!Number.isInteger(id) || id <= 0) {
        const error = new Error('Invalid todo id');
        error.status = 400;
        throw error;
    }
    return id;
}

/**
 * Sends a formatted error response.
 * @param {import('express').Response} res Express response.
 * @param {unknown} err Error-like value.
 * @returns {import('express').Response}
 */
function handleError(res, err) {
    const status = err && typeof err.status === 'number' ? err.status : 500;
    const message = err instanceof Error ? err.message : 'Internal server error';
    return res.status(status).json({ success: false, error: message });
}

/**
 * Handles GET /api/todos.
 * @param {import('express').Request} req Express request.
 * @param {import('express').Response} res Express response.
 * @returns {import('express').Response}
 */
function getAllTodos(req, res) {
    try {
        const todos = todoModel.getAll();
        return res.status(200).json({ success: true, data: todos });
    } catch (err) {
        return handleError(res, err);
    }
}

/**
 * Handles GET /api/todos/:id.
 * @param {import('express').Request} req Express request.
 * @param {import('express').Response} res Express response.
 * @returns {import('express').Response}
 */
function getTodoById(req, res) {
    try {
        const id = parseId(req.params.id);
        const todo = todoModel.getById(id);

        if (!todo) {
            return res.status(404).json({ success: false, error: 'Todo not found' });
        }

        return res.status(200).json({ success: true, data: todo });
    } catch (err) {
        return handleError(res, err);
    }
}

/**
 * Handles POST /api/todos.
 * @param {import('express').Request} req Express request.
 * @param {import('express').Response} res Express response.
 * @returns {import('express').Response}
 */
function createTodo(req, res) {
    try {
        const todo = todoModel.create(req.body || {});
        return res.status(201).json({ success: true, data: todo });
    } catch (err) {
        return handleError(res, err);
    }
}

/**
 * Handles PUT /api/todos/:id.
 * @param {import('express').Request} req Express request.
 * @param {import('express').Response} res Express response.
 * @returns {import('express').Response}
 */
function updateTodo(req, res) {
    try {
        const id = parseId(req.params.id);
        const todo = todoModel.update(id, req.body || {});
        return res.status(200).json({ success: true, data: todo });
    } catch (err) {
        return handleError(res, err);
    }
}

/**
 * Handles DELETE /api/todos/:id.
 * @param {import('express').Request} req Express request.
 * @param {import('express').Response} res Express response.
 * @returns {import('express').Response}
 */
function deleteTodo(req, res) {
    try {
        const id = parseId(req.params.id);
        const deleted = todoModel.delete(id);

        if (!deleted) {
            return res.status(404).json({ success: false, error: 'Todo not found' });
        }

        return res.status(200).json({ success: true, message: 'Todo deleted' });
    } catch (err) {
        return handleError(res, err);
    }
}

module.exports = {
    getAllTodos,
    getTodoById,
    createTodo,
    updateTodo,
    deleteTodo
};
