import React from 'react';
import { Link } from 'react-router-dom';
import { Home, Users, Shield, Star } from 'lucide-react';

const StatsCallToAction = () => {
  return (
    <section className="w-full px-6 lg:px-16 max-w-[1400px] mx-auto font-['Inter',sans-serif] pb-16">
      <div className="bg-[#4F46E5] rounded-xl flex flex-col lg:flex-row items-center p-8 md:p-12 gap-8 lg:gap-12 text-white shadow-md">
        
        {/* Left Side: CTA */}
        <div className="flex-1 w-full lg:w-5/12 flex flex-col">
          <h2 className="text-xl md:text-2xl lg:text-3xl font-semibold tracking-tight mb-2">Find a Home That Fits Your Lifestyle</h2>
          <p className="text-indigo-100 mb-6 text-sm md:text-base">Join thousands of people using StayPrime today.</p>
          
          <div className="flex flex-wrap gap-4 mt-2">
            <Link to="/browse" className="bg-white text-[#4F46E5] px-6 py-2.5 rounded-md font-bold text-sm hover:bg-gray-50 transition-colors inline-block">
              Browse Properties
            </Link>
            <Link to="/browse?purpose=sale" className="border border-white/70 text-white px-6 py-2.5 rounded-md font-bold text-sm hover:bg-white/10 transition-colors inline-block">Browse Properties for Sale</Link>
          </div>
        </div>

        {/* Divider */}
        <div className="hidden lg:block w-px h-32 bg-white/30 mx-4"></div>
        <div className="block lg:hidden w-full h-px bg-white/30 my-2"></div>

        {/* Right Side: Stats */}
        <div className="flex-1 w-full lg:w-auto">
          <div className="grid grid-cols-2 md:grid-cols-4 gap-6 lg:gap-4 xl:gap-8">
            
            <div className="flex flex-col items-start">
              <Home size={28} className="mb-4 text-white" strokeWidth={1.5} />
              <h3 className="text-lg md:text-xl font-bold mb-1">25K+</h3>
              <p className="text-indigo-100 text-[10px] md:text-xs">Active Listings</p>
            </div>
            
            <div className="flex flex-col items-start">
              <Users size={28} className="mb-4 text-white" strokeWidth={1.5} />
              <h3 className="text-lg md:text-xl font-bold mb-1">15K+</h3>
              <p className="text-indigo-100 text-[10px] md:text-xs">Happy Renters</p>
            </div>
            
            <div className="flex flex-col items-start">
              <Shield size={28} className="mb-4 text-white" strokeWidth={1.5} />
              <h3 className="text-lg md:text-xl font-bold mb-1">5K+</h3>
              <p className="text-indigo-100 text-[10px] md:text-xs">Verified Landlords</p>
            </div>
            
            <div className="flex flex-col items-start">
              <Star size={28} className="mb-4 text-white" strokeWidth={1.5} />
              <h3 className="text-lg md:text-xl font-bold mb-1">4.8/5</h3>
              <p className="text-indigo-100 text-[10px] md:text-xs">Average Rating</p>
            </div>

          </div>
        </div>
        
      </div>
    </section>
  );
};

export default StatsCallToAction;
