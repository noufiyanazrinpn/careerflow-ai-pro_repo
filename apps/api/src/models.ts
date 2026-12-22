import mongoose, { Schema } from "mongoose";

const userSchema = new Schema({
  name: { type: String, required: true, trim: true },
  email: { type: String, required: true, unique: true, lowercase: true, trim: true },
  passwordHash: { type: String, required: true }
}, { timestamps: true });

const jobSchema = new Schema({
  userId: { type: Schema.Types.ObjectId, ref: "User", required: true, index: true },
  company: { type: String, required: true, trim: true },
  title: { type: String, required: true, trim: true },
  location: { type: String, default: "" },
  employmentType: { type: String, default: "Full-time" },
  salary: { type: String, default: "" },
  description: { type: String, default: "" },
  url: { type: String, default: "" },
  status: { type: String, enum: ["saved", "applied", "interview", "offer", "rejected"], default: "saved" },
  appliedAt: { type: Date },
  notes: { type: String, default: "" }
}, { timestamps: true });

const resumeAnalysisSchema = new Schema({
  userId: { type: Schema.Types.ObjectId, ref: "User", required: true, index: true },
  jobTitle: String,
  matchScore: Number,
  summary: String,
  matchedSkills: [String],
  missingSkills: [String],
  recommendations: [String],
  provider: String,
  createdAt: { type: Date, default: Date.now }
});

export const User = mongoose.model("User", userSchema);
export const Job = mongoose.model("Job", jobSchema);
export const ResumeAnalysis = mongoose.model("ResumeAnalysis", resumeAnalysisSchema);
