import React from 'react';
import { Home } from 'lucide-react';
import { Link } from 'react-router-dom';
import { ROUTES } from '../../routes/routeConstants';

const CallToActionSection = () => {
  return (
    <section className="w-full px-6 lg:px-16 py-10 lg:py-16 font-sans bg-white">
      <div className="max-w-7xl mx-auto bg-[#4F46E5] rounded-xl flex flex-col lg:flex-row items-center justify-between p-8 lg:p-12 gap-8 shadow-lg">
        
        {/* Left Side: Icon & Text */}
        <div className="flex flex-col sm:flex-row items-center sm:items-start lg:items-center gap-6 text-center sm:text-left w-full lg:w-auto">
          <div className="bg-white rounded-full p-5 flex-shrink-0 shadow-sm">
            <Home className="text-[#4F46E5]" size={36} fill="currentColor" strokeWidth={0} />
          </div>
          <div>
            <h2 className="text-2xl lg:text-3xl font-bold text-white mb-2">
              Ready to find your next home?
            </h2>
            <p className="text-indigo-100 text-base lg:text-lg">
              Join thousands of happy renters and landlords today
            </p>
          </div>
        </div>

        {/* Right Side: Buttons */}
        <div className="flex flex-col sm:flex-row items-center gap-4 w-full lg:w-auto">
          <Link 
            to={`${ROUTES.Signup}?role=tenant`}
            onClick={() => window.scrollTo(0, 0)}
            className="w-full sm:w-auto bg-white text-[#4F46E5] font-semibold py-3 px-8 rounded-md hover:bg-gray-50 transition-colors text-center whitespace-nowrap shadow-sm"
          >
            Register as Tenant
          </Link>
          <Link 
            to={`${ROUTES.Signup}?role=landlord`}
            onClick={() => window.scrollTo(0, 0)}
            className="w-full sm:w-auto bg-transparent border border-indigo-200 text-white font-semibold py-3 px-8 rounded-md hover:bg-white/10 transition-colors text-center whitespace-nowrap"
          >
            Register as Landlord
          </Link>
        </div>

      </div>
    </section>
  );
};

export default CallToActionSection;
