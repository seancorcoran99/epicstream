import { Search, Bell, Play, Plus, ChevronRight, Tv2, Film, Library, Puzzle, Settings, UserCircle2, MonitorPlay } from "lucide-react";

const rows = [
  { title: "Continue watching", items: ["The next episode", "Pick up where you left off", "Your recent playback"] },
  { title: "Your library", items: ["Private collection", "Shared with you", "Recently added"] },
  { title: "Explore", items: ["Movies", "TV series", "Documentaries"] },
];

export default function Home() {
  return (
    <main className="shell">
      <aside className="sidebar">
        <a className="brand" href="#"><span className="brand-mark">E</span><span>EPIC<span className="accent">STREAM</span></span></a>
        <div className="nav-label">MENU</div>
        <a className="nav-item active" href="#"><MonitorPlay size={18}/> Home</a>
        <a className="nav-item" href="#discover"><Search size={18}/> Discover</a>
        <a className="nav-item" href="#library"><Library size={18}/> My library</a>
        <a className="nav-item" href="#providers"><Puzzle size={18}/> Sources & add-ons</a>
        <a className="nav-item" href="#settings"><Settings size={18}/> Settings</a>
        <div className="sidebar-bottom"><div className="avatar">G</div><div><strong>Guest profile</strong><small>Demo mode</small></div></div>
      </aside>

      <section className="main">
        <header className="topbar">
          <div className="mobile-brand">EPIC<span className="accent">STREAM</span></div>
          <div className="search"><Search size={17}/><span>Search movies, shows and your library</span><kbd>⌘ K</kbd></div>
          <button className="icon-button" aria-label="Notifications"><Bell size={19}/></button>
          <button className="profile-button"><UserCircle2 size={20}/> Profile</button>
        </header>

        <section className="hero">
          <div className="hero-content">
            <div className="eyebrow"><span className="live-dot"/> YOUR ENTERTAINMENT, TOGETHER</div>
            <h1>Everything you love.<br/><em>All in one place.</em></h1>
            <p>Discover great stories, bring your media together, and pick up watching on any screen.</p>
            <div className="hero-actions"><button className="primary"><Play size={17} fill="currentColor"/> Explore catalogue</button><button className="secondary"><Plus size={17}/> Add a source</button></div>
          </div>
          <div className="hero-art" aria-hidden="true"><div className="orb orb-one"/><div className="orb orb-two"/><div className="art-card card-back">EPIC<br/>STORIES</div><div className="art-card card-front"><span>YOUR NEXT<br/>FAVOURITE</span><b>IS WAITING</b></div></div>
          <div className="hero-foot"><span>EPICSTREAM</span><span>DISCOVER · COLLECT · WATCH</span></div>
        </section>

        <section className="quick-grid">
          <a className="quick-card" href="#discover"><span className="quick-icon"><Film/></span><span><b>Discover</b><small>Find something to watch</small></span><ChevronRight size={17}/></a>
          <a className="quick-card" href="#library"><span className="quick-icon"><Library/></span><span><b>Your libraries</b><small>Private and shared collections</small></span><ChevronRight size={17}/></a>
          <a className="quick-card" href="#providers"><span className="quick-icon"><Puzzle/></span><span><b>Connect sources</b><small>Manage authorised providers</small></span><ChevronRight size={17}/></a>
        </section>

        {rows.map((row, idx) => <section className="content-section" key={row.title} id={idx===1?"library":idx===2?"discover":undefined}>
          <div className="section-heading"><div><h2>{row.title}</h2><p>{idx===0?"Your viewing, ready when you are":idx===1?"Keep your collections organised":"Find your next great watch"}</p></div><a href="#">View all <ChevronRight size={15}/></a></div>
          <div className="tile-row">{row.items.map((item,i)=><div className={`tile tile-${idx}-${i}`} key={item}><div className="tile-symbol">{idx===0?<Play/>:idx===1?<Library/>:<Tv2/>}</div><div><b>{item}</b><small>{idx===0?"Connect your account to sync progress":idx===1?"Private or shared access":"Browse authorised catalogues"}</small></div></div>)}</div>
        </section>)}
        <footer><span>© 2026 EpicStream</span><span>Demo interface · Connect your backend to get started</span></footer>
      </section>
    </main>
  );
}
