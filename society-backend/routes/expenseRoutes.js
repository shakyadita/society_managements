const express = require('express');
const router = express.Router();
const { getExpenses, addExpense, deleteExpense } = require('../controllers/expenseController');
const { protect, adminOnly } = require('../middleware/authMiddleware');

router.use(protect, adminOnly);

router.route('/').get(getExpenses).post(addExpense);
router.route('/:id').delete(deleteExpense);

module.exports = router;
