const express = require('express');
const todoController = require('../controllers/todoController');

const router = express.Router();

/**
 * Registers todo CRUD routes.
 */
router.get('/', todoController.getAllTodos);
router.get('/:id', todoController.getTodoById);
router.post('/', todoController.createTodo);
router.put('/:id', todoController.updateTodo);
router.delete('/:id', todoController.deleteTodo);

module.exports = router;
