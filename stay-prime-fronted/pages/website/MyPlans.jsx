import React, { useState } from 'react';
import { Link } from 'react-router-dom';
import { useQuery } from '@tanstack/react-query';
import { Calendar, ShieldCheck, ChevronLeft, ChevronRight, RefreshCw, AlertCircle, Zap, MapPin } from 'lucide-react';
import toast from 'react-hot-toast';
import useAuth from '../../hooks/useAuth';
import subscriptionService from '../../api/services/subscriptionService';
import TableSkeleton from '../../components/common/TableSkeleton';
import { ROUTES } from '../../routes/routeConstants';
import getImageUrl from '../../utils/imageUtils';
import dummyPic from '../../assets/images/dummy-pic.png';

const MyPlans = () => {
  const { user } = useAuth();
  const [currentPage, setCurrentPage] = useState(1);
  const [isRefreshing, setIsRefreshing] = useState(false);
  const limit = 5;

  const isLandlord = user?.role === 'landlord';
  const primaryBg = isLandlord ? 'bg-purple-600' : 'bg-blue-600';
  const primaryText = isLandlord ? 'text-purple-600' : 'text-blue-600';

  // Active Subscription (for tenants)
  const {
    data: activePlan,
    isLoading: loadingActive,
    refetch: refetchActive
  } = useQuery({
    queryKey: ['myActiveSubscription', user?.id],
    queryFn: async () => {
      if (!user?.id) return null;
      const res = await subscriptionService.getMyActiveSubscription();
      if (!res?.success) throw new Error(res?.message || "Failed to load active plan");
      return res.data;
    },
    enabled: !!user?.id && !isLandlord,
    staleTime: 5 * 60 * 1000
  });

  // Active Property Boosts (for landlords)
  const {
    data: activeBoosts = [],
    isLoading: loadingBoosts,
    refetch: refetchBoosts
  } = useQuery({
    queryKey: ['myActiveBoosts', user?.id],
    queryFn: async () => {
      if (!user?.id) return [];
      const res = await subscriptionService.getMyActiveBoosts();
      if (!res?.success) throw new Error(res?.message || "Failed to load active boosts");
      return Array.isArray(res.data) ? res.data : [];
    },
    enabled: !!user?.id && isLandlord,
    staleTime: 2 * 60 * 1000
  });

  // Subscription / Boost Billing History (paginated)
  const {
    data: historyRes,
    isLoading: loadingHistory,
    refetch: refetchHistory,
  } = useQuery({
    queryKey: ['mySubscriptionHistory', user?.id, currentPage],
    queryFn: async () => {
      if (!user?.id) return null;
      const res = await subscriptionService.getMySubscriptionHistory({ page: currentPage, limit });
      if (!res?.success) throw new Error(res?.message || "Failed to load history");
      return res.data;
    },
    enabled: !!user?.id,
    staleTime: 2 * 60 * 1000
  });

  const handleRefresh = async () => {
    try {
      setIsRefreshing(true);
      toast.loading("Refreshing plan details...", { id: "plans-refresh" });
      await Promise.all([
        isLandlord ? refetchBoosts() : refetchActive(),
        refetchHistory(),
      ]);
      toast.success("Details updated!", { id: "plans-refresh" });
    } catch (err) {
      console.error(err);
      toast.error("Failed to refresh details.", { id: "plans-refresh" });
    } finally {
      setIsRefreshing(false);
    }
  };

  const formatDate = (dateString) => {
    if (!dateString) return 'N/A';
    return new Date(dateString).toLocaleDateString('en-US', {
      year: 'numeric',
      month: 'long',
      day: 'numeric'
    });
  };

  const getDaysRemainingFromEndDate = (endDateString) => {
    if (!endDateString) return 0;
    const end = new Date(endDateString);
    const now = new Date();
    const diff = end.getTime() - now.getTime();
    if (diff <= 0) return 0;
    return Math.ceil(diff / (1000 * 60 * 60 * 24));
  };

  const historyItems = historyRes?.rows || historyRes?.items || [];
  const totalItems = historyRes?.count || historyRes?.totalItems || historyRes?.pagination?.totalItems || 0;
  const totalPages = Math.ceil(totalItems / limit) || 1;

  return (
    <div className="w-full min-h-screen bg-slate-50/50 py-12 px-6 lg:px-16 font-['Inter',sans-serif] [&_.font-extrabold]:font-semibold [&_.font-black]:font-semibold [&_.font-bold]:font-semibold">
      <div className="max-w-5xl mx-auto space-y-8">

        {/* Header */}
        <div className="flex flex-col md:flex-row md:items-center justify-between gap-4 border-b border-gray-200 pb-5">
          <div>
            <h1 className="text-3xl font-black text-gray-900 tracking-tight">
              {isLandlord ? 'My Property Boosts' : 'My Subscription Plans'}
            </h1>
            <p className="text-gray-500 font-medium text-sm mt-1">
              {isLandlord
                ? 'Track your actively boosted properties, expiry dates, and boost payment history.'
                : 'Manage your active plans, billing details, and view payment transaction history.'}
            </p>
          </div>
          <div className="flex items-center gap-3">
            {isLandlord && (
              <Link
                to={`${ROUTES.Pricing}?tab=landlords`}
                className="inline-flex items-center gap-2 px-4 py-2.5 rounded-lg text-sm font-bold text-white bg-amber-500 hover:bg-amber-600 transition-all shadow-sm"
              >
                <Zap size={15} className="fill-white" />
                Boost a Property
              </Link>
            )}
            <button
              onClick={handleRefresh}
              disabled={isRefreshing}
              className="inline-flex items-center gap-2 px-4 py-2.5 rounded-lg text-sm font-bold text-gray-700 bg-white border border-gray-200 hover:bg-gray-50 transition-all shadow-sm active:scale-95 disabled:opacity-50"
            >
              <RefreshCw size={15} className={isRefreshing ? "animate-spin text-gray-400" : "text-gray-500"} />
              Refresh
            </button>
          </div>
        </div>

        {/* Active Section */}
        {isLandlord ? (
          loadingBoosts ? (
            <div className="bg-white rounded-2xl border border-gray-100 p-8 shadow-sm flex items-center justify-center min-h-[180px]">
              <RefreshCw className="animate-spin text-gray-400" size={32} />
            </div>
          ) : activeBoosts.length > 0 ? (
            <div className="space-y-4">
              <div className="flex items-center justify-between">
                <h2 className="text-lg font-bold text-gray-900">
                  Active Boosted Properties ({activeBoosts.length})
                </h2>
              </div>
              <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                {activeBoosts.map((boost) => {
                  const prop = boost.listing || {};
                  const daysLeft = getDaysRemainingFromEndDate(boost.endDate);
                  return (
                    <div key={boost.id} className="bg-white rounded-2xl border border-amber-200 shadow-sm overflow-hidden flex flex-col">
                      <div className="p-4 flex items-center gap-4 border-b border-amber-100 bg-amber-50/40">
                        <img
                          src={getImageUrl(prop.images)}
                          alt={prop.title || 'Property'}
                          onError={(e) => { e.currentTarget.onerror = null; e.currentTarget.src = dummyPic; }}
                          className="w-16 h-16 rounded-xl object-cover bg-gray-100 shrink-0"
                        />
                        <div className="min-w-0 flex-1">
                          <span className="inline-flex items-center gap-1 px-2 py-0.5 rounded-full bg-amber-500 text-white text-[10px] font-bold uppercase mb-1">
                            <Zap size={10} className="fill-white" />
                            {boost.plan?.name || 'Property Boost'}
                          </span>
                          <h3 className="font-bold text-gray-900 text-sm truncate">
                            {prop.title || prop.listingId || 'Property'}
                          </h3>
                          <div className="flex items-center gap-1 text-xs text-gray-500 truncate mt-0.5">
                            <MapPin size={11} className="shrink-0" />
                            <span className="truncate">{prop.city || 'Location N/A'}</span>
                            <span>•</span>
                            <span className="font-mono text-[10px]">{prop.listingId || '-'}</span>
                          </div>
                        </div>
                      </div>
                      <div className="p-4 flex items-center justify-between gap-4 text-xs">
                        <div className="space-y-1">
                          <span className="text-[10px] font-bold text-gray-400 uppercase tracking-wider block">Expires On</span>
                          <span className="font-bold text-gray-800">{formatDate(boost.endDate)}</span>
                        </div>
                        <div className="text-right space-y-1">
                          <span className="text-[10px] font-bold text-gray-400 uppercase tracking-wider block">Remaining</span>
                          <span className="font-extrabold text-amber-700 text-sm">{daysLeft} Day{daysLeft === 1 ? '' : 's'}</span>
                        </div>
                        {prop.listingId && (
                          <Link
                            to={ROUTES.LandlordPropertyDetail.replace(':id', encodeURIComponent(prop.listingId))}
                            className="px-3 py-1.5 rounded-lg border border-gray-200 text-gray-700 font-bold hover:bg-gray-50 shrink-0"
                          >
                            View
                          </Link>
                        )}
                      </div>
                    </div>
                  );
                })}
              </div>
            </div>
          ) : (
            <div className="bg-white rounded-2xl border border-gray-100 p-8 shadow-sm flex flex-col items-center text-center max-w-lg mx-auto space-y-4">
              <div className="w-14 h-14 rounded-full flex items-center justify-center bg-amber-50 text-amber-600">
                <Zap size={28} />
              </div>
              <h3 className="text-lg font-bold text-gray-900">No Active Property Boosts</h3>
              <p className="text-gray-500 font-medium text-xs max-w-sm">
                Listing properties is free! Boost any approved property to place it at the top of website results and reach more tenants or buyers.
              </p>
              <Link
                to={`${ROUTES.Pricing}?tab=landlords`}
                className="px-5 py-2.5 rounded-xl bg-amber-500 hover:bg-amber-600 text-white text-xs font-bold"
              >
                Explore Booster Plans
              </Link>
            </div>
          )
        ) : (
          loadingActive ? (
            <div className="bg-white rounded-2xl border border-gray-100 p-8 shadow-sm flex items-center justify-center min-h-[200px]">
              <RefreshCw className="animate-spin text-gray-400" size={32} />
            </div>
          ) : activePlan ? (
            <div className="bg-white rounded-2xl border border-gray-100 shadow-sm overflow-hidden grid grid-cols-1 md:grid-cols-3">
              <div className={`p-8 text-white flex flex-col justify-between ${primaryBg}`}>
                <div>
                  <span className="text-[10px] uppercase font-extrabold tracking-wider bg-white/20 px-2.5 py-1 rounded-full">Active Plan</span>
                  <h2 className="text-3xl font-black mt-4 leading-tight">{activePlan.plan?.name}</h2>
                  <p className="text-sm font-semibold opacity-90 mt-1">XAF {Number(activePlan.plan?.price || 0).toLocaleString()} / {activePlan.plan?.durationDays} Days</p>
                </div>
                <div className="mt-8 flex items-center gap-2 text-xs font-bold bg-white/10 p-3 rounded-lg border border-white/10">
                  <ShieldCheck size={16} />
                  <span>Valid Subscription Activated</span>
                </div>
              </div>

              <div className="p-8 md:col-span-2 flex flex-col justify-between space-y-6">
                <div className="grid grid-cols-1 sm:grid-cols-2 gap-6">
                  <div className="space-y-1">
                    <span className="text-[11px] font-bold text-gray-400 uppercase tracking-wider">Start Date</span>
                    <div className="flex items-center gap-2 font-bold text-gray-800 text-sm">
                      <Calendar size={16} className={primaryText} />
                      <span>{formatDate(activePlan.startDate)}</span>
                    </div>
                  </div>
                  <div className="space-y-1">
                    <span className="text-[11px] font-bold text-gray-400 uppercase tracking-wider">Expiry Date</span>
                    <div className="flex items-center gap-2 font-bold text-gray-800 text-sm">
                      <Calendar size={16} className="text-red-500" />
                      <span>{formatDate(activePlan.endDate)}</span>
                    </div>
                  </div>
                </div>

                <div className="border-t border-gray-100 pt-6 flex items-center justify-between">
                  <div className="space-y-1">
                    <span className="text-[11px] font-bold text-gray-400 uppercase tracking-wider">Time Remaining</span>
                    <p className="text-2xl font-black text-gray-800">
                      {getDaysRemainingFromEndDate(activePlan.endDate)} Days
                    </p>
                  </div>
                  <div className="text-right">
                    <span className="text-xs uppercase font-extrabold tracking-wider text-green-600 bg-green-50 border border-green-100 px-3 py-1 rounded-full">
                      Active
                    </span>
                  </div>
                </div>
              </div>
            </div>
          ) : (
            <div className="bg-white rounded-2xl border border-gray-100 p-8 shadow-sm flex flex-col items-center text-center max-w-lg mx-auto space-y-4">
              <div className="w-14 h-14 rounded-full flex items-center justify-center bg-blue-50 text-blue-600">
                <AlertCircle size={28} />
              </div>
              <h3 className="text-lg font-bold text-gray-900">No Active Subscription Plan</h3>
              <p className="text-gray-500 font-medium text-xs max-w-sm">
                Upgrade to a premium plan to unlock full features, secure booking opportunities, and premium properties.
              </p>
            </div>
          )
        )}

        {/* Billing History */}
        <div className="bg-white rounded-2xl border border-gray-100 shadow-sm p-6 space-y-6">
          <div>
            <h3 className="text-lg font-bold text-gray-900">Billing & Payment History</h3>
            <p className="text-gray-500 font-medium text-xs mt-0.5">Track your payments, invoice status, and transaction references.</p>
          </div>

          {loadingHistory ? (
            <div className="overflow-x-auto">
              <table className="w-full">
                <tbody>
                  <TableSkeleton columns={7} rows={5} />
                </tbody>
              </table>
            </div>
          ) : historyItems.length > 0 ? (
            <div className="space-y-4">
              {/* Desktop Table View */}
              <div className="hidden md:block overflow-x-auto">
                <table className="w-full text-left border-collapse">
                  <thead>
                    <tr className="border-b border-gray-100 text-[11px] font-bold text-gray-400 uppercase tracking-wider">
                      <th className="py-3 px-4">Plan Name</th>
                      <th className="py-3 px-4">Property</th>
                      <th className="py-3 px-4">Amount</th>
                      <th className="py-3 px-4">Payment Method</th>
                      <th className="py-3 px-4">Transaction Reference</th>
                      <th className="py-3 px-4">Status</th>
                      <th className="py-3 px-4 text-right">Payment Date</th>
                    </tr>
                  </thead>
                  <tbody>
                    {historyItems.map((sub) => {
                      const txn = sub.transaction || {};
                      const isExpired = sub.status === 'active' && sub.endDate && new Date(sub.endDate) <= new Date();
                      const displayStatus = isExpired ? 'expired' : sub.status;
                      return (
                        <tr key={sub.id} className="border-b border-gray-100 text-xs text-gray-700 font-medium hover:bg-slate-50/50 transition-colors">
                          <td className="py-4 px-4 font-bold text-gray-900">{sub.plan?.name || 'N/A'}</td>
                          <td className="py-4 px-4">
                            {sub.listing ? (
                              <div className="min-w-0">
                                <span className="font-semibold text-gray-800 block truncate max-w-[180px]">{sub.listing.title}</span>
                                <span className="font-mono text-[10px] text-gray-400">{sub.listing.listingId}</span>
                              </div>
                            ) : (
                              <span className="text-gray-400">—</span>
                            )}
                          </td>
                          <td className="py-4 px-4 font-bold">XAF {Number(txn.amount || sub.plan?.price || 0).toLocaleString()}</td>
                          <td className="py-4 px-4 uppercase font-bold text-[10px]">{txn.paymentMethod || 'Stripe'}</td>
                          <td className="py-4 px-4 font-mono text-gray-400 text-[10px]">{txn.transactionId || 'N/A'}</td>
                          <td className="py-4 px-4">
                            <span className={`inline-block px-2.5 py-0.5 rounded-full text-[10px] font-extrabold uppercase ${
                              displayStatus === 'active'
                                ? 'bg-green-50 text-green-600 border border-green-100'
                                : 'bg-gray-50 text-gray-500 border border-gray-100'
                            }`}>
                              {displayStatus}
                            </span>
                          </td>
                          <td className="py-4 px-4 text-right text-gray-500">{formatDate(txn.paymentDate || sub.createdAt)}</td>
                        </tr>
                      );
                    })}
                  </tbody>
                </table>
              </div>

              {/* Mobile Card List View */}
              <div className="block md:hidden space-y-4">
                {historyItems.map((sub) => {
                  const txn = sub.transaction || {};
                  const isExpired = sub.status === 'active' && sub.endDate && new Date(sub.endDate) <= new Date();
                  const displayStatus = isExpired ? 'expired' : sub.status;
                  return (
                    <div key={sub.id} className="bg-slate-50/50 border border-gray-100 rounded-xl p-4 space-y-3">
                      <div className="flex justify-between items-start">
                        <div>
                          <h4 className="font-bold text-gray-900 text-sm">{sub.plan?.name || 'N/A'}</h4>
                          {sub.listing && (
                            <span className="text-xs font-semibold text-amber-700 block mt-0.5">
                              {sub.listing.title} ({sub.listing.listingId})
                            </span>
                          )}
                          <span className="text-[10px] text-gray-400 font-semibold">{formatDate(txn.paymentDate || sub.createdAt)}</span>
                        </div>
                        <span className={`inline-block px-2.5 py-0.5 rounded-full text-[9px] font-extrabold uppercase ${
                          displayStatus === 'active'
                            ? 'bg-green-50 text-green-600 border border-green-100'
                            : 'bg-gray-50 text-gray-500 border border-gray-100'
                        }`}>
                          {displayStatus}
                        </span>
                      </div>

                      <div className="grid grid-cols-2 gap-2 text-xs pt-2 border-t border-gray-200/50">
                        <div>
                          <span className="text-[10px] font-bold text-gray-400 uppercase tracking-wider block">Amount</span>
                          <span className="font-bold text-gray-900">XAF {Number(txn.amount || sub.plan?.price || 0).toLocaleString()}</span>
                        </div>
                        <div>
                          <span className="text-[10px] font-bold text-gray-400 uppercase tracking-wider block">Method</span>
                          <span className="uppercase font-bold text-[10px] text-gray-800">{txn.paymentMethod || 'Stripe'}</span>
                        </div>
                      </div>

                      <div className="pt-1.5">
                        <span className="text-[10px] font-bold text-gray-400 uppercase tracking-wider block">Reference</span>
                        <span className="font-mono text-gray-500 text-[10px] break-all">{txn.transactionId || 'N/A'}</span>
                      </div>
                    </div>
                  );
                })}
              </div>

              {totalPages > 1 && (
                <div className="flex items-center justify-between border-t border-gray-100 pt-4 text-xs font-semibold text-gray-500">
                  <span>Showing Page {currentPage} of {totalPages}</span>
                  <div className="flex gap-2">
                    <button
                      onClick={() => setCurrentPage((prev) => Math.max(prev - 1, 1))}
                      disabled={currentPage === 1}
                      className="p-2 border border-gray-200 rounded-lg hover:bg-gray-50 transition-colors disabled:opacity-50 disabled:hover:bg-transparent"
                    >
                      <ChevronLeft size={16} />
                    </button>
                    <button
                      onClick={() => setCurrentPage((prev) => Math.min(prev + 1, totalPages))}
                      disabled={currentPage === totalPages}
                      className="p-2 border border-gray-200 rounded-lg hover:bg-gray-50 transition-colors disabled:opacity-50 disabled:hover:bg-transparent"
                    >
                      <ChevronRight size={16} />
                    </button>
                  </div>
                </div>
              )}
            </div>
          ) : (
            <div className="text-center py-8 text-gray-400 font-semibold text-xs border border-dashed border-gray-200 rounded-xl">
              No payment history found.
            </div>
          )}
        </div>

      </div>
    </div>
  );
};

export default MyPlans;
