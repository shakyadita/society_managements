// Run with: npm run seed:admin
// Creates the first Admin account from the DEFAULT_ADMIN_* values in .env
require('dotenv').config();
const connectDB = require('../config/db');
const Admin = require('../models/Admin');

const run = async () => {
  await connectDB();

  const email = process.env.DEFAULT_ADMIN_EMAIL;
  const existing = await Admin.findOne({ email });

  if (existing) {
    console.log(`Admin already exists for ${email}, skipping.`);
    process.exit(0);
  }

  const admin = await Admin.create({
    name: process.env.DEFAULT_ADMIN_NAME || 'Society Admin',
    email,
    password: process.env.DEFAULT_ADMIN_PASSWORD || 'Admin@123',
  });

  console.log('Admin created:');
  console.log(`  Email: ${admin.email}`);
  console.log(`  Password: ${process.env.DEFAULT_ADMIN_PASSWORD || 'Admin@123'} (change this after first login)`);
  process.exit(0);
};

run().catch((err) => {
  console.error(err);
  process.exit(1);
});
