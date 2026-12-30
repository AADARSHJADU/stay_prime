import React, { useState, useEffect } from 'react';
import { Link, useSearchParams } from 'react-router-dom';
import topInFaqImage from '../../assets/images/topinfaq.png';
import faqContactImage from '../../assets/images/faq-contact (1).png';
import Accordion from '../../components/common/Accordion';
import { useGetPublicFaqs } from '../../hooks/useFaq';
import TableSkeleton from '../../components/common/TableSkeleton';

export const faqItems = [
    {
        category: 'renter',
        question: "WHAT IS STAYPRIME AND HOW DOES IT WORK?",
        answer: "StayPrime is a rental marketplace that connects tenants with verified landlords, making it easy to find properties, communicate directly, and secure your next home."
    },
    {
        category: 'renter',
        question: "HOW DO I FIND RENTAL PROPERTIES ON STAYPRIME?",
        answer: "You can use our search filters to find properties by location, price, number of bedrooms, and amenities to match your needs perfectly."
    },
    {
        category: 'landlord',
        question: "HOW DO LANDLORDS LIST A PROPERTY ON STAYPRIME?",
        answer: "Landlords can list properties by registering an account, navigating to the 'Add Property' section, and filling in the required details and photos."
    }
];

const Faq = () => {
    const [searchParams] = useSearchParams();
    const getInitialTab = () => {
        const tab = searchParams.get('tab');
        if (tab === 'renters') return 'For Renters';
        if (tab === 'landlords') return 'For Landlords';
        return 'All';
    };
    const [activeTab, setActiveTab] = useState(getInitialTab());

    useEffect(() => {
        const tab = searchParams.get('tab');
        if (tab === 'renters') {
            setActiveTab('For Renters');
        } else if (tab === 'landlords') {
            setActiveTab('For Landlords');
        } else {
            setActiveTab('All');
        }
    }, [searchParams]);

    // Fetch dynamic FAQs using TanStack Query
    const { data: apiFaqs = [], isLoading, isError } = useGetPublicFaqs(activeTab, 'All');

    // Map & filter items dynamically
    const formattedFaqs = (Array.isArray(apiFaqs) ? apiFaqs : []).map(item => ({
        question: item.question || item.title || '',
        answer: item.answer || item.content || item.description || '',
        category: item.category || (item.type === 'LANDLORD' ? 'landlord' : 'renter'),
    })).filter(item => item.question && item.answer);

    const filteredFaqs = formattedFaqs.filter(item => {
        if (activeTab === 'All') return true;
        if (activeTab === 'For Renters') return item.category === 'renter';
        if (activeTab === 'For Landlords') return item.category === 'landlord';
        return true;
    });

    return (
        <div className="w-full min-h-screen bg-white overflow-x-hidden font-['Inter',sans-serif]">
            {/* Hero Banner Section */}
            <section className="w-full px-4 sm:px-6 md:px-12 lg:px-16 py-8 sm:py-12 md:py-20 overflow-hidden bg-gradient-to-b from-blue-50/30 to-white">
                <div className="mx-auto max-w-7xl flex flex-col md:flex-row items-center justify-between gap-8 md:gap-12">

                    {/* Left Text Content */}
                    <div className="w-full md:w-1/2 flex flex-col text-center md:text-left">
                        <h1 className="text-3xl sm:text-4xl md:text-5xl lg:text-[52px] font-semibold text-gray-900 mb-3 sm:mb-4 md:mb-6 leading-tight tracking-tight">
                            Frequently Asked<br className="hidden sm:inline md:block" /> Questions
                        </h1>
                        <p className="text-sm sm:text-base md:text-lg text-gray-600 max-w-xl mx-auto md:mx-0 leading-relaxed">
                            Find answers to common questions about renting, listing properties, subscriptions, and using StayPrime.
                        </p>
                    </div>

                    {/* Right Image Content */}
                    <div className="w-full md:w-1/2 flex justify-center md:justify-end">
                        <img
                            src={topInFaqImage}
                            alt="Frequently Asked Questions"
                            className="w-full max-w-[260px] sm:max-w-[340px] md:max-w-[440px] lg:max-w-full h-auto object-contain drop-shadow-sm"
                        />
                    </div>

                </div>
            </section>

            {/* Main FAQ Content with Tabs */}
            <section className="w-full px-4 sm:px-6 md:px-12 lg:px-16 py-8 sm:py-12 md:py-16 bg-white">
                <div className="mx-auto max-w-7xl">

                    {/* Tabs */}
                    <div className="flex justify-center mb-10 sm:mb-14">
                        <div className="inline-flex flex-col sm:flex-row w-full sm:w-auto p-1.5 bg-gray-100/90 sm:bg-transparent rounded-2xl sm:rounded-none gap-2 sm:gap-4">
                            <button
                                onClick={() => setActiveTab('All')}
                                className={`w-full sm:w-auto px-6 sm:px-8 py-3 rounded-xl sm:rounded-none font-bold text-xs sm:text-sm transition-all shadow-sm ${activeTab === 'All'
                                    ? 'bg-[#2563EB] text-white border-[#2563EB] shadow-blue-500/20'
                                    : 'bg-white text-gray-700 border border-gray-200 hover:border-gray-300'
                                    }`}
                            >
                                All FAQs
                            </button>
                            <button
                                onClick={() => setActiveTab('For Renters')}
                                className={`w-full sm:w-auto px-6 sm:px-8 py-3 rounded-xl sm:rounded-none font-bold text-xs sm:text-sm transition-all shadow-sm ${activeTab === 'For Renters'
                                    ? 'bg-[#2563EB] text-white border-[#2563EB] shadow-blue-500/20'
                                    : 'bg-white text-gray-700 border border-gray-200 hover:border-gray-300'
                                    }`}
                            >
                                For Renters
                            </button>
                            <button
                                onClick={() => setActiveTab('For Landlords')}
                                className={`w-full sm:w-auto px-6 sm:px-8 py-3 rounded-xl sm:rounded-none font-bold text-xs sm:text-sm transition-all shadow-sm ${activeTab === 'For Landlords'
                                    ? 'bg-[#2563EB] text-white border-[#2563EB] shadow-blue-500/20'
                                    : 'bg-white text-gray-700 border border-gray-200 hover:border-gray-300'
                                    }`}
                            >
                                For Landlords
                            </button>
                        </div>
                    </div>

                    {/* Heading */}
                    <div className="mb-8 sm:mb-10 text-center md:text-left">
                        <h2 className="text-xl sm:text-2xl md:text-3xl font-semibold tracking-tight text-gray-900 mb-1 sm:mb-2">FAQs</h2>
                        <h3 className="text-lg sm:text-2xl md:text-3xl font-semibold tracking-tight text-[#2563EB]">
                            Have questions? <span className="text-gray-900 block sm:inline mt-1 sm:mt-0">We got answers.</span>
                        </h3>
                    </div>

                    {/* Accordion / Loading / Empty */}
                    <div className="w-full">
                        {isLoading ? (
                            <div className="py-6">
                                <div className="h-6 w-48 bg-gray-200 rounded animate-pulse mb-6"></div>
                                <div className="overflow-x-auto">
                                    <table className="w-full">
                                        <tbody>
                                            <TableSkeleton columns={2} rows={5} />
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        ) : isError ? (
                            <div className="py-12 text-center text-red-500">
                                <p className="font-semibold text-base sm:text-lg">Unable to load FAQs at this time.</p>
                            </div>
                        ) : filteredFaqs.length > 0 ? (
                            <Accordion items={filteredFaqs} questionClassName="font-medium text-gray-900 text-sm sm:text-base leading-relaxed pr-2" />
                        ) : (
                            <div className="py-12 text-center text-gray-500">
                                <p className="font-semibold text-base sm:text-lg">No FAQs found.</p>
                            </div>
                        )}
                    </div>

                </div>
            </section>

            {/* Contact Support Banner */}
            <section className="w-full px-4 sm:px-6 md:px-12 lg:px-16 pt-10 sm:pt-16 md:pt-28 pb-12 sm:pb-16 md:pb-20 bg-white">
                <div className="mx-auto max-w-7xl bg-[#F8FBFF] rounded-2xl sm:rounded-3xl flex flex-col md:flex-row items-center justify-between relative border border-blue-100/60 p-6 sm:p-8 md:p-0 overflow-hidden md:overflow-visible">

                    {/* Left Image Content */}
                    <div className="w-full md:w-1/2 flex justify-center md:justify-start self-end px-2 sm:px-4 md:px-8 mb-4 md:mb-0">
                        <img
                            src={faqContactImage}
                            alt="Customer Support"
                            className="w-full max-w-[240px] sm:max-w-[280px] md:max-w-[380px] lg:max-w-[420px] object-contain object-bottom mt-0 md:-mt-28 lg:-mt-32 mx-auto md:mx-0 rounded-xl md:rounded-none"
                        />
                    </div>

                    {/* Right Text Content */}
                    <div className="w-full md:w-1/2 p-2 sm:p-6 md:p-8 lg:p-12 flex flex-col items-center md:items-start text-center md:text-left">
                        <h2 className="text-2xl sm:text-3xl md:text-3xl lg:text-4xl font-semibold tracking-tight text-gray-900 mb-2 sm:mb-3 leading-tight">
                            Can't find your answer?
                        </h2>
                        <p className="text-gray-600 mb-6 text-sm sm:text-base leading-relaxed max-w-sm">
                            Join thousands of happy renters finding their perfect place
                        </p>
                        <Link 
                            to="/contact" 
                            onClick={() => window.scrollTo(0, 0)}
                            className="w-full sm:w-auto bg-[#2563EB] hover:bg-blue-700 text-white font-bold py-3.5 px-8 rounded-xl transition-all shadow-md shadow-blue-500/20 text-center text-sm sm:text-base active:scale-[0.98]"
                        >
                            Contact Support
                        </Link>
                    </div>

                </div>
            </section>
        </div>
    );
};

export default Faq;
