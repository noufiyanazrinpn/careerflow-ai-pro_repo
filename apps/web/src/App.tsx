import { ReactNode, useEffect, useMemo, useState } from "react";
import { useDispatch, useSelector } from "react-redux";
import {
  Activity, ArrowDownRight, ArrowUpRight, Bell, BriefcaseBusiness, Check,
  ChevronDown, CircleHelp, FileText, Filter, LayoutDashboard, LogOut,
  Menu, Plus, Search, Settings, Sparkles, Target, TrendingUp, Users,
  X, CalendarDays, MapPin, MoreHorizontal, BrainCircuit, Trash2
} from "lucide-react";
import { Area, AreaChart, CartesianGrid, ResponsiveContainer, Tooltip, XAxis, YAxis } from "recharts";
import api from "./api";
import { addDemoJob, Job, JobStatus, logout, RootState, setJobs, setSession } from "./store";

const demoJobs: Job[] = [
  {_id:"d1", company:"Nexa Technologies", title:"Frontend Developer", location:"Dubai, UAE", status:"interview", salary:"AED 8k–10k", updatedAt:"2026-12-18"},
  {_id:"d2", company:"Orbit Digital", title:"MERN Stack Developer", location:"Abu Dhabi, UAE", status:"applied", salary:"AED 7k–9k", updatedAt:"2026-12-17"},
  {_id:"d3", company:"CloudNine Labs", title:"React Developer", location:"Remote", status:"saved", salary:"AED 6k–8k", updatedAt:"2026-12-16"},
  {_id:"d4", company:"Vertex Systems", title:"Software Engineer", location:"Dubai, UAE", status:"rejected", salary:"Not disclosed", updatedAt:"2026-12-12"},
  {_id:"d5", company:"PixelCraft", title:"Junior Full Stack Developer", location:"Sharjah, UAE", status:"offer", salary:"AED 7k–9k", updatedAt:"2026-12-10"}
];
const chartData = [
  {week:"W1",applications:3,interviews:0},{week:"W2",applications:5,interviews:1},
  {week:"W3",applications:4,interviews:2},{week:"W4",applications:8,interviews:2},
  {week:"W5",applications:6,interviews:3},{week:"W6",applications:9,interviews:4}
];
const statusLabel: Record<JobStatus,string> = {saved:"Saved",applied:"Applied",interview:"Interview",offer:"Offer",rejected:"Rejected"};
const statusClass: Record<JobStatus,string> = {saved:"status-saved",applied:"status-applied",interview:"status-interview",offer:"status-offer",rejected:"status-rejected"};

type Analytics = {
  total: number;
  applied: number;
  interviews: number;
  offers: number;
  rejected: number;
};

const emptyAnalytics: Analytics = {
  total: 0,
  applied: 0,
  interviews: 0,
  offers: 0,
  rejected: 0
};

export default function App() {
  const dispatch = useDispatch();
  const {token,user,jobs,demo} = useSelector((s:RootState)=>s);
  const [page,setPage] = useState("Overview");
  const [query,setQuery] = useState("");
  const [showModal,setShowModal] = useState(false);
  const [showAuth,setShowAuth] = useState(false);
  const [menuOpen,setMenuOpen] = useState(false);
  const [notice,setNotice] = useState("");
  const [aiResult,setAiResult] = useState<any>(null);
  const [aiLoading,setAiLoading] = useState(false);
  const [analytics, setAnalytics] = useState<Analytics>(emptyAnalytics);

  useEffect(() => {
  if (token) {
    Promise.all([
      api.get("/jobs"),
      api.get("/analytics/overview")
    ])
      .then(([jobsResponse, analyticsResponse]) => {
        dispatch(setJobs(jobsResponse.data));
        setAnalytics(analyticsResponse.data);
      })
      .catch(() => {
        setNotice("Could not load your dashboard data. Please try again.");
      });
  } else {
    dispatch(setJobs(demoJobs));
    setAnalytics(emptyAnalytics);
  }
}, [token, dispatch]);

  const stats = demo
  ? {
      total: jobs.length,
      applied: jobs.filter(j => j.status === "applied").length,
      interviews: jobs.filter(j => j.status === "interview").length,
      offers: jobs.filter(j => j.status === "offer").length,
      rejected: jobs.filter(j => j.status === "rejected").length
    }
  : analytics;

  const filtered = jobs.filter(j=>(j.title+" "+j.company).toLowerCase().includes(query.toLowerCase()));

  async function refreshAnalytics() {
  if (!token) return;

  try {
    const response = await api.get("/analytics/overview");
    setAnalytics(response.data);
  } catch {
    setNotice("Could not refresh dashboard analytics.");
  }
}

  async function saveJob(data:{company:string;title:string;location:string;status:JobStatus}) {
    try {
      if(token) {
        const r=await api.post("/jobs",data);
        dispatch(setJobs([r.data,...jobs]));
      } else {
        dispatch(addDemoJob({_id:crypto.randomUUID(),...data,updatedAt:new Date().toISOString()}));
      }
      setShowModal(false); setNotice("Application added successfully.");
    } catch { setNotice("Unable to save application. Please try again."); }
  }
  async function changeStatus(job:Job,status:JobStatus) {
    if(token) {
      try { const r=await api.patch(`/jobs/${job._id}`,{status}); dispatch(setJobs(jobs.map(j=>j._id===job._id?r.data:j))); }
      catch { setNotice("Could not update application."); }
    } else dispatch(setJobs(jobs.map(j=>j._id===job._id?{...j,status}:j)));
  }
  async function deleteJob(job:Job) {
    if(token) {
      try { await api.delete(`/jobs/${job._id}`); } catch { setNotice("Could not delete application."); return; }
    }
    dispatch(setJobs(jobs.filter(j=>j._id!==job._id)));
  }
  async function analyze() {
    if(!token) { setShowAuth(true); return; }
    const resumeText=prompt("Paste your resume text (at least 80 characters):");
    if(!resumeText) return;
    const jobDescription=prompt("Paste the target job description (at least 40 characters):");
    if(!jobDescription) return;
    setAiLoading(true); setAiResult(null);
    try { const r=await api.post("/ai/resume-analysis",{resumeText,jobDescription,jobTitle:"Target role"}); setAiResult(r.data); setPage("AI Studio"); }
    catch(e:any) { setNotice(e?.response?.data?.message || "AI analysis failed. Check API key and provider configuration."); }
    finally { setAiLoading(false); }
  }
  async function authenticate(email:string,password:string,name?:string) {
    try {
      const r=await api.post(name?"/auth/register":"/auth/login",name?{name,email,password}:{email,password});
      dispatch(setSession(r.data)); setShowAuth(false); setNotice("Welcome to CareerFlow AI.");
    } catch(e:any) { setNotice(e?.response?.data?.message || "Authentication failed."); }
  }

  const nav = [
    {label:"WORKSPACE",items:[["Overview",LayoutDashboard],["Applications",BriefcaseBusiness],["AI Studio",Sparkles],["Resume",FileText],["Interviews",CalendarDays]]},
    {label:"INSIGHTS",items:[["Analytics",TrendingUp],["Career profile",Users]]}
  ] as const;

  return <div className="app-shell">
    <aside className={`sidebar ${menuOpen?"sidebar-open":""}`}>
      <div className="brand"><div className="brand-mark"><Sparkles size={19}/></div><span>careerflow<span className="brand-ai">.ai</span></span><button className="mobile-close icon-btn" onClick={()=>setMenuOpen(false)}><X size={18}/></button></div>
      <div className="workspace-switch"><div className="avatar avatar-purple">CF</div><div><strong>Personal workspace</strong><small>Free plan</small></div><ChevronDown size={15}/></div>
      <nav>{nav.map(group=><div className="nav-group" key={group.label}><p>{group.label}</p>{group.items.map(([label,Icon])=><button key={label} className={`nav-link ${page===label?"active":""}`} onClick={()=>{setPage(label);setMenuOpen(false);}}><Icon size={18}/>{label}{label==="AI Studio"&&<span className="nav-new">NEW</span>}</button>)}</div>)}</nav>
      <div className="sidebar-bottom"><div className="upgrade-card"><div className="upgrade-icon"><Sparkles size={17}/></div><strong>Make your next move</strong><p>Get clearer insights into your career journey.</p><button onClick={()=>setPage("AI Studio")}>Explore AI Studio <ArrowUpRight size={14}/></button></div><button className="nav-link"><Settings size={18}/>Settings</button><button className="nav-link"><CircleHelp size={18}/>Help & support</button><div className="profile-mini"><div className="avatar avatar-green">{user?.name?.slice(0,1).toUpperCase()||"A"}</div><div><strong>{user?.name||"Alex Morgan"}</strong><small>{user?.email||"alex@example.com"}</small></div><button className="icon-btn" title="Log out" onClick={()=>{dispatch(logout());setNotice("Signed out.");}}><LogOut size={16}/></button></div></div>
    </aside>
    {menuOpen&&<div className="mobile-scrim" onClick={()=>setMenuOpen(false)}/>}
    <main className="main-area">
      <header className="topbar"><div className="topbar-left"><button className="icon-btn mobile-menu" onClick={()=>setMenuOpen(true)}><Menu size={20}/></button><div className="breadcrumb">Workspace <span>/</span> <strong>{page}</strong></div></div><div className="topbar-actions"><div className="search-box"><Search size={16}/><input placeholder="Search anything..." value={query} onChange={e=>setQuery(e.target.value)}/><kbd>⌘ K</kbd></div><button className="icon-btn notification"><Bell size={19}/><i/></button>{token?<div className="avatar avatar-green">{user?.name?.slice(0,1).toUpperCase()}</div>:<button className="btn btn-outline btn-small" onClick={()=>setShowAuth(true)}>Sign in</button>}</div></header>
      <div className="content">
        <div className="welcome-row"><div><div className="eyebrow"><span className="eyebrow-dot"/> YOUR CAREER, IN FLOW</div><h1>{page==="Overview"?"Good morning, "+(user?.name?.split(" ")[0]||"Alex")+".":page}</h1><p className="page-subtitle">{page==="Overview"?"Here's what's happening with your job search.":page==="Applications"?"Keep every opportunity moving forward.":page==="AI Studio"?"Turn your experience into your next opportunity.":"Your career journey, made clearer."}</p></div><button className="btn btn-primary" onClick={()=>setShowModal(true)}><Plus size={17}/> Add application</button></div>
        {demo&&<div className="demo-banner"><Sparkles size={16}/><span><strong>You're exploring demo mode.</strong> Your sample data is stored only in this session. Create an account to save applications to MongoDB.</span><button onClick={()=>setShowAuth(true)}>Create free account <ArrowUpRight size={14}/></button></div>}
        {notice&&<div className="notice"><span>{notice}</span><button onClick={()=>setNotice("")}><X size={15}/></button></div>}
        {page==="AI Studio"?<section className="ai-page"><div className="ai-hero"><div className="ai-orb"><BrainCircuit size={30}/></div><div><span className="eyebrow">CAREER INTELLIGENCE</span><h2>Your next move, made smarter.</h2><p>Get a clear picture of how your experience aligns with the roles you want.</p></div></div><div className="ai-action-card"><div className="card-icon purple"><Sparkles size={20}/></div><div className="ai-action-copy"><h3>Resume match analysis</h3><p>Compare your resume against a job description to uncover strengths, gaps and actionable next steps.</p><button className="btn btn-primary" disabled={aiLoading} onClick={analyze}>{aiLoading?"Analyzing…":"Start an analysis"} <ArrowUpRight size={16}/></button></div><div className="ai-decoration"><Target size={68}/></div></div>{aiResult&&<div className="panel ai-result"><div className="panel-heading"><div><h3>Analysis results</h3><p>AI-generated guidance. Review before making changes.</p></div><span className="score">{aiResult.matchScore}% match</span></div><p>{aiResult.summary}</p><div className="skill-columns"><div><h4>Matched skills</h4>{aiResult.matchedSkills?.map((s:string)=><span className="skill-chip good" key={s}>{s}</span>)}</div><div><h4>Skills to strengthen</h4>{aiResult.missingSkills?.map((s:string)=><span className="skill-chip missing" key={s}>{s}</span>)}</div></div><h4>Recommendations</h4><ul>{aiResult.recommendations?.map((s:string)=><li key={s}>{s}</li>)}</ul></div>}</section>:page==="Resume"?<div className="panel empty-panel"><div className="empty-icon"><FileText size={25}/></div><h3>Your resume workspace</h3><p>Resume file upload and version management are planned for the next release. You can already run a text-based analysis in AI Studio.</p><button className="btn btn-primary" onClick={()=>setPage("AI Studio")}>Open AI Studio</button></div>:page==="Interviews"?<div className="panel empty-panel"><div className="empty-icon"><CalendarDays size={25}/></div><h3>Interview preparation</h3><p>Interview scheduling and AI mock interviews are on the product roadmap. Track interview-stage applications from your Applications page.</p><button className="btn btn-primary" onClick={()=>setPage("Applications")}>View applications</button></div>:page==="Career profile"?<div className="panel empty-panel"><div className="empty-icon"><Users size={25}/></div><h3>Your career profile</h3><p>Keep your professional headline, skills and preferences ready for upcoming opportunities.</p><span className="coming-pill">Profile editor coming next</span></div>:page==="Analytics"?<div className="panel"><div className="panel-heading"><div><h3>Application insights</h3><p>Your activity over the last six weeks</p></div></div><div className="chart-wrap"><ResponsiveContainer width="100%" height="100%"><AreaChart data={chartData}><defs><linearGradient id="applicationFill" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stopColor="#7768e8" stopOpacity={.22}/><stop offset="95%" stopColor="#7768e8" stopOpacity={0}/></linearGradient></defs><CartesianGrid strokeDasharray="3 3" vertical={false} stroke="#edf0f5"/><XAxis dataKey="week" axisLine={false} tickLine={false}/><YAxis axisLine={false} tickLine={false}/><Tooltip/><Area type="monotone" dataKey="applications" stroke="#7768e8" strokeWidth={2.5} fill="url(#applicationFill)"/></AreaChart></ResponsiveContainer></div></div>:<>
          <div className="stats-grid"><Stat icon={<BriefcaseBusiness size={19}/>} label="Total applications" value={stats.total} change="+12.5%" tone="purple"/><Stat icon={<Activity size={19}/>} label="In progress" value={stats.applied+stats.interviews} change="Active" tone="blue"/><Stat icon={<CalendarDays size={19}/>} label="Interviews" value={stats.interviews} change="Keep going" tone="orange"/><Stat icon={<Target size={19}/>} label="Offers received" value={stats.offers} change="Your wins" tone="green"/></div>
          <div className="dashboard-grid"><section className="panel activity-panel"><div className="panel-heading"><div><h3>Application activity</h3><p>Your application momentum over time</p></div><button className="select-like">Last 6 weeks <ChevronDown size={14}/></button></div><div className="chart-wrap"><ResponsiveContainer width="100%" height="100%"><AreaChart data={chartData}><defs><linearGradient id="fill" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stopColor="#7768e8" stopOpacity={.20}/><stop offset="100%" stopColor="#7768e8" stopOpacity={0}/></linearGradient></defs><CartesianGrid strokeDasharray="3 3" vertical={false} stroke="#edf0f5"/><XAxis dataKey="week" axisLine={false} tickLine={false} tick={{fill:"#9aa1b2",fontSize:11}}/><YAxis axisLine={false} tickLine={false} tick={{fill:"#9aa1b2",fontSize:11}}/><Tooltip contentStyle={{border:"1px solid #edf0f5",borderRadius:12,boxShadow:"0 8px 30px #20243a12"}}/><Area type="monotone" dataKey="applications" stroke="#7768e8" strokeWidth={2.5} fill="url(#fill)"/></AreaChart></ResponsiveContainer></div><div className="chart-legend"><span><i className="legend-purple"/> Applications</span><span><i className="legend-gray"/> Weekly activity</span></div></section>
          <section className="panel progress-panel"><div className="panel-heading"><div><h3>Application progress</h3><p>Where things stand</p></div><button className="icon-btn"><MoreHorizontal size={19}/></button></div><div className="progress-ring-wrap"><div className="progress-ring"><div><strong>{stats.total?Math.round((stats.interviews+stats.offers)/stats.total*100):0}%</strong><small>Progressed</small></div></div></div><div className="progress-rows"><Progress label="Applied" count={stats.applied} total={stats.total} color="#8173e9"/><Progress label="Interview" count={stats.interviews} total={stats.total} color="#e7a34c"/><Progress label="Offers" count={stats.offers} total={stats.total} color="#38ad82"/><Progress label="Rejected" count={jobs.filter(j=>j.status==="rejected").length} total={stats.total} color="#e27b83"/></div></section></div>
          <section className="panel applications-panel"><div className="panel-heading"><div><h3>Recent applications</h3><p>Keep an eye on your latest opportunities</p></div><button className="text-btn" onClick={()=>setPage("Applications")}>View all <ArrowUpRight size={15}/></button></div><div className="table-toolbar"><div className="table-search"><Search size={15}/><input placeholder="Filter applications..." value={query} onChange={e=>setQuery(e.target.value)}/></div><button className="filter-btn"><Filter size={15}/> Filter</button></div><div className="table-scroll"><table><thead><tr><th>COMPANY / ROLE</th><th>LOCATION</th><th>STATUS</th><th>UPDATED</th><th></th></tr></thead><tbody>{filtered.slice(0,6).map(job=><tr key={job._id}><td><div className="company-cell"><div className="company-logo">{job.company.slice(0,1)}</div><div><strong>{job.title}</strong><small>{job.company}</small></div></div></td><td><span className="location-cell"><MapPin size={13}/>{job.location||"Not specified"}</span></td><td><select className={`status-select ${statusClass[job.status]}`} value={job.status} onChange={e=>changeStatus(job,e.target.value as JobStatus)}>{Object.entries(statusLabel).map(([v,l])=><option value={v} key={v}>{l}</option>)}</select></td><td className="date-cell">{job.updatedAt?new Date(job.updatedAt).toLocaleDateString("en",{month:"short",day:"numeric"}):"Today"}</td><td><button className="icon-btn delete-btn" title="Delete application" onClick={()=>deleteJob(job)}><Trash2 size={15}/></button></td></tr>)}</tbody></table>{filtered.length===0&&<div className="no-results">No applications found. Try another search.</div>}</div></section>
        </>}
        <footer className="footer"><span>© 2026 CareerFlow AI. Built for your next chapter.</span><span><span className="live-dot"/> All systems operational</span></footer>
      </div>
    </main>
    {showModal&&<JobModal onClose={()=>setShowModal(false)} onSave={saveJob}/>}
    {showAuth&&<AuthModal onClose={()=>setShowAuth(false)} onSubmit={authenticate}/>}
  </div>;
}
function Stat({icon,label,value,change,tone}:{icon:ReactNode;label:string;value:number;change:string;tone:string}) {
  return <div className="stat-card"><div className={`stat-icon ${tone}`}>{icon}</div><div className="stat-label">{label}</div><div className="stat-bottom"><strong>{value}</strong><span className={`stat-change ${tone}`}>{tone==="green"?<ArrowUpRight size={13}/>:<ArrowDownRight size={13}/>} {change}</span></div></div>;
}
function Progress({label,count,total,color}:{label:string;count:number;total:number;color:string}) {
  return <div className="progress-item"><div><span>{label}</span><strong>{count}</strong></div><div className="progress-track"><i style={{width:`${total?count/total*100:0}%`,background:color}}/></div></div>;
}
function JobModal({onClose,onSave}:{onClose:()=>void;onSave:(v:any)=>void}) {
  const [company,setCompany]=useState(""); const [title,setTitle]=useState(""); const [location,setLocation]=useState("Dubai, UAE"); const [status,setStatus]=useState<JobStatus>("saved");
  return <div className="modal-backdrop" onMouseDown={e=>e.target===e.currentTarget&&onClose()}><form className="modal" onSubmit={e=>{e.preventDefault();onSave({company,title,location,status});}}><div className="modal-head"><div><span className="eyebrow">NEW OPPORTUNITY</span><h2>Add an application</h2></div><button type="button" className="icon-btn" onClick={onClose}><X size={18}/></button></div><label>Company name<input required value={company} onChange={e=>setCompany(e.target.value)} placeholder="e.g. Acme Technologies"/></label><label>Job title<input required value={title} onChange={e=>setTitle(e.target.value)} placeholder="e.g. Frontend Developer"/></label><label>Location<input value={location} onChange={e=>setLocation(e.target.value)}/></label><label>Current status<select value={status} onChange={e=>setStatus(e.target.value as JobStatus)}>{Object.entries(statusLabel).map(([v,l])=><option value={v} key={v}>{l}</option>)}</select></label><div className="modal-actions"><button type="button" className="btn btn-outline" onClick={onClose}>Cancel</button><button className="btn btn-primary" type="submit">Save application</button></div></form></div>;
}
function AuthModal({onClose,onSubmit}:{onClose:()=>void;onSubmit:(email:string,password:string,name?:string)=>void}) {
  const [register,setRegister]=useState(true); const [name,setName]=useState(""); const [email,setEmail]=useState(""); const [password,setPassword]=useState("");
  return <div className="modal-backdrop"><form className="modal" onSubmit={e=>{e.preventDefault();onSubmit(email,password,register?name:undefined);}}><div className="modal-head"><div><span className="eyebrow">YOUR CAREER WORKSPACE</span><h2>{register?"Create your account":"Welcome back"}</h2></div><button type="button" className="icon-btn" onClick={onClose}><X size={18}/></button></div>{register&&<label>Full name<input required value={name} onChange={e=>setName(e.target.value)} placeholder="Your name"/></label>}<label>Email address<input type="email" required value={email} onChange={e=>setEmail(e.target.value)} placeholder="you@example.com"/></label><label>Password<input type="password" minLength={8} required value={password} onChange={e=>setPassword(e.target.value)} placeholder="At least 8 characters"/></label><button className="btn btn-primary full-btn">{register?"Create account":"Sign in"}</button><p className="auth-switch">{register?"Already have an account?":"New to CareerFlow?"} <button type="button" onClick={()=>setRegister(!register)}>{register?"Sign in":"Create account"}</button></p></form></div>;
}
