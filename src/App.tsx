import React, { useState, useEffect, useRef } from "react";
import { 
  Home, 
  Camera, 
  Receipt, 
  BarChart3, 
  Plus, 
  Search, 
  ChevronRight, 
  ChevronLeft,
  X,
  Share2,
  Edit2,
  Trash2,
  ArrowLeft,
  CheckCircle2,
  Calendar,
  Utensils,
  Car,
  ShoppingBag,
  Package,
  Gamepad2,
  MoreHorizontal,
  Smartphone,
  Laptop,
  Headphones,
  BookOpen,
  Shirt,
  ChefHat
} from "lucide-react";
import { motion, AnimatePresence } from "motion/react";
import { api } from "./services/api";
import { Item, Expense, Stats } from "./types";
import { PieChart, Pie, Cell, ResponsiveContainer, BarChart, Bar, XAxis, YAxis, Tooltip } from "recharts";
import { format, parseISO } from "date-fns";
import { GoogleGenAI } from "@google/genai";

// --- Components ---

const BottomNav = ({ activeTab, setActiveTab }: { activeTab: string; setActiveTab: (tab: string) => void }) => {
  const tabs = [
    { id: "home", label: "Home", icon: Home },
    { id: "camera", label: "Camera", icon: Camera },
    { id: "expense", label: "Expense", icon: Receipt },
    { id: "stats", label: "Stats", icon: BarChart3 },
  ];

  return (
    <nav className="fixed bottom-0 left-0 w-full h-20 bg-white/80 dark:bg-[#131313]/80 backdrop-blur-2xl flex justify-around items-center px-4 pb-4 border-t border-slate-200/20 z-50">
      {tabs.map((tab) => (
        <button
          key={tab.id}
          onClick={() => setActiveTab(tab.id)}
          className={`flex flex-col items-center justify-center transition-all active:scale-90 p-2 rounded-full ${
            activeTab === tab.id ? "text-[#FFB778] scale-110" : "text-slate-400 dark:text-slate-500"
          }`}
        >
          <tab.icon size={24} fill={activeTab === tab.id ? "currentColor" : "none"} />
          <span className="text-[11px] font-medium mt-1">{tab.label}</span>
        </button>
      ))}
    </nav>
  );
};

// --- Pages ---

const HomeScreen = ({ onNavigate }: { onNavigate: (page: string, params?: any) => void }) => {
  const [stats, setStats] = useState<Stats | null>(null);

  useEffect(() => {
    api.getStats().then(setStats);
  }, []);

  const categories = [
    { name: "衣橱", count: 42, icon: Shirt, color: "bg-blue-500" },
    { name: "办公用品", count: 18, icon: Laptop, color: "bg-amber-500" },
    { name: "厨具", count: 24, icon: ChefHat, color: "bg-rose-500" },
    { name: "电子设备", count: 12, icon: Smartphone, color: "bg-indigo-500" },
    { name: "书籍", count: 32, icon: BookOpen, color: "bg-emerald-500" },
    { name: "其他", count: 0, icon: Package, color: "bg-slate-500" },
  ];

  return (
    <div className="pt-24 px-6 max-w-2xl mx-auto pb-32">
      <header className="mb-8">
        <h2 className="text-[34px] font-bold tracking-tight leading-tight">我的物品</h2>
        <p className="text-slate-500 font-medium mt-1">共 {stats?.totalItems || 0} 件物品</p>
      </header>

      <section className="mb-10">
        <div className="relative group">
          <Search className="absolute left-4 top-1/2 -translate-y-1/2 text-slate-400" size={20} />
          <input
            className="w-full bg-slate-100 dark:bg-[#2A2A2A] border-none rounded-full py-3.5 pl-12 pr-4 text-[17px] focus:ring-2 focus:ring-[#FFB778]/20 transition-all placeholder:text-slate-400"
            placeholder="搜索物品..."
            type="text"
          />
        </div>
      </section>

      <section className="grid grid-cols-2 gap-4 mb-10">
        <div className="bg-white dark:bg-[#2A2A2A] p-6 rounded-[24px] shadow-sm flex flex-col justify-between aspect-square">
          <div className="w-12 h-12 bg-[#FFB778]/10 rounded-2xl flex items-center justify-center">
            <BarChart3 className="text-[#FFB778]" size={24} />
          </div>
          <div>
            <p className="text-slate-500 text-sm font-medium">本月新增</p>
            <h3 className="text-2xl font-bold mt-1">14 件</h3>
          </div>
        </div>
        <div className="bg-[#FFB778] p-6 rounded-[24px] shadow-sm flex flex-col justify-between aspect-square text-white">
          <div className="w-12 h-12 bg-white/20 rounded-2xl flex items-center justify-center">
            <Receipt size={24} />
          </div>
          <div>
            <p className="text-white/70 text-sm font-medium">总价值估算</p>
            <h3 className="text-2xl font-bold mt-1">¥{stats?.totalValue.toLocaleString() || 0}</h3>
          </div>
        </div>
      </section>

      <section className="bg-white dark:bg-[#2A2A2A] rounded-[24px] overflow-hidden shadow-sm">
        <div className="divide-y divide-slate-100 dark:divide-slate-800">
          {categories.map((cat) => (
            <div
              key={cat.name}
              onClick={() => onNavigate("itemList", { category: cat.name })}
              className="flex items-center justify-between p-4 hover:bg-slate-50 dark:hover:bg-[#353535] transition-colors cursor-pointer active:bg-slate-100"
            >
              <div className="flex items-center gap-4">
                <div className={`w-10 h-10 rounded-lg ${cat.color} flex items-center justify-center text-white`}>
                  <cat.icon size={22} />
                </div>
                <span className="text-[17px] font-medium">{cat.name}</span>
              </div>
              <div className="flex items-center gap-2">
                <span className="text-slate-500 text-[15px]">{cat.count}</span>
                <ChevronRight className="text-slate-300" size={20} />
              </div>
            </div>
          ))}
        </div>
      </section>

      <section className="mt-12 overflow-hidden rounded-[32px] relative h-48 group">
        <div className="absolute inset-0 bg-gradient-to-br from-[#FFB778] to-[#E8913A] opacity-90"></div>
        <div 
          className="absolute inset-0 bg-cover bg-center mix-blend-overlay opacity-40 transition-transform duration-700 group-hover:scale-110"
          style={{ backgroundImage: "url('https://images.unsplash.com/photo-1513519245088-0e12902e5a38?auto=format&fit=crop&q=80')" }}
        ></div>
        <div className="relative h-full flex flex-col justify-end p-8 text-white">
          <p className="text-sm font-semibold tracking-widest uppercase opacity-70">Tips</p>
          <h4 className="text-xl font-bold mt-2">整理您的生活，从记录开始。</h4>
        </div>
      </section>
    </div>
  );
};

const CameraScreen = ({ onNavigate }: { onNavigate: (page: string, params?: any) => void }) => {
  const videoRef = useRef<HTMLVideoElement>(null);
  const canvasRef = useRef<HTMLCanvasElement>(null);
  const [isAnalyzing, setIsAnalyzing] = useState(false);

  useEffect(() => {
    const startCamera = async () => {
      try {
        const stream = await navigator.mediaDevices.getUserMedia({ video: { facingMode: "environment" } });
        if (videoRef.current) {
          videoRef.current.srcObject = stream;
        }
      } catch (err) {
        console.error("Error accessing camera:", err);
      }
    };
    startCamera();
    return () => {
      if (videoRef.current?.srcObject) {
        (videoRef.current.srcObject as MediaStream).getTracks().forEach(track => track.stop());
      }
    };
  }, []);

  const captureAndAnalyze = async () => {
    if (!canvasRef.current || !videoRef.current) return;
    setIsAnalyzing(true);

    const context = canvasRef.current.getContext("2d");
    if (context) {
      context.drawImage(videoRef.current, 0, 0, canvasRef.current.width, canvasRef.current.height);
      const imageData = canvasRef.current.toDataURL("image/jpeg").split(",")[1];

      try {
        const ai = new GoogleGenAI({ apiKey: process.env.GEMINI_API_KEY });
        const response = await ai.models.generateContent({
          model: "gemini-3-flash-preview",
          contents: [
            {
              parts: [
                { text: "Identify the item in this image. Return JSON format with: name, category, sub_category, estimated_price (number), note (brief description). Categories should be one of: 衣橱, 办公用品, 厨具, 电子设备, 书籍, 其他." },
                { inlineData: { data: imageData, mimeType: "image/jpeg" } }
              ]
            }
          ],
          config: { responseMimeType: "application/json" }
        });

        const result = JSON.parse(response.text || "{}");
        onNavigate("result", { ...result, image_url: canvasRef.current.toDataURL("image/jpeg") });
      } catch (err) {
        console.error("AI Analysis failed:", err);
        // Fallback or error message
        onNavigate("result", { name: "Unknown Item", category: "其他", image_url: canvasRef.current.toDataURL("image/jpeg") });
      } finally {
        setIsAnalyzing(false);
      }
    }
  };

  return (
    <div className="fixed inset-0 bg-black z-[60] flex flex-col">
      <header className="absolute top-0 w-full z-50 flex items-center justify-between px-6 h-16 bg-black/30 backdrop-blur-md">
        <button onClick={() => onNavigate("home")} className="text-white active:scale-95 transition-transform">
          <X size={24} />
        </button>
        <div className="text-lg font-semibold tracking-tight text-white">Camera</div>
        <div className="w-8"></div>
      </header>

      <video 
        ref={videoRef} 
        autoPlay 
        playsInline 
        className="w-full h-full object-cover"
      />
      <canvas ref={canvasRef} width={640} height={480} className="hidden" />

      <div className="absolute inset-x-8 top-1/4 bottom-1/3 border-2 border-white/20 rounded-3xl pointer-events-none">
        <div className="absolute top-0 left-0 w-8 h-8 border-t-4 border-l-4 border-[#FFB778] rounded-tl-xl"></div>
        <div className="absolute top-0 right-0 w-8 h-8 border-t-4 border-r-4 border-[#FFB778] rounded-tr-xl"></div>
        <div className="absolute bottom-0 left-0 w-8 h-8 border-b-4 border-l-4 border-[#FFB778] rounded-bl-xl"></div>
        <div className="absolute bottom-0 right-0 w-8 h-8 border-b-4 border-r-4 border-[#FFB778] rounded-br-xl"></div>
      </div>

      <div className="absolute bottom-0 left-0 w-full h-40 flex items-center justify-center px-8 pb-10 bg-black/40 backdrop-blur-2xl">
        <button 
          onClick={captureAndAnalyze}
          disabled={isAnalyzing}
          className="w-20 h-20 rounded-full border-4 border-white flex items-center justify-center p-1 active:scale-95 transition-all disabled:opacity-50"
        >
          <div className="w-full h-full bg-white rounded-full flex items-center justify-center">
            {isAnalyzing && <div className="w-8 h-8 border-4 border-[#FFB778] border-t-transparent rounded-full animate-spin"></div>}
          </div>
        </button>
      </div>
    </div>
  );
};

const ItemListScreen = ({ category, onNavigate }: { category: string; onNavigate: (page: string, params?: any) => void }) => {
  const [items, setItems] = useState<Item[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    api.getItems(category).then((data) => {
      setItems(data);
      setLoading(false);
    });
  }, [category]);

  const totalSpent = items.reduce((sum, item) => sum + (item.price || 0), 0);

  return (
    <div className="pt-24 px-4 max-w-2xl mx-auto pb-32">
      <header className="fixed top-0 left-0 w-full z-50 bg-white/70 dark:bg-[#131313]/70 backdrop-blur-xl shadow-sm h-16 flex items-center justify-between px-6">
        <button onClick={() => onNavigate("home")} className="flex items-center gap-2 text-[#FFB778] active:scale-95 transition-transform">
          <ArrowLeft size={20} />
          <span className="font-medium">返回</span>
        </button>
        <h1 className="font-semibold tracking-tight">{category}</h1>
        <div className="flex items-center gap-4">
          <Search className="text-[#FFB778]" size={20} />
          <Plus className="text-[#FFB778]" size={20} onClick={() => onNavigate("camera")} />
        </div>
      </header>

      <section className="mb-10 p-6 bg-white dark:bg-[#2A2A2A] rounded-xl shadow-sm">
        <div className="flex justify-between items-end">
          <div>
            <p className="text-slate-500 text-sm font-medium mb-1">总支出 (本月)</p>
            <h2 className="text-3xl font-extrabold tracking-tight">¥{totalSpent.toLocaleString()}</h2>
          </div>
          <div className="text-right">
            <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-rose-100 text-rose-600">
              +12.5%
            </span>
            <p className="text-slate-400 text-[10px] mt-1">对比上月</p>
          </div>
        </div>
      </section>

      <div className="space-y-4">
        {loading ? (
          <div className="flex justify-center py-10">
            <div className="w-8 h-8 border-4 border-[#FFB778] border-t-transparent rounded-full animate-spin"></div>
          </div>
        ) : items.length === 0 ? (
          <div className="text-center py-20 text-slate-400">暂无物品</div>
        ) : (
          items.map((item) => (
            <div
              key={item.id}
              onClick={() => onNavigate("itemDetail", { id: item.id })}
              className="bg-white dark:bg-[#2A2A2A] rounded-xl p-4 flex items-center gap-4 shadow-sm hover:shadow-md transition-all cursor-pointer active:scale-[0.98]"
            >
              <div className="w-16 h-16 rounded-xl bg-slate-100 dark:bg-[#353535] overflow-hidden flex-shrink-0">
                <img src={item.image_url || "https://images.unsplash.com/photo-1523275335684-37898b6baf30?auto=format&fit=crop&q=80"} className="w-full h-full object-cover" />
              </div>
              <div className="flex-grow">
                <div className="flex justify-between items-start">
                  <h3 className="font-bold text-base">{item.name}</h3>
                  <span className="text-[#FFB778] font-bold text-lg">¥{item.price?.toLocaleString()}</span>
                </div>
                <p className="text-slate-500 text-sm mt-1">{item.created_at ? format(parseISO(item.created_at), "yyyy年MM月dd日") : "未知日期"}</p>
              </div>
            </div>
          ))
        )}
      </div>
    </div>
  );
};

const ResultScreen = ({ data, onNavigate }: { data: any; onNavigate: (page: string, params?: any) => void }) => {
  const [item, setItem] = useState<Item>({
    name: data.name || "",
    category: data.category || "其他",
    sub_category: data.sub_category || "",
    price: data.estimated_price || 0,
    image_url: data.image_url || "",
    note: data.note || "",
  });

  const handleSave = async () => {
    await api.createItem(item);
    onNavigate("home");
  };

  return (
    <div className="min-h-screen bg-slate-50 dark:bg-[#131313] pb-32">
      <header className="fixed top-0 w-full z-50 bg-white/80 dark:bg-[#131313]/80 backdrop-blur-md flex justify-between items-center px-6 h-16">
        <button onClick={() => onNavigate("camera")} className="text-slate-400 hover:bg-slate-100 dark:hover:bg-[#353535] p-2 rounded-full">
          <X size={24} />
        </button>
        <h1 className="text-[#FFB778] font-bold text-xl tracking-tight">识别结果</h1>
        <button className="text-slate-400 hover:bg-slate-100 dark:hover:bg-[#353535] p-2 rounded-full">
          <Share2 size={24} />
        </button>
      </header>

      <main className="max-w-2xl mx-auto px-6 pt-24 space-y-8">
        <section className="relative group">
          <div className="aspect-square w-full overflow-hidden rounded-[2rem] shadow-2xl">
            <img src={item.image_url} className="w-full h-full object-cover" />
          </div>
          <div className="absolute bottom-4 right-4 bg-white/60 dark:bg-black/60 backdrop-blur-md px-4 py-2 rounded-full flex items-center gap-2">
            <CheckCircle2 className="text-[#FFB778]" size={16} />
            <span className="text-xs font-bold text-[#FFB778] uppercase tracking-widest">AI Analyzed</span>
          </div>
        </section>

        <div className="space-y-4">
          <div className="bg-white dark:bg-[#2A2A2A] rounded-[1.5rem] p-6">
            <label className="block text-xs font-bold text-slate-400 uppercase tracking-widest mb-2">Item Name</label>
            <div className="flex items-center justify-between">
              <input 
                className="bg-transparent border-none p-0 text-2xl font-bold focus:ring-0 w-full" 
                type="text" 
                value={item.name}
                onChange={(e) => setItem({ ...item, name: e.target.value })}
              />
              <Edit2 className="text-[#FFB778] ml-4" size={20} />
            </div>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div className="bg-white dark:bg-[#2A2A2A] rounded-[1.5rem] p-6">
              <label className="block text-xs font-bold text-slate-400 uppercase tracking-widest mb-2">Category</label>
              <select 
                className="w-full bg-slate-50 dark:bg-[#353535] border-none rounded-xl py-3 px-4 focus:ring-2 focus:ring-[#FFB778]/20"
                value={item.category}
                onChange={(e) => setItem({ ...item, category: e.target.value })}
              >
                <option>衣橱</option>
                <option>办公用品</option>
                <option>厨具</option>
                <option>电子设备</option>
                <option>书籍</option>
                <option>其他</option>
              </select>
            </div>
            <div className="bg-white dark:bg-[#2A2A2A] rounded-[1.5rem] p-6">
              <label className="block text-xs font-bold text-slate-400 uppercase tracking-widest mb-2">Price</label>
              <input 
                className="w-full bg-slate-50 dark:bg-[#353535] border-none rounded-xl py-3 px-4 focus:ring-2 focus:ring-[#FFB778]/20" 
                type="number"
                value={item.price}
                onChange={(e) => setItem({ ...item, price: parseFloat(e.target.value) })}
              />
            </div>
          </div>

          <div className="bg-white dark:bg-[#2A2A2A] rounded-[1.5rem] p-6">
            <label className="block text-xs font-bold text-slate-400 uppercase tracking-widest mb-2">Description</label>
            <textarea 
              className="w-full bg-slate-50 dark:bg-[#353535] border-none rounded-xl py-3 px-4 focus:ring-2 focus:ring-[#FFB778]/20 resize-none" 
              rows={4}
              value={item.note}
              onChange={(e) => setItem({ ...item, note: e.target.value })}
            />
          </div>
        </div>
      </main>

      <div className="fixed bottom-0 left-0 w-full p-6 z-50">
        <div className="max-w-2xl mx-auto">
          <button 
            onClick={handleSave}
            className="w-full bg-gradient-to-br from-[#FFB778] to-[#E8913A] text-white font-bold text-lg py-5 rounded-full shadow-xl active:scale-95 transition-all"
          >
            保存 (Save)
          </button>
        </div>
      </div>
    </div>
  );
};

const ItemDetailScreen = ({ id, onNavigate }: { id: number; onNavigate: (page: string, params?: any) => void }) => {
  const [item, setItem] = useState<Item | null>(null);

  useEffect(() => {
    api.getItem(id).then(setItem);
  }, [id]);

  const handleDelete = async () => {
    if (confirm("确定要删除这个物品吗？")) {
      await api.deleteItem(id);
      onNavigate("home");
    }
  };

  if (!item) return null;

  return (
    <div className="min-h-screen bg-slate-50 dark:bg-[#131313] pb-32">
      <header className="fixed top-0 w-full z-50 flex items-center justify-between px-6 h-16 bg-white/70 dark:bg-[#131313]/70 backdrop-blur-md">
        <button onClick={() => onNavigate("home")} className="w-10 h-10 flex items-center justify-center rounded-full bg-white dark:bg-[#2A2A2A] text-[#FFB778] active:scale-90 transition-transform">
          <ArrowLeft size={20} />
        </button>
        <h1 className="font-bold text-lg tracking-tight">物品详情</h1>
        <button className="w-10 h-10 flex items-center justify-center rounded-full bg-white dark:bg-[#2A2A2A] text-[#FFB778] active:scale-90 transition-transform">
          <Share2 size={20} />
        </button>
      </header>

      <main className="pb-32">
        <section className="relative w-full h-[397px] overflow-hidden">
          <img src={item.image_url || "https://images.unsplash.com/photo-1523275335684-37898b6baf30?auto=format&fit=crop&q=80"} className="w-full h-full object-cover" />
          <div className="absolute inset-0 bg-gradient-to-t from-black/40 to-transparent"></div>
        </section>

        <article className="relative -mt-10 px-6">
          <div className="bg-white dark:bg-[#2A2A2A] rounded-xl p-8 shadow-sm">
            <div className="mb-8">
              <div className="inline-flex items-center px-3 py-1 rounded-full bg-[#FFB778]/10 text-[#FFB778] text-[12px] font-bold mb-4">
                {item.category}
              </div>
              <h2 className="text-3xl font-extrabold leading-tight">{item.name}</h2>
            </div>

            <div className="space-y-6">
              <div className="flex items-center justify-between py-4 border-b border-slate-100 dark:border-slate-800">
                <div className="flex items-center gap-3 text-slate-500">
                  <Receipt size={20} />
                  <span className="font-medium">购买价格</span>
                </div>
                <span className="text-xl font-bold">¥ {item.price?.toLocaleString()}</span>
              </div>
              <div className="flex items-center justify-between py-4 border-b border-slate-100 dark:border-slate-800">
                <div className="flex items-center gap-3 text-slate-500">
                  <Calendar size={20} />
                  <span className="font-medium">购买日期</span>
                </div>
                <span className="font-semibold">{item.created_at ? format(parseISO(item.created_at), "yyyy年MM月dd日") : "未知"}</span>
              </div>
            </div>

            <div className="mt-10">
              <h3 className="text-slate-400 text-sm font-bold uppercase tracking-widest mb-4">备注信息</h3>
              <div className="bg-slate-50 dark:bg-[#353535] rounded-xl p-5">
                <p className="leading-relaxed">{item.note || "暂无备注"}</p>
              </div>
            </div>
          </div>
        </article>
      </main>

      <footer className="fixed bottom-0 w-full p-6 bg-white/80 dark:bg-[#131313]/80 backdrop-blur-md flex flex-col gap-3">
        <button className="w-full bg-gradient-to-br from-[#FFB778] to-[#E8913A] py-4 rounded-xl text-white font-bold text-lg active:scale-95 transition-transform">
          编辑
        </button>
        <button onClick={handleDelete} className="w-full py-3 text-rose-500 font-bold text-base active:scale-95 transition-transform">
          删除
        </button>
      </footer>
    </div>
  );
};

const AddExpenseSheet = ({ onNavigate }: { onNavigate: (page: string, params?: any) => void }) => {
  const [amount, setAmount] = useState("");
  const [category, setCategory] = useState("餐饮");
  const [description, setDescription] = useState("");

  const categories = [
    { id: "餐饮", icon: Utensils, color: "bg-[#FFB778]" },
    { id: "交通", icon: Car, color: "bg-blue-500" },
    { id: "购物", icon: ShoppingBag, color: "bg-rose-500" },
    { id: "日用", icon: Package, color: "bg-emerald-500" },
    { id: "娱乐", icon: Gamepad2, color: "bg-indigo-500" },
    { id: "其他", icon: MoreHorizontal, color: "bg-slate-500" },
  ];

  const handleSave = async () => {
    if (!amount) return;
    await api.createExpense({
      amount: parseFloat(amount),
      category,
      description,
      date: new Date().toISOString(),
    });
    onNavigate("expense");
  };

  return (
    <div className="fixed inset-0 bg-black/40 z-[60] flex items-end">
      <motion.div 
        initial={{ y: "100%" }}
        animate={{ y: 0 }}
        className="w-full bg-white dark:bg-[#131313] rounded-t-[2.5rem] shadow-2xl flex flex-col h-[751px] max-h-[90vh]"
      >
        <div className="flex flex-col items-center pt-3 pb-2">
          <div className="w-9 h-1.5 bg-slate-200 dark:bg-slate-800 rounded-full"></div>
          <h2 className="mt-4 text-lg font-bold tracking-tight">新增记录</h2>
        </div>

        <div className="flex-1 overflow-y-auto px-6 pb-24">
          <section className="mt-8 mb-10">
            <div className="flex flex-col items-center">
              <div className="flex items-baseline gap-1 text-[#FFB778]">
                <span className="text-3xl font-medium tracking-tight">¥</span>
                <input 
                  autoFocus
                  className="w-full text-6xl font-extrabold bg-transparent border-none focus:ring-0 text-center placeholder:text-[#FFB778]/20 tracking-tighter" 
                  placeholder="0.00" 
                  type="number"
                  value={amount}
                  onChange={(e) => setAmount(e.target.value)}
                />
              </div>
            </div>
          </section>

          <section className="mb-8">
            <label className="text-sm font-bold text-slate-400 uppercase tracking-wider mb-4 block">选择分类</label>
            <div className="flex gap-3 overflow-x-auto pb-4 no-scrollbar">
              {categories.map((cat) => (
                <button 
                  key={cat.id}
                  onClick={() => setCategory(cat.id)}
                  className="flex flex-col items-center gap-2 shrink-0"
                >
                  <div className={`w-16 h-16 rounded-2xl flex items-center justify-center transition-all active:scale-90 ${
                    category === cat.id ? `${cat.color} shadow-lg shadow-[#FFB778]/20 text-white` : "bg-slate-100 dark:bg-[#2A2A2A] text-slate-400"
                  }`}>
                    <cat.icon size={24} />
                  </div>
                  <span className={`text-xs ${category === cat.id ? "font-bold text-[#FFB778]" : "font-medium text-slate-400"}`}>{cat.id}</span>
                </button>
              ))}
            </div>
          </section>

          <section className="space-y-4">
            <div className="flex items-center justify-between p-5 bg-slate-50 dark:bg-[#2A2A2A] rounded-xl">
              <div className="flex items-center gap-3">
                <Calendar className="text-slate-400" size={20} />
                <div>
                  <p className="text-sm font-semibold">日期</p>
                  <p className="text-xs text-slate-400">今天, {format(new Date(), "yyyy年MM月dd日")}</p>
                </div>
              </div>
              <ChevronRight className="text-slate-300" size={20} />
            </div>

            <div className="bg-slate-50 dark:bg-[#2A2A2A] rounded-xl p-5">
              <div className="flex items-center gap-3 mb-3">
                <Edit2 className="text-slate-400" size={20} />
                <p className="text-sm font-semibold">备注</p>
              </div>
              <textarea 
                className="w-full bg-transparent border-none p-0 focus:ring-0 text-sm placeholder:text-slate-300 resize-none" 
                placeholder="添加补充说明..." 
                rows={2}
                value={description}
                onChange={(e) => setDescription(e.target.value)}
              />
            </div>
          </section>
        </div>

        <div className="absolute bottom-0 left-0 right-0 px-6 pb-8 pt-4 bg-gradient-to-t from-white dark:from-[#131313] to-transparent">
          <button 
            onClick={handleSave}
            className="w-full h-16 bg-[#FFB778] text-white rounded-xl font-bold text-lg shadow-xl shadow-[#FFB778]/20 flex items-center justify-center gap-2 active:scale-95 transition-transform"
          >
            <span>保存</span>
            <CheckCircle2 size={20} />
          </button>
        </div>
      </motion.div>
    </div>
  );
};

const AccountScreen = ({ onNavigate }: { onNavigate: (page: string, params?: any) => void }) => {
  const [expenses, setExpenses] = useState<Expense[]>([]);
  const [currentMonth, setCurrentMonth] = useState(new Date());

  useEffect(() => {
    api.getExpensesByMonth(currentMonth.getFullYear(), currentMonth.getMonth() + 1).then(setExpenses);
  }, [currentMonth]);

  const totalSpent = expenses.reduce((sum, exp) => sum + exp.amount, 0);

  const changeMonth = (delta: number) => {
    const newDate = new Date(currentMonth);
    newDate.setMonth(newDate.getMonth() + delta);
    setCurrentMonth(newDate);
  };

  return (
    <div className="pt-24 px-6 max-w-2xl mx-auto pb-32">
      <header className="fixed top-0 w-full z-50 bg-white/70 dark:bg-[#131313]/70 backdrop-blur-xl shadow-sm flex items-center justify-between px-6 h-16">
        <Home size={24} className="text-[#FFB778]" onClick={() => onNavigate("home")} />
        <h1 className="font-semibold tracking-tight">账单明细</h1>
        <Plus size={24} className="text-[#FFB778]" onClick={() => onNavigate("addExpense")} />
      </header>

      <section className="mb-10 text-center">
        <div className="flex items-center justify-center gap-4 mb-4">
          <button onClick={() => changeMonth(-1)} className="w-10 h-10 flex items-center justify-center rounded-full bg-slate-100 dark:bg-[#2A2A2A] text-slate-500">
            <ChevronLeft size={20} />
          </button>
          <span className="font-semibold tracking-wide">{format(currentMonth, "yyyy年MM月")}</span>
          <button onClick={() => changeMonth(1)} className="w-10 h-10 flex items-center justify-center rounded-full bg-slate-100 dark:bg-[#2A2A2A] text-slate-500">
            <ChevronRight size={20} />
          </button>
        </div>
        <p className="text-slate-500 text-sm font-medium mb-1">Monthly Expenditure</p>
        <h2 className="text-5xl font-extrabold tracking-tight">¥{totalSpent.toLocaleString()}</h2>
      </section>

      <div className="space-y-4">
        {expenses.map((exp) => (
          <div key={exp.id} className="bg-white dark:bg-[#2A2A2A] rounded-xl p-5 flex items-center justify-between transition-all hover:translate-x-1 shadow-sm">
            <div className="flex items-center gap-4">
              <div className="w-12 h-12 rounded-full bg-[#FFB778]/10 flex items-center justify-center">
                <Utensils className="text-[#FFB778]" size={24} />
              </div>
              <div>
                <h4 className="font-bold">{exp.description || exp.category}</h4>
                <p className="text-xs text-slate-400">{format(parseISO(exp.date), "MM月dd日 HH:mm")}</p>
              </div>
            </div>
            <span className="text-lg font-bold text-rose-500">-¥{exp.amount.toLocaleString()}</span>
          </div>
        ))}
      </div>
    </div>
  );
};

const StatsScreen = ({ onNavigate }: { onNavigate: (page: string, params?: any) => void }) => {
  const [stats, setStats] = useState<Stats | null>(null);

  useEffect(() => {
    api.getStats().then(setStats);
  }, []);

  if (!stats) return null;

  const COLORS = ["#FFB778", "#3B82F6", "#F43F5E", "#10B981", "#6366F1", "#64748B"];

  return (
    <div className="pt-24 px-6 max-w-2xl mx-auto pb-32 space-y-10">
      <header className="fixed top-0 w-full z-50 bg-white/70 dark:bg-[#131313]/70 backdrop-blur-xl shadow-sm flex items-center justify-between px-6 h-16">
        <Home size={24} className="text-[#FFB778]" onClick={() => onNavigate("home")} />
        <h1 className="font-semibold tracking-tight">统计分析</h1>
        <Plus size={24} className="text-[#FFB778]" />
      </header>

      <section className="grid grid-cols-2 gap-4">
        <div className="col-span-2 p-8 bg-white dark:bg-[#2A2A2A] rounded-3xl flex flex-col justify-between aspect-[16/9] relative overflow-hidden group shadow-sm">
          <div className="z-10">
            <p className="text-slate-400 text-sm font-semibold tracking-widest uppercase mb-2">Total Value</p>
            <h2 className="text-5xl font-extrabold tracking-tighter">¥{stats.totalValue.toLocaleString()}</h2>
            <div className="mt-4 inline-flex items-center text-emerald-600 text-xs font-bold bg-emerald-50 px-2 py-1 rounded-full">
              <BarChart3 size={14} className="mr-1" />
              +12.5% vs Last Period
            </div>
          </div>
          <Package className="absolute -right-8 -bottom-8 opacity-10 text-[#FFB778]" size={180} />
        </div>
        <div className="p-6 bg-white dark:bg-[#2A2A2A] rounded-3xl flex flex-col justify-between aspect-square shadow-sm">
          <div>
            <p className="text-slate-400 text-xs font-semibold tracking-wide mb-1">Total Items</p>
            <h3 className="text-3xl font-bold">{stats.totalItems}</h3>
          </div>
          <Package className="text-[#FFB778]" size={32} />
        </div>
        <div className="p-6 bg-[#FFB778] text-white rounded-3xl flex flex-col justify-between aspect-square shadow-xl shadow-[#FFB778]/20">
          <div>
            <p className="opacity-80 text-xs font-semibold tracking-wide mb-1">Monthly Spent</p>
            <h3 className="text-3xl font-bold">¥{stats.monthlySpent.toLocaleString()}</h3>
          </div>
          <div className="flex justify-end">
            <Receipt size={32} />
          </div>
        </div>
      </section>

      <section className="space-y-6">
        <h3 className="text-2xl font-bold tracking-tight">Categories</h3>
        <div className="p-8 bg-white dark:bg-[#2A2A2A] rounded-3xl space-y-8 shadow-sm">
          <div className="h-6 w-full flex rounded-full overflow-hidden bg-slate-100 dark:bg-slate-800">
            {stats.categoryDistribution.map((cat, idx) => (
              <div 
                key={cat.category} 
                style={{ width: `${(cat.count / stats.totalItems) * 100}%`, backgroundColor: COLORS[idx % COLORS.length] }} 
              />
            ))}
          </div>
          <div className="grid grid-cols-2 gap-y-4 pt-2">
            {stats.categoryDistribution.map((cat, idx) => (
              <div key={cat.category} className="flex items-center gap-3">
                <div className="w-3 h-3 rounded-full" style={{ backgroundColor: COLORS[idx % COLORS.length] }}></div>
                <span className="text-sm font-medium">{cat.category}</span>
                <span className="text-xs text-slate-400 ml-auto pr-4">{Math.round((cat.count / stats.totalItems) * 100)}%</span>
              </div>
            ))}
          </div>
        </div>
      </section>

      <section className="space-y-6">
        <h3 className="text-2xl font-bold tracking-tight">Recent Additions</h3>
        <div className="flex overflow-x-auto gap-4 pb-6 no-scrollbar">
          {stats.recentItems.map((item) => (
            <div key={item.id} className="flex-shrink-0 w-44 space-y-3 group">
              <div className="w-full aspect-[4/5] rounded-3xl overflow-hidden bg-slate-100 dark:bg-[#2A2A2A] shadow-sm">
                <img src={item.image_url || "https://images.unsplash.com/photo-1523275335684-37898b6baf30?auto=format&fit=crop&q=80"} className="w-full h-full object-cover group-hover:scale-105 transition-transform duration-500" />
              </div>
              <div>
                <p className="font-bold text-sm truncate">{item.name}</p>
                <p className="text-[#FFB778] font-semibold text-xs mt-0.5">¥{item.price?.toLocaleString()}</p>
              </div>
            </div>
          ))}
        </div>
      </section>
    </div>
  );
};

// --- Main App ---

export default function App() {
  const [activeTab, setActiveTab] = useState("home");
  const [currentPage, setCurrentPage] = useState<{ name: string; params?: any }>({ name: "home" });

  const navigate = (name: string, params?: any) => {
    setCurrentPage({ name, params });
    // Sync tab if applicable
    if (["home", "camera", "expense", "stats"].includes(name)) {
      setActiveTab(name);
    }
  };

  const renderPage = () => {
    switch (currentPage.name) {
      case "home": return <HomeScreen onNavigate={navigate} />;
      case "camera": return <CameraScreen onNavigate={navigate} />;
      case "itemList": return <ItemListScreen category={currentPage.params.category} onNavigate={navigate} />;
      case "result": return <ResultScreen data={currentPage.params} onNavigate={navigate} />;
      case "itemDetail": return <ItemDetailScreen id={currentPage.params.id} onNavigate={navigate} />;
      case "addExpense": return <AddExpenseSheet onNavigate={navigate} />;
      case "expense": return <AccountScreen onNavigate={navigate} />;
      case "stats": return <StatsScreen onNavigate={navigate} />;
      default: return <HomeScreen onNavigate={navigate} />;
    }
  };

  return (
    <div className="min-h-screen bg-slate-50 dark:bg-[#131313] text-slate-900 dark:text-slate-100 font-sans">
      <AnimatePresence mode="wait">
        <motion.div
          key={currentPage.name}
          initial={{ opacity: 0, x: 10 }}
          animate={{ opacity: 1, x: 0 }}
          exit={{ opacity: 0, x: -10 }}
          transition={{ duration: 0.2 }}
        >
          {renderPage()}
        </motion.div>
      </AnimatePresence>
      
      {/* Show BottomNav only on main tabs */}
      {["home", "expense", "stats"].includes(currentPage.name) && (
        <BottomNav activeTab={activeTab} setActiveTab={(tab) => navigate(tab)} />
      )}
    </div>
  );
}
