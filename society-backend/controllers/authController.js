const asyncHandler = require('express-async-handler');
const Admin = require('../models/Admin');
const Owner = require('../models/Owner');
const generateToken = require('../utils/generateToken');
const { Op } = require('sequelize'); // Used to search by either email or flatNumber[cite: 2]

// @desc    Unified login for both Admin and Owner (Checks Flat Number / Email)
// @route   POST /api/login
// @access  Public
const login = asyncHandler(async (req, res) => {
  const { email, flatNumber, password } = req.body;

  // Identifier can be either the email or the flat number entered by the user[cite: 2]
  const identifier = (email || flatNumber || '').toString().toLowerCase().trim();

  if (!identifier || !password) {
    res.status(400);
    throw new Error('Email/Flat Number and password are required');
  }

  // 1. Try Admin First (Admins typically log in with email)[cite: 2]
  const admin = await Admin.findOne({ where: { email: identifier } });
  if (admin && (await admin.matchPassword(password))) {
    const token = generateToken(admin.id, 'admin');
    return res.status(200).json({
      success: true,
      message: 'Admin login successful',
      token,
      user: {
        id: admin.id,
        name: admin.name,
        email: admin.email,
        role: 'admin',
      },
    });
  }

  // 2. Try Owner (Owners can log in using either their Email or Flat Number)[cite: 2]
  const owner = await Owner.findOne({
    where: {
      [Op.or]: [
        { email: identifier },
        { flatNumber: identifier }
      ]
    }
  });

  if (owner) {
    // Check password securely (supports direct match or model's matchPassword method)
    let isPasswordMatched = false;
    try {
      if (owner.password === password) {
        isPasswordMatched = true;
      } else if (typeof owner.matchPassword === 'function') {
        isPasswordMatched = await owner.matchPassword(password);
      }
    } catch (err) {
      isPasswordMatched = (owner.password === password);
    }

    if (isPasswordMatched) {
      const token = generateToken(owner.id, 'owner');
      return res.status(200).json({
        success: true,
        message: 'Owner login successful',
        token,
        user: {
          id: owner.id,
          name: owner.name,
          email: owner.email,
          phone: owner.phone,
          flatNumber: owner.flatNumber,
          totalDue: owner.totalDue || 0,
          role: 'owner',
        },
      });
    }
  }

  // If nothing matches[cite: 2]
  res.status(401).json({
    success: false,
    message: 'Invalid Flat Number/Email or password',
  });
});

// @desc    Get currently logged-in user's profile (admin or owner)
// @route   GET /api/me
// @access  Private
const getMe = asyncHandler(async (req, res) => {
  // req.profile is a Sequelize instance, convert it using .toJSON()[cite: 2]
  const profileData = req.profile.toJSON ? req.profile.toJSON() : req.profile;
  
  res.status(200).json({
    success: true,
    user: { ...profileData, role: req.user.role },
  });
});

module.exports = { login, getMe };