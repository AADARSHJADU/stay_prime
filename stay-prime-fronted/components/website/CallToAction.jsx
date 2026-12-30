import React from 'react';
import { useNavigate } from 'react-router-dom';
import { Home } from 'lucide-react';
import faqbuilding from '../../assets/images/faqbuilding.png';
import useAuth from '../../hooks/useAuth';
import { ROUTES } from '../../routes/routeConstants';

const CallToAction = () => {
  const navigate = useNavigate();
  const { isAuthenticated, user } = useAuth();

  const isLandlord = isAuthenticated && (user?.role === 'landlord' || user?.role === 'LANDLORD');

  return (
    <section className="w-full px-6 lg:px-16 mx-auto font-sans pb-16 pt-8">
      <div className="bg-[#4F46E5] rounded-xl flex flex-col md:flex-row items-center justify-between overflow-hidden relative min-h-[220px]">
        
        {/* Left Content */}
        <div className="p-8 md:p-10 lg:pl-16 flex flex-col sm:flex-row items-start sm:items-center gap-6 z-10 w-full md:w-2/3">
          {/* Icon */}
          <div className="w-20 h-20 bg-white rounded-full flex items-center justify-center shrink-0 shadow-sm">
            <Home size={36} className="text-[#4F46E5]" />
          </div>
          
          {/* Text and Buttons */}
          <div className="flex flex-col gap-3">
            <div>
              <h2 className="text-xl md:text-2xl font-bold text-white mb-2">Ready to find your next home?</h2>
              <p className="text-indigo-100 text-sm md:text-base">Join thousands of happy renters and landlords today</p>
            </div>
            
            <div className="flex flex-wrap gap-4 mt-2">
              <button 
                onClick={() => navigate(ROUTES.Browse)}
                className="bg-white text-[#4F46E5] px-6 py-2.5 rounded-md font-semibold text-sm hover:bg-gray-50 transition-colors cursor-pointer"
              >
                Browse Properties
              </button>
              {isLandlord && (
                <button 
                  onClick={() => navigate('/admin/properties/add')}
                  className="bg-transparent border border-white text-white px-6 py-2.5 rounded-md font-semibold text-sm hover:bg-white/10 transition-colors cursor-pointer"
                >
                  List Your Property
                </button>
              )}
            </div>
          </div>
        </div>
        
        {/* Right Image */}
        <div className="hidden md:flex absolute right-4 lg:right-12 bottom-0 h-full items-end z-0">
          <img 
            src={faqbuilding} 
            alt="Building" 
            className="h-[90%] lg:h-[98%] w-auto object-contain object-bottom" 
          />
        </div>
      </div>
    </section>
  );
};

export default CallToAction;
