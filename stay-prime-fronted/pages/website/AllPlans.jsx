import React, { useState, useEffect } from 'react';
import { useGetPublicSubscriptionPlans } from '../../hooks/useSubscription';
import TableSkeleton from '../../components/common/TableSkeleton';
import { ArrowLeft, ChevronLeft, ChevronRight } from 'lucide-react';
import { useNavigate, useSearchParams } from 'react-router-dom';
import { ROUTES } from '../../routes/routeConstants';

const AllPlans = () => {
    const navigate = useNavigate();
    const [searchParams, setSearchParams] = useSearchParams();
    const tabParam = searchParams.get('tab');
    
    // Initialize activeTab with query param if present
    const [activeTab, setActiveTab] = useState(tabParam === 'landlords' ? 'landlords' : 'renters');
    const [page, setPage] = useState(1);
    const limit = 6;

    // Always scroll to top when page opens or page changes
    useEffect(() => {
        window.scrollTo(0, 0);
    }, [page, activeTab]);

    const { data: apiPlansData, isLoading } = useGetPublicSubscriptionPlans(activeTab);

    const isRenters = activeTab === 'renters';
    const primaryColor = isRenters ? '#3B82F6' : '#7C3AED';
    const lightBg = isRenters ? 'bg-[#EFF6FF]' : 'bg-[#F3E8FF]';
    const lightHover = isRenters ? 'hover:bg-[#DBEAFE]' : 'hover:bg-[#E9D5FF]';
    const sideBorder = isRenters ? 'border-[#93C5FD]' : 'border-[#C4B5FD]';

    const rawPlans = Array.isArray(apiPlansData)
        ? apiPlansData
        : (apiPlansData?.items || apiPlansData?.data || []);

    const allPlans = rawPlans.map((p) => {
        const isFree = Number(p.price) === 0;
        return {
            id: p.id,
            name: p.name,
            description: p.description || (isRenters ? "Plan tailored for home search" : "Boost 1 property to appear at the top of listings"),
            price: `XAF ${Number(p.price).toLocaleString()}`,
            durationDays: p.durationDays,
            buttonText: isFree ? "Current Plan" : (isRenters ? "Buy Plan" : "Boost a Property"),
            buttonStyle: isFree
                ? `${lightBg} text-[${primaryColor}] ${lightHover}`
                : `bg-[${primaryColor}] text-white hover:opacity-90`,
            borderColor: sideBorder,
            isFree,
        };
    });

    // Pagination calculations
    const totalItems = allPlans.length;
    const totalPages = Math.ceil(totalItems / limit) || 1;
    const paginatedPlans = allPlans.slice((page - 1) * limit, page * limit);

    return (
        <div className="w-full min-h-screen bg-gray-50/50 py-12 px-4 md:px-8 lg:px-16 font-sans">
            <div className="max-w-7xl mx-auto">
                {/* Header with Back Button and Centered Heading */}
                <div className="relative flex items-center justify-center mb-8">
                    <button
                        onClick={() => navigate(-1)}
                        className="absolute left-0 inline-flex items-center gap-2 text-gray-600 hover:text-gray-900 font-semibold text-sm transition-colors"
                    >
                        <ArrowLeft size={18} /> Back to Pricing
                    </button>
                    <h1 className="text-2xl md:text-3xl font-extrabold text-gray-900 text-center">
                        All Subscription Plans
                    </h1>
                </div>

                {/* Role Tabs */}
                <div className="flex justify-center mb-10">
                    <div className="bg-white p-1.5 rounded-xl shadow-sm border border-gray-200 flex sm:inline-flex gap-1.5 sm:gap-2 w-full sm:w-auto">
                        <button
                            onClick={() => {
                                setActiveTab('renters');
                                setPage(1);
                                setSearchParams({ tab: 'renters' });
                            }}
                            className={`flex-1 sm:flex-initial px-4 sm:px-8 py-2.5 rounded-lg font-bold text-xs sm:text-sm transition-all duration-200 whitespace-nowrap ${
                                activeTab === 'renters'
                                    ? 'bg-[#3B82F6] text-white shadow-md'
                                    : 'text-gray-600 hover:text-gray-900 hover:bg-gray-100'
                            }`}
                        >
                            For Renters
                        </button>
                        <button
                            onClick={() => {
                                setActiveTab('landlords');
                                setPage(1);
                                setSearchParams({ tab: 'landlords' });
                            }}
                            className={`flex-1 sm:flex-initial px-4 sm:px-8 py-2.5 rounded-lg font-bold text-xs sm:text-sm transition-all duration-200 whitespace-nowrap ${
                                activeTab === 'landlords'
                                    ? 'bg-[#7C3AED] text-white shadow-md'
                                    : 'text-gray-600 hover:text-gray-900 hover:bg-gray-100'
                            }`}
                        >
                            For Landlords
                        </button>
                    </div>
                </div>

                {/* Grid of Plans */}
                {isLoading ? (
                    <div className="py-6 bg-white p-6 rounded-2xl shadow-sm border border-gray-200">
                        <TableSkeleton columns={3} rows={6} />
                    </div>
                ) : paginatedPlans.length > 0 ? (
                    <div>
                        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6 mb-10">
                            {paginatedPlans.map((plan) => (
                                <div
                                    key={plan.id}
                                    className="bg-white rounded-2xl border border-gray-200 shadow-sm hover:shadow-md transition-all p-6 flex flex-col justify-between"
                                >
                                    <div>
                                        <h3 className="text-xl font-bold text-gray-900 mb-2">{plan.name}</h3>
                                        <div className="flex items-baseline gap-1 mb-6">
                                            <span className="text-3xl font-extrabold text-gray-900">{plan.price}</span>
                                            <span className="text-sm font-bold text-gray-600">/ {plan.durationDays} Days</span>
                                        </div>

                                        <button
                                            onClick={() => {
                                                if (!plan.isFree) {
                                                    navigate(`${ROUTES.Pricing}?tab=${activeTab}`);
                                                }
                                            }}
                                            disabled={plan.isFree}
                                            className={`w-full py-2.5 rounded-lg font-semibold text-sm transition-colors mb-6 cursor-pointer disabled:cursor-default ${plan.buttonStyle}`}
                                            style={plan.buttonStyle.includes('text-[') ? {
                                                color: primaryColor,
                                            } : { backgroundColor: primaryColor }}
                                        >
                                            {plan.buttonText}
                                        </button>

                                        {plan.description && (
                                            <div
                                                className="prose prose-sm text-gray-700 text-xs leading-relaxed font-medium break-words whitespace-normal"
                                                dangerouslySetInnerHTML={{ __html: plan.description }}
                                            />
                                        )}
                                    </div>
                                </div>
                            ))}
                        </div>

                        {/* Pagination Bar */}
                        {totalPages > 1 && (
                            <div className="flex items-center justify-between border-t border-gray-200 pt-6">
                                <p className="text-sm text-gray-600">
                                    Showing <span className="font-semibold">{((page - 1) * limit) + 1}</span> to{' '}
                                    <span className="font-semibold">{Math.min(page * limit, totalItems)}</span> of{' '}
                                    <span className="font-semibold">{totalItems}</span> plans
                                </p>
                                <div className="flex items-center gap-2">
                                    <button
                                        onClick={() => setPage((p) => Math.max(p - 1, 1))}
                                        disabled={page === 1}
                                        className="p-2 rounded-lg border border-gray-200 hover:bg-gray-100 disabled:opacity-50 disabled:cursor-not-allowed"
                                    >
                                        <ChevronLeft size={18} />
                                    </button>
                                    <span className="text-sm font-bold text-gray-800 px-3">
                                        {page} / {totalPages}
                                    </span>
                                    <button
                                        onClick={() => setPage((p) => Math.min(p + 1, totalPages))}
                                        disabled={page === totalPages}
                                        className="p-2 rounded-lg border border-gray-200 hover:bg-gray-100 disabled:opacity-50 disabled:cursor-not-allowed"
                                    >
                                        <ChevronRight size={18} />
                                    </button>
                                </div>
                            </div>
                        )}
                    </div>
                ) : (
                    <div className="py-16 text-center text-gray-500 bg-white rounded-2xl border border-gray-200">
                        No plans available for this role.
                    </div>
                )}
            </div>
        </div>
    );
};

export default AllPlans;
