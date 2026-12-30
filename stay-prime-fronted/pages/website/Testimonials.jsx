import React, { useState } from 'react'
import { Link } from 'react-router-dom'
import HeroSection from '../../components/website/HeroSection'
import bgImage from '../../assets/images/bg-4.png'
import { Home, Star } from 'lucide-react'

const testimonialsData = [
  {
    id: 1,
    category: 'renters',
    text: "Finding a short-stay luxury apartment in Yaoundé used to take days of back-and-forth calls. With StayPrime, I reserved and paid via MTN Mobile Money in under 3 minutes. The property matched the photos 100%!",
    name: "Jean-Paul Mbarga",
    role: "Software Engineer & Tenant",
    avatar: "https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=250&q=80"
  },
  {
    id: 2,
    category: 'landlords',
    text: "As a landlord managing multiple short-stay apartments, StayPrime's automated Mobile Money payout system is a game changer. I get real-time tenant notifications and direct payouts as soon as bookings complete.",
    name: "Liza Albelo",
    role: "Property Owner (5 Listings)",
    avatar: "https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?auto=format&fit=crop&w=250&q=80"
  },
  {
    id: 3,
    category: 'renters',
    text: "I spent two months working remotely in Douala. StayPrime made booking short-term stays so straightforward. Clear pricing with zero hidden fees and instant landlord communication via the in-app chat.",
    name: "Sarah Jenkins",
    role: "Digital Nomad & Short-Stay Guest",
    avatar: "https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=250&q=80"
  },
  {
    id: 4,
    category: 'landlords',
    text: "Listing my long-stay residential properties on StayPrime helped me reach verified, high-quality tenants faster than traditional agencies. The single-click application approval panel is super intuitive.",
    name: "Emmanuel Abega",
    role: "Real Estate Investor",
    avatar: "https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=250&q=80"
  },
  {
    id: 5,
    category: 'renters',
    text: "Applying for a 1-year long stay apartment was super smooth. The landlord approved my application within 2 hours, and I received official digital receipts straight to my dashboard.",
    name: "Clement Nfor",
    role: "Medical Resident & Long-Term Tenant",
    avatar: "https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=250&q=80"
  },
  {
    id: 6,
    category: 'landlords',
    text: "The landlord dashboard gives me full visibility into received short-stay payments and long-stay rental requests. Occupancy rates across my properties have increased by 40% since joining.",
    name: "Grace Kouam",
    role: "Property Manager",
    avatar: "https://images.unsplash.com/photo-1580489944761-15a19d654956?auto=format&fit=crop&w=250&q=80"
  },
  {
    id: 7,
    category: 'renters',
    text: "The instant property filters saved me so much time. I found a beautifully furnished 2 BHK apartment close to my workplace within my exact budget. Highly recommend StayPrime!",
    name: "Audrey Tchamda",
    role: "Marketing Consultant",
    avatar: "https://images.unsplash.com/photo-1517841905240-472988babdf9?auto=format&fit=crop&w=250&q=80"
  },
  {
    id: 8,
    category: 'landlords',
    text: "The direct tenant messaging system allows me to verify guest details and answer queries before finalizing lease agreements. Reliable platform with fantastic landlord support!",
    name: "Patrick Foko",
    role: "Private Property Landlord",
    avatar: "https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?auto=format&fit=crop&w=250&q=80"
  },
  {
    id: 9,
    category: 'landlords',
    text: "StayPrime delivers real value. Both short-stay vacation rentals and long-stay leases run seamlessly on one single platform. Highly recommended to any property owner.",
    name: "Michelle Ebongue",
    role: "Luxury Villa Host",
    avatar: "https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=250&q=80"
  }
];

const Testimonials = () => {
  const [activeTab, setActiveTab] = useState('All Reviews');

  const filteredData = testimonialsData.filter(t => {
    if (activeTab === 'All Reviews') return true;
    if (activeTab === 'For Renters') return t.category === 'renters';
    if (activeTab === 'For Landlords') return t.category === 'landlords';
    return true;
  });

  return (
    <div className="w-full min-h-screen bg-[#fcfcfc] font-['Inter',sans-serif] pb-24">
      <HeroSection 
        title={
          <>
            Trusted by thousand<br />
            of happy renters and<br />
            landlords
          </>
        }
        subtitle="Whether you're finding your next home or listing your property we offer flexible plans that grow with your needs."
        bgImage={bgImage}
        hideSearchBar={true}
        overlayClassName="hidden"
        titleClassName="font-['Inter',sans-serif] text-4xl md:text-5xl lg:text-[52px] font-semibold tracking-tight text-gray-900 leading-tight mb-6"
        subtitleClassName="font-['Inter',sans-serif] text-base md:text-lg text-gray-600 leading-relaxed max-w-xl"
      />

      <section className="w-full px-6 lg:px-16 pt-8 max-w-[1400px] mx-auto">
        
        {/* Top Bar */}
        <div className="flex flex-col md:flex-row items-center justify-between gap-6 mb-12">
          
          {/* Tabs */}
          <div className="flex flex-wrap gap-2 md:gap-4">
            {['All Reviews', 'For Renters', 'For Landlords'].map((tab) => (
              <button 
                key={tab}
                onClick={() => setActiveTab(tab)}
                className={`px-8 py-3 rounded text-sm font-semibold transition-colors border ${
                  activeTab === tab 
                    ? 'bg-[#2563EB] text-white border-[#2563EB]' 
                    : 'bg-white text-gray-700 border-gray-200 hover:border-gray-300'
                }`}
              >
                {tab}
              </button>
            ))}
          </div>

          {/* Rating Badge */}
          <div className="flex items-center gap-2">
            <svg width="20" height="20" viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">
              <path d="M22.56 12.25c0-.78-.07-1.53-.2-2.25H12v4.26h5.92c-.26 1.37-1.04 2.53-2.21 3.31v2.77h3.57c2.08-1.92 3.28-4.74 3.28-8.09z" fill="#4285F4"/>
              <path d="M12 23c2.97 0 5.46-.98 7.28-2.66l-3.57-2.77c-.98.66-2.23 1.06-3.71 1.06-2.86 0-5.29-1.93-6.16-4.53H2.18v2.84C3.99 20.53 7.7 23 12 23z" fill="#34A853"/>
              <path d="M5.84 14.09c-.22-.66-.35-1.36-.35-2.09s.13-1.43.35-2.09V7.07H2.18C1.43 8.55 1 10.22 1 12s.43 3.45 1.18 4.93l2.85-2.22.81-.62z" fill="#FBBC05"/>
              <path d="M12 5.38c1.62 0 3.06.56 4.21 1.64l3.15-3.15C17.45 2.09 14.97 1 12 1 7.7 1 3.99 3.47 2.18 7.07l3.66 2.84c.87-2.6 3.3-4.53 6.16-4.53z" fill="#EA4335"/>
            </svg>
            <span className="text-gray-700 font-medium text-sm ml-1">100% Satisfied</span>
            <div className="flex items-center gap-1 ml-1 border-l pl-3 border-gray-300">
              <Star size={16} className="fill-[#FBBF24] text-[#FBBF24]" />
              <span className="font-bold text-gray-900 text-sm">5.0</span>
            </div>
          </div>
        </div>

        {/* Grid */}
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
          {filteredData.map((item) => (
            <div key={item.id} className="bg-white p-8 rounded-xl shadow-[0_2px_15px_-3px_rgba(0,0,0,0.07),0_10px_20px_-2px_rgba(0,0,0,0.04)] border border-gray-50 flex flex-col h-full hover:shadow-lg transition-shadow duration-300">
              {/* Stars */}
              <div className="flex gap-1 mb-5">
                {[...Array(5)].map((_, i) => (
                  <Star key={i} size={16} className="fill-[#2563EB] text-[#2563EB]" />
                ))}
              </div>
              {/* Text */}
              <p className="text-gray-700 text-sm leading-7 mb-8 flex-1">
                "{item.text}"
              </p>
              {/* Profile */}
              <div className="flex items-center gap-3 mt-auto">
                <img src={item.avatar} alt={item.name} className="w-10 h-10 rounded-full object-cover" />
                <div>
                  <h4 className="font-semibold text-gray-900 text-sm">{item.name}</h4>
                  <p className="text-gray-500 text-xs leading-relaxed mt-0.5">{item.role}</p>
                </div>
              </div>
            </div>
          ))}
        </div>
      </section>


      <section className="w-full px-6 lg:px-16 pb-20 bg-white mt-10">
        <div className="mx-auto ">
          <div className="relative bg-[#4F46E5] rounded-xl overflow-hidden flex flex-col md:flex-row items-center justify-between p-8 lg:p-10">
            
            {/* Background Graphic (Buildings) */}
            <div className="absolute right-0 bottom-0 opacity-15 pointer-events-none">
              <svg width="220" height="150" viewBox="0 0 220 150" fill="none" xmlns="http://www.w3.org/2000/svg">
                <rect x="150" y="10" width="55" height="140" rx="4" fill="white"/>
                <rect x="90" y="40" width="65" height="110" rx="4" fill="white"/>
                <rect x="40" y="70" width="55" height="80" rx="4" fill="white"/>
                <rect x="165" y="30" width="12" height="16" rx="2" fill="#4F46E5"/>
                <rect x="165" y="60" width="12" height="16" rx="2" fill="#4F46E5"/>
                <rect x="165" y="90" width="12" height="16" rx="2" fill="#4F46E5"/>
                <rect x="105" y="60" width="12" height="16" rx="2" fill="#4F46E5"/>
                <rect x="125" y="60" width="12" height="16" rx="2" fill="#4F46E5"/>
                <rect x="105" y="90" width="12" height="16" rx="2" fill="#4F46E5"/>
                <rect x="125" y="90" width="12" height="16" rx="2" fill="#4F46E5"/>
                <rect x="55" y="90" width="12" height="16" rx="2" fill="#4F46E5"/>
              </svg>
            </div>

            {/* Left Content */}
            <div className="flex items-center gap-6 z-10 w-full md:w-auto">
              <div className="w-16 h-16 rounded-full bg-white flex items-center justify-center shrink-0 shadow-sm">
                <Home size={32} className="text-[#4F46E5]" strokeWidth={2.5} />
              </div>
              <div className="text-white">
                <h3 className="text-2xl font-semibold tracking-tight mb-1.5">Ready to Get Started?</h3>
                <p className="text-white/90 text-sm md:text-base leading-relaxed">Join thousands of happy renters finding their perfect place</p>
              </div>
            </div>

            {/* Right Content */}
            <div className="z-10 mt-8 md:mt-0 w-full md:w-auto flex justify-start md:justify-end">
              <Link 
                to="/browse" 
                onClick={() => window.scrollTo(0, 0)}
                className="bg-white text-[#4F46E5] font-bold px-8 py-3.5 rounded-md hover:bg-gray-50 transition-colors shadow-sm whitespace-nowrap text-sm tracking-wide inline-block text-center"
              >
                Browse Properties
              </Link>
            </div>

          </div>
        </div>
      </section>


    </div>
  )
}

export default Testimonials
