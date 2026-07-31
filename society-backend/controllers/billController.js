const asyncHandler = require('express-async-handler');
const Bill = require('../models/Bill');
const Owner = require('../models/Owner');

const parseMonthYear = (label) => {
  const parts = label.trim().split(/\s+/);
  const year = parseInt(parts[parts.length - 1], 10);
  const month = parts.slice(0, -1).join(' ') || parts[0];
  return { month, year: Number.isNaN(year) ? new Date().getFullYear() : year };
};

// @desc    Get all bills
const getBills = asyncHandler(async (req, res) => {
  const filter = {};
  if (req.query.ownerId) filter.ownerId = req.query.ownerId;

  const bills = await Bill.findAll({
    where: filter,
    include: [{ model: Owner, attributes: ['name', 'flatNumber', 'phone', 'email'] }],
    order: [['createdAt', 'DESC']],
  });

  res.status(200).json({ success: true, count: bills.length, data: bills });
});

// @desc    Generate maintenance bills
const generateBills = asyncHandler(async (req, res) => {
  const { billMonthYear, amount, dueDate } = req.body;

  if (!billMonthYear || amount === undefined) {
    res.status(400);
    throw new Error('Bill month/year and amount are required');
  }

  const { month, year } = parseMonthYear(billMonthYear);
  const owners = await Owner.findAll({ where: { isActive: true } });

  if (owners.length === 0) {
    res.status(400);
    throw new Error('No owners found to generate bills for');
  }

  const results = [];
  for (const owner of owners) {
    try {
      const bill = await Bill.create({
        ownerId: owner.id,
        month,
        year,
        billMonthYear,
        amount,
        dueDate: dueDate || null,
        status: 'pending',
      });
      results.push(bill);
    } catch (err) {
      console.error('Error creating bill for owner:', err.message);
    }
  }

  res.status(201).json({
    success: true,
    message: `Maintenance bills generated for ${results.length} owner(s)`,
    data: results,
  });
});

// @desc    Get bills for logged-in owner
const getMyBills = asyncHandler(async (req, res) => {
  const bills = await Bill.findAll({
    where: { ownerId: req.user.id },
    order: [['createdAt', 'DESC']],
  });
  res.status(200).json({ success: true, count: bills.length, data: bills });
});

// @desc    Mark bill as paid
const markBillPaid = asyncHandler(async (req, res) => {
  const bill = await Bill.findByPk(req.params.id);
  if (!bill) {
    res.status(404);
    throw new Error('Bill not found');
  }
  bill.status = 'paid';
  bill.paidOn = new Date();
  await bill.save();
  res.status(200).json({ success: true, message: 'Bill marked as paid', data: bill });
});

module.exports = { getBills, generateBills, getMyBills, markBillPaid };