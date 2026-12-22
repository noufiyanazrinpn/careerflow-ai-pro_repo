import { configureStore, createSlice, PayloadAction } from "@reduxjs/toolkit";

export type JobStatus = "saved" | "applied" | "interview" | "offer" | "rejected";
export type Job = {
  _id: string; company: string; title: string; location?: string;
  status: JobStatus; updatedAt?: string; salary?: string;
};
type State = { token: string | null; user: { name: string; email: string } | null; jobs: Job[]; demo: boolean };
const initialState: State = {
  token: localStorage.getItem("cf_token"),
  user: JSON.parse(localStorage.getItem("cf_user") || "null"),
  jobs: [],
  demo: !localStorage.getItem("cf_token")
};
const slice = createSlice({
  name: "careerflow",
  initialState,
  reducers: {
    setSession(state, action: PayloadAction<{token:string; user:{name:string;email:string}}>) {
      state.token = action.payload.token; state.user = action.payload.user; state.demo = false;
      localStorage.setItem("cf_token", action.payload.token);
      localStorage.setItem("cf_user", JSON.stringify(action.payload.user));
    },
    logout(state) {
      state.token = null; state.user = null; state.demo = true; state.jobs = [];
      localStorage.removeItem("cf_token"); localStorage.removeItem("cf_user");
    },
    setJobs(state, action: PayloadAction<Job[]>) { state.jobs = action.payload; },
    addDemoJob(state, action: PayloadAction<Job>) { state.jobs.unshift(action.payload); }
  }
});
export const { setSession, logout, setJobs, addDemoJob } = slice.actions;
export const store = configureStore({ reducer: slice.reducer });
export type RootState = ReturnType<typeof store.getState>;
export type AppDispatch = typeof store.dispatch;
