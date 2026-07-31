const asyncHandler = require('express-async-handler');
const Payment = require('../models/Payment');
const Bill = require('../models/Bill');
const Owner = require('../models/Owner');

// @desc    Get all payments (Payments Management screen)
// @route   GET /api/payments
// @access  Private/Admin
const getPayments = asyncHandler(async (req, res) => {
  const payments = await Payment.findAll({
    include: [
      { model: Owner, attributes: ['name', 'flatNumber', 'phone'] },
      { model: Bill, attributes: ['billMonthYear', 'amount'] },
    ],
    order: [['createdAt', 'DESC']],
  });

  res.status(200).json({ success: true, count: payments.length, data: payments });
});

// @desc    Record a payment against a bill
// @route   POST /api/payments
// @access  Private/Admin
const recordPayment = asyncHandler(async (req, res) => {
  const { billId, amount, method, transactionId } = req.body;

  if (!billId || amount === undefined) {
    res.status(400);
    throw new Error('billId and amount are required');
  }

  const bill = await Bill.findByPk(billId);
  if (!bill) {
    res.status(404);
    throw new Error('Bill not found');
  }

  const payment = await Payment.create({
    ownerId: bill.ownerId,
    billId: bill.id,
    amount,
    method,
    transactionId,
    recordedBy: req.user?.id,
  });

  bill.status = 'paid';
  bill.paidOn = new Date();
  await bill.save();

  res.status(201).json({ success: true, message: 'Payment recorded successfully', data: payment });
});

// @desc    Get payment history for the logged-in owner
// @route   GET /api/owner/payments
// @access  Private/Owner
const getMyPayments = asyncHandler(async (req, res) => {
  const payments = await Payment.findAll({
    where: { ownerId: req.user.id },
    include: [{ model: Bill, attributes: ['billMonthYear', 'amount'] }],
    order: [['createdAt', 'DESC']],
  });

  res.status(200).json({ success: true, count: payments.length, data: payments });
});

module.exports = { getPayments, recordPayment, getMyPayments };
