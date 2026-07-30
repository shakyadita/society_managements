const asyncHandler = require('express-async-handler');
const Complaint = require('../models/Complaint');
const Owner = require('../models/Owner');

const getComplaints = asyncHandler(async (req, res) => {
  const filter = {};
  if (req.user.role === 'owner') {
    filter.ownerId = req.user.id;
  }

  const complaints = await Complaint.findAll({
    where: filter,
    include: [{ model: Owner, attributes: ['name', 'flatNumber'] }],
    order: [['createdAt', 'DESC']],
  });

  res.status(200).json({ success: true, count: complaints.length, data: complaints });
});

const addComplaint = asyncHandler(async (req, res) => {
  const { title, description, flat_no } = req.body;

  if (!title || !description || !flat_no) {
    res.status(400);
    throw new Error('Title, description and flat number are required');
  }

  const complaint = await Complaint.create({
    title,
    description,
    flat_no,
    ownerId: req.user.role === 'owner' ? req.user.id : null,
  });

  res.status(201).json({ success: true, message: 'Complaint submitted successfully', data: complaint });
});

const updateComplaintStatus = asyncHandler(async (req, res) => {
  const { status } = req.body;
  const allowed = ['Pending', 'In Progress', 'Resolved'];

  if (!status || !allowed.includes(status)) {
    res.status(400);
    throw new Error(`Status must be one of: ${allowed.join(', ')}`);
  }

  const complaint = await Complaint.findByPk(req.params.id);
  if (!complaint) {
    res.status(404);
    throw new Error('Complaint not found');
  }

  complaint.status = status;
  await complaint.save();

  res.status(200).json({ success: true, message: 'Complaint status updated', data: complaint });
});

const deleteComplaint = asyncHandler(async (req, res) => {
  const complaint = await Complaint.findByPk(req.params.id);
  if (!complaint) {
    res.status(404);
    throw new Error('Complaint not found');
  }
  await complaint.destroy();
  res.status(200).json({ success: true, message: 'Complaint removed' });
});

module.exports = { getComplaints, addComplaint, updateComplaintStatus, deleteComplaint };