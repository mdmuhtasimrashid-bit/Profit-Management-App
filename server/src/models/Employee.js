import mongoose from 'mongoose';

const EmployeeSchema = new mongoose.Schema(
  {
    name: {
      type: String,
      required: [true, 'Employee name is required'],
      trim: true
    },
    phoneNumber: {
      type: String,
      required: [true, 'Phone number is required'],
      trim: true
    },
    position: {
      type: String,
      required: [true, 'Position is required'],
      trim: true
    },
    commissionPerOrder: {
      type: Number,
      default: 0,
      min: [0, 'Commission cannot be negative']
    },
    hireDate: {
      type: Date,
      required: true,
      default: Date.now
    }
  },
  {
    timestamps: true
  }
);

EmployeeSchema.index({ name: 'text' });
EmployeeSchema.index({ position: 1 });

export default mongoose.model('Employee', EmployeeSchema);
