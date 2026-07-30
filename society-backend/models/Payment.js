const { DataTypes } = require('sequelize');
const sequelize = require('../config/db');
const Owner = require('./Owner');
const Bill = require('./Bill');
const Admin = require('./Admin');

const Payment = sequelize.define('Payment', {
  id: {
    type: DataTypes.INTEGER,
    autoIncrement: true,
    primaryKey: true,
  },
  ownerId: {
    type: DataTypes.INTEGER,
    allowNull: false,
    references: {
      model: Owner,
      key: 'id',
    },
  },
  billId: {
    type: DataTypes.INTEGER,
    allowNull: false,
    references: {
      model: Bill,
      key: 'id',
    },
  },
  amount: {
    type: DataTypes.DECIMAL(10, 2),
    allowNull: false,
    validate: {
      min: 0,
    },
  },
  method: {
    type: DataTypes.ENUM('cash', 'upi', 'card', 'netbanking', 'cheque', 'other'),
    defaultValue: 'cash',
  },
  transactionId: {
    type: DataTypes.STRING,
  },
  paymentDate: {
    type: DataTypes.DATE,
    defaultValue: DataTypes.NOW,
  },
  status: {
    type: DataTypes.ENUM('success', 'pending', 'failed'),
    defaultValue: 'success',
  },
  recordedBy: {
    type: DataTypes.INTEGER,
    allowNull: true,
    references: {
      model: Admin,
      key: 'id',
    },
  },
}, {
  tableName: 'payments',
  timestamps: true,
});

// Define relations
Owner.hasMany(Payment, { foreignKey: 'ownerId', onDelete: 'CASCADE' });
Payment.belongsTo(Owner, { foreignKey: 'ownerId' });

Bill.hasMany(Payment, { foreignKey: 'billId', onDelete: 'CASCADE' });
Payment.belongsTo(Bill, { foreignKey: 'billId' });

Admin.hasMany(Payment, { foreignKey: 'recordedBy', onDelete: 'SET NULL' });
Payment.belongsTo(Admin, { foreignKey: 'recordedBy' });

module.exports = Payment;