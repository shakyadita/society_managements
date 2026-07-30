const asyncHandler = require('express-async-handler');
const Payment = require('../models/Payment');
const Bill = require('../models/Bill');

// @desc    Get all payments (Payments Management screen)
// @route   GET /api/payments
// @access  Private/Admin
const getPayments = asyncHandler(async (req, res) => {
  const payments = await Payment.find()
    .populate('owner', 'name flatNumber phone')
    .populate('bill', 'billMonthYear amount')
    .sort({ createdAt: -1 });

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

  const bill = await Bill.findById(billId);
  if (!bill) {
    res.status(404);
    throw new Error('Bill not found');
  }

  const payment = await Payment.create({
    owner: bill.owner,
    bill: bill._id,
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
  const payments = await Payment.find({ owner: req.user.id })
    .populate('bill', 'billMonthYear amount')
    .sort({ createdAt: -1 });

  res.status(200).json({ success: true, count: payments.length, data: payments });
});

module.exports = { getPayments, recordPayment, getMyPayments };
