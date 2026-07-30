const asyncHandler = require('express-async-handler');
const Expense = require('../models/Expense');

// @desc    Get all monthly society expenses
// @route   GET /api/expenses
// @access  Private/Admin
const getExpenses = asyncHandler(async (req, res) => {
  const expenses = await Expense.findAll({ order: [['createdAt', 'DESC']] });
  res.status(200).json({ success: true, count: expenses.length, data: expenses });
});

// @desc    Add a monthly society expense (description, amount, date)
// @route   POST /api/expenses
// @access  Private/Admin
const addExpense = asyncHandler(async (req, res) => {
  const { description, amount, date } = req.body;

  if (!description || !amount) {
    res.status(400);
    throw new Error('Description and amount are required');
  }

  const expense = await Expense.create({
    description,
    amount,
    date: date || new Date(),
    addedBy: req.user?.id || null,
  });

  res.status(201).json({ success: true, message: 'Expense added successfully', data: expense });
});

// @desc    Delete an expense
// @route   DELETE /api/expenses/:id
// @access  Private/Admin
const deleteExpense = asyncHandler(async (req, res) => {
  const expense = await Expense.findByPk(req.params.id);
  
  if (!expense) {
    res.status(404);
    throw new Error('Expense not found');
  }

  await expense.destroy();
  res.status(200).json({ success: true, message: 'Expense removed' });
});

module.exports = { getExpenses, addExpense, deleteExpense };