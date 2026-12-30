import React, { useState } from 'react';
import { Star, ChevronLeft, ChevronRight } from 'lucide-react';

const testimonials = [
  {
    id: 1,
    name: 'Jean-Paul Mbarga',
    role: 'Software Engineer & Tenant',
    image: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=250&q=80',
    review: 'Finding a short-stay luxury apartment in Yaoundé used to take days of back-and-forth calls. With StayPrime, I reserved and paid via Mobile Money in under 3 minutes. The property matched 100%!'
  },
  {
    id: 2,
    name: 'Liza Albelo',
    role: 'Property Owner (5 Listings)',
    image: 'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?auto=format&fit=crop&w=250&q=80',
    review: 'As a landlord managing multiple short-stay apartments, StayPrime\'s automated Mobile Money payout system is a game changer. I get instant tenant notifications and direct payouts.'
  },
  {
    id: 3,
    name: 'Sarah Jenkins',
    role: 'Digital Nomad & Guest',
    image: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=250&q=80',
    review: 'I spent two months working remotely in Douala. StayPrime made booking short-term stays so straightforward. Clear pricing with zero hidden fees and direct landlord chat.'
  },
  {
    id: 4,
    name: 'Emmanuel Abega',
    role: 'Real Estate Investor',
    image: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=250&q=80',
    review: 'Listing my long-stay residential properties on StayPrime helped me reach verified, high-quality tenants faster than traditional agencies. The application panel is super intuitive.'
  },
  {
    id: 5,
    name: 'Clement Nfor',
    role: 'Medical Resident & Tenant',
    image: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=250&q=80',
    review: 'Applying for a 1-year long stay apartment was super smooth. The landlord approved my application within 2 hours, and I received digital receipts straight to my dashboard.'
  },
  {
    id: 6,
    name: 'Grace Kouam',
    role: 'Property Manager',
    image: 'https://images.unsplash.com/photo-1580489944761-15a19d654956?auto=format&fit=crop&w=250&q=80',
    review: 'The landlord dashboard gives me full visibility into received short-stay payments and long-stay rental requests. Occupancy rates across my properties have increased significantly.'
  },
  {
    id: 7,
    name: 'Audrey Tchamda',
    role: 'Marketing Consultant',
    image: 'https://images.unsplash.com/photo-1517841905240-472988babdf9?auto=format&fit=crop&w=250&q=80',
    review: 'The instant property filters saved me so much time. I found a beautifully furnished 2 BHK apartment close to my workplace within my exact budget. Highly recommend!'
  },
  {
    id: 8,
    name: 'Patrick Foko',
    role: 'Private Landlord',
    image: 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?auto=format&fit=crop&w=250&q=80',
    review: 'The direct tenant messaging system allows me to verify guest details and answer queries before finalizing lease agreements. Reliable platform with fantastic landlord support!'
  },
  {
    id: 9,
    name: 'Michelle Ebongue',
    role: 'Luxury Villa Host',
    image: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=250&q=80',
    review: 'StayPrime delivers real value. Both short-stay vacation rentals and long-stay leases run seamlessly on one single platform. Highly recommended to any property owner.'
  }
];

const TestimonialSection = () => {
  const [currentIndex, setCurrentIndex] = useState(0);
  const [itemsPerPage, setItemsPerPage] = useState(3);

  React.useEffect(() => {
    const handleResize = () => {
      if (window.innerWidth < 768) setItemsPerPage(1);
      else if (window.innerWidth < 1024) setItemsPerPage(2);
      else setItemsPerPage(3);
    };
    handleResize(); // initial check
    window.addEventListener('resize', handleResize);
    return () => window.removeEventListener('resize', handleResize);
  }, []);

  const handleNext = () => {
    setCurrentIndex((prev) => (prev >= testimonials.length - itemsPerPage ? 0 : prev + 1));
  };

  const handlePrev = () => {
    setCurrentIndex((prev) => (prev <= 0 ? testimonials.length - itemsPerPage : prev - 1));
  };

  return (
    <section className="w-full px-4 md:px-8 lg:px-16 py-2 font-sans  overflow-hidden">
      <div className="max-w-7xl mx-auto">
        
        {/* Header */}
        <div className="mb-12 pt-10 text-center md:text-left">
          <h2 className="text-3xl font-extrabold text-gray-900 mb-2">What People Say</h2>
          <p className="text-gray-600 font-medium">Trusted by thousands of renters and landlords</p>
        </div>

        {/* Carousel Container */}
        <div className="overflow-hidden w-full py-4 -my-4">
          <div 
            className="flex transition-transform duration-500 ease-in-out"
            style={{ transform: `translateX(-${currentIndex * (100 / itemsPerPage)}%)` }}
          >
            {testimonials.map((t) => (
              <div 
                key={t.id} 
                className="flex-shrink-0 px-2 sm:px-4" 
                style={{ width: `${100 / itemsPerPage}%` }}
              >
                <div className="bg-white rounded-xl p-5 md:p-8 shadow-[0_8px_30px_rgb(0,0,0,0.04)] flex flex-col h-full border border-gray-100 min-h-[250px] md:min-h-[300px]">
                  {/* Stars */}
                  <div className="flex gap-1.5 mb-4 md:mb-6">
                    {[...Array(5)].map((_, i) => (
                      <Star key={i} className="text-[#3b82f6]" size={18} fill="currentColor" strokeWidth={0} />
                    ))}
                  </div>
                  
                  {/* Review */}
                  <p className="text-gray-700 text-sm leading-relaxed mb-10 flex-grow font-medium">
                    {t.review}
                  </p>
                  
                  {/* Profile */}
                  <div className="flex items-center gap-4 mt-auto">
                    <img src={t.image} alt={t.name} className="w-12 h-12 rounded-full object-cover bg-gray-200" />
                    <div>
                      <h4 className="font-bold text-gray-900 text-sm">{t.name}</h4>
                      <p className="text-xs text-gray-500 mt-0.5">{t.role}</p>
                    </div>
                  </div>
                </div>
              </div>
            ))}
          </div>
        </div>

        {/* Navigation Buttons */}
        <div className="flex justify-center gap-4 mt-12">
          <button 
            onClick={handlePrev}
            className="bg-[#2563EB] hover:bg-blue-700 text-white p-3 rounded-full transition-colors shadow-md flex items-center justify-center"
          >
            <ChevronLeft size={20} strokeWidth={2.5} />
          </button>
          <button 
            onClick={handleNext}
            className="bg-[#2563EB] hover:bg-blue-700 text-white p-3 rounded-full transition-colors shadow-md flex items-center justify-center"
          >
            <ChevronRight size={20} strokeWidth={2.5} />
          </button>
        </div>

      </div>
    </section>
  );
};

export default TestimonialSection;
