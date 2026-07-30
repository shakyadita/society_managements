require('dotenv').config();
const bcrypt = require('bcryptjs');
const sequelize = require('./config/db');
const Admin = require('./models/Admin');

const seedAdmin = async () => {
  try {
    await sequelize.authenticate();
    console.log('Database connected successfully for seeding...');

    // Aadhi pasun admin aahe ka check kara
    const existingAdmin = await Admin.findOne({ 
      where: { email: process.env.DEFAULT_ADMIN_EMAIL || 'admin@suryaapartment.com' } 
    });

    if (existingAdmin) {
      console.log('Admin already exists in database!');
      process.exit();
    }

    // Password hash kara
    const salt = await bcrypt.genSalt(10);
    const hashedPassword = await bcrypt.hash(
      process.env.DEFAULT_ADMIN_PASSWORD || 'Admin@123', 
      salt
    );

    // Navin Admin create kara
    await Admin.create({
      name: process.env.DEFAULT_ADMIN_NAME || 'Society Admin',
      email: process.env.DEFAULT_ADMIN_EMAIL || 'admin@suryaapartment.com',
      password: hashedPassword,
    });

    console.log('✅ Default Admin created successfully!');
    console.log(`Email: ${process.env.DEFAULT_ADMIN_EMAIL || 'admin@suryaapartment.com'}`);
    console.log(`Password: ${process.env.DEFAULT_ADMIN_PASSWORD || 'Admin@123'}`);
    process.exit();
  } catch (error) {
    console.error('Seeding error:', error);
    process.exit(1);
  }
};

seedAdmin();