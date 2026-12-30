import React, { useState, useEffect, useMemo } from "react";
import { useNavigate } from "react-router-dom";
import {
    ArrowLeft,
    ChevronLeft,
    ChevronRight,
    Calendar,
    Clock,
    AlertCircle,
    CheckCircle2,
    DollarSign,
    ExternalLink,
    HelpCircle,
    Info,
    X,
    FileText,
    Sparkles
} from "lucide-react";
import { toast, Toaster } from "react-hot-toast";

// Pre-loaded candidate properties to select from (each with multiple images for carousel support)
const MOCK_PROPERTIES = [
    {
        id: "PRP-000125",
        name: "Luxury Penthouse",
        location: "Downtown, New York",
        images: [
            "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=600&h=400&q=80",
            "https://images.unsplash.com/photo-1600607687939-ce8a6c25118c?auto=format&fit=crop&w=600&h=400&q=80",
            "https://images.unsplash.com/photo-1600566753376-12c8ab7fb75b?auto=format&fit=crop&w=600&h=400&q=80"
        ],
        price: "$4,500",
        landlord: "Michael Johnson"
    },
    {
        id: "PRP-000126",
        name: "Modern Condo",
        location: "Miami, Florida",
        images: [
            "https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=600&h=400&q=80",
            "https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?auto=format&fit=crop&w=600&h=400&q=80",
            "https://images.unsplash.com/photo-1560448204-e02f11c3d0e2?auto=format&fit=crop&w=600&h=400&q=80"
        ],
        price: "$3,200",
        landlord: "Sarah Williams"
    },
    {
        id: "PRP-000127",
        name: "Beachside Villa",
        location: "Malibu, California",
        images: [
            "https://images.unsplash.com/photo-1600596542815-ffad4c1539a9?auto=format&fit=crop&w=600&h=400&q=80",
            "https://images.unsplash.com/photo-1613977257363-707ba9348227?auto=format&fit=crop&w=600&h=400&q=80",
            "https://images.unsplash.com/photo-1613490493576-7fde63acd811?auto=format&fit=crop&w=600&h=400&q=80"
        ],
        price: "$6,800",
        landlord: "David Brown"
    },
    {
        id: "PRP-000128",
        name: "City View Apartment",
        location: "Chicago, Illinois",
        images: [
            "https://images.unsplash.com/photo-1564013799919-ab600027ffc6?auto=format&fit=crop&w=600&h=400&q=80",
            "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=600&h=400&q=80",
            "https://images.unsplash.com/photo-1505691938895-1758d7feb511?auto=format&fit=crop&w=600&h=400&q=80"
        ],
        price: "$2,700",
        landlord: "Emily Davis"
    }
];

const PACKAGES = {
    "Premium (31 Days)": { days: 31, price: 120.00, label: "Premium" },
    "Standard (14 Days)": { days: 14, price: 60.00, label: "Standard" },
    "Basic (7 Days)": { days: 7, price: 35.00, label: "Basic" }
};

const AddFeautre = () => {
    const navigate = useNavigate();

    // 1. Property Select states
    const [selectedPropertyId, setSelectedPropertyId] = useState("PRP-000125");
    const [isPropertyDropdownOpen, setIsPropertyDropdownOpen] = useState(false);

    // Carousel Image Index State
    const [activeImageIndex, setActiveImageIndex] = useState(0);

    // Get currently selected property details
    const selectedProperty = useMemo(() => {
        return MOCK_PROPERTIES.find(p => p.id === selectedPropertyId) || MOCK_PROPERTIES[0];
    }, [selectedPropertyId]);

    // Reset image index when selected property changes
    useEffect(() => {
        setActiveImageIndex(0);
    }, [selectedPropertyId]);

    // Carousel left/right slides handlers
    const handlePrevImage = (e) => {
        e.stopPropagation();
        const total = selectedProperty.images.length;
        setActiveImageIndex(prev => (prev - 1 + total) % total);
    };

    const handleNextImage = (e) => {
        e.stopPropagation();
        const total = selectedProperty.images.length;
        setActiveImageIndex(prev => (prev + 1) % total);
    };

    // 2. Promotion details states
    const [promoType, setPromoType] = useState("Homepage Banner");
    const [placement, setPlacement] = useState("Homepage Top Banner");

    // Dynamic promotion banner descriptor
    const placementText = useMemo(() => {
        if (promoType === "Homepage Banner") return "This listing will be displayed on the top banner of homepage.";
        if (promoType === "Top Search Result") return "This listing will appear at the absolute top of related search filters.";
        if (promoType === "Featured Card") return "This listing will display with high-visibility featured borders in primary categories.";
        return "This property will appear in premium spotlight slots rotating across the dashboard.";
    }, [promoType]);

    // 3. Scheduling states
    const [startDate, setStartDate] = useState("2024-05-25");
    const [startTime, setStartTime] = useState("10:00");
    const [endDate, setEndDate] = useState("2024-06-25");
    const [endTime, setEndTime] = useState("23:59");
    const [timezone, setTimezone] = useState("UTC -05:00");

    // Dynamic duration counter
    const durationDays = useMemo(() => {
        const start = new Date(startDate);
        const end = new Date(endDate);
        const diffTime = Math.abs(end - start);
        const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24));
        return isNaN(diffDays) ? 31 : diffDays;
    }, [startDate, endDate]);

    // 4. Priority & visibility states
    const [priority, setPriority] = useState("1(Highest)");
    const [visibility, setVisibility] = useState("Public");
    const [autoExpire, setAutoExpire] = useState(true);

    // 5. Pricing states
    const [promoPackage, setPromoPackage] = useState("Premium (31 Days)");
    const [customAmount, setCustomAmount] = useState("120.00");
    const [paymentStatus, setPaymentStatus] = useState("Paid");

    // Update package default amount on selection
    useEffect(() => {
        if (PACKAGES[promoPackage]) {
            setCustomAmount(PACKAGES[promoPackage].price.toFixed(2));
        }
    }, [promoPackage]);

    // 6. Additional options states
    const [showFeaturedBadge, setShowFeaturedBadge] = useState(true);
    const [highlightCard, setHighlightCard] = useState(true);
    const [sendNotification, setSendNotification] = useState(true);
    const [notes, setNotes] = useState("");

    // Form Save submission
    const handleSave = (e) => {
        e.preventDefault();

        const promoPayload = {
            id: selectedProperty.id,
            name: selectedProperty.name,
            location: selectedProperty.location,
            image: selectedProperty.images[0],
            landlord: selectedProperty.landlord,
            landlordVerified: true,
            landlordAvatar: "https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&w=40&h=40&q=80",
            promoType: promoType,
            startDate: new Date(startDate).toLocaleDateString("en-US", { month: "short", day: "numeric", year: "numeric" }),
            endDate: new Date(endDate).toLocaleDateString("en-US", { month: "short", day: "numeric", year: "numeric" }),
            priority: parseInt(priority) || 1,
            views: 0,
            status: paymentStatus === "Paid" ? "Active" : "Expired"
        };

        // Pull active list, inject top, save to simulate
        toast.success("Creating promotion campaign...", { icon: "✨" });

        setTimeout(() => {
            toast.success("Promotion successfully saved and published!");
            navigate("/admin/featured");
        }, 1200);
    };

    return (
        <div className="-m-4 p-6 min-h-[calc(100vh-4rem)] flex flex-col font-sans bg-[#F8FAFC]">
            <Toaster position="top-right" />

            {/* HEADER CONTROLS DOCK */}
            <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 mb-6">
                <div>
                    <button
                        onClick={() => navigate("/admin/featured")}
                        className="group flex items-center gap-1.5 text-slate-500 hover:text-slate-900 transition-colors text-xs font-bold uppercase tracking-wider mb-1 bg-transparent border-0 cursor-pointer p-0"
                    >
                        <ArrowLeft size={14} className="group-hover:-translate-x-0.5 transition-transform" />
                        <span>Back to Listings</span>
                    </button>
                    <h1 className="text-[24px] font-bold text-[#0F172A] tracking-tight">
                        Add Featured Listing
                    </h1>
                    <p className="text-sm text-[#64748B] mt-0.5">
                        Promote a property by featuring it in selected placements.
                    </p>
                </div>

                <div className="flex items-center gap-3 shrink-0 self-end sm:self-auto">
                    <button
                        type="button"
                        onClick={() => navigate("/admin/featured")}
                        className="px-5 py-2.5 bg-white border border-[#E2E8F0] hover:bg-[#F8FAFC] text-slate-700 rounded-xl text-sm font-semibold transition-all shadow-xs cursor-pointer"
                    >
                        Cancel
                    </button>
                    <button
                        onClick={handleSave}
                        className="px-5 py-2.5 bg-[#2563EB] hover:bg-[#1D4ED8] text-white rounded-xl text-sm font-semibold transition-all shadow-sm cursor-pointer"
                    >
                        Save & Publish
                    </button>
                </div>
            </div>

            {/* CONTENT SPLIT SECTION */}
            <div className="grid grid-cols-1 lg:grid-cols-12 gap-6 items-start">
                
                {/* LEFT COLUMN: THE 6 FORM BLOCKS */}
                <form onSubmit={handleSave} className="lg:col-span-8 space-y-6">

                    {/* SECTION 1: SELECT PROPERTY */}
                    <div className="bg-white p-5 rounded-2xl border border-slate-200/80 shadow-[0_4px_24px_rgba(0,0,0,0.01)] space-y-4">
                        <h3 className="text-xs font-bold text-slate-450 uppercase tracking-wider">
                            1. Select Property
                        </h3>
                        
                        <div className="relative">
                            <label className="text-xs font-bold text-slate-650 block mb-1">
                                Property <span className="text-red-500">*</span>
                            </label>
                            
                            {/* Selected property card layout */}
                            <div className="flex flex-col sm:flex-row sm:items-center justify-between border border-slate-200 rounded-xl p-3 bg-slate-50/50 gap-4">
                                <div className="flex items-center gap-3.5 min-w-0">
                                    <img
                                        src={selectedProperty.images[0]}
                                        alt={selectedProperty.name}
                                        className="w-16 h-12 rounded-lg object-cover border border-slate-100 shrink-0 shadow-xs"
                                    />
                                    <div className="min-w-0 leading-tight">
                                        <h4 className="font-extrabold text-slate-900 truncate text-sm">{selectedProperty.name}</h4>
                                        <span className="block text-[11px] text-slate-400 font-semibold truncate mt-0.5">{selectedProperty.location}</span>
                                        <span className="block text-[9.5px] font-mono text-slate-450 mt-1 font-bold">ID: {selectedProperty.id}</span>
                                    </div>
                                </div>

                                <div className="flex items-center gap-2.5 shrink-0 self-end sm:self-auto">
                                    <button
                                        type="button"
                                        onClick={() => setIsPropertyDropdownOpen(!isPropertyDropdownOpen)}
                                        className="px-3 py-1.5 bg-white border border-[#E2E8F0] hover:bg-slate-50 text-slate-600 rounded-lg text-xs font-bold shadow-xs cursor-pointer"
                                    >
                                        Change Property
                                    </button>
                                    <button
                                        type="button"
                                        onClick={() => {
                                            toast.success("Opening property detail tab in new window...");
                                        }}
                                        className="p-1.5 hover:bg-slate-100 text-slate-400 hover:text-slate-650 rounded-lg transition-colors cursor-pointer"
                                        title="View Property Page"
                                    >
                                        <ExternalLink size={14} />
                                    </button>
                                </div>
                            </div>

                            {/* Dropdown popup selector */}
                            {isPropertyDropdownOpen && (
                                <div className="absolute left-0 right-0 mt-2 bg-white border border-slate-250 rounded-xl shadow-xl z-20 py-1.5 divide-y divide-slate-100 animate-in fade-in slide-in-from-top-1 duration-150">
                                    {MOCK_PROPERTIES.map(p => (
                                        <div
                                            key={p.id}
                                            onClick={() => {
                                                setSelectedPropertyId(p.id);
                                                setIsPropertyDropdownOpen(false);
                                                toast.success(`Selected "${p.name}"!`);
                                            }}
                                            className="px-4 py-2.5 hover:bg-slate-50 cursor-pointer flex items-center justify-between transition-colors"
                                        >
                                            <div className="flex items-center gap-3 min-w-0">
                                                <img src={p.images[0]} alt={p.name} className="w-10 h-8 rounded-md object-cover border shrink-0" />
                                                <div className="min-w-0 leading-tight">
                                                    <span className="block font-bold text-xs text-slate-800 truncate">{p.name}</span>
                                                    <span className="block text-[10px] text-slate-400 font-semibold truncate">{p.location}</span>
                                                </div>
                                            </div>
                                            <span className="font-mono text-[9px] text-slate-400 font-bold">ID: {p.id}</span>
                                        </div>
                                    ))}
                                </div>
                            )}
                        </div>
                    </div>

                    {/* SECTION 2: PROMOTION TYPE & PLACEMENT */}
                    <div className="bg-white p-5 rounded-2xl border border-slate-200/80 shadow-[0_4px_24px_rgba(0,0,0,0.01)] space-y-4">
                        <h3 className="text-xs font-bold text-slate-450 uppercase tracking-wider">
                            2. Promotion Type & Placement
                        </h3>

                        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                            {/* Promo Type */}
                            <div className="flex flex-col gap-1">
                                <label className="text-xs font-bold text-slate-650">
                                    Promotion Type <span className="text-red-500">*</span>
                                </label>
                                <select
                                    value={promoType}
                                    onChange={(e) => setPromoType(e.target.value)}
                                    className="w-full px-3 py-2.5 bg-white border border-[#E2E8F0] focus:border-[#2563EB] rounded-xl text-xs font-bold text-slate-700 outline-hidden shadow-xs"
                                >
                                    <option value="Homepage Banner">Homepage Banner</option>
                                    <option value="Top Search Result">Top Search Result</option>
                                    <option value="Featured Card">Featured Card</option>
                                    <option value="Premium Spotlight">Premium Spotlight</option>
                                </select>
                            </div>

                            {/* Placement */}
                            <div className="flex flex-col gap-1">
                                <label className="text-xs font-bold text-slate-650">
                                    Placement <span className="text-red-500">*</span>
                                </label>
                                <select
                                    value={placement}
                                    onChange={(e) => setPlacement(e.target.value)}
                                    className="w-full px-3 py-2.5 bg-white border border-[#E2E8F0] focus:border-[#2563EB] rounded-xl text-xs font-bold text-slate-700 outline-hidden shadow-xs"
                                >
                                    <option value="Homepage Top Banner">Homepage Top Banner</option>
                                    <option value="Search Header Area">Search Header Area</option>
                                    <option value="Featured Card Feed">Featured Card Feed</option>
                                    <option value="Carousel Area">Carousel Area</option>
                                </select>
                            </div>
                        </div>

                        {/* Callout information box */}
                        <div className="p-3.5 bg-blue-50 border border-blue-100 rounded-xl flex items-start gap-2.5 text-blue-800 text-xs">
                            <Info size={14} className="shrink-0 mt-0.5" />
                            <span className="font-semibold">{placementText}</span>
                        </div>
                    </div>

                    {/* SECTION 3: SCHEDULE & DURATION */}
                    <div className="bg-white p-5 rounded-2xl border border-slate-200/80 shadow-[0_4px_24px_rgba(0,0,0,0.01)] space-y-4">
                        <h3 className="text-xs font-bold text-slate-450 uppercase tracking-wider">
                            3. Schedule & Duration
                        </h3>

                        <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-4 gap-4">
                            {/* Start Date */}
                            <div className="flex flex-col gap-1 relative">
                                <label className="text-xs font-bold text-slate-650">
                                    Start Date <span className="text-red-500">*</span>
                                </label>
                                <input
                                    type="date"
                                    value={startDate}
                                    onChange={(e) => setStartDate(e.target.value)}
                                    className="w-full px-3 py-2.5 bg-white border border-[#E2E8F0] rounded-xl text-xs font-bold text-slate-800 focus:border-[#2563EB] outline-hidden shadow-xs"
                                />
                            </div>

                            {/* Start Time */}
                            <div className="flex flex-col gap-1 relative">
                                <label className="text-xs font-bold text-slate-650">
                                    Start Time <span className="text-red-500">*</span>
                                </label>
                                <input
                                    type="time"
                                    value={startTime}
                                    onChange={(e) => setStartTime(e.target.value)}
                                    className="w-full px-3 py-2.5 bg-white border border-[#E2E8F0] rounded-xl text-xs font-bold text-slate-800 focus:border-[#2563EB] outline-hidden shadow-xs"
                                />
                            </div>

                            {/* End Date */}
                            <div className="flex flex-col gap-1 relative">
                                <label className="text-xs font-bold text-slate-650">
                                    End Date <span className="text-red-500">*</span>
                                </label>
                                <input
                                    type="date"
                                    value={endDate}
                                    onChange={(e) => setEndDate(e.target.value)}
                                    className="w-full px-3 py-2.5 bg-white border border-[#E2E8F0] rounded-xl text-xs font-bold text-slate-800 focus:border-[#2563EB] outline-hidden shadow-xs"
                                />
                            </div>

                            {/* End Time */}
                            <div className="flex flex-col gap-1 relative">
                                <label className="text-xs font-bold text-slate-650">
                                    End Time <span className="text-red-500">*</span>
                                </label>
                                <input
                                    type="time"
                                    value={endTime}
                                    onChange={(e) => setEndTime(e.target.value)}
                                    className="w-full px-3 py-2.5 bg-white border border-[#E2E8F0] rounded-xl text-xs font-bold text-slate-800 focus:border-[#2563EB] outline-hidden shadow-xs"
                                />
                            </div>
                        </div>

                        {/* Duration and Timezone */}
                        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                            <div className="flex flex-col gap-1">
                                <label className="text-xs font-bold text-slate-650">Duration</label>
                                <input
                                    type="text"
                                    disabled
                                    value={`${durationDays} Days`}
                                    className="w-full px-3 py-2.5 bg-slate-50 border border-slate-200 rounded-xl text-xs font-bold text-slate-500"
                                />
                            </div>

                            <div className="flex flex-col gap-1">
                                <label className="text-xs font-bold text-slate-650">Time Zone</label>
                                <select
                                    value={timezone}
                                    onChange={(e) => setTimezone(e.target.value)}
                                    className="w-full px-3 py-2.5 bg-white border border-[#E2E8F0] focus:border-[#2563EB] rounded-xl text-xs font-bold text-slate-700 outline-hidden shadow-xs"
                                >
                                    <option value="UTC -05:00">(UTC -05:00) Eastern Time (US & Canada)</option>
                                    <option value="UTC +05:30">(UTC +05:30) Chennai, Kolkata, Mumbai</option>
                                    <option value="UTC +00:00">(UTC +00:00) Greenwich Mean Time (GMT)</option>
                                </select>
                            </div>
                        </div>
                    </div>

                    {/* SECTION 4: PRIORITY & VISIBILITY */}
                    <div className="bg-white p-5 rounded-2xl border border-slate-200/80 shadow-[0_4px_24px_rgba(0,0,0,0.01)] space-y-4">
                        <h3 className="text-xs font-bold text-slate-450 uppercase tracking-wider">
                            4. Priority & Visibility
                        </h3>

                        <div className="grid grid-cols-1 md:grid-cols-12 gap-5 items-stretch">
                            {/* Display Priority */}
                            <div className="md:col-span-4 flex flex-col gap-1">
                                <label className="text-xs font-bold text-slate-650">
                                    Display Priority <span className="text-red-500">*</span>
                                </label>
                                <select
                                    value={priority}
                                    onChange={(e) => setPriority(e.target.value)}
                                    className="w-full px-3 py-2.5 bg-white border border-[#E2E8F0] focus:border-[#2563EB] rounded-xl text-xs font-bold text-slate-700 outline-hidden shadow-xs"
                                >
                                    <option value="1 (Highest)">1 (Highest)</option>
                                    <option value="2 (High)">2 (High)</option>
                                    <option value="3 (Medium)">3 (Medium)</option>
                                    <option value="4 (Low)">4 (Low)</option>
                                </select>
                                <span className="text-[10px] text-slate-400 font-semibold mt-0.5 block">Lower number = higher priority</span>
                            </div>

                            {/* Visibility */}
                            <div className="md:col-span-4 flex flex-col gap-1">
                                <label className="text-xs font-bold text-slate-650">
                                    Visibility <span className="text-red-500">*</span>
                                </label>
                                <select
                                    value={visibility}
                                    onChange={(e) => setVisibility(e.target.value)}
                                    className="w-full px-3 py-2.5 bg-white border border-[#E2E8F0] focus:border-[#2563EB] rounded-xl text-xs font-bold text-slate-700 outline-hidden shadow-xs"
                                >
                                    <option value="Public">Public</option>
                                    <option value="Private">Private</option>
                                    <option value="Unlisted">Unlisted</option>
                                </select>
                                <span className="text-[10px] text-slate-400 font-semibold mt-0.5 block">Who can see this featured listing</span>
                            </div>

                            {/* Auto Expire Switch Toggle */}
                            <div className="md:col-span-4 bg-slate-50 border border-slate-150 rounded-xl p-3 flex items-center justify-between gap-3 self-center">
                                <div className="leading-tight">
                                    <span className="block font-black text-xs text-slate-800">Auto Expire</span>
                                    <span className="block text-[9px] text-slate-400 font-medium mt-0.5">Remove promotion on end date</span>
                                </div>
                                <button
                                    type="button"
                                    onClick={() => setAutoExpire(!autoExpire)}
                                    className={`w-10 h-5 rounded-full p-0.5 transition-colors duration-250 shrink-0 cursor-pointer ${
                                        autoExpire ? "bg-[#2563EB]" : "bg-slate-200"
                                    }`}
                                >
                                    <div className={`w-4 h-4 bg-white rounded-full transition-transform duration-250 shadow-xs ${
                                        autoExpire ? "translate-x-5" : "translate-x-0"
                                    }`} />
                                </button>
                            </div>
                        </div>
                    </div>

                    {/* SECTION 5: PRICING & PAYMENT */}
                    <div className="bg-white p-5 rounded-2xl border border-slate-200/80 shadow-[0_4px_24px_rgba(0,0,0,0.01)] space-y-4">
                        <h3 className="text-xs font-bold text-slate-450 uppercase tracking-wider">
                            5. Pricing & Payment
                        </h3>

                        <div className="grid grid-cols-1 md:grid-cols-12 gap-4 items-end">
                            {/* Package dropdown */}
                            <div className="md:col-span-5 flex flex-col gap-1">
                                <div className="flex justify-between items-center mb-0.5">
                                    <label className="text-xs font-bold text-slate-650">
                                        Promotion Package <span className="text-red-500">*</span>
                                    </label>
                                    <span className="text-[10.5px] text-[#2563EB] hover:underline cursor-pointer font-extrabold font-sans">
                                        View Packages
                                    </span>
                                </div>
                                <select
                                    value={promoPackage}
                                    onChange={(e) => setPromoPackage(e.target.value)}
                                    className="w-full px-3 py-2.5 bg-white border border-[#E2E8F0] focus:border-[#2563EB] rounded-xl text-xs font-bold text-slate-700 outline-hidden shadow-xs"
                                >
                                    <option value="Premium (31 Days)">Premium (31 Days)</option>
                                    <option value="Standard (14 Days)">Standard (14 Days)</option>
                                    <option value="Basic (7 Days)">Basic (7 Days)</option>
                                </select>
                            </div>

                            {/* Amount XAF */}
                            <div className="md:col-span-4 flex flex-col gap-1 relative">
                                <label className="text-xs font-bold text-slate-650">Amount (XAF)</label>
                                <div className="relative">
                                    <input
                                        type="text"
                                        value={`XAF ${customAmount}`}
                                        onChange={(e) => setCustomAmount(e.target.value.replace("XAF", "").trim())}
                                        className="w-full pl-3 pr-3 py-2.5 bg-white border border-[#E2E8F0] focus:border-[#2563EB] rounded-xl text-xs font-bold text-slate-800 outline-hidden shadow-xs"
                                    />
                                </div>
                            </div>

                            {/* Payment Status Dropdown */}
                            <div className="md:col-span-3 flex flex-col gap-1">
                                <label className="text-xs font-bold text-slate-650">Payment Status</label>
                                <select
                                    value={paymentStatus}
                                    onChange={(e) => setPaymentStatus(e.target.value)}
                                    className="w-full px-3 py-2.5 bg-white border border-[#E2E8F0] focus:border-[#2563EB] rounded-xl text-xs font-bold text-slate-700 outline-hidden shadow-xs"
                                >
                                    <option value="Paid">Paid</option>
                                    <option value="Pending">Pending</option>
                                </select>
                            </div>
                        </div>

                        {/* Callout status confirm */}
                        {paymentStatus === "Paid" ? (
                            <div className="p-3 bg-emerald-50 border border-emerald-100 rounded-xl flex items-center gap-2 text-emerald-800 text-xs font-semibold">
                                <CheckCircle2 size={15} className="text-emerald-600 shrink-0" />
                                <span>Payment received. This promotion is ready to be published.</span>
                            </div>
                        ) : (
                            <div className="p-3 bg-amber-50 border border-amber-100 rounded-xl flex items-center gap-2 text-amber-800 text-xs font-semibold">
                                <AlertCircle size={15} className="text-amber-600 shrink-0" />
                                <span>Promotion will be created in Awaiting Payment status.</span>
                            </div>
                        )}
                    </div>

                    {/* SECTION 6: ADDITIONAL SETTINGS */}
                    <div className="bg-white p-5 rounded-2xl border border-slate-200/80 shadow-[0_4px_24px_rgba(0,0,0,0.01)] space-y-5">
                        <h3 className="text-xs font-bold text-slate-450 uppercase tracking-wider">
                            6. Additional Settings
                        </h3>

                        {/* Toggle Switches Row */}
                        <div className="grid grid-cols-1 md:grid-cols-3 gap-4.5">
                            
                            {/* Toggle 1: Show badge */}
                            <div className="flex items-center justify-between gap-3 p-3 bg-slate-50/50 border border-slate-150 rounded-xl">
                                <div className="leading-tight">
                                    <span className="block font-black text-[11px] text-slate-800">Show 'Featured' Badge</span>
                                    <span className="block text-[9px] text-slate-400 font-medium mt-0.5">Display badge on property card</span>
                                </div>
                                <button
                                    type="button"
                                    onClick={() => setShowFeaturedBadge(!showFeaturedBadge)}
                                    className={`w-9 h-5 rounded-full p-0.5 transition-colors duration-250 shrink-0 cursor-pointer ${
                                        showFeaturedBadge ? "bg-[#2563EB]" : "bg-slate-200"
                                    }`}
                                >
                                    <div className={`w-4 h-4 bg-white rounded-full transition-transform duration-250 shadow-xs ${
                                        showFeaturedBadge ? "translate-x-4" : "translate-x-0"
                                    }`} />
                                </button>
                            </div>

                            {/* Toggle 2: Highlight Card */}
                            <div className="flex items-center justify-between gap-3 p-3 bg-slate-50/50 border border-slate-150 rounded-xl">
                                <div className="leading-tight">
                                    <span className="block font-black text-[11px] text-slate-800">Highlight Property Card</span>
                                    <span className="block text-[9px] text-slate-400 font-medium mt-0.5">Apply custom standout styling</span>
                                </div>
                                <button
                                    type="button"
                                    onClick={() => setHighlightCard(!highlightCard)}
                                    className={`w-9 h-5 rounded-full p-0.5 transition-colors duration-250 shrink-0 cursor-pointer ${
                                        highlightCard ? "bg-[#2563EB]" : "bg-slate-200"
                                    }`}
                                >
                                    <div className={`w-4 h-4 bg-white rounded-full transition-transform duration-250 shadow-xs ${
                                        highlightCard ? "translate-x-4" : "translate-x-0"
                                    }`} />
                                </button>
                            </div>

                            {/* Toggle 3: Notification */}
                            <div className="flex items-center justify-between gap-3 p-3 bg-slate-50/50 border border-slate-150 rounded-xl">
                                <div className="leading-tight">
                                    <span className="block font-black text-[11px] text-slate-800">Send Notification to Landlord</span>
                                    <span className="block text-[9px] text-slate-400 font-medium mt-0.5">Notify landlord on publication</span>
                                </div>
                                <button
                                    type="button"
                                    onClick={() => setSendNotification(!sendNotification)}
                                    className={`w-9 h-5 rounded-full p-0.5 transition-colors duration-250 shrink-0 cursor-pointer ${
                                        sendNotification ? "bg-[#2563EB]" : "bg-slate-200"
                                    }`}
                                >
                                    <div className={`w-4 h-4 bg-white rounded-full transition-transform duration-250 shadow-xs ${
                                        sendNotification ? "translate-x-4" : "translate-x-0"
                                    }`} />
                                </button>
                            </div>
                        </div>

                        {/* Text Area Notes */}
                        <div className="flex flex-col gap-1 relative">
                            <label className="text-xs font-bold text-slate-650">Notes (Optional)</label>
                            <textarea
                                value={notes}
                                onChange={(e) => {
                                    if (e.target.value.length <= 250) setNotes(e.target.value);
                                }}
                                rows={3}
                                placeholder="Add internal notes about this promotion..."
                                className="w-full px-3 py-2.5 bg-white border border-[#E2E8F0] focus:border-[#2563EB] rounded-xl text-xs font-medium text-slate-800 outline-hidden shadow-xs"
                            ></textarea>
                            <span className="text-[10px] text-slate-450 font-bold block text-right mt-1">
                                {notes.length}/250
                            </span>
                        </div>
                    </div>
                </form>

                {/* RIGHT COLUMN: PREVIEW AND PROMOTION SUMMARY */}
                <div className="lg:col-span-4 space-y-6 lg:sticky lg:top-6">
                    
                    {/* CARD PREVIEW TITLE */}
                    <div className="space-y-3">
                        <h3 className="text-xs font-bold text-[#64748B] uppercase tracking-wider leading-none">
                            Preview ({promoType})
                        </h3>

                        {/* LIVE PREVIEW PROPERTY CARD */}
                        <div className={`bg-white rounded-2xl overflow-hidden shadow-md transition-all duration-350 border ${
                            highlightCard ? "border-blue-500 shadow-[0_8px_30px_rgb(37,99,235,0.08)] scale-[1.01]" : "border-slate-100"
                        }`}>
                            <div className="relative h-[180px] overflow-hidden group">
                                <img
                                    src={selectedProperty.images[activeImageIndex]}
                                    alt={selectedProperty.name}
                                    className="w-full h-full object-cover transition-all duration-500 ease-in-out"
                                />

                                {/* FEATURED BADGE */}
                                {showFeaturedBadge && (
                                    <div className="absolute left-3 top-3 px-2 py-0.5 bg-[#2563EB] text-white text-[9.5px] font-black uppercase rounded-sm flex items-center gap-0.5 shadow-sm z-10 animate-in fade-in duration-200">
                                        <Sparkles size={9} className="animate-pulse" />
                                        <span>Featured</span>
                                    </div>
                                )}

                                {/* Card slider chevrons */}
                                <div className="absolute inset-0 flex items-center justify-between px-2.5 opacity-0 group-hover:opacity-100 transition-opacity z-10 duration-200">
                                    <button
                                        type="button"
                                        onClick={handlePrevImage}
                                        className="w-6 h-6 rounded-full bg-white/95 shadow-md flex items-center justify-center text-slate-700 hover:bg-white hover:scale-105 transition-all cursor-pointer border border-slate-100"
                                    >
                                        <ChevronLeft size={12} strokeWidth={3} />
                                    </button>
                                    <button
                                        type="button"
                                        onClick={handleNextImage}
                                        className="w-6 h-6 rounded-full bg-white/95 shadow-md flex items-center justify-center text-slate-700 hover:bg-white hover:scale-105 transition-all cursor-pointer border border-slate-100"
                                    >
                                        <ChevronRight size={12} strokeWidth={3} />
                                    </button>
                                </div>
                            </div>

                            {/* Card Footer Detail */}
                            <div className="p-4 flex items-center justify-between">
                                <div className="min-w-0">
                                    <h4 className="font-extrabold text-slate-900 truncate leading-tight text-sm">
                                        {selectedProperty.name}
                                    </h4>
                                    <span className="block text-[11px] text-slate-400 font-semibold truncate mt-0.5">
                                        {selectedProperty.location}
                                    </span>
                                </div>
                                <div className="text-right shrink-0">
                                    <span className="block font-black text-slate-950 text-sm leading-none">
                                        {selectedProperty.price}
                                    </span>
                                    <span className="text-[10px] text-slate-400 font-semibold">/month</span>
                                </div>
                            </div>

                            {/* Photo slider dots pagination indices */}
                            <div className="flex justify-center items-center gap-1.5 pb-3">
                                {selectedProperty.images.map((img, idx) => (
                                    <div
                                        key={idx}
                                        onClick={() => setActiveImageIndex(idx)}
                                        className={`w-1.5 h-1.5 rounded-full cursor-pointer transition-all duration-300 ${
                                            activeImageIndex === idx ? "bg-[#2563EB] scale-125 px-1.5" : "bg-slate-200 hover:bg-slate-300"
                                        }`}
                                    ></div>
                                ))}
                            </div>
                        </div>
                    </div>

                    {/* PROMOTION SUMMARY CONTAINER */}
                    <div className="bg-white rounded-2xl border border-slate-200 p-5 shadow-[0_4px_24px_rgba(0,0,0,0.01)] space-y-4">
                        <div className="border-b border-slate-100 pb-3">
                            <h3 className="text-xs font-bold text-slate-800 uppercase tracking-wider leading-none">
                                Promotion Summary
                            </h3>
                        </div>

                        {/* Summary detail rows */}
                        <div className="space-y-3 text-xs font-bold text-slate-500">
                            <div className="flex justify-between items-center">
                                <span className="text-slate-450 font-semibold">Promotion Type</span>
                                <span className="text-slate-800">{promoType}</span>
                            </div>

                            <div className="flex justify-between items-center">
                                <span className="text-slate-450 font-semibold">Placement</span>
                                <span className="text-slate-800">{placement}</span>
                            </div>

                            <div className="flex justify-between items-center">
                                <span className="text-slate-450 font-semibold">Start Date</span>
                                <span className="text-slate-800">
                                    {new Date(startDate).toLocaleDateString("en-US", { month: "short", day: "numeric", year: "numeric" })} at {startTime}
                                </span>
                            </div>

                            <div className="flex justify-between items-center">
                                <span className="text-slate-450 font-semibold">End Date</span>
                                <span className="text-slate-800">
                                    {new Date(endDate).toLocaleDateString("en-US", { month: "short", day: "numeric", year: "numeric" })} at {endTime}
                                </span>
                            </div>

                            <div className="flex justify-between items-center">
                                <span className="text-slate-450 font-semibold">Duration</span>
                                <span className="text-slate-800">{durationDays} Days</span>
                            </div>

                            <div className="flex justify-between items-center">
                                <span className="text-slate-450 font-semibold">Display Priority</span>
                                <span className="text-slate-800">{priority}</span>
                            </div>

                            <div className="flex justify-between items-center">
                                <span className="text-slate-450 font-semibold">Visibility</span>
                                <span className="text-slate-800">{visibility}</span>
                            </div>

                            <div className="flex justify-between items-center">
                                <span className="text-slate-450 font-semibold">Package</span>
                                <span className="text-slate-800">{promoPackage}</span>
                            </div>

                            <div className="flex justify-between items-center">
                                <span className="text-slate-450 font-semibold">Amount</span>
                                <span className="text-slate-800">${parseFloat(customAmount || 0).toFixed(2)}</span>
                            </div>

                            <div className="border-t border-slate-100 pt-3 flex justify-between items-baseline">
                                <span className="text-slate-800 font-extrabold uppercase">Total Paid</span>
                                <span className="text-lg font-black text-emerald-600 font-mono">
                                    ${parseFloat(customAmount || 0).toFixed(2)}
                                </span>
                            </div>
                        </div>
                    </div>

                    {/* IMPORTANT NOTES BLOCK */}
                    <div className="p-4 bg-slate-50 border border-slate-150 rounded-2xl space-y-2.5">
                        <div className="flex items-center gap-2 text-slate-800">
                            <Info size={14} className="text-slate-500" />
                            <span className="text-xs font-black uppercase">Important Notes</span>
                        </div>
                        <ul className="list-disc pl-4 text-[10.5px] text-slate-450 space-y-1.5 font-bold">
                            <li>The listing will be visible in selected placement during the scheduled time.</li>
                            <li>You can pause or extend this promotion anytime.</li>
                            <li>Make sure the property is active and published.</li>
                        </ul>
                    </div>
                </div>
            </div>
        </div>
    );
};

export default AddFeautre;