import React, { useState } from "react";
import { useNavigate, useLocation } from "react-router-dom";
import { useQueryClient } from "@tanstack/react-query";
import Select from "react-select";
import {
    Banknote,
    Plus,
    Download,
    Eye,
    ArrowUp,
    ArrowDown,
    Search,
    Edit3,
    X,
    Check,
    RefreshCw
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
import useDebounce from "../../hooks/useDebounce";
import TableSkeleton from "../../components/common/TableSkeleton";
import Pagination from "../../components/common/Pagination";
import {
    useGetAdminSubscriptionPlans,
    useGetAdminSubscriptionStats,
    useGetAdminSubscriptionTransactions
} from "../../hooks/queries/useAdminSubscriptions";
import getImageUrl from "../../utils/imageUtils";

const SubscriptionAndPayment = () => {
    const navigate = useNavigate();
    const queryClient = useQueryClient();
    const [isRefreshing, setIsRefreshing] = useState(false);

    const handleRefresh = async () => {
        setIsRefreshing(true);
        await queryClient.invalidateQueries({ queryKey: ['admin-subscriptions'] });
        setIsRefreshing(false);
    };

    // 🔹 TABS STATE
    const location = useLocation();
    const queryParams = new URLSearchParams(location.search);
    const initialTab = queryParams.get("tab") || "plans";
    const [activeTab, setActiveTab] = useState(initialTab);
    const [viewPlanModal, setViewPlanModal] = useState(null);

    // 🔹 FILTER SELECTORS FOR TRANSACTIONS
    const statusOptions = [
        { value: "All Status", label: "All Status" },
        { value: "Success", label: "Success" },
        { value: "Pending", label: "Pending" },
        { value: "Failed", label: "Failed" },
    ];
    const [selectedStatus, setSelectedStatus] = useState(statusOptions[0]);

    // 🔹 FILTER SELECTORS FOR TRANSACTIONS
    const paymentMethodOptions = [
        { value: "All", label: "All Methods" },
        { value: "stripe", label: "Stripe" },
        { value: "mtn", label: "MTN MoMo" },
        { value: "orange", label: "Orange" }
    ];
    const [selectedPaymentMethod, setSelectedPaymentMethod] = useState(paymentMethodOptions[0]);

    const txnUserTypeOptions = [
        { value: "All", label: "All Roles" },
        { value: "Tenant", label: "Tenant" },
        { value: "Landlord", label: "Landlord" },
    ];
    const [selectedTxnUserType, setSelectedTxnUserType] = useState(txnUserTypeOptions[0]);

    const [searchQuery, setSearchQuery] = useState("");
    const debouncedSearchQuery = useDebounce(searchQuery, 500);
    const [currentPage, setCurrentPage] = useState(1);

    // 🔹 GLOBAL PERIOD FILTER FOR REVENUE TAB
    const periodOptions = [
        { value: "this_month", label: "This Month" },
        { value: "last_month", label: "Last Month" },
        { value: "this_year", label: "This Year" },
        { value: "all_time", label: "All Time" }
    ];
    const [globalPeriod, setGlobalPeriod] = useState(periodOptions[0]);
    // 🔹 FILTER SELECTORS FOR PLANS
    const planUserTypeOptions = [
        { value: "All", label: "All Users" },
        { value: "Tenant", label: "Tenant" },
        { value: "Landlord", label: "Landlord" },
    ];
    const [planUserType, setPlanUserType] = useState(planUserTypeOptions[0]);

    const planStatusOptions = [
        { value: "All", label: "All Status" },
        { value: "Active", label: "Active" },
        { value: "Inactive", label: "Inactive" },
    ];
    const [planStatus, setPlanStatus] = useState(planStatusOptions[0]);
    const [planSearch, setPlanSearch] = useState("");
    const debouncedPlanSearch = useDebounce(planSearch, 500);
    const [currentPlanPage, setCurrentPlanPage] = useState(1);

    // 🔹 REACT-SELECT CUSTOM STYLES
    const selectStyles = {
        control: (provided) => ({
            ...provided,
            border: "none",
            boxShadow: "none",
            background: "transparent",
            cursor: "pointer",
            minHeight: '32px'
        }),
        valueContainer: (provided) => ({
            ...provided,
            padding: '0 8px',
        }),
        indicatorSeparator: () => ({
            display: "none",
        }),
        singleValue: (provided) => ({
            ...provided,
            color: "#475569",
            fontWeight: "600",
        }),
    };

    // 🔹 API HOOKS
    const { data: plansRes, isLoading: isLoadingPlans } = useGetAdminSubscriptionPlans({
        userType: planUserType.value === "All" ? "" : planUserType.value,
        status: planStatus.value === "All" ? "" : planStatus.value,
        search: debouncedPlanSearch,
        page: currentPlanPage,
        limit: 10
    });
    // subscriptionService returns response.data directly, so plansRes is { items, pagination }
    const apiPlans = plansRes?.items || plansRes?.rows || (Array.isArray(plansRes) ? plansRes : []);
    const plansTotalPages = plansRes?.pagination?.totalPages || 1;

    const { data: dynamicStats } = useGetAdminSubscriptionStats({ period: globalPeriod.value });

    const { data: txnRes, isLoading: isLoadingTxn } = useGetAdminSubscriptionTransactions({
        status: selectedStatus.value === "All Status" ? "" : selectedStatus.value,
        paymentMethod: selectedPaymentMethod.value === "All" ? "" : selectedPaymentMethod.value,
        userType: selectedTxnUserType.value === "All" ? "" : selectedTxnUserType.value,
        search: debouncedSearchQuery,
        page: currentPage,
        limit: 10,
        period: globalPeriod.value
    });

    const txnTotalPages = txnRes?.pagination?.totalPages || 1;

    const stats = [
        {
            title: "Total Revenue",
            value: dynamicStats?.totalRevenue !== undefined ? `XAF ${Number(dynamicStats.totalRevenue).toLocaleString()}` : "XAF 0",
            subtext: "Total earnings",
            trend: dynamicStats?.revenueTrend !== undefined ? `${Math.abs(dynamicStats.revenueTrend)}%` : "18.6%",
            trendIcon: (dynamicStats?.revenueTrend >= 0) ? ArrowUp : ArrowDown,
            colorClass: "bg-[#E6F4EA] text-[#10B981]",
            trendColor: (dynamicStats?.revenueTrend >= 0) ? "text-[#10B981]" : "text-[#EF4444]",
        },
        {
            title: "Active Subscriptions",
            value: dynamicStats?.activeSubscriptions !== undefined ? dynamicStats.activeSubscriptions.toLocaleString() : "1,248",
            subtext: "Active users",
            trend: dynamicStats?.subsTrend !== undefined ? `${Math.abs(dynamicStats.subsTrend)}%` : "8.7%",
            trendIcon: (dynamicStats?.subsTrend >= 0) ? ArrowUp : ArrowDown,
            colorClass: "bg-[#EFF6FF] text-[#2563EB]",
            trendColor: (dynamicStats?.subsTrend >= 0) ? "text-[#10B981]" : "text-[#EF4444]",
        }
    ];

    // 🔹 REVENUE OVERVIEW CHART DATA
    const lineData = dynamicStats?.chartData?.length > 0
        ? dynamicStats.chartData
        : [
            { name: "No Data", revenue: 0 }
        ];

    // Merge API plans into UI format
    const plans = apiPlans?.length > 0 ? apiPlans.map((p, idx) => ({
        name: p.name,
        price: `XAF ${Number(p.price).toLocaleString()}`,
        durationDays: p.durationDays,
        period: `/${p.durationDays} days`,
        status: p.isActive ? "Active" : "Inactive",
        description: p.description,
        features: p.description ? [p.description] : ["No description available"],
        userType: p.userType ? p.userType.charAt(0).toUpperCase() + p.userType.slice(1) : "Both",
        activeUsers: p.activeUsers !== undefined ? p.activeUsers.toLocaleString() : "0",
        revenue: p.revenue !== undefined ? `XAF ${Number(p.revenue).toLocaleString()}` : "XAF 0",
        popular: idx === 1 || p.price > 10,
        createdAt: new Date(p.createdAt).toLocaleDateString("en-US", { year: 'numeric', month: 'short', day: 'numeric' }),
        rawId: p.id
    })) : [];

    // 🔹 RECHARTS TOOLTIP FORMATTER
    const formatYAxis = (value) => {
        if (value === 0) return "XAF 0";
        if (value >= 1000) return `XAF ${value / 1000}K`;
        return `XAF ${value}`;
    };

    const CustomChartTooltip = ({ active, payload, label }) => {
        if (active && payload && payload.length) {
            return (
                <div className="bg-white p-3 rounded-lg border border-slate-100 shadow-xl text-xs">
                    <p className="font-bold text-slate-800 mb-1">{label}</p>
                    <div className="flex items-center gap-2">
                        <span className="w-2 h-2 rounded-full bg-[#2563EB]"></span>
                        <span className="text-slate-500 font-semibold">Revenue:</span>
                        <span className="font-extrabold text-slate-900">
                            XAF {payload[0].value.toLocaleString()}
                        </span>
                    </div>
                </div>
            );
        }
        return null;
    };

    // 🔹 DYNAMIC TRANSACTIONS SEARCH & FILTER
    const apiTxns = txnRes?.items || txnRes?.rows || (Array.isArray(txnRes) ? txnRes : []);
    const filteredTransactions = apiTxns.length > 0 ? apiTxns.map(txn => {
        const isCompleted = txn.paymentStatus === 'completed';
        const isFailed = txn.paymentStatus === 'failed';
        return {
            id: txn.transactionId || `TXN-${txn.id}`,
            user: {
                name: txn.user?.name || "Unknown",
                email: txn.user?.email || "No email",
                avatar: getImageUrl(txn.user?.profilePicUrl, `https://ui-avatars.com/api/?name=${encodeURIComponent(txn.user?.name || 'U')}&background=random`),
            },
            plan: txn.plan?.name || "Unknown",
            planColor: "bg-[#F3E8FF] text-[#8B5CF6]",
            listing: txn.listing || null,
            amount: `XAF ${Number(txn.amount).toLocaleString()}`,
            method: txn.paymentMethod || "Stripe",
            methodDetails: "",
            status: isCompleted ? 'Success' : (txn.paymentStatus.charAt(0).toUpperCase() + txn.paymentStatus.slice(1)),
            statusColor: isCompleted ? "bg-[#E6F4EA] text-[#10B981]" : (isFailed ? "bg-[#FCE8E6] text-[#EF4444]" : "bg-[#FFFBEB] text-[#F59E0B]"),
            date: new Date(txn.createdAt).toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' }),
            time: new Date(txn.createdAt).toLocaleTimeString('en-US', { hour: '2-digit', minute: '2-digit', hour12: true }),
            rawId: txn.id
        };
    }) : [];

    return (
        <div className="-m-4 p-6 min-h-[calc(100vh-4rem)] flex flex-col font-sans bg-gray-50 space-y-6">
            <div className="flex flex-col gap-6">
                <div className="flex flex-col md:flex-row md:items-center md:justify-between gap-4">
                    <div>
                        <h1 className="text-[28px] font-bold text-[#0F172A] tracking-tight">
                            Subscriptions & Payments
                        </h1>
                        <p className="text-sm text-[#64748B]">
                            Manage subscriptions, payments, and revenue for the platform.
                        </p>
                    </div>

                    {/* HEADER ACTIONS */}
                    <div className="flex items-center gap-3 self-start md:self-auto">
                        <button
                            onClick={handleRefresh}
                            disabled={isRefreshing}
                            className={`flex items-center justify-center gap-2 bg-white border border-[#E2E8F0] hover:bg-[#F8FAFC] text-[#334155] px-4 py-2.5 rounded-xl text-sm font-semibold shadow-xs transition-colors duration-200 cursor-pointer ${isRefreshing ? "opacity-75 cursor-not-allowed" : ""}`}
                        >
                            <RefreshCw size={16} className={isRefreshing ? "animate-spin text-[#2563EB]" : ""} />
                            <span className="hidden sm:inline">{isRefreshing ? "Refreshing..." : "Refresh"}</span>
                        </button>
                        {activeTab === "plans" && (
                            <button
                                onClick={() => navigate("/admin/payments/add")}
                                className="flex items-center justify-center gap-2 bg-[#2563EB] hover:bg-blue-700 text-white px-4 py-2.5 rounded-xl text-sm font-semibold shadow-sm transition-colors duration-200 cursor-pointer"
                            >
                                <Plus size={16} strokeWidth={2.5} />
                                <span>Add New Plan</span>
                            </button>
                        )}
                    </div>
                </div>

                {/* TABS */}
                <div className="flex items-center gap-6 border-b border-gray-200">
                    <button
                        onClick={() => setActiveTab('plans')}
                        className={`pb-3 text-sm font-bold transition-colors cursor-pointer ${activeTab === 'plans' ? 'text-[#2563EB] border-b-2 border-[#2563EB]' : 'text-slate-500 hover:text-slate-700'}`}
                    >
                        Subscription Plans
                    </button>
                    <button
                        onClick={() => setActiveTab('revenue')}
                        className={`pb-3 text-sm font-bold transition-colors cursor-pointer ${activeTab === 'revenue' ? 'text-[#2563EB] border-b-2 border-[#2563EB]' : 'text-slate-500 hover:text-slate-700'}`}
                    >
                        Revenue & Transactions
                    </button>
                </div>
            </div>

            {/* TAB CONTENT: PLANS */}
            {activeTab === "plans" && (
                <div className="flex flex-col gap-6">
                    {/* SUBSCRIPTION PLANS TABLE */}
                    <div className="bg-white p-5 rounded-md border border-[#E2E8F0] shadow-xs flex flex-col">
                        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 pb-4 border-b border-slate-100">
                            <h3 className="text-[16px] font-bold text-slate-700">Available Plans</h3>

                            <div className="flex flex-wrap items-center gap-2 self-start sm:self-auto">
                                {/* Search Bar */}
                                <div className="relative min-w-[220px]">
                                    <Search size={14} className="absolute left-2.5 top-1/2 -translate-y-1/2 text-slate-400" />
                                    <input
                                        type="text"
                                        placeholder="Search plans by name..."
                                        value={planSearch}
                                        onChange={(e) => setPlanSearch(e.target.value)}
                                        className="w-full pl-8 pr-3 py-1.5 text-[12px] bg-slate-50 hover:bg-slate-100 focus:bg-white border border-[#E2E8F0] focus:border-slate-300 rounded-md text-slate-600 font-medium placeholder-slate-400 outline-none transition-all duration-200 shadow-3xs"
                                    />
                                </div>

                                {/* User Type Filter */}
                                <div className="bg-slate-50 hover:bg-slate-100 px-2 rounded-md border border-[#E2E8F0] text-[12px] font-semibold text-slate-500 min-w-[120px] hover:border-slate-300 transition-colors shadow-3xs cursor-pointer flex items-center">
                                    <Select
                                        value={planUserType}
                                        onChange={setPlanUserType}
                                        options={planUserTypeOptions}
                                        isSearchable={false}
                                        className="text-[12px] font-semibold text-slate-500 w-full"
                                        classNamePrefix="react-select"
                                        styles={selectStyles}
                                    />
                                </div>

                                {/* Status Filter */}
                                <div className="bg-slate-50 hover:bg-slate-100 px-2 rounded-md border border-[#E2E8F0] text-[12px] font-semibold text-slate-500 min-w-[120px] hover:border-slate-300 transition-colors shadow-3xs cursor-pointer flex items-center">
                                    <Select
                                        value={planStatus}
                                        onChange={setPlanStatus}
                                        options={planStatusOptions}
                                        isSearchable={false}
                                        className="text-[12px] font-semibold text-slate-500 w-full"
                                        classNamePrefix="react-select"
                                        styles={selectStyles}
                                    />
                                </div>
                            </div>
                        </div>

                        {/* Table Element */}
                        <div className="overflow-x-auto mt-2">
                            <table className="w-full text-left border-collapse min-w-[800px]">
                                <thead>
                                    <tr className="border-b border-slate-100 text-[11px] font-bold text-slate-400 uppercase tracking-wider bg-slate-50/50">
                                        <th className="py-4 px-4 rounded-tl-md">Plan Name</th>
                                        <th className="py-4 px-3">Target User</th>
                                        <th className="py-4 px-3">Price</th>
                                        <th className="py-4 px-3">Duration</th>
                                        <th className="py-4 px-3">Created At</th>
                                        <th className="py-4 px-3">Status</th>
                                        <th className="py-4 px-3 text-center">Active Subs</th>
                                        <th className="py-4 px-4 text-right rounded-tr-md">Actions</th>
                                    </tr>
                                </thead>
                                <tbody className="divide-y divide-slate-50">
                                    {isLoadingPlans ? (
                                        <TableSkeleton columns={8} rows={3} />
                                    ) : plans.length > 0 ? (
                                        plans.map((plan, index) => (
                                            <tr key={index} className="text-sm text-slate-600 hover:bg-slate-50/50 transition-colors group">
                                                <td className="py-4 px-4">
                                                    <div className="flex flex-col">
                                                        <div className="flex items-center gap-2">
                                                            <span className="font-extrabold text-slate-800 text-[13px]">{plan.name}</span>
                                                        </div>
                                                        <span className="text-[11px] text-slate-400 font-medium truncate max-w-[200px] mt-0.5">{plan.description}</span>
                                                    </div>
                                                </td>
                                                <td className="py-4 px-3">
                                                    <span className="bg-slate-100 text-slate-600 text-[11px] font-bold px-2.5 py-1 rounded-md border border-slate-200">
                                                        {plan.userType}
                                                    </span>
                                                </td>
                                                <td className="py-4 px-3 font-black text-slate-800 text-[14px]">{plan.price}</td>
                                                <td className="py-4 px-3 text-[12px] font-semibold text-slate-500">{plan.durationDays} Days</td>
                                                <td className="py-4 px-3 text-[12px] font-semibold text-slate-600">{plan.createdAt}</td>
                                                <td className="py-4 px-3">
                                                    <span className={`px-2.5 py-1 rounded-full text-[10px] font-bold ${plan.status === 'Active' ? 'bg-[#E6F4EA] text-[#10B981]' : 'bg-slate-100 text-slate-500'}`}>
                                                        {plan.status}
                                                    </span>
                                                </td>
                                                <td className="py-4 px-3 text-center font-bold text-slate-700">{plan.activeUsers}</td>
                                                <td className="py-4 px-4 text-right">
                                                    <div className="flex items-center justify-end gap-2">
                                                        <button
                                                            onClick={() => setViewPlanModal(plan)}
                                                            className="p-1.5 hover:text-blue-600 hover:bg-blue-50 text-slate-400 rounded transition-all cursor-pointer"
                                                            title="View Details"
                                                        >
                                                            <Eye size={16} />
                                                        </button>
                                                        <button
                                                            onClick={() => navigate(`/admin/payments/edit/${plan.rawId}`)}
                                                            className="inline-flex items-center gap-1.5 px-3 py-1.5 bg-white border border-slate-200 hover:border-blue-500 hover:text-blue-600 text-slate-600 text-[11px] font-bold rounded shadow-sm transition-all cursor-pointer"
                                                        >
                                                            <Edit3 size={13} />
                                                            Edit Plan
                                                        </button>
                                                    </div>
                                                </td>
                                            </tr>
                                        ))
                                    ) : (
                                        <tr>
                                            <td colSpan="8" className="py-12 text-center text-slate-400 font-medium bg-slate-50/30">
                                                No subscription plans found matching your criteria.
                                            </td>
                                        </tr>
                                    )}
                                </tbody>
                            </table>
                        </div>

                        {/* Table Pagination Footer for Plans */}
                        <div className="border-t border-slate-100">
                            <Pagination
                                currentPage={currentPlanPage}
                                totalPages={plansTotalPages}
                                onPageChange={setCurrentPlanPage}
                                disabled={isLoadingPlans}
                            />
                        </div>
                    </div>
                </div>
            )}

            {/* TAB CONTENT: REVENUE & TRANSACTIONS */}
            {activeTab === "revenue" && (
                <div className="flex flex-col gap-6">
                    {/* GLOBAL PERIOD FILTER */}
                    <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between bg-white p-4 rounded-md border border-[#E2E8F0] shadow-xs gap-4">
                        <h3 className="text-[16px] font-bold text-slate-700">Revenue Dashboard</h3>
                        <div className="w-[180px]">
                            <Select
                                value={globalPeriod}
                                onChange={setGlobalPeriod}
                                options={periodOptions}
                                isSearchable={false}
                                className="text-[12px] font-semibold text-slate-600"
                                classNamePrefix="react-select"
                                styles={selectStyles}
                            />
                        </div>
                    </div>

                    {/* STATS CARDS SECTION */}
                    <div className="grid grid-cols-1 sm:grid-cols-2 gap-6">
                        {stats.map((item, i) => {
                            const Icon = item.trendIcon;
                            return (
                                <div
                                    key={i}
                                    className="bg-white p-4 rounded-md border border-[#E2E8F0] shadow-xs flex items-center gap-3 hover:shadow-sm transition-all duration-300 min-w-0"
                                >
                                    <div className={`w-8 h-8 rounded-full flex items-center justify-center shrink-0 ${item.colorClass}`}>
                                        <Banknote size={14} strokeWidth={2.5} />
                                    </div>
                                    <div className="min-w-0 flex-1">
                                        <span className="text-[10px] font-bold text-slate-400 uppercase tracking-wider block truncate">
                                            {item.title}
                                        </span>
                                        <h3 className="text-xs sm:text-sm md:text-base font-extrabold text-slate-800 mt-0.5 leading-tight break-words">
                                            {item.value}
                                        </h3>
                                        <div className="flex items-center gap-1 mt-1 text-[9px] font-semibold whitespace-nowrap">
                                            <span className={`flex items-center gap-0.5 shrink-0 ${item.trendColor}`}>
                                                <Icon size={10} strokeWidth={3} />
                                                {item.trend}
                                            </span>
                                            <span className="text-slate-400 font-medium">vs last month</span>
                                        </div>
                                    </div>
                                </div>
                            );
                        })}
                    </div>

                    {/* TOP CHART ROW */}
                    <div className="grid grid-cols-1 gap-6">
                        {/* REVENUE OVERVIEW (CHART) */}
                        <div className="bg-white p-5 rounded-md border border-[#E2E8F0] shadow-xs flex flex-col">
                            <div className="flex items-center justify-between mb-4">
                                <h3 className="text-[16px] font-bold text-slate-700">Revenue Overview</h3>
                            </div>

                            <div className="h-[250px] w-full mt-2">
                                <ResponsiveContainer width="100%" height="100%">
                                    <LineChart data={lineData} margin={{ top: 5, right: 10, left: -20, bottom: 0 }}>
                                        <CartesianGrid vertical={false} stroke="#F1F5F9" />
                                        <XAxis
                                            dataKey="name"
                                            axisLine={false}
                                            tickLine={false}
                                            tick={{ fill: "#94A3B8", fontSize: 11, fontWeight: 500 }}
                                            minTickGap={30}
                                        />
                                        <YAxis
                                            axisLine={false}
                                            tickLine={false}
                                            tickFormatter={formatYAxis}
                                            tick={{ fill: "#94A3B8", fontSize: 11, fontWeight: 500 }}
                                            width={60}
                                        />
                                        <Tooltip content={<CustomChartTooltip />} />
                                        <Line
                                            type="monotone"
                                            dataKey="revenue"
                                            stroke="#2563EB"
                                            strokeWidth={3}
                                            dot={false}
                                            activeDot={{ r: 6, fill: "#2563EB", strokeWidth: 0 }}
                                        />
                                    </LineChart>
                                </ResponsiveContainer>
                            </div>
                        </div>
                    </div>

                    {/* RECENT TRANSACTIONS TABLE */}
                    <div className="bg-white p-5 rounded-md border border-[#E2E8F0] shadow-xs flex flex-col">
                        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 pb-4 border-b border-slate-100">
                            <h3 className="text-[16px] font-bold text-slate-700">Recent Transactions</h3>

                            <div className="flex flex-wrap items-center gap-2 self-start sm:self-auto">
                                {/* Search Bar */}
                                <div className="flex flex-col gap-1">
                                    <span className="text-[10px] font-bold text-slate-400 uppercase tracking-wider px-1">Search</span>
                                    <div className="relative min-w-[200px]">
                                        <Search size={14} className="absolute left-2.5 top-1/2 -translate-y-1/2 text-slate-400" />
                                        <input
                                            type="text"
                                            placeholder="Search transactions..."
                                            value={searchQuery}
                                            onChange={(e) => setSearchQuery(e.target.value)}
                                            className="w-full pl-8 pr-3 min-h-[34px] text-[12px] bg-slate-50 hover:bg-slate-100 focus:bg-white border border-[#E2E8F0] focus:border-slate-300 rounded-md text-slate-600 font-medium placeholder-slate-400 outline-none transition-all duration-200 shadow-3xs"
                                        />
                                    </div>
                                </div>

                                <div className="flex flex-col gap-1">
                                    <span className="text-[10px] font-bold text-slate-400 uppercase tracking-wider px-1">Method</span>
                                    <div className="bg-slate-50 hover:bg-slate-100 px-1 rounded-md border border-[#E2E8F0] text-[12px] font-semibold text-slate-500 min-w-[140px] hover:border-slate-300 transition-colors shadow-3xs cursor-pointer flex items-center">
                                        <Select
                                            value={selectedPaymentMethod}
                                            onChange={setSelectedPaymentMethod}
                                            options={paymentMethodOptions}
                                            isSearchable={false}
                                            className="text-[12px] font-semibold text-slate-500 w-full"
                                            classNamePrefix="react-select"
                                            styles={selectStyles}
                                        />
                                    </div>
                                </div>
                                <div className="flex flex-col gap-1">
                                    <span className="text-[10px] font-bold text-slate-400 uppercase tracking-wider px-1">Role</span>
                                    <div className="bg-slate-50 hover:bg-slate-100 px-1 rounded-md border border-[#E2E8F0] text-[12px] font-semibold text-slate-500 min-w-[130px] hover:border-slate-300 transition-colors shadow-3xs cursor-pointer flex items-center">
                                        <Select
                                            value={selectedTxnUserType}
                                            onChange={setSelectedTxnUserType}
                                            options={txnUserTypeOptions}
                                            isSearchable={false}
                                            className="text-[12px] font-semibold text-slate-500 w-full"
                                            classNamePrefix="react-select"
                                            styles={selectStyles}
                                        />
                                    </div>
                                </div>
                                <div className="flex flex-col gap-1">
                                    <span className="text-[10px] font-bold text-slate-400 uppercase tracking-wider px-1">Status</span>
                                    <div className="bg-slate-50 hover:bg-slate-100 px-1 rounded-md border border-[#E2E8F0] text-[12px] font-semibold text-slate-500 min-w-[140px] hover:border-slate-300 transition-colors shadow-3xs cursor-pointer flex items-center">
                                        <Select
                                            value={selectedStatus}
                                            onChange={setSelectedStatus}
                                            options={statusOptions}
                                            isSearchable={false}
                                            className="text-[12px] font-semibold text-slate-500 w-full"
                                            classNamePrefix="react-select"
                                            styles={selectStyles}
                                        />
                                    </div>
                                </div>
                            </div>
                        </div>

                        {/* Table Element */}
                        <div className="overflow-x-auto mt-2 [&::-webkit-scrollbar]:hidden [-ms-overflow-style:none] [scrollbar-width:none]">
                            <table className="w-full text-left border-collapse">
                                <thead>
                                    <tr className="border-b border-slate-100 text-[11px] font-bold text-slate-400 uppercase tracking-wider bg-slate-50/50">
                                        <th className="py-4 px-4 rounded-tl-md whitespace-nowrap">Transaction ID</th>
                                        <th className="py-4 px-3 whitespace-nowrap">User</th>
                                        <th className="py-4 px-3 whitespace-nowrap">Plan</th>
                                        <th className="py-4 px-3 whitespace-nowrap">Property</th>
                                        <th className="py-4 px-3 whitespace-nowrap">Amount</th>
                                        <th className="py-4 px-3 whitespace-nowrap">Method</th>
                                        <th className="py-4 px-3 whitespace-nowrap">Status</th>
                                        <th className="py-4 px-3 whitespace-nowrap">Date</th>
                                        <th className="py-4 px-4 text-right rounded-tr-md whitespace-nowrap">Actions</th>
                                    </tr>
                                </thead>
                                <tbody className="divide-y divide-slate-50">
                                    {isLoadingTxn ? (
                                        <TableSkeleton columns={9} rows={5} />
                                    ) : filteredTransactions.length > 0 ? (
                                        filteredTransactions.map((txn, index) => (
                                            <tr key={index} className="text-xs text-slate-600 font-semibold hover:bg-slate-50/50 transition-colors">
                                                <td className="py-3 px-4 text-slate-800 font-bold text-[12px] whitespace-nowrap">{txn.id}</td>
                                                <td className="py-3 px-3">
                                                    <div className="flex items-center gap-2">
                                                        <img
                                                            src={txn.user.avatar}
                                                            alt={txn.user.name}
                                                            className="w-8 h-8 rounded-full object-cover shrink-0"
                                                            onError={(e) => { e.target.onerror = null; e.target.src = `https://ui-avatars.com/api/?name=${encodeURIComponent(txn.user.name)}&background=random`; }}
                                                        />
                                                        <div className="min-w-0">
                                                            <h4 className="font-extrabold text-slate-800 leading-tight truncate">{txn.user.name}</h4>
                                                            <span className="text-[10px] text-slate-400 font-medium block truncate">{txn.user.email}</span>
                                                        </div>
                                                    </div>
                                                </td>
                                                <td className="py-3 px-3">
                                                    <span className={`px-2 py-0.5 rounded text-[10px] font-extrabold whitespace-nowrap ${txn.planColor}`}>
                                                        {txn.plan}
                                                    </span>
                                                </td>
                                                <td className="py-3 px-3 whitespace-nowrap">
                                                    {txn.listing ? (
                                                        <div className="min-w-0">
                                                            <span className="text-[11px] font-bold text-amber-800 block truncate max-w-[160px]" title={txn.listing.title}>
                                                                {txn.listing.title}
                                                            </span>
                                                            <span className="text-[9.5px] font-mono text-slate-400">
                                                                {txn.listing.listingId}
                                                            </span>
                                                        </div>
                                                    ) : (
                                                        <span className="text-slate-400">-</span>
                                                    )}
                                                </td>
                                                <td className="py-3 px-3 font-bold text-slate-800 whitespace-nowrap">{txn.amount}</td>
                                                <td className="py-3 px-3 text-[11px] text-slate-500 font-medium whitespace-nowrap">
                                                    {txn.method} <span className="text-slate-400">{txn.methodDetails}</span>
                                                </td>
                                                <td className="py-3 px-3 whitespace-nowrap">
                                                    <span className={`px-2 py-0.5 rounded text-[10px] font-extrabold ${txn.statusColor}`}>
                                                        {txn.status}
                                                    </span>
                                                </td>
                                                <td className="py-3 px-3 whitespace-nowrap">
                                                    <span className="text-slate-700 block">{txn.date}</span>
                                                    <span className="text-[10px] text-slate-400 font-medium block mt-0.5">{txn.time}</span>
                                                </td>
                                                <td className="py-3 px-4 text-right">
                                                    <div className="flex items-center justify-end gap-1 text-slate-400">
                                                        <button
                                                            onClick={() => navigate(`/admin/payments/transactions/${txn.rawId}`)}
                                                            className="p-1.5 hover:text-slate-700 hover:bg-slate-100 rounded transition-all cursor-pointer"
                                                        >
                                                            <Eye size={15} />
                                                        </button>
                                                    </div>
                                                </td>
                                            </tr>
                                        ))
                                    ) : (
                                        <tr>
                                            <td colSpan="9" className="py-8 text-center text-slate-400 font-medium bg-slate-50/30">
                                                No transactions found matching filters.
                                            </td>
                                        </tr>
                                    )}
                                </tbody>
                            </table>
                        </div>

                        {/* Table Pagination Footer */}
                        <div className="border-t border-slate-100">
                            <Pagination
                                currentPage={currentPage}
                                totalPages={txnTotalPages}
                                onPageChange={setCurrentPage}
                                disabled={isLoadingTxn}
                            />
                        </div>
                    </div>
                </div>
            )}

            {/* MODAL: VIEW PLAN DETAILS */}
            {viewPlanModal && (
                <div
                    className="fixed inset-0 z-50 flex items-center justify-center bg-slate-900/50 backdrop-blur-sm p-4"
                    onClick={() => setViewPlanModal(null)}
                >
                    <div
                        className="bg-white rounded-xl shadow-2xl w-full max-w-sm overflow-hidden flex flex-col relative animate-in fade-in zoom-in duration-200"
                        onClick={(e) => e.stopPropagation()}
                    >
                        {/* Close button */}
                        <button
                            onClick={() => setViewPlanModal(null)}
                            className="absolute top-3 right-3 p-1.5 bg-slate-100 hover:bg-slate-200 text-slate-600 rounded-full transition-colors z-10 cursor-pointer"
                        >
                            <X size={16} />
                        </button>

                        {/* Card Content */}
                        <div className="p-6">
                            {/* Header */}
                            <div className="text-center pb-4 pt-2">
                                <div className="flex justify-center items-center gap-2 mb-2">
                                    <span className="text-sm font-black text-slate-800 uppercase tracking-wide">
                                        {viewPlanModal.name}
                                    </span>
                                    <span className="bg-slate-100 text-slate-600 text-[9px] font-bold px-2 py-0.5 rounded-md">
                                        {viewPlanModal.userType}
                                    </span>
                                </div>
                                <div className="mt-3 flex items-baseline justify-center">
                                    <span className="text-[36px] font-extrabold text-slate-900 tracking-tight">{viewPlanModal.price}</span>
                                    <span className="text-[12px] text-slate-500 font-semibold ml-1">{viewPlanModal.period}</span>
                                </div>
                                <div className="mt-3 flex items-center justify-center gap-3">
                                    <span className={`text-[10px] font-bold px-3 py-1 rounded-full inline-block ${viewPlanModal.status === 'Active' ? 'bg-[#E6F4EA] text-[#10B981]' : 'bg-slate-100 text-slate-500'}`}>
                                        {viewPlanModal.status}
                                    </span>
                                    <span className="text-[11px] font-semibold text-slate-500">
                                        Created: {viewPlanModal.createdAt}
                                    </span>
                                </div>
                            </div>

                            {/* Features Bullet List */}
                            <div className="space-y-3 py-5 border-t border-slate-100 mt-2">
                                <span className="text-[10px] font-bold text-slate-400 uppercase tracking-wider block mb-1">
                                    Plan Details
                                </span>
                                {viewPlanModal.features.map((feat, fidx) => (
                                    <div key={fidx} className="flex items-start gap-2.5 text-xs font-semibold text-slate-600">
                                        <Check size={16} className="text-[#10B981] shrink-0 mt-0.5" strokeWidth={3} />
                                        <span className="leading-relaxed">{feat}</span>
                                    </div>
                                ))}
                            </div>

                            {/* Lower Info */}
                            <div className="flex justify-between items-center bg-slate-50 rounded-lg p-3 mb-5 border border-slate-100">
                                <div className="text-center w-1/2 border-r border-slate-200">
                                    <span className="block font-black text-slate-800 text-[14px]">{viewPlanModal.activeUsers}</span>
                                    <span className="block text-[10px] font-bold text-slate-500 mt-0.5 uppercase tracking-wider">Active Users</span>
                                </div>
                                <div className="text-center w-1/2">
                                    <span className="block font-black text-[#10B981] text-[14px]">{viewPlanModal.revenue}</span>
                                    <span className="block text-[10px] font-bold text-slate-500 mt-0.5 uppercase tracking-wider">Revenue</span>
                                </div>
                            </div>

                            {/* Edit Plan Button */}
                            <button
                                onClick={() => {
                                    setViewPlanModal(null);
                                    navigate(`/admin/payments/edit/${viewPlanModal.rawId}`);
                                }}
                                className="py-3 rounded-xl text-xs font-extrabold w-full transition-all duration-200 cursor-pointer bg-[#2563EB] hover:bg-blue-700 text-white shadow-md shadow-blue-500/20"
                            >
                                Edit Plan Configuration
                            </button>
                        </div>
                    </div>
                </div>
            )}
        </div>
    );
};

export default SubscriptionAndPayment;