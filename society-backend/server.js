require('dotenv').config();
const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const sequelize = require('./config/db');

// Import models so they get registered with Sequelize
require('./models/Admin');
require('./models/Owner');
require('./models/Bill');
require('./models/Complaint');
require('./models/Expense');
require('./models/Notice');
require('./models/Payment');

const { notFound, errorHandler } = require('./middleware/errorMiddleware');

// Route modules
const authRoutes = require('./routes/authRoutes');
const dashboardRoutes = require('./routes/dashboardRoutes');
const ownerRoutes = require('./routes/ownerRoutes');
const expenseRoutes = require('./routes/expenseRoutes');
const billRoutes = require('./routes/billRoutes');
const paymentRoutes = require('./routes/paymentRoutes');
const noticeRoutes = require('./routes/noticeRoutes');
const complaintRoutes = require('./routes/complaintRoutes');
const ownerSelfRoutes = require('./routes/ownerSelfRoutes');

const app = express();

// --- Global middleware ---
app.use(helmet());
app.use(
  cors({
    origin: process.env.CORS_ORIGIN === '*' ? true : process.env.CORS_ORIGIN?.split(','),
  })
);
app.use(express.json());
app.use(express.urlencoded({ extended: true }));
if (process.env.NODE_ENV !== 'test') {
  app.use(morgan('dev'));
}

// --- Health check ---
app.get('/', (req, res) => {
  res.json({ success: true, message: 'Surya Apartment API is running' });
});

// --- API Routes ---
app.use('/api', authRoutes);
app.use('/api', dashboardRoutes);
app.use('/api/owners', ownerRoutes);
app.use('/api/expenses', expenseRoutes);
app.use('/api/bills', billRoutes);
app.use('/api/payments', paymentRoutes);
app.use('/api/notices', noticeRoutes);
app.use('/api/complaints', complaintRoutes);
app.use('/api/owner', ownerSelfRoutes);

// --- Error handling (must be last) ---
app.use(notFound);
app.use(errorHandler);

const PORT = process.env.PORT || 5001;

// Database Connection & Server Start
sequelize.authenticate()
  .then(() => {
    console.log('PostgreSQL Database Connected Successfully.');
    return sequelize.sync({ alter: true }); 
  })
  .then(() => {
    console.log('Database synced successfully.');
    app.listen(PORT, () => {
      console.log(`Server running in ${process.env.NODE_ENV || 'development'} mode on port ${PORT}`);
    });
  })
  .catch((err) => {
    console.error('Unable to connect to the database:', err);
  });