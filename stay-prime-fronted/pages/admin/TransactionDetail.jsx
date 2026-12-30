import React from "react";
import { useNavigate, useParams } from "react-router-dom";
import {
    ArrowLeft,
    User,
    CheckCircle,
    Copy,
    FileCheck,
    Settings,
    Clock,
} from "lucide-react";
import { toast, Toaster } from "react-hot-toast";
import { useGetAdminSubscriptionTransaction } from "../../hooks/queries/useAdminSubscriptions";
import TableSkeleton from "../../components/common/TableSkeleton";
import getImageUrl from "../../utils/imageUtils";

const TransactionDetail = () => {
    const navigate = useNavigate();
    const { id } = useParams();

    const handleBack = () => {
        if (window.history.length > 2) {
            navigate(-1);
        } else {
            navigate("/admin/payments?tab=revenue");
        }
    };

    const { data: txnResponse, isLoading, isError } = useGetAdminSubscriptionTransaction(id);

    // Copy to clipboard helper
    const handleCopyText = (text, type) => {
        navigator.clipboard.writeText(text);
        toast.success(`${type} copied to clipboard!`, {
            icon: "📋",
            style: {
                borderRadius: "10px",
                background: "#0F172A",
                color: "#fff"
            }
        });
    };

    if (isLoading) {
        return (
            <div className="-m-4 p-6 min-h-[calc(100vh-4rem)] flex flex-col font-sans bg-[#F8FAFC]">
                <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 mb-6">
                    <div className="flex items-center gap-3">
                        <button
                            onClick={handleBack}
                            className="p-2 bg-white border border-[#E2E8F0] hover:bg-[#F8FAFC] text-slate-700 hover:text-slate-900 rounded-xl transition-all shadow-xs cursor-pointer"
                        >
                            <ArrowLeft size={18} />
                        </button>
                        <div>
                            <h1 className="text-[24px] font-bold text-[#0F172A] tracking-tight">
                                Loading Transaction...
                            </h1>
                        </div>
                    </div>
                </div>
                <div className="bg-white p-6 rounded-2xl border border-[#E2E8F0] space-y-4">
                    <div className="h-6 bg-slate-200 rounded animate-pulse w-1/4"></div>
                    <div className="h-20 bg-slate-100 rounded animate-pulse w-full mt-4"></div>
                    <div className="h-20 bg-slate-100 rounded animate-pulse w-full"></div>
                </div>
            </div>
        )
    }

    if (isError || !txnResponse) {
        return (
            <div className="-m-4 p-6 min-h-[calc(100vh-4rem)] flex flex-col font-sans bg-[#F8FAFC]">
                <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 mb-6">
                    <div className="flex items-center gap-3">
                        <button
                            onClick={handleBack}
                            className="p-2 bg-white border border-[#E2E8F0] hover:bg-[#F8FAFC] text-slate-700 hover:text-slate-900 rounded-xl transition-all shadow-xs cursor-pointer"
                        >
                            <ArrowLeft size={18} />
                        </button>
                        <div>
                            <h1 className="text-[24px] font-bold text-[#0F172A] tracking-tight">
                                Transaction Not Found
                            </h1>
                        </div>
                    </div>
                </div>
            </div>
        )
    }

    const txn = txnResponse;

    // Formatting
    const dateObj = new Date(txn.createdAt);
    const formattedDate = dateObj.toLocaleDateString("en-US", { year: 'numeric', month: 'short', day: 'numeric' });
    const formattedTime = dateObj.toLocaleTimeString("en-US", { hour: '2-digit', minute: '2-digit' });

    return (
        <div className="-m-4 p-6 min-h-[calc(100vh-4rem)] flex flex-col font-sans bg-[#F8FAFC]">
            <Toaster position="top-right" />

            {/* HEADER NAVIGATION ROW */}
            <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 mb-6">
                <div className="flex items-center gap-3">
                    <button
                        onClick={handleBack}
                        className="p-2 bg-white border border-[#E2E8F0] hover:bg-[#F8FAFC] text-slate-700 hover:text-slate-900 rounded-xl transition-all shadow-xs cursor-pointer"
                        title="Back to Payments"
                    >
                        <ArrowLeft size={18} />
                    </button>
                    <div>
                        <h1 className="text-[24px] font-bold text-[#0F172A] tracking-tight">
                            Transaction Details
                        </h1>
                        <p className="text-sm text-[#64748B] mt-0.5">
                            View detailed information about this transaction.
                        </p>
                    </div>
                </div>
            </div>

            {/* THREE STATS OVERVIEW CARD CONTAINER */}
            <div className="grid grid-cols-1 md:grid-cols-3 gap-6 mb-6">

                {/* 1. Transaction status Card */}
                <div className="bg-white p-5 rounded-2xl border border-slate-100 shadow-[0_4px_24px_rgba(0,0,0,0.015)] flex items-center gap-4">
                    <div className="w-12 h-12 rounded-full bg-emerald-50 text-[#10B981] flex items-center justify-center shrink-0">
                        <FileCheck size={22} strokeWidth={2} />
                    </div>
                    <div className="min-w-0 flex-1">
                        <span className="text-[10px] text-slate-400 font-bold uppercase tracking-wider block">Transaction ID</span>
                        <h2 className="text-[18px] font-black text-slate-900 mt-0.5 flex items-start sm:items-center gap-1">
                            <span className="inline-block break-all" title={txn.transactionId}>{txn.transactionId}</span>
                        </h2>
                        <div className="flex items-center gap-2 mt-1">
                            <span className={`px-2 py-0.5 rounded-md text-[9px] font-black uppercase tracking-wider ${txn.paymentStatus === "completed" ? "bg-[#DCFCE7] text-[#16A34A]" :
                                    txn.paymentStatus === "pending" ? "bg-amber-100 text-amber-700" :
                                        txn.paymentStatus === "refunded" ? "bg-slate-100 text-slate-600" :
                                            "bg-[#FEE2E2] text-[#DC2626]"
                                }`}>
                                {txn.paymentStatus}
                            </span>
                            <span className="text-[10px] text-slate-400 font-semibold flex items-center gap-1">
                                <Clock size={11} />
                                {formattedDate} • {formattedTime}
                            </span>
                        </div>
                    </div>
                </div>

                {/* 2. Price Card */}
                <div className="bg-white p-5 rounded-2xl border border-slate-100 shadow-[0_4px_24px_rgba(0,0,0,0.015)] flex items-center gap-4">
                    <div className="w-12 h-12 rounded-full bg-blue-50 text-blue-600 flex items-center justify-center shrink-0">
                        <span className="text-xs font-black font-mono">XAF</span>
                    </div>
                    <div className="min-w-0 flex-1">
                        <span className="text-[10px] text-slate-400 font-bold uppercase tracking-wider block">Amount Paid</span>
                        <h2 className="text-[20px] font-black text-slate-900 mt-0.5">
                            XAF {Number(txn.amount).toLocaleString()} <span className="text-xs font-bold text-slate-400 uppercase">{txn.currency}</span>
                        </h2>
                        <span className="text-[10px] text-slate-400 font-semibold block mt-1 uppercase">
                            via {txn.paymentMethod}
                        </span>
                    </div>
                </div>

                {/* 3. Subscription Info Card */}
                <div className="bg-white p-5 rounded-2xl border border-slate-100 shadow-[0_4px_24px_rgba(0,0,0,0.015)] flex items-center gap-4">
                    <div className="w-12 h-12 rounded-full bg-purple-50 text-purple-600 flex items-center justify-center shrink-0">
                        <Settings size={20} />
                    </div>
                    <div className="min-w-0 flex-1">
                        <span className="text-[10px] text-slate-400 font-bold uppercase tracking-wider block">Plan Details</span>
                        <div className="flex items-center gap-2 mt-0.5">
                            <h2 className="text-[16px] font-extrabold text-slate-800">{txn.plan?.name || "Unknown"}</h2>
                        </div>
                        <span className="text-[10px] text-slate-400 font-semibold block mt-1">
                            {txn.plan?.durationDays} Days Duration
                        </span>
                    </div>
                </div>
            </div>

            {/* SPLIT LAYOUT SECTIONS */}
            <div className="grid grid-cols-1 lg:grid-cols-12 gap-6">

                {/* LEFT SIDE PANEL: TXN INFO */}
                <div className="lg:col-span-8 space-y-6">

                    {/* TWO BOXES IN A ROW: TRANSACTION INFO & SUBSCRIPTION INFO */}
                    <div className="grid grid-cols-1 md:grid-cols-2 gap-6">

                        {/* Transaction Information Panel */}
                        <div className="bg-white rounded-2xl border border-[#E2E8F0] p-5 shadow-[0_4px_24px_rgba(0,0,0,0.02)] space-y-4">
                            <h3 className="text-xs font-bold text-slate-800 uppercase tracking-wider border-b border-[#F1F5F9] pb-3 mb-1">
                                Transaction Information
                            </h3>

                            <div className="space-y-2.5 text-xs">
                                <div className="flex justify-between items-center py-0.5">
                                    <span className="text-slate-400 font-semibold">Transaction ID</span>
                                    <div className="flex items-start gap-1.5 justify-end text-right">
                                        <span className="font-extrabold text-slate-800 font-mono break-all text-[11px] sm:text-xs max-w-[150px] sm:max-w-none" title={txn.transactionId}>{txn.transactionId}</span>
                                        <button onClick={() => handleCopyText(txn.transactionId, "Transaction ID")} className="text-slate-300 hover:text-slate-600 transition-colors shrink-0 mt-0.5">
                                            <Copy size={13} />
                                        </button>
                                    </div>
                                </div>



                                <div className="flex justify-between items-center py-0.5">
                                    <span className="text-slate-400 font-semibold">Payment Method</span>
                                    <span className="font-extrabold text-slate-800 uppercase">{txn.paymentMethod}</span>
                                </div>

                                <div className="border-t border-slate-100 my-1 pt-2 flex justify-between items-center">
                                    <span className="text-slate-400 font-semibold">Subtotal</span>
                                    <span className="font-bold text-slate-800">XAF {Number(txn.amount).toLocaleString()}</span>
                                </div>

                                <div className="flex justify-between items-center py-0.5 text-sm font-black border-t border-slate-100 pt-2">
                                    <span className="text-slate-900">Total Amount</span>
                                    <span className="text-[#10B981]">XAF {Number(txn.amount).toLocaleString()}</span>
                                </div>

                                <div className="flex justify-between items-center py-0.5">
                                    <span className="text-slate-400 font-semibold">Currency</span>
                                    <span className="font-extrabold text-slate-800 uppercase">{txn.currency}</span>
                                </div>
                            </div>
                        </div>

                        {/* Subscription Details Panel */}
                        <div className="bg-white rounded-2xl border border-[#E2E8F0] p-5 shadow-[0_4px_24px_rgba(0,0,0,0.02)] space-y-4 flex flex-col justify-start">
                            <div className="space-y-4">
                                <h3 className="text-xs font-bold text-slate-800 uppercase tracking-wider border-b border-[#F1F5F9] pb-3 mb-1">
                                    Subscription Information
                                </h3>

                                <div className="space-y-2.5 text-xs">
                                    <div className="flex justify-between items-center py-0.5">
                                        <span className="text-slate-400 font-semibold">Plan Name</span>
                                        <span className="px-2 py-0.5 bg-[#EFF6FF] text-[#2563EB] text-[9.5px] font-black uppercase rounded">
                                            {txn.plan?.name || "Unknown"}
                                        </span>
                                    </div>

                                    <div className="flex justify-between items-center py-0.5">
                                        <span className="text-slate-400 font-semibold">Plan ID</span>
                                        <div className="flex items-center gap-1.5">
                                            <span className="font-extrabold text-slate-800 font-mono truncate max-w-[120px]" title={txn.plan?.id || "-"}>{txn.plan?.id || "-"}</span>
                                        </div>
                                    </div>

                                    <div className="flex justify-between items-center py-0.5">
                                        <span className="text-slate-400 font-semibold">Base Price</span>
                                        <span className="font-extrabold text-slate-800">XAF{txn.plan?.price || 0}</span>
                                    </div>

                                    <div className="flex justify-between items-center py-0.5">
                                        <span className="text-slate-400 font-semibold">Duration</span>
                                        <span className="font-extrabold text-slate-800">{txn.plan?.durationDays || 0} Days</span>
                                    </div>

                                    {txn.listing && (
                                        <>
                                            <div className="border-t border-slate-100 pt-2 mt-2 flex justify-between items-center py-0.5">
                                                <span className="text-slate-400 font-semibold">Boosted Property</span>
                                                <span className="font-extrabold text-amber-700 text-right max-w-[180px] truncate" title={txn.listing.title}>
                                                    {txn.listing.title}
                                                </span>
                                            </div>
                                            <div className="flex justify-between items-center py-0.5">
                                                <span className="text-slate-400 font-semibold">Listing ID</span>
                                                <span className="font-extrabold text-slate-800 font-mono">{txn.listing.listingId}</span>
                                            </div>
                                            {txn.listing.boostExpiresAt && (
                                                <div className="flex justify-between items-center py-0.5">
                                                    <span className="text-slate-400 font-semibold">Boost Expires</span>
                                                    <span className="font-extrabold text-slate-800">
                                                        {new Date(txn.listing.boostExpiresAt).toLocaleDateString('en-US', { year: 'numeric', month: 'short', day: 'numeric' })}
                                                    </span>
                                                </div>
                                            )}
                                        </>
                                    )}
                                </div>
                            </div>
                        </div>
                    </div>

                </div>

                {/* RIGHT SIDE PANEL: USER INFORMATION */}
                <div className="lg:col-span-4 space-y-6 lg:sticky lg:top-6">

                    {/* USER INFORMATION SUMMARY CARD */}
                    <div className="bg-white rounded-2xl border border-[#E2E8F0] p-5 shadow-[0_4px_24px_rgba(0,0,0,0.02)] space-y-4">
                        <div className="flex items-center gap-1.5 border-b border-[#F1F5F9] pb-3 mb-1">
                            <User size={15} className="text-slate-400" />
                            <h3 className="text-xs font-bold text-slate-800 uppercase tracking-wider">
                                User Information
                            </h3>
                        </div>

                        {/* Avatar details */}
                        <div className="flex items-center gap-3 py-1">
                            <img 
                                src={getImageUrl(txn.user?.profilePicUrl || txn.user?.avatar, `https://ui-avatars.com/api/?name=${encodeURIComponent(txn.user?.name || 'U')}&background=random`)} 
                                alt={txn.user?.name || "User"} 
                                onError={(e) => {
                                    e.target.onerror = null;
                                    e.target.src = `https://ui-avatars.com/api/?name=${encodeURIComponent(txn.user?.name || 'U')}&background=random`;
                                }}
                                className="w-12 h-12 rounded-full object-cover border-2 border-slate-100 shrink-0" 
                            />
                            <div className="min-w-0">
                                <h4 className="font-extrabold text-slate-900 leading-tight truncate" title={txn.user?.name}>{txn.user?.name || "Unknown"}</h4>
                                <a href={`mailto:${txn.user?.email}`} className="text-[10px] text-slate-400 hover:text-[#2563EB] hover:underline font-bold block mt-0.5 truncate" title={txn.user?.email}>
                                    {txn.user?.email || "No Email"}
                                </a>
                            </div>
                        </div>

                        {/* User fields properties table */}
                        <div className="space-y-2 border-t border-slate-100 pt-3 text-xs">
                            <div className="flex justify-between items-center py-0.5">
                                <span className="text-slate-400 font-semibold">User ID</span>
                                <div className="flex items-center gap-1.5">
                                    <span className="font-extrabold text-slate-800 font-mono truncate max-w-[120px]" title={txn.user?.id}>{txn.user?.id}</span>
                                </div>
                            </div>

                            <div className="flex justify-between items-center py-0.5">
                                <span className="text-slate-400 font-semibold">Phone</span>
                                <span className="font-extrabold text-slate-800">{txn.user?.mobile || "-"}</span>
                            </div>

                            <div className="flex justify-between items-center py-0.5">
                                <span className="text-slate-400 font-semibold">Registered On</span>
                                <span className="font-extrabold text-slate-800">
                                    {txn.user?.createdAt ? new Date(txn.user.createdAt).toLocaleDateString() : "-"}
                                </span>
                            </div>
                        </div>
                    </div>

                    {/* PAST TRANSACTIONS */}
                    {txn.related && txn.related.length > 0 && (
                        <div className="bg-white rounded-2xl border border-[#E2E8F0] p-5 shadow-[0_4px_24px_rgba(0,0,0,0.02)] space-y-4">
                            <div className="flex items-center gap-1.5 border-b border-[#F1F5F9] pb-3 mb-1">
                                <Clock size={15} className="text-slate-400" />
                                <h3 className="text-xs font-bold text-slate-800 uppercase tracking-wider">
                                    Past Transactions
                                </h3>
                            </div>
                            <div className="space-y-3.5">
                                {txn.related.map((item, idx) => (
                                    <div
                                        key={idx}
                                        onClick={() => navigate(`/admin/payments/transactions/${item.id}`)}
                                        className="flex items-center justify-between text-xs cursor-pointer group hover:bg-slate-50 p-2 rounded-xl border border-transparent hover:border-slate-100 transition-all"
                                    >
                                        <div className="min-w-0 flex-1">
                                            <span className="font-extrabold text-slate-800 font-mono group-hover:text-[#2563EB] flex items-center gap-1 break-all">
                                                <span>{item.transactionId}</span>
                                            </span>
                                            <span className="text-[9.5px] text-slate-400 font-semibold block mt-0.5">
                                                {new Date(item.createdAt).toLocaleDateString()}
                                            </span>
                                        </div>
                                        <div className="text-right">
                                            <span className="font-black text-slate-800 block">XAF {Number(item.amount || 0).toLocaleString()}</span>
                                            <span className={`px-1.5 py-0.5 rounded text-[8.5px] font-black inline-block mt-0.5 uppercase ${item.paymentStatus === "completed" ? "bg-[#E6F4EA] text-[#10B981]" :
                                                    item.paymentStatus === "pending" ? "bg-amber-100 text-amber-700" :
                                                        "bg-[#FEE2E2] text-[#DC2626]"
                                                }`}>
                                                {item.paymentStatus}
                                            </span>
                                        </div>
                                    </div>
                                ))}
                            </div>
                        </div>
                    )}

                </div>
            </div>
        </div>
    );
};

export default TransactionDetail;