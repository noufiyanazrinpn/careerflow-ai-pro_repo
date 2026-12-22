import express, { NextFunction, Request, Response } from "express";
import cors from "cors";
import helmet from "helmet";
import rateLimit from "express-rate-limit";
import mongoose from "mongoose";
import bcrypt from "bcryptjs";
import jwt from "jsonwebtoken";
import { z } from "zod";
import { env } from "./config.js";
import { User, Job, ResumeAnalysis } from "./models.js";
import { aiProvider } from "./ai.js";
import multer from "multer";
import { extractPdfText } from "./pdf.js";

const app = express();
const resumeUpload = multer({
  storage: multer.memoryStorage(),
  limits: {
    fileSize: 5 * 1024 * 1024,
    files: 1,
  },
  fileFilter: (_req, file, callback) => {
    if (
      file.mimetype !== "application/pdf" ||
      !file.originalname.toLowerCase().endsWith(".pdf")
    ) {
      return callback(new Error("Only PDF files are allowed."));
    }

    callback(null, true);
  },
});

app.use(helmet());
app.use(cors({ origin: env.CLIENT_URL.split(",").map(s => s.trim()), credentials: true }));
app.use(express.json({ limit: "1mb" }));
app.use("/api", rateLimit({ windowMs: 60_000, limit: 120, standardHeaders: true, legacyHeaders: false }));

type AuthRequest = Request & { userId?: string };
function auth(req: AuthRequest, res: Response, next: NextFunction) {
  const token = req.header("authorization")?.replace(/^Bearer\s+/i, "");
  if (!token) return res.status(401).json({ message: "Authentication required." });
  try {
    const payload = jwt.verify(token, env.JWT_SECRET) as { sub: string };
    req.userId = payload.sub;
    next();
  } catch {
    return res.status(401).json({ message: "Invalid or expired token." });
  }
}
const asyncRoute = (fn: (req: AuthRequest, res: Response) => Promise<unknown>) =>
  (req: AuthRequest, res: Response, next: NextFunction) => { void fn(req, res).catch(next); };

app.get("/api/v1/health", (_req, res) => {
  const databaseConnected = mongoose.connection.readyState === 1;

  return res.status(databaseConnected ? 200 : 503).json({
    status: databaseConnected ? "ok" : "degraded",
    service: "CareerFlow AI API",
    database: databaseConnected ? "connected" : "disconnected"
  });
});

app.post("/api/v1/auth/register", asyncRoute(async (req, res) => {
  const input = z.object({
    name: z.string().min(2).max(80),
    email: z.string().email(),
    password: z.string().min(8).max(100)
  }).parse(req.body);
  const email = input.email.toLowerCase();
  if (await User.findOne({ email })) return res.status(409).json({ message: "An account with this email already exists." });
  const passwordHash = await bcrypt.hash(input.password, 12);
  const user = await User.create({ name: input.name, email, passwordHash });
  const token = jwt.sign({}, env.JWT_SECRET, { subject: String(user._id), expiresIn: env.JWT_EXPIRES_IN as jwt.SignOptions["expiresIn"] });
  return res.status(201).json({ token, user: { id: user.id, name: user.name, email: user.email } });
}));

app.post("/api/v1/auth/login", asyncRoute(async (req, res) => {
  const input = z.object({ email: z.string().email(), password: z.string().min(1) }).parse(req.body);
  const user = await User.findOne({ email: input.email.toLowerCase() });
  if (!user || !(await bcrypt.compare(input.password, user.passwordHash))) {
    return res.status(401).json({ message: "Email or password is incorrect." });
  }
  const token = jwt.sign({}, env.JWT_SECRET, { subject: String(user._id), expiresIn: env.JWT_EXPIRES_IN as jwt.SignOptions["expiresIn"] });
  return res.json({ token, user: { id: user.id, name: user.name, email: user.email } });
}));

app.get("/api/v1/auth/me", auth, asyncRoute(async (req, res) => {
  const user = await User.findById(req.userId).select("name email");
  if (!user) return res.status(404).json({ message: "User not found." });
  return res.json({ user: { id: user.id, name: user.name, email: user.email } });
}));

app.get("/api/v1/jobs", auth, asyncRoute(async (req, res) => {
  const jobs = await Job.find({ userId: req.userId }).sort({ updatedAt: -1 });
  return res.json(jobs);
}));

app.post("/api/v1/jobs", auth, asyncRoute(async (req, res) => {
  const input = z.object({
    company: z.string().min(1).max(120),
    title: z.string().min(1).max(120),
    location: z.string().max(120).optional(),
    employmentType: z.string().optional(),
    salary: z.string().optional(),
    description: z.string().max(20000).optional(),
    url: z.string().url().or(z.literal("")).optional(),
    status: z.enum(["saved", "applied", "interview", "offer", "rejected"]).optional(),
    notes: z.string().max(5000).optional()
  }).parse(req.body);
  const job = await Job.create({ ...input, userId: req.userId });
  return res.status(201).json(job);
}));

app.patch("/api/v1/jobs/:id", auth, asyncRoute(async (req, res) => {
  const input = z.object({
    company: z.string().min(1).max(120).optional(),
    title: z.string().min(1).max(120).optional(),
    location: z.string().max(120).optional(),
    employmentType: z.string().optional(),
    salary: z.string().optional(),
    description: z.string().max(20000).optional(),
    url: z.string().url().or(z.literal("")).optional(),
    status: z.enum(["saved", "applied", "interview", "offer", "rejected"]).optional(),
    notes: z.string().max(5000).optional()
  }).parse(req.body);
  const job = await Job.findOneAndUpdate({ _id: req.params.id, userId: req.userId }, input, { new: true, runValidators: true });
  if (!job) return res.status(404).json({ message: "Job not found." });
  return res.json(job);
}));

app.delete("/api/v1/jobs/:id", auth, asyncRoute(async (req, res) => {
  const job = await Job.findOneAndDelete({ _id: req.params.id, userId: req.userId });
  if (!job) return res.status(404).json({ message: "Job not found." });
  return res.status(204).send();
}));

app.get("/api/v1/analytics/overview", auth, asyncRoute(async (req, res) => {
  const [total, applied, interviews, offers, rejected] = await Promise.all([
    Job.countDocuments({ userId: req.userId }),
    Job.countDocuments({ userId: req.userId, status: "applied" }),
    Job.countDocuments({ userId: req.userId, status: "interview" }),
    Job.countDocuments({ userId: req.userId, status: "offer" }),
    Job.countDocuments({ userId: req.userId, status: "rejected" })
  ]);
  return res.json({ total, applied, interviews, offers, rejected });
}));

app.post("/api/v1/ai/resume-analysis", auth, asyncRoute(async (req, res) => {
  const input = z.object({
    resumeText: z.string().min(80).max(20000),
    jobDescription: z.string().min(40).max(12000),
    jobTitle: z.string().max(120).optional()
  }).parse(req.body);
  const result = await aiProvider.analyzeResume(input.resumeText, input.jobDescription);
  const saved = await ResumeAnalysis.create({ ...result, jobTitle: input.jobTitle || "", userId: req.userId, provider: env.AI_BASE_URL });
  return res.status(201).json(saved);
}));

app.get("/api/v1/ai/analyses", auth, asyncRoute(async (req, res) => {
  const items = await ResumeAnalysis.find({ userId: req.userId }).sort({ createdAt: -1 }).limit(30);
  return res.json(items);
}));


app.post(
  "/api/v1/ai/resume-upload",
  auth,
  (req, res, next) => {
    resumeUpload.single("resume")(req, res, (error) => {
      if (error instanceof multer.MulterError) {
        if (error.code === "LIMIT_FILE_SIZE") {
          return res.status(413).json({
            message: "PDF must be 5 MB or smaller.",
          });
        }

        return res.status(400).json({
          message: "Invalid file upload.",
        });
      }

      if (error) {
        return res.status(400).json({
          message: error.message,
        });
      }

      next();
    });
  },
  asyncRoute(async (req, res) => {
    if (!req.file) {
      return res.status(400).json({
        message: "Please upload a PDF resume.",
      });
    }

    // Check the PDF file signature.
    const signature = req.file.buffer.subarray(0, 5).toString();

    if (signature !== "%PDF-") {
      return res.status(400).json({
        message: "The uploaded file is not a valid PDF.",
      });
    }

    const resumeText = await extractPdfText(req.file.buffer);

    if (resumeText.length < 80) {
      return res.status(400).json({
        message: "The PDF does not contain enough readable resume text.",
      });
    }

    if (resumeText.length > 20000) {
      return res.status(400).json({
        message: "Extracted resume text exceeds the 20,000 character limit.",
      });
    }

    return res.json({
      message: "Resume text extracted successfully.",
      resumeText,
      characterCount: resumeText.length,
    });
  }),
);

app.use((err: unknown, _req: Request, res: Response, _next: NextFunction) => {
  if (err instanceof z.ZodError) return res.status(400).json({ message: "Invalid request.", issues: err.issues });
  console.error(err);
  return res.status(500).json({ message: err instanceof Error ? err.message : "Internal server error." });
});

async function start() {
  await mongoose.connect(env.MONGODB_URI);
  app.listen(env.PORT, () => console.log(`CareerFlow API listening at http://localhost:${env.PORT}`));
}
start().catch(err => { console.error("Failed to start API:", err); process.exit(1); });
