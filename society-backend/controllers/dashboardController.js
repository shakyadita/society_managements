const asyncHandler = require('express-async-handler');
const Owner = require('../models/Owner');
const Bill = require('../models/Bill');
const Payment = require('../models/Payment');

// @desc    Admin dashboard summary stats
// @route   GET /api/dashboard-stats
// @access  Private/Admin
// Matches ApiService.getDashboardStats() exactly: returns { success, data: {...} }
const getDashboardStats = asyncHandler(async (req, res) => {
  const totalOwners = await Owner.countDocuments();
  // "Total Flats" is modeled as one flat per owner record
  const totalFlats = totalOwners;

  const collectionAgg = await Payment.aggregate([
    { $match: { status: 'success' } },
    { $group: { _id: null, total: { $sum: '$amount' } } },
  ]);
  const totalCollection = collectionAgg[0]?.total || 0;

  const pendingAgg = await Bill.aggregate([
    { $match: { status: { $in: ['pending', 'overdue'] } } },
    { $group: { _id: null, total: { $sum: { $add: ['$amount', '$penalty'] } } } },
  ]);
  const pendingAmount = pendingAgg[0]?.total || 0;

  res.status(200).json({
    success: true,
    data: {
      totalFlats,
      totalOwners,
      totalCollection,
      pendingAmount,
    },
  });
});

module.exports = { getDashboardStats };
