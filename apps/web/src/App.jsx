import { useEffect, useState } from "react";
import { Activity, ArrowDownRight, ArrowUpRight, Bell, Boxes, CheckCircle2, CircleDot, Clock3, MapPin, Package, Plus, Search, Truck } from "lucide-react";

const API = import.meta.env.VITE_API_URL || "http://localhost:8000";
const sampleOrders = [
  { tracking_code: "LG-8F21A4C0", customer_name: "Merveille K.", destination: "Gombe, Kinshasa", status: "in_transit", created_at: new Date().toISOString() },
  { tracking_code: "LG-2B90D1E7", customer_name: "Patrick M.", destination: "Limete, Kinshasa", status: "pending", created_at: new Date().toISOString() },
  { tracking_code: "LG-7C13F8A2", customer_name: "Sarah B.", destination: "Ngaliema, Kinshasa", status: "delivered", created_at: new Date().toISOString() },
  { tracking_code: "LG-5D44E9B1", customer_name: "Junior T.", destination: "Kasa-Vubu, Kinshasa", status: "in_transit", created_at: new Date().toISOString() },
];

const labels = { pending: "En attente", in_transit: "En transit", delivered: "Livrée", cancelled: "Annulée" };

export default function App() {
  const [orders, setOrders] = useState(sampleOrders);
  const [stats, setStats] = useState({ total_orders: 1284, delivered: 1092, in_transit: 142, pending: 50, delivery_rate: 85 });
  const [query, setQuery] = useState("");
  const [showForm, setShowForm] = useState(false);
  const [form, setForm] = useState({ customer_name: "", destination: "", description: "" });
  const [apiOnline, setApiOnline] = useState(false);

  async function refresh() {
    try {
      const [o, s] = await Promise.all([
        fetch(API + "/api/v1/orders"),
        fetch(API + "/api/v1/dashboard"),
      ]);
      if (!o.ok || !s.ok) throw new Error("API unavailable");
      setOrders(await o.json());
      setStats(await s.json());
      setApiOnline(true);
    } catch { setApiOnline(false); }
  }

  useEffect(() => { refresh(); }, []);

  async function submitOrder(e) {
    e.preventDefault();
    try {
      const response = await fetch(API + "/api/v1/orders", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(form),
      });
      if (!response.ok) throw new Error("Creation failed");
      setForm({ customer_name: "", destination: "", description: "" });
      setShowForm(false);
      refresh();
    } catch { alert("Impossible de joindre l'API. Vérifiez que le service FastAPI est démarré."); }
  }

  const visibleOrders = orders.filter(o =>
    [o.tracking_code, o.customer_name, o.destination].join(" ").toLowerCase().includes(query.toLowerCase())
  );

  const cards = [
    { label: "Commandes totales", value: stats.total_orders.toLocaleString("fr-FR"), note: "Toutes périodes", icon: Package, tone: "blue" },
    { label: "Livrées", value: stats.delivered.toLocaleString("fr-FR"), note: "Confirmées", icon: CheckCircle2, tone: "green" },
    { label: "En transit", value: stats.in_transit.toLocaleString("fr-FR"), note: "En cours", icon: Truck, tone: "orange" },
    { label: "En attente", value: stats.pending.toLocaleString("fr-FR"), note: "À traiter", icon: Clock3, tone: "purple" },
  ];

  return <div className="app-shell">
    <aside className="sidebar">
      <div className="brand"><div className="brand-mark"><Boxes size={22}/></div><div><strong>LogiTrack</strong><span>LOGISTICS PLATFORM</span></div></div>
      <div className="workspace-label">ESPACE DE TRAVAIL</div>
      <nav>
        <a className="nav-item active"><Activity size={18}/> Vue d'ensemble</a>
        <a className="nav-item"><Package size={18}/> Commandes <span className="nav-count">{stats.total_orders}</span></a>
        <a className="nav-item"><Truck size={18}/> Livraisons</a>
        <a className="nav-item"><MapPin size={18}/> Suivi colis</a>
      </nav>
      <div className="sidebar-bottom"><div className="help-card"><div className="help-icon"><CircleDot size={17}/></div><b>Centre d'assistance</b><p>Besoin d'aide pour vos opérations ?</p><button>Contacter le support</button></div><div className="profile"><div className="avatar">AD</div><div><b>Administrateur</b><span>Gestionnaire</span></div><span className="dots">•••</span></div></div>
    </aside>
    <main className="main-content">
      <header className="topbar"><div className="breadcrumb">Pages <span>/</span> <b>Vue d'ensemble</b></div><div className="top-actions"><span className={apiOnline ? "api-status online" : "api-status"}><i/> {apiOnline ? "API connectée" : "Mode aperçu"}</span><button className="icon-button" aria-label="Notifications"><Bell size={19}/><i/></button><div className="avatar small">AD</div></div></header>
      <section className="page-heading"><div><div className="eyebrow">MARDI 02 DÉCEMBRE 2026</div><h1>Vue d'ensemble</h1><p>Voici ce qui se passe dans vos opérations logistiques aujourd'hui.</p></div><button className="primary-button" onClick={() => setShowForm(!showForm)}><Plus size={17}/> Nouvelle commande</button></section>
      {showForm && <form className="order-form" onSubmit={submitOrder}><h3>Créer une commande</h3><input required placeholder="Nom du client" value={form.customer_name} onChange={e=>setForm({...form,customer_name:e.target.value})}/><input required placeholder="Destination" value={form.destination} onChange={e=>setForm({...form,destination:e.target.value})}/><input placeholder="Description du colis" value={form.description} onChange={e=>setForm({...form,description:e.target.value})}/><button className="primary-button">Enregistrer</button></form>}
      <div className="section-title"><h2>Indicateurs clés</h2><span>Actualisation en direct lorsque l'API est disponible</span></div>
      <div className="stats-grid">{cards.map((c) => <article className="stat-card" key={c.label}><div className="stat-top"><span>{c.label}</span><div className={"stat-icon "+c.tone}><c.icon size={19}/></div></div><strong>{c.value}</strong><div className="stat-foot"><span className="trend"><ArrowUpRight size={14}/>{c.note}</span><span>Ce mois</span></div></article>)}</div>
      <section className="panel"><div className="panel-heading"><div><h2>Commandes récentes</h2><p>Suivez l'évolution de vos dernières expéditions.</p></div><button className="outline-button">Voir toutes les commandes <ArrowUpRight size={15}/></button></div><div className="table-toolbar"><div className="search-box"><Search size={17}/><input placeholder="Rechercher une commande..." value={query} onChange={e=>setQuery(e.target.value)}/></div><span>{visibleOrders.length} résultat(s)</span></div><div className="table-wrap"><table><thead><tr><th>RÉFÉRENCE</th><th>CLIENT</th><th>DESTINATION</th><th>STATUT</th><th>DATE</th></tr></thead><tbody>{visibleOrders.map((o,i)=><tr key={o.id || o.tracking_code}><td className="tracking">{o.tracking_code}</td><td className="customer"><span className="customer-avatar">{(o.customer_name||"C").slice(0,1)}</span>{o.customer_name}</td><td>{o.destination}</td><td><span className={"status "+o.status}><i/>{labels[o.status] || o.status}</span></td><td>{new Date(o.created_at).toLocaleDateString("fr-FR")}</td></tr>)}</tbody></table>{visibleOrders.length===0 && <div className="empty">Aucune commande trouvée.</div>}</div></section>
      <footer>© 2026 LogiTrack <span>Smart Logistics & Delivery Management</span></footer>
    </main>
  </div>;
}
