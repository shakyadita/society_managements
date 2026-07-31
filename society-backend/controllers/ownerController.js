const asyncHandler = require('express-async-handler');
const Owner = require('../models/Owner');

// @desc    Get all owners (Admin view)
// @route   GET /api/owners
const getOwners = asyncHandler(async (req, res) => {
  const owners = await Owner.findAll({
    attributes: { exclude: ['password'] }
  });
  res.status(200).json({
    success: true,
    data: owners,
  });
});

// @desc    Register / Add new owner (Admin action)
// @route   POST /api/owners
const createOwner = asyncHandler(async (req, res) => {
  const { name, email, phone, flatNumber, password } = req.body;

  if (!name || !email || !phone || !flatNumber || !password) {
    res.status(400);
    throw new Error('Please fill all required fields');
  }

  // Check if owner already exists
  const ownerExists = await Owner.findOne({ where: { email: email.toLowerCase().trim() } });
  if (ownerExists) {
    res.status(400);
    throw new Error('Owner with this email already exists');
  }

  const owner = await Owner.create({
    name,
    email: email.toLowerCase().trim(),
    phone,
    flatNumber,
    password, 
  });

  if (owner) {
    res.status(201).json({
      success: true,
      message: 'Owner added successfully',
      data: {
        id: owner.id,
        name: owner.name,
        email: owner.email,
        flatNumber: owner.flatNumber,
        phone: owner.phone,
      },
    });
  } else {
    res.status(400);
    throw new Error('Invalid owner data');
  }
});

// @desc    Delete an owner
// @route   DELETE /api/owners/:id
const deleteOwner = asyncHandler(async (req, res) => {
  const owner = await Owner.findByPk(req.params.id);

  if (!owner) {
    res.status(404);
    throw new Error('Owner not found');
  }

  await owner.destroy();
  res.status(200).json({ success: true, message: 'Owner removed' });
});

module.exports = { getOwners, createOwner, deleteOwner };