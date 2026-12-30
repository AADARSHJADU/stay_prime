import React, { useState, useEffect } from 'react';
import { useDispatch } from 'react-redux';
import { useGetActiveTermsCondition } from '../../hooks/useTermsCondition';
import { getActiveTermsCondition } from '../../store/appContent/appContentThunk';
import { FileCheck, FileText } from 'lucide-react';
import TableSkeleton from '../../components/common/TableSkeleton';

const TermsConditions = () => {
    const dispatch = useDispatch();
    // Default active tab is tenant
    const [activeTab, setActiveTab] = useState('tenant');

    // Fetch data using TanStack Query hook
    const { data: termsData, isLoading, isError } = useGetActiveTermsCondition(activeTab);

    // Also dispatch Redux Thunk to keep Redux store updated
    useEffect(() => {
        dispatch(getActiveTermsCondition(activeTab));
    }, [dispatch, activeTab]);

    return (
        <div className="w-full min-h-screen bg-gray-50/50">
            {/* Header Banner */}
            <section className="bg-dark text-white py-14 px-4 md:px-8 lg:px-16 text-center">
                <div className="max-w-4xl mx-auto">
                    <div className="inline-flex items-center gap-2 bg-blue-600/20 text-blue-400 px-4 py-1.5 rounded-full text-sm font-semibold mb-4 border border-blue-500/30">
                        <FileCheck size={18} />
                        Terms of Service
                    </div>
                    <h1 className="text-3xl md:text-5xl font-extrabold tracking-tight mb-4">
                        Terms & Conditions
                    </h1>
                    <p className="text-gray-300 text-base md:text-lg max-w-2xl mx-auto">
                        Please review the rules, guidelines, and terms governing your use of StayPrime.
                    </p>
                </div>
            </section>

            {/* Container */}
            <div className="nowmx-auto px-4 md:px-8 py-12">
                {/* Role Tabs - Default Tenant */}
                <div className="flex justify-center mb-10">
                    <div className="bg-white p-1.5 rounded-xl shadow-sm border border-gray-200 inline-flex gap-2">
                        <button
                            onClick={() => setActiveTab('tenant')}
                            className={`px-6 py-2.5 rounded-lg font-bold text-sm transition-all duration-200 ${
                                activeTab === 'tenant'
                                    ? 'bg-[#2563EB] text-white shadow-md'
                                    : 'text-gray-600 hover:text-gray-900 hover:bg-gray-100'
                            }`}
                        >
                            Tenant Terms
                        </button>
                        <button
                            onClick={() => setActiveTab('landlord')}
                            className={`px-6 py-2.5 rounded-lg font-bold text-sm transition-all duration-200 ${
                                activeTab === 'landlord'
                                    ? 'bg-[#2563EB] text-white shadow-md'
                                    : 'text-gray-600 hover:text-gray-900 hover:bg-gray-100'
                            }`}
                        >
                            Landlord Terms
                        </button>
                    </div>
                </div>

                {/* Main Content Card */}
                <div className="bg-white rounded-2xl shadow-sm border border-gray-200 p-6 md:p-10">
                    {isLoading ? (
                        <div className="py-6">
                            <div className="h-6 w-48 bg-gray-200 rounded animate-pulse mb-6"></div>
                            <div className="overflow-x-auto">
                                <table className="w-full">
                                    <tbody>
                                        <TableSkeleton columns={3} rows={5} />
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    ) : isError ? (
                        <div className="py-16 text-center text-red-500">
                            <p className="font-semibold text-lg mb-2">Unable to load terms & conditions</p>
                            <p className="text-sm text-gray-500">Please try refreshing the page or check back later.</p>
                        </div>
                    ) : termsData ? (
                        <div>
                            <div className="flex flex-wrap items-center justify-between border-b border-gray-100 pb-6 mb-6 gap-4">
                                <div>
                                    <h2 className="text-xl md:text-2xl font-bold text-gray-900 capitalize">
                                        {termsData.type || activeTab} Terms & Conditions
                                    </h2>
                                </div>
                                {termsData.updatedAt && (
                                    <p className="text-xs md:text-sm text-gray-500">
                                        Last Updated: {new Date(termsData.updatedAt).toLocaleDateString()}
                                    </p>
                                )}
                            </div>

                            {/* Render Terms Content */}
                            <div
                                className="prose prose-blue max-w-none text-gray-700 leading-relaxed text-sm md:text-base"
                                dangerouslySetInnerHTML={{ __html: termsData.content }}
                            />
                        </div>
                    ) : (
                        <div className="py-16 text-center text-gray-500">
                            <FileText className="w-12 h-12 text-gray-300 mx-auto mb-3" />
                            <p className="font-semibold text-gray-700">No active terms found</p>
                            <p className="text-sm mt-1">There are currently no active terms & conditions for {activeTab}s.</p>
                        </div>
                    )}
                </div>
            </div>
        </div>
    );
};

export default TermsConditions;
