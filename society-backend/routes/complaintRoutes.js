const express = require('express');
const router = express.Router();
const {
  getComplaints,
  addComplaint,
  updateComplaintStatus,
  deleteComplaint,
} = require('../controllers/complaintController');
const { protect, adminOnly } = require('../middleware/authMiddleware');

// GET /api/complaints  -> admin sees all, owner sees only their own
// POST /api/complaints -> matches ApiService.addComplaint()
router.route('/').get(protect, getComplaints).post(protect, addComplaint);

router.put('/:id', protect, adminOnly, updateComplaintStatus);
router.delete('/:id', protect, adminOnly, deleteComplaint);

module.exports = router;
