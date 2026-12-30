import React from 'react';
import Accordion from '../common/Accordion';
import faqBuilding from '../../assets/images/faqbuilding.png';
import { useGetPublicFaqs } from '../../hooks/useFaq';
import TableSkeleton from '../common/TableSkeleton';

const FaqSection = () => {
  const [activeTab, setActiveTab] = React.useState('All'); // 'All' | 'For Renters' | 'For Landlords'

  // Fetch dynamic public FAQs from backend API
  const { data: apiFaqs = [], isLoading } = useGetPublicFaqs(activeTab, 'All');

  const defaultFaqItems = [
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

  const parsedFaqs = (Array.isArray(apiFaqs) ? apiFaqs : [])
    .map(item => ({
      question: item.question || item.title || '',
      answer: item.answer || item.content || item.description || '',
      category: item.category || (item.type === 'LANDLORD' ? 'landlord' : 'renter'),
    }))
    .filter(item => item.question && item.answer);

  const formattedFaqs = parsedFaqs.length > 0 ? parsedFaqs : defaultFaqItems;

  const filteredFaqs = formattedFaqs.filter(item => {
    if (activeTab === 'All') return true;
    if (activeTab === 'For Renters') return item.category === 'renter';
    if (activeTab === 'For Landlords') return item.category === 'landlord';
    return true;
  });

  return (
    <section className="w-full px-4 md:px-8 lg:px-16 py-12 md:py-16 font-sans bg-white overflow-hidden">
      <div className="mx-auto max-w-7xl">
        
        {/* Header Section */}
        <div className="flex flex-col md:flex-row items-center justify-between mb-8 lg:mb-12 gap-6">
          <div className="text-center md:text-left">
            <h2 className="text-2xl md:text-4xl font-extrabold text-gray-900 mb-2">FAQ's</h2>
            <h3 className="text-xl md:text-3xl font-extrabold text-[#2563EB]">
              Have questions ? <span className="text-gray-900 block sm:inline mt-1 sm:mt-0">We got answers.</span>
            </h3>
          </div>

          {/* Role Tabs Switcher */}
          <div className="flex flex-wrap justify-center gap-2 bg-gray-100 p-1.5 rounded-xl border border-gray-200">
            <button
              onClick={() => setActiveTab('All')}
              className={`px-5 py-2 font-bold text-xs md:text-sm rounded-lg transition-all ${
                activeTab === 'All'
                  ? 'bg-[#2563EB] text-white shadow-sm'
                  : 'text-gray-600 hover:text-gray-900'
              }`}
            >
              All FAQs
            </button>
            <button
              onClick={() => setActiveTab('For Renters')}
              className={`px-5 py-2 font-bold text-xs md:text-sm rounded-lg transition-all ${
                activeTab === 'For Renters'
                  ? 'bg-[#2563EB] text-white shadow-sm'
                  : 'text-gray-600 hover:text-gray-900'
              }`}
            >
              For Renters
            </button>
            <button
              onClick={() => setActiveTab('For Landlords')}
              className={`px-5 py-2 font-bold text-xs md:text-sm rounded-lg transition-all ${
                activeTab === 'For Landlords'
                  ? 'bg-[#2563EB] text-white shadow-sm'
                  : 'text-gray-600 hover:text-gray-900'
              }`}
            >
              For Landlords
            </button>
          </div>
        </div>

        {/* Content Section */}
        <div className="flex flex-col lg:flex-row gap-12 lg:gap-16 items-center lg:items-start">
          
          {/* Left Side: Accordion */}
          <div className="w-full lg:w-[55%] xl:w-3/5 order-2 lg:order-1">
            {isLoading ? (
              <div className="py-4">
                <div className="overflow-x-auto">
                  <table className="w-full">
                    <tbody>
                      <TableSkeleton columns={2} rows={5} />
                    </tbody>
                  </table>
                </div>
              </div>
            ) : filteredFaqs.length > 0 ? (
              <Accordion
                items={filteredFaqs.map(item => {
                  const question = item.question === item.question.toUpperCase() ? item.question.toLowerCase() : item.question;
                  return { ...item, question: question.charAt(0).toUpperCase() + question.slice(1) };
                })}
                questionClassName="font-medium text-gray-900 text-sm sm:text-base leading-relaxed pr-2"
              />
            ) : (
              <div className="py-8 text-center text-gray-500 font-medium">No FAQs available</div>
            )}
          </div>

          {/* Right Side: Image */}
          <div className="w-full lg:w-[45%] xl:w-2/5 order-1 lg:order-2 flex justify-center">
            <img 
              src={faqBuilding} 
              alt="FAQ Building" 
              className="w-full max-w-[300px] sm:max-w-[380px] lg:max-w-full h-auto object-contain drop-shadow-lg"
            />
          </div>

        </div>
      </div>
    </section>
  );
};

export default FaqSection;
