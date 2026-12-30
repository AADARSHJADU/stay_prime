import React, { useState } from "react";
import { Link } from "react-router-dom";
import Select from "react-select";
import {
  Users,
  UserCheck,
  Home,
  FileText,
  Banknote,
  DollarSign,
  Calendar,
  ChevronDown,
  UserPlus,
  ShieldAlert,
  Flag,
  CreditCard,
  Clock,
  CheckCircle2,
  XCircle,
  RefreshCw,
  ClipboardList,
  Star,
  TrendingUp,
  Trash2,
  Edit,
  Loader2,
} from "lucide-react";
import {
  LineChart,
  Line,
  XAxis,
  YAxis,
  Tooltip,
  ResponsiveContainer,
  CartesianGrid,
} from "recharts";
import Modal from "../../components/common/Modal";
import Pagination from "../../components/common/Pagination";
import DeleteConfirmModal from "../../components/common/DeleteConfirmModal";
import TableSkeleton from "../../components/common/TableSkeleton";
import { useDashboardStats } from "../../hooks/queries/useDashboardStats";
import { useRecentActivities, useClearRecentActivities } from "../../hooks/queries/useRecentActivities";

// ─── Action → Icon & Color Mapping ────────────────────────────────────
const ACTION_CONFIG = {
  listing_approved: {
    icon: CheckCircle2,
    bgClass: "bg-[#E6F4EA]",
    iconColorClass: "text-[#10B981]",
  },
  listing_rejected: {
    icon: XCircle,
    bgClass: "bg-[#FCE8E6]",
    iconColorClass: "text-[#EF4444]",
  },
  listing_deleted: {
    icon: Trash2,
    bgClass: "bg-[#FCE8E6]",
    iconColorClass: "text-[#EF4444]",
  },
  user_created: {
    icon: UserPlus,
    bgClass: "bg-[#E6F4EA]",
    iconColorClass: "text-[#10B981]",
  },
  user_updated: {
    icon: Edit,
    bgClass: "bg-[#EFF6FF]",
    iconColorClass: "text-[#2563EB]",
  },
  user_deleted: {
    icon: Trash2,
    bgClass: "bg-[#FCE8E6]",
    iconColorClass: "text-[#EF4444]",
  },
  landlord_approved: {
    icon: UserCheck,
    bgClass: "bg-[#E6F4EA]",
    iconColorClass: "text-[#10B981]",
  },
  landlord_rejected: {
    icon: XCircle,
    bgClass: "bg-[#FCE8E6]",
    iconColorClass: "text-[#EF4444]",
  },
  property_featured: {
    icon: Star,
    bgClass: "bg-[#F3E8FF]",
    iconColorClass: "text-[#8B5CF6]",
  },
  property_trending: {
    icon: TrendingUp,
    bgClass: "bg-[#FDF2E9]",
    iconColorClass: "text-[#F97316]",
  },
  subscription_created: {
    icon: CreditCard,
    bgClass: "bg-[#E6F4EA]",
    iconColorClass: "text-[#10B981]",
  },
  subscription_updated: {
    icon: CreditCard,
    bgClass: "bg-[#F3E8FF]",
    iconColorClass: "text-[#8B5CF6]",
  },
  subscription_deleted: {
    icon: Trash2,
    bgClass: "bg-[#FCE8E6]",
    iconColorClass: "text-[#EF4444]",
  },
  faq_created: {
    icon: FileText,
    bgClass: "bg-[#E6F4EA]",
    iconColorClass: "text-[#10B981]",
  },
  faq_updated: {
    icon: Edit,
    bgClass: "bg-[#EFF6FF]",
    iconColorClass: "text-[#2563EB]",
  },
  faq_deleted: {
    icon: Trash2,
    bgClass: "bg-[#FCE8E6]",
    iconColorClass: "text-[#EF4444]",
  },
  amenity_created: {
    icon: CheckCircle2,
    bgClass: "bg-[#E6F4EA]",
    iconColorClass: "text-[#10B981]",
  },
  amenity_updated: {
    icon: Edit,
    bgClass: "bg-[#EFF6FF]",
    iconColorClass: "text-[#2563EB]",
  },
  amenity_deleted: {
    icon: Trash2,
    bgClass: "bg-[#FCE8E6]",
    iconColorClass: "text-[#EF4444]",
  },
  property_type_created: {
    icon: Home,
    bgClass: "bg-[#E6F4EA]",
    iconColorClass: "text-[#10B981]",
  },
  property_type_updated: {
    icon: Edit,
    bgClass: "bg-[#EFF6FF]",
    iconColorClass: "text-[#2563EB]",
  },
  property_type_deleted: {
    icon: Trash2,
    bgClass: "bg-[#FCE8E6]",
    iconColorClass: "text-[#EF4444]",
  },
  listing_type_created: {
    icon: FileText,
    bgClass: "bg-[#E6F4EA]",
    iconColorClass: "text-[#10B981]",
  },
  listing_type_updated: {
    icon: Edit,
    bgClass: "bg-[#EFF6FF]",
    iconColorClass: "text-[#2563EB]",
  },
  listing_type_deleted: {
    icon: Trash2,
    bgClass: "bg-[#FCE8E6]",
    iconColorClass: "text-[#EF4444]",
  },
  business_type_created: {
    icon: CheckCircle2,
    bgClass: "bg-[#E6F4EA]",
    iconColorClass: "text-[#10B981]",
  },
  business_type_updated: {
    icon: Edit,
    bgClass: "bg-[#EFF6FF]",
    iconColorClass: "text-[#2563EB]",
  },
  business_type_deleted: {
    icon: Trash2,
    bgClass: "bg-[#FCE8E6]",
    iconColorClass: "text-[#EF4444]",
  },
  privacy_policy_created: {
    icon: ShieldAlert,
    bgClass: "bg-[#FFFBEB]",
    iconColorClass: "text-[#F59E0B]",
  },
  terms_condition_created: {
    icon: FileText,
    bgClass: "bg-[#FFFBEB]",
    iconColorClass: "text-[#F59E0B]",
  },
  support_contact_updated: {
    icon: Flag,
    bgClass: "bg-[#EFF6FF]",
    iconColorClass: "text-[#2563EB]",
  },
  user_password_reset: {
    icon: RefreshCw,
    bgClass: "bg-[#FFFBEB]",
    iconColorClass: "text-[#F59E0B]",
  },
  general: {
    icon: ClipboardList,
    bgClass: "bg-[#EFF6FF]",
    iconColorClass: "text-[#2563EB]",
  },
};

const DEFAULT_ACTION_CONFIG = {
  icon: ClipboardList,
  bgClass: "bg-[#EFF6FF]",
  iconColorClass: "text-[#2563EB]",
};

// ─── Relative Time Formatter ──────────────────────────────────────────
const getRelativeTime = (dateString) => {
  const now = new Date();
  const date = new Date(dateString);
  const diffMs = now - date;
  const diffSec = Math.floor(diffMs / 1000);
  const diffMin = Math.floor(diffSec / 60);
  const diffHr = Math.floor(diffMin / 60);
  const diffDay = Math.floor(diffHr / 24);

  if (diffSec < 60) return "Just now";
  if (diffMin < 60) return `${diffMin} min${diffMin > 1 ? "s" : ""} ago`;
  if (diffHr < 24) return `${diffHr} hour${diffHr > 1 ? "s" : ""} ago`;
  if (diffDay < 7) return `${diffDay} day${diffDay > 1 ? "s" : ""} ago`;
  return date.toLocaleDateString();
};

const Dashboard = () => {
  // 🔹 RECENT ACTIVITY — Dashboard Widget Query (Always page 1, top 6)
  const { data: widgetData = { items: [] }, isLoading: widgetLoading } = useRecentActivities(1, 6);
  const topActivities = (widgetData.items || []).slice(0, 6);

  // 🔹 RECENT ACTIVITY — Modal Query (Paginated)
  const [isActivityModalOpen, setIsActivityModalOpen] = useState(false);
  const [activityPage, setActivityPage] = useState(1);
  const { data: modalData = { items: [], totalPages: 1 }, isLoading: modalLoading } = useRecentActivities(activityPage, 10);
  const modalActivities = modalData.items || [];
  const totalActivityPages = modalData.totalPages || 1;

  // Delete All State
  const [deleteModalOpen, setDeleteModalOpen] = useState(false);
  const clearActivitiesMutation = useClearRecentActivities();

  const handleClearAll = () => {
    clearActivitiesMutation.mutate(undefined, {
      onSuccess: () => {
        setDeleteModalOpen(false);
        if (activityPage !== 1) setActivityPage(1);
      }
    });
  };

  // 🔹 OPTIONS FOR TOP DATE SELECTOR
  const dateRanges = [
    { value: "today", label: "Today" },
    { value: "this_week", label: "This Week" },
    { value: "last_week", label: "Last Week" },
    { value: "this_month", label: "This Month" },
    { value: "last_month", label: "Last Month" },
    { value: "this_year", label: "This Year" },
    { value: "all_time", label: "All Time" },
  ];
  const [selectedRange, setSelectedRange] = useState(dateRanges[3]); // Default to "This Month"

  // 🔹 FETCH DYNAMIC DASHBOARD STATS
  const { data: statsResponse, isLoading: statsLoading } = useDashboardStats(selectedRange.value);
  const dashboardStats = statsResponse || {
    topStats: { totalUsers: 0, verifiedLandlords: 0, totalProperties: 0, activeListings: 0, totalRevenue: 0 },
    chartData: [],
    landlordVerification: { pending: 0, approved: 0, rejected: 0 },
    propertyListings: { pending: 0, approved: 0, rejected: 0 },
    userDistribution: { tenants: 0, landlords: 0, admins: 0 }
  };
  const { topStats, chartData, landlordVerification, propertyListings, userDistribution } = dashboardStats;
  const listingPurposes = dashboardStats.listingPurposes || {};



  // 🔹 SIMPLE REACT-SELECT CUSTOM STYLES
  const selectStyles = {
    control: (provided) => ({
      ...provided,
      border: "none",
      boxShadow: "none",
      background: "transparent",
      cursor: "pointer",
      fontFamily: "Inter, sans-serif",
      fontSize: "0.875rem",
      fontWeight: 400,
    }),
    option: (provided) => ({
      ...provided,
      fontFamily: "Inter, sans-serif",
      fontSize: "0.875rem",
      fontWeight: 400,
    }),
    indicatorSeparator: () => ({
      display: "none",
    }),
  };

  const stats = [
    {
      title: "Total Users",
      value: statsLoading ? "..." : topStats.totalUsers.toLocaleString(),
      icon: Users,
      colorClass: "bg-[#2563EB] text-white",
    },
    {
      title: "Verified Landlords",
      value: statsLoading ? "..." : topStats.verifiedLandlords.toLocaleString(),
      icon: UserCheck,
      colorClass: "bg-[#10B981] text-white",
    },
    {
      title: "Total Properties",
      value: statsLoading ? "..." : topStats.totalProperties.toLocaleString(),
      icon: Home,
      colorClass: "bg-[#F97316] text-white",
    },
    {
      title: "Active Listings",
      value: statsLoading ? "..." : topStats.activeListings.toLocaleString(),
      icon: FileText,
      colorClass: "bg-[#8B5CF6] text-white",
    },
    {
      title: "Total Revenue",
      value: statsLoading ? "..." : `XAF ${parseFloat(topStats.totalRevenue || 0).toLocaleString()}`,
      icon: Banknote,
      colorClass: "bg-[#F59E0B] text-white",
    },
  ];

  const lineData = chartData;

  const formatYAxis = (value) => {
    if (value === 0) return "0";
    if (value >= 1000) return `${value / 1000}K`;
    return value;
  };

  const CustomTooltip = ({ active, payload, label }) => {
    if (active && payload && payload.length) {
      return (
        <div className="bg-white p-3 rounded-md border border-slate-100 shadow-lg text-xs">
          <p className="font-semibold text-slate-800 mb-1.5">{label || "Details"}</p>
          {payload.map((entry, index) => (
            <div key={index} className="flex items-center gap-2 py-0.5">
              <span
                className="w-2.5 h-2.5 rounded-full"
                style={{ backgroundColor: entry.stroke }}
              ></span>
              <span className="text-slate-500 font-medium">{entry.name}:</span>
              <span className="font-bold text-slate-900">
                {entry.name === "Revenue (XAF)"
                  ? `XAF ${entry.value.toLocaleString()}`
                  : entry.value.toLocaleString()}
              </span>
            </div>
          ))}
        </div>
      );
    }
    return null;
  };

  return (
    <div className="-m-4 p-6 min-h-[calc(100vh-4rem)] flex flex-col font-sans bg-gray-50 space-y-6">
      <div className="flex flex-col md:flex-row md:items-center md:justify-between gap-4">
        <div>
          <h1 className="text-[28px] font-bold text-[#0F172A] tracking-tight">
            Welcome back, Admin! 👋
          </h1>
          <p className="text-sm text-[#64748B] ">
            Here's what's happening on your platform today.
          </p>
        </div>

        {/* DATE SELECTOR */}
        <div className="flex items-center gap-2 bg-white px-3.5 py-1.5 rounded-md border border-[#E2E8F0] shadow-xs self-start min-w-[200px] hover:border-slate-300 transition-colors">
          <Calendar size={16} className="text-slate-500 shrink-0" />
          <Select
            value={selectedRange}
            onChange={setSelectedRange}
            options={dateRanges}
            isSearchable={false}
            className="flex-1 text-sm font-normal text-slate-600"
            classNamePrefix="react-select"
            styles={selectStyles}
          />
        </div>
      </div>

      {/* 🔹 TOP STATS CARDS */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-5 gap-4">
        {stats.map((item, i) => {
          const Icon = item.icon;
          return (
            <div
              key={i}
              className="bg-white p-5 rounded-md border border-[#E2E8F0] shadow-xs flex items-start gap-3 hover:shadow-sm transition-all duration-300 min-w-0"
            >
              {/* Icon Circle */}
              <div
                className={`w-9 h-9 rounded-full flex items-center justify-center shrink-0 ${item.colorClass}`}
              >
                <Icon size={16} strokeWidth={2.2} />
              </div>

              {/* Data Column */}
              <div className="min-w-0 flex-1">
                <p className="text-[10px] font-bold text-slate-400 uppercase tracking-wider block">
                  {item.title}
                </p>
                <h2 className="text-sm sm:text-base lg:text-lg font-extrabold text-slate-800 mt-0.5 tracking-tight break-words">
                  {item.value}
                </h2>
              </div>
            </div>
          );
        })}
      </div>

      <div className="mb-6 rounded-md border border-[#E2E8F0] bg-white p-5 shadow-xs">
        <div className="mb-4 flex flex-wrap items-center justify-between gap-3"><div><h3 className="text-[17px] font-bold text-slate-700">Rent &amp; Sale Listings</h3><p className="text-xs text-slate-500">Property activity for the selected period</p></div><Link to="/admin/properties?purpose=sale" className="text-sm font-semibold text-blue-600 hover:underline">Review sale listings →</Link></div>
        <div className="grid grid-cols-2 gap-3 sm:grid-cols-3 lg:grid-cols-6">{[['Rent', listingPurposes.rent], ['Sale', listingPurposes.sale], ['Sale pending', listingPurposes.salePending], ['For sale', listingPurposes.saleForSale], ['Under offer', listingPurposes.saleUnderOffer], ['Sold', listingPurposes.saleSold]].map(([label, value]) => <div key={label} className="rounded-md border border-slate-100 bg-slate-50 p-3"><p className="text-xs font-semibold text-slate-500">{label}</p><p className="mt-1 text-lg font-bold text-slate-800">{statsLoading ? '...' : (value ?? 0)}</p></div>)}</div>
      </div>

      {/* 🔹 MIDDLE SECTION (Line Chart + Recent Activity) */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* PLATFORM OVERVIEW (Line Chart) */}
        <div className="bg-white p-6 rounded-md border border-[#E2E8F0] shadow-xs lg:col-span-2 flex flex-col justify-between">
          <div className="flex items-center justify-between mb-4">
            <h3 className="text-[17px] font-bold text-slate-600">
              Platform Overview
            </h3>
          </div>

          {/* Custom Legend */}
          <div className="flex items-center gap-5 mb-6">
            <div className="flex items-center gap-1.5">
              <span className="w-2.5 h-2.5 rounded-full bg-[#2563EB]"></span>
              <span className="text-xs font-bold text-slate-600">Users</span>
            </div>
            <div className="flex items-center gap-1.5">
              <span className="w-2.5 h-2.5 rounded-full bg-[#10B981]"></span>
              <span className="text-xs font-bold text-slate-600">Properties</span>
            </div>
            <div className="flex items-center gap-1.5">
              <span className="w-2.5 h-2.5 rounded-full bg-[#8B5CF6]"></span>
              <span className="text-xs font-bold text-slate-600">Revenue (XAF)</span>
            </div>
          </div>

          <div className="h-[250px] w-full mt-2 relative">
            {statsLoading && (
              <div className="absolute inset-0 bg-white z-10 overflow-hidden">
                <table className="w-full text-left border-collapse">
                  <tbody>
                    <TableSkeleton rows={4} columns={3} />
                  </tbody>
                </table>
              </div>
            )}
            {lineData && lineData.length > 0 ? (
              <ResponsiveContainer width="100%" height="100%">
                <LineChart
                  data={lineData}
                  margin={{ top: 5, right: 10, left: -20, bottom: 0 }}
                >
                  <CartesianGrid vertical={false} stroke="#F1F5F9" />
                  <XAxis
                    dataKey="name"
                    axisLine={false}
                    tickLine={false}
                    tick={{ fill: "#94A3B8", fontSize: 11, fontWeight: 500 }}
                    padding={{ left: 10, right: 10 }}
                  />
                  <YAxis
                    axisLine={false}
                    tickLine={false}
                    tick={{ fill: "#94A3B8", fontSize: 11, fontWeight: 500 }}
                    tickFormatter={formatYAxis}
                  />
                  <Tooltip content={<CustomTooltip />} />
                  <Line
                    type="monotone"
                    name="Users"
                    dataKey="users"
                    stroke="#2563EB"
                    strokeWidth={2}
                    dot={{ r: 4, fill: "#2563EB", strokeWidth: 0 }}
                    activeDot={{ r: 6 }}
                  />
                  <Line
                    type="monotone"
                    name="Properties"
                    dataKey="properties"
                    stroke="#10B981"
                    strokeWidth={2}
                    dot={{ r: 4, fill: "#10B981", strokeWidth: 0 }}
                    activeDot={{ r: 6 }}
                  />
                  <Line
                    type="monotone"
                    name="Revenue (XAF)"
                    dataKey="revenue"
                    stroke="#8B5CF6"
                    strokeWidth={2}
                    dot={{ r: 4, fill: "#8B5CF6", strokeWidth: 0 }}
                    activeDot={{ r: 6 }}
                  />
                </LineChart>
              </ResponsiveContainer>
            ) : (
              <div className="w-full h-full flex flex-col items-center justify-center text-slate-400">
                <p className="text-sm font-semibold">No data available for this period</p>
              </div>
            )}
          </div>
        </div>

        {/* RECENT ACTIVITY — Dynamic from Backend */}
        <div className="bg-white p-6 rounded-md border border-[#E2E8F0] shadow-xs flex flex-col justify-between">
          <div className="flex items-center justify-between mb-5">
            <h3 className="text-[17px] font-bold text-slate-600">
              Recent Activity
            </h3>
            <button
              onClick={() => setIsActivityModalOpen(true)}
              className="text-xs font-bold text-[#2563EB] hover:underline cursor-pointer bg-transparent border-none"
            >
              View All
            </button>
          </div>

          {/* Activity Feed */}
          <div className="space-y-4 flex-1 overflow-y-auto pr-1">
            {widgetLoading ? (
              <div className="w-full bg-white rounded-xl border border-slate-100 overflow-hidden shadow-sm">
                <table className="w-full text-left border-collapse">
                  <tbody>
                    <TableSkeleton rows={5} columns={2} />
                  </tbody>
                </table>
              </div>
            ) : topActivities.length === 0 ? (
              <div className="flex flex-col items-center justify-center h-full py-10 text-center">
                <ClipboardList size={32} className="text-slate-300 mb-2" />
                <p className="text-sm text-slate-400 font-medium">No recent activity</p>
                <p className="text-xs text-slate-300 mt-1">Admin actions will appear here</p>
              </div>
            ) : (
              topActivities.map((act, index) => {
                const config = ACTION_CONFIG[act.action] || DEFAULT_ACTION_CONFIG;
                const ActIcon = config.icon;
                return (
                  <div key={act.id || index} className="flex items-start gap-3">
                    <div
                      className={`w-9 h-9 rounded-full flex items-center justify-center shrink-0 ${config.bgClass}`}
                    >
                      <ActIcon size={16} className={config.iconColorClass} />
                    </div>
                    <div className="flex-1 min-w-0">
                      <p className="text-[13px] font-bold text-slate-600 leading-tight">
                        {act.title}
                      </p>
                      <p className="text-[11px] text-slate-400 font-medium mt-0.5 break-words">
                        {act.description}
                      </p>
                    </div>
                    <span className="text-[11px] font-semibold text-slate-400 whitespace-nowrap self-start mt-0.5">
                      {getRelativeTime(act.time)}
                    </span>
                  </div>
                );
              })
            )}
          </div>
        </div>
      </div>

      {/* 🔹 BOTTOM THREE SECTION CARDS */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
        {/* LANDLORD VERIFICATION */}
        <div className="bg-white p-6 rounded-md border border-[#E2E8F0] shadow-xs">
          <div className="flex items-center justify-between mb-5">
            <h3 className="text-[15px] font-bold text-slate-700">
              Landlord Verification
            </h3>
          </div>

          <div className="space-y-3.5">
            {/* Pending */}
            <div className="flex items-center justify-between py-1 border-b last:border-b-0 border-slate-50">
              <div className="flex items-center gap-3">
                <div className="w-8 h-8 rounded-full bg-[#FFF2E8] flex items-center justify-center shrink-0">
                  <Clock size={15} className="text-[#F97316]" />
                </div>
                <span className="text-[13.5px] font-medium text-slate-500">
                  Pending
                </span>
              </div>
              <span className="text-[15px] font-bold text-slate-600">{statsLoading ? "..." : landlordVerification.pending}</span>
            </div>

            {/* Approved */}
            <div className="flex items-center justify-between py-1 border-b last:border-b-0 border-slate-50">
              <div className="flex items-center gap-3">
                <div className="w-8 h-8 rounded-full bg-[#E6F4EA] flex items-center justify-center shrink-0">
                  <CheckCircle2 size={15} className="text-[#10B981]" />
                </div>
                <span className="text-[13.5px] font-medium text-slate-500">
                  Approved
                </span>
              </div>
              <span className="text-[15px] font-bold text-slate-600">{statsLoading ? "..." : landlordVerification.approved}</span>
            </div>

            {/* Rejected */}
            <div className="flex items-center justify-between py-1 border-b last:border-b-0 border-slate-50">
              <div className="flex items-center gap-3">
                <div className="w-8 h-8 rounded-full bg-[#FCE8E6] flex items-center justify-center shrink-0">
                  <XCircle size={15} className="text-[#EF4444]" />
                </div>
                <span className="text-[13.5px] font-medium text-slate-500">
                  Rejected
                </span>
              </div>
              <span className="text-[15px] font-bold text-slate-600">{statsLoading ? "..." : landlordVerification.rejected}</span>
            </div>
          </div>
        </div>

        {/* PROPERTY LISTINGS */}
        <div className="bg-white p-6 rounded-md border border-[#E2E8F0] shadow-xs">
          <div className="flex items-center justify-between mb-5">
            <h3 className="text-[15px] font-bold text-slate-700">
              Property Listings
            </h3>
          </div>

          <div className="space-y-3.5">
            {/* Pending Review */}
            <div className="flex items-center justify-between py-1 border-b last:border-b-0 border-slate-50">
              <div className="flex items-center gap-3">
                <div className="w-8 h-8 rounded-full bg-[#FFF2E8] flex items-center justify-center shrink-0">
                  <ClipboardList size={15} className="text-[#F97316]" />
                </div>
                <span className="text-[13.5px] font-medium text-slate-500">
                  Pending Review
                </span>
              </div>
              <span className="text-[15px] font-bold text-slate-600">{statsLoading ? "..." : propertyListings.pending}</span>
            </div>

            {/* Approved */}
            <div className="flex items-center justify-between py-1 border-b last:border-b-0 border-slate-50">
              <div className="flex items-center gap-3">
                <div className="w-8 h-8 rounded-full bg-[#E6F4EA] flex items-center justify-center shrink-0">
                  <CheckCircle2 size={15} className="text-[#10B981]" />
                </div>
                <span className="text-[13.5px] font-medium text-slate-500">
                  Approved
                </span>
              </div>
              <span className="text-[15px] font-bold text-slate-600">{statsLoading ? "..." : propertyListings.approved}</span>
            </div>

            {/* Rejected */}
            <div className="flex items-center justify-between py-1 border-b last:border-b-0 border-slate-50">
              <div className="flex items-center gap-3">
                <div className="w-8 h-8 rounded-full bg-[#FCE8E6] flex items-center justify-center shrink-0">
                  <XCircle size={15} className="text-[#EF4444]" />
                </div>
                <span className="text-[13.5px] font-medium text-slate-500">
                  Rejected
                </span>
              </div>
              <span className="text-[15px] font-bold text-slate-600">{statsLoading ? "..." : propertyListings.rejected}</span>
            </div>
          </div>
        </div>

        {/* USER DISTRIBUTION */}
        <div className="bg-white p-6 rounded-md border border-[#E2E8F0] shadow-xs">
          <div className="flex items-center justify-between mb-5">
            <h3 className="text-[15px] font-bold text-slate-700">
              User Distribution
            </h3>
          </div>

          <div className="space-y-3.5">
            {/* Tenants */}
            <div className="flex items-center justify-between py-1 border-b last:border-b-0 border-slate-50">
              <div className="flex items-center gap-3">
                <div className="w-8 h-8 rounded-full bg-[#EFF6FF] flex items-center justify-center shrink-0">
                  <Users size={15} className="text-[#2563EB]" />
                </div>
                <span className="text-[13.5px] font-medium text-slate-500">
                  Tenants
                </span>
              </div>
              <span className="text-[15px] font-bold text-slate-600">{statsLoading ? "..." : userDistribution.tenants.toLocaleString()}</span>
            </div>

            {/* Landlords */}
            <div className="flex items-center justify-between py-1 border-b last:border-b-0 border-slate-50">
              <div className="flex items-center gap-3">
                <div className="w-8 h-8 rounded-full bg-[#E6F4EA] flex items-center justify-center shrink-0">
                  <Home size={15} className="text-[#10B981]" />
                </div>
                <span className="text-[13.5px] font-medium text-slate-500">
                  Landlords
                </span>
              </div>
              <span className="text-[15px] font-bold text-slate-600">{statsLoading ? "..." : userDistribution.landlords.toLocaleString()}</span>
            </div>

            {/* Admins */}
            <div className="flex items-center justify-between py-1 border-b last:border-b-0 border-slate-50">
              <div className="flex items-center gap-3">
                <div className="w-8 h-8 rounded-full bg-[#F3E8FF] flex items-center justify-center shrink-0">
                  <ShieldAlert size={15} className="text-[#8B5CF6]" />
                </div>
                <span className="text-[13.5px] font-medium text-slate-500">
                  Admins
                </span>
              </div>
              <span className="text-[15px] font-bold text-slate-600">{statsLoading ? "..." : (userDistribution.admins || 0).toLocaleString()}</span>
            </div>
          </div>
        </div>
      </div>
      {/* Recent Activities Modal */}
      <Modal
        isOpen={isActivityModalOpen}
        onClose={() => setIsActivityModalOpen(false)}
        title="All Recent Activities"
        subtitle="A comprehensive log of all administrative actions"
        maxWidthClass="max-w-5xl"
        headerAction={
          <button
            onClick={() => setDeleteModalOpen(true)}
            disabled={modalActivities.length === 0}
            className="flex items-center gap-2 px-3 py-1.5 text-xs font-semibold text-red-600 bg-red-50 hover:bg-red-100 rounded-md transition-colors disabled:opacity-50 cursor-pointer disabled:cursor-not-allowed"
          >
            <Trash2 size={14} />
            Clear All Logs
          </button>
        }
      >
        <div className="flex flex-col h-full max-h-[70vh]">
          <div className="flex-1 overflow-y-auto pr-2 space-y-4 min-h-[300px]">
            {modalLoading ? (
              <div className="w-full bg-white rounded-xl border border-slate-100 overflow-hidden shadow-sm">
                <table className="w-full text-left border-collapse">
                  <tbody>
                    <TableSkeleton rows={10} columns={2} />
                  </tbody>
                </table>
              </div>
            ) : modalActivities.length === 0 ? (
              <div className="flex flex-col items-center justify-center h-full py-10 text-center">
                <ClipboardList size={48} className="text-slate-300 mb-3" />
                <p className="text-base text-slate-500 font-medium">No activity logs found</p>
              </div>
            ) : (
              modalActivities.map((act, index) => {
                const config = ACTION_CONFIG[act.action] || DEFAULT_ACTION_CONFIG;
                const ActIcon = config.icon;
                return (
                  <div key={act.id || index} className="flex items-start gap-4 p-3 hover:bg-slate-50 rounded-lg transition-colors border border-transparent hover:border-slate-100">
                    <div className={`w-10 h-10 rounded-full flex items-center justify-center shrink-0 ${config.bgClass}`}>
                      <ActIcon size={18} className={config.iconColorClass} />
                    </div>
                    <div className="flex-1 min-w-0">
                      <div className="flex items-center justify-between gap-2">
                        <p className="text-sm font-bold text-slate-700">{act.title}</p>
                        <span className="text-xs font-semibold text-slate-400 whitespace-nowrap">
                          {new Date(act.time).toLocaleString([], { dateStyle: 'medium', timeStyle: 'short' })}
                        </span>
                      </div>
                      <p className="text-xs text-slate-500 font-medium mt-1">{act.description}</p>

                      {act.admin && (
                        <div className="flex items-center gap-2 mt-2">
                          <span className="text-[10px] font-bold text-slate-400 uppercase tracking-wider">Done By:</span>
                          <span className="text-xs font-semibold text-slate-600">{act.admin.name} ({act.admin.email})</span>
                        </div>
                      )}
                    </div>
                  </div>
                );
              })
            )}
          </div>

          {totalActivityPages > 1 && (
            <div className="mt-6 border-t border-slate-100 pt-4">
              <Pagination
                currentPage={activityPage}
                totalPages={totalActivityPages}
                onPageChange={setActivityPage}
              />
            </div>
          )}
        </div>
      </Modal>

      {/* Delete Confirmation Modal */}
      <DeleteConfirmModal
        isOpen={deleteModalOpen}
        onClose={() => !clearActivitiesMutation.isPending && setDeleteModalOpen(false)}
        onConfirm={handleClearAll}
        title="Clear All Activities"
        message="Are you sure you want to permanently delete ALL recent activity logs? This action cannot be undone."
        isLoading={clearActivitiesMutation.isPending}
      />
    </div>
  );
};

export default Dashboard;
