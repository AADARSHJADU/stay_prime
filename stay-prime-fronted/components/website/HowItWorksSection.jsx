import React, { useState } from 'react';
import {
  Search,
  MessageCircle,
  ShieldCheck,
  Home,
  ClipboardList,
  Users,
  TrendingUp,
  Building,
  MessageSquareMore
} from 'lucide-react';

const tenantFeatures = [
  {
    id: 1,
    icon: Search,
    title: 'Find a Place to Rent or Buy',
    desc: 'Explore short-stay and long-term rentals, or browse properties listed for sale.'
  },
  {
    id: 2,
    icon: MessageCircle,
    title: 'Instant Real-Time Chat',
    desc: 'Message landlords and sellers directly to ask questions and discuss property visits.'
  },
  {
    id: 3,
    icon: ShieldCheck,
    title: 'Choose Your Next Step',
    desc: 'Book a short stay, apply for a long-term rental, or discuss purchase terms with the seller.'
  },
  {
    id: 4,
    icon: Home,
    title: 'Make Your Move',
    desc: 'Manage rental bookings on StayPrime or complete your property purchase directly with the seller.'
  }
];

const landlordFeatures = [
  {
    id: 1,
    icon: ClipboardList,
    title: 'List for Rent or Sale',
    desc: 'Add property photos, pricing and details, then submit your rental or sale listing for review.'
  },
  {
    id: 2,
    icon: Users,
    title: 'Reach Tenants and Buyers',
    desc: 'Help people discover your rental property or property for sale on StayPrime.'
  },
  {
    id: 3,
    icon: MessageSquareMore,
    title: 'Connect Directly',
    desc: 'Message interested tenants and buyers, answer questions, and manage rental applications.'
  },
  {
    id: 4,
    icon: TrendingUp,
    title: 'Manage Your Property',
    desc: 'Manage rental bookings and payouts, or discuss sale terms and complete the sale directly with the buyer.'
  }
];

const HowItWorksSection = () => {
  const [activeTab, setActiveTab] = useState('tenant'); // 'tenant' | 'landlord'

  const isTenant = activeTab === 'tenant';

  // Colors based on active tab
  const sectionBgColor = isTenant ? 'bg-[#F4F7FF]' : 'bg-[#F5F3FF]';
  const decorativeCircleColor = isTenant ? 'bg-[#E0E7FF]' : 'bg-[#EAE5FF]';

  return (
    <>
      {/* Heading */}
      <div className="mb-8 bg-white w-full px-4 md:px-8 lg:px-16">
        <h2 className="text-3xl font-bold text-gray-900 mb-2">How It Works</h2>
        <p className="text-gray-600">Find or list properties for rent and sale.</p>
      </div>
      <section className={`w-full px-4 md:px-8 py-10 font-sans relative overflow-hidden transition-colors duration-500 ${sectionBgColor}`}>

        {/* Decorative background circle */}
        <div className={`absolute top-0 right-0 w-[600px] h-[600px] rounded-full translate-x-1/3 -translate-y-1/3 opacity-50 transition-colors duration-500 ${decorativeCircleColor}`}></div>

        <div className="max-w-6xl mx-auto relative z-10">

          {/* Tab Switcher */}
          <div className="flex justify-center mb-8 sm:mb-16 px-1">
            <div className="bg-white rounded-full shadow-sm border border-gray-200 w-full max-w-[480px] p-1">
              <div className="relative flex w-full">
                {/* Sliding Background Indicator */}
                <div
                  className={`absolute top-0 bottom-0 w-1/2 rounded-full transition-all duration-500 ease-out ${isTenant ? 'translate-x-0 bg-[#2563EB]' : 'translate-x-full bg-[#6D28D9]'
                    }`}
                ></div>

                <button
                  onClick={() => setActiveTab('tenant')}
                  className={`relative z-10 flex-1 flex justify-center items-center gap-1.5 sm:gap-2 py-2.5 sm:py-3 px-2 text-xs sm:text-sm md:text-base rounded-full font-bold transition-colors duration-300 whitespace-nowrap ${isTenant ? 'text-white' : 'text-gray-900 hover:text-gray-700'
                    }`}
                >
                  <Users className="w-4 h-4 sm:w-5 sm:h-5 shrink-0" strokeWidth={2.25} />
                  <span>For Tenants</span>
                </button>
                <button
                  onClick={() => setActiveTab('landlord')}
                  className={`relative z-10 flex-1 flex justify-center items-center gap-1.5 sm:gap-2 py-2.5 sm:py-3 px-2 text-xs sm:text-sm md:text-base rounded-full font-bold transition-colors duration-300 whitespace-nowrap ${!isTenant ? 'text-white' : 'text-gray-900 hover:text-gray-700'
                    }`}
                >
                  <Building className="w-4 h-4 sm:w-5 sm:h-5 shrink-0" strokeWidth={2.25} />
                  <span>For Landlords</span>
                </button>
              </div>
            </div>
          </div>

          {/* Slider Container */}
          <div className="overflow-hidden w-full py-4 -my-4">
            <div
              className="flex transition-transform duration-500 ease-in-out w-full"
              style={{ transform: `translateX(${isTenant ? '0%' : '-100%'})` }}
            >

              {/* Tenant Grid */}
              <div className="w-full flex-shrink-0">
                <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 px-1">
                  {tenantFeatures.map((feature) => {
                    const Icon = feature.icon;
                    return (
                      <div key={feature.id} className="bg-white rounded-2xl p-6 sm:p-8 shadow-[0_8px_30px_rgb(0,0,0,0.04)] flex flex-col items-center text-center h-full border border-gray-50 transition-all duration-300 hover:-translate-y-1 hover:shadow-lg">
                        <div className="w-20 h-20 rounded-full flex items-center justify-center mb-6 bg-[#DBEAFE] transition-colors duration-500">
                          <Icon
                            className="text-[#2563EB]"
                            size={32}
                            strokeWidth={2.25}
                          />
                        </div>
                        <h3 className="text-lg font-bold text-gray-900 mb-3">{feature.title}</h3>
                        <p className="text-gray-600 text-sm leading-relaxed">{feature.desc}</p>
                      </div>
                    );
                  })}
                </div>
              </div>

              {/* Landlord Grid */}
              <div className="w-full flex-shrink-0">
                <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 px-1">
                  {landlordFeatures.map((feature) => {
                    const Icon = feature.icon;
                    return (
                      <div key={feature.id} className="bg-white rounded-2xl p-6 sm:p-8 shadow-[0_8px_30px_rgb(0,0,0,0.04)] flex flex-col items-center text-center h-full border border-gray-50 transition-all duration-300 hover:-translate-y-1 hover:shadow-lg">
                        <div className="w-20 h-20 rounded-full flex items-center justify-center mb-6 bg-[#EDE9FE] transition-colors duration-500">
                          <Icon
                            className="text-[#6D28D9]"
                            size={32}
                            strokeWidth={2.25}
                          />
                        </div>
                        <h3 className="text-lg font-bold text-gray-900 mb-3">{feature.title}</h3>
                        <p className="text-gray-600 text-sm leading-relaxed">{feature.desc}</p>
                      </div>
                    );
                  })}
                </div>
              </div>

            </div>
          </div>

        </div>
      </section>
    </>
  );
};

export default HowItWorksSection;
