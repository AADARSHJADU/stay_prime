import React from 'react';
import { useParams, Link, useNavigate } from 'react-router-dom';
import { 
  MapPin, Star, Check, Phone, ArrowRight, ChevronRight
} from 'lucide-react';
import { ROUTES } from '../../routes/routeConstants';

const BookingSuccess = () => {
  const { id } = useParams();
  const navigate = useNavigate();

  return (
    <div className="w-full min-h-screen bg-gray-50/50 font-sans pb-24">
      
      {/* Top Navigation Breadcrumbs */}
      <div className="max-w-[1200px] mx-auto px-6 lg:px-8 pt-8 mb-6">
        <div className="flex items-center text-sm font-semibold">
          <Link to={ROUTES.Entry} className="text-gray-800 hover:text-primary transition-colors">Home</Link>
          <ChevronRight size={16} className="text-gray-500 mx-1" strokeWidth={2.5} />
          <span className="text-primary cursor-default">Modern Apartment in Downtown</span>
        </div>
      </div>

      {/* Main Content */}
      <div className="max-w-[1200px] mx-auto px-6 lg:px-8 grid grid-cols-1 lg:grid-cols-12 gap-12 items-start">
        
        {/* Left Column: Summary & Property (4 Cols) */}
        <div className="lg:col-span-4 space-y-6">
          
          {/* Property Card */}
          <div className="bg-white rounded-xl border border-gray-200 shadow-sm overflow-hidden">
            <img 
              src="https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=800&q=80" 
              alt="Property"
              className="w-full h-48 object-cover"
            />
            <div className="p-5 space-y-3">
              <h3 className="font-extrabold text-gray-900 text-[17px] leading-tight">
                Modern 2BR Apartment in Downtown
              </h3>
              <div className="flex items-center gap-1.5 text-[13px] text-gray-600 font-medium">
                <MapPin size={14} className="text-gray-900 flex-shrink-0" />
                <span>75 Howard St, San Francisco</span>
              </div>
              <div className="flex items-center gap-1.5 text-[13px] font-semibold text-gray-700 pt-1">
                <span className="text-gray-900">Very Good</span>
                <span className="text-gray-400">|</span>
                <span className="text-gray-900">8.8</span>
                <div className="flex items-center text-warning fill-warning">
                  <Star size={12} className="fill-warning" />
                  <Star size={12} className="fill-warning" />
                  <Star size={12} className="fill-warning" />
                  <Star size={12} className="fill-warning" />
                  <Star size={12} className="text-gray-300 fill-gray-300" />
                </div>
                <span className="text-gray-400">|</span>
                <span className="text-gray-500 font-medium">2050 reviews</span>
              </div>
            </div>
          </div>

          {/* Booking Details Summary */}
          <div className="bg-white rounded-xl border border-gray-200 shadow-sm p-6">
            <h3 className="font-extrabold text-[#3B4D61] text-lg mb-5">Your booking details</h3>
            
            <div className="grid grid-cols-2 gap-4 mb-6">
              <div className="border-r border-gray-100 pr-4">
                <p className="text-gray-500 text-[13px] font-semibold mb-1">Check-in</p>
                <p className="font-extrabold text-gray-900 text-[14px]">24 Apr, 2026</p>
                <p className="text-gray-600 text-[13px] font-bold">3:00 PM</p>
              </div>
              <div className="pl-2">
                <p className="text-gray-500 text-[13px] font-semibold mb-1">Check-out</p>
                <p className="font-extrabold text-gray-900 text-[14px]">24 July, 2026</p>
                <p className="text-gray-600 text-[13px] font-bold">12:00</p>
              </div>
            </div>

            <div className="space-y-4">
              <div className="flex justify-between items-center text-[13px]">
                <span className="text-[#3B4D61] font-semibold">Total Time Stay</span>
                <span className="text-gray-600 font-medium">3 Months</span>
              </div>
              <div className="border-t border-gray-100"></div>
              <div className="flex justify-between items-center text-[13px]">
                <span className="text-[#3B4D61] font-semibold">Lease Type</span>
                <span className="text-gray-600 font-medium">Monthly</span>
              </div>
              <div className="border-t border-gray-100"></div>
              <div className="flex justify-between items-center text-[13px]">
                <span className="text-[#3B4D61] font-semibold">Monthly Rent</span>
                <span className="text-gray-900 font-extrabold">$120</span>
              </div>
              <div className="border-t border-gray-100"></div>
              <div className="flex justify-between items-center text-[13px]">
                <span className="text-[#3B4D61] font-semibold">Security Deposit</span>
                <span className="text-gray-900 font-extrabold">$120</span>
              </div>
              <div className="border-t border-gray-100"></div>
              <div className="flex justify-between items-center text-[13px]">
                <span className="text-[#3B4D61] font-semibold">One-Time Service Fee</span>
                <span className="text-gray-900 font-extrabold">$120</span>
              </div>
              <div className="border-t border-gray-100"></div>
            </div>

            <div className="flex justify-between items-center mt-6 pt-6 border-t border-gray-200">
              <span className="text-[#3B4D61] font-extrabold text-[14px]">Total Due Today</span>
              <span className="text-gray-900 font-extrabold text-xl">$360</span>
            </div>
          </div>

        </div>

        {/* Right Column: Success Message & Contact (8 Cols) */}
        <div className="lg:col-span-8 flex flex-col justify-center h-full pt-10">
          
          {/* Success Status */}
          <div className="flex flex-col items-center justify-center mb-16">
            <div className="w-20 h-20 bg-[#3B82F6] rounded-full flex items-center justify-center shadow-lg mb-6 shadow-blue-500/20">
              <Check size={40} className="text-white" strokeWidth={3} />
            </div>
            
            <h1 className="text-[28px] font-extrabold text-gray-900 mb-2">
              Your Booking is Confirm
            </h1>
            <p className="text-lg text-gray-500 font-medium mb-10">
              Please check your mail
            </p>

            <div className="flex flex-col w-full max-w-sm gap-4">
              <button 
                onClick={() => navigate(ROUTES.Entry)}
                className="w-full bg-[#2563EB] text-white font-extrabold text-[15px] py-3.5 rounded-lg shadow-md hover:bg-blue-700 active:scale-[0.98] transition-all text-center"
              >
                Reserve More
              </button>
              <button 
                onClick={() => navigate(`/review-property/${id || 1}`)}
                className="w-full bg-white border-2 border-[#2563EB] text-[#2563EB] font-extrabold text-[15px] py-3.5 rounded-lg shadow-sm hover:bg-blue-50 active:scale-[0.98] transition-all text-center"
              >
                Review Property
              </button>
            </div>
          </div>

          {/* Contact Landlord Card */}
          <div className="bg-white rounded-xl border border-gray-200 shadow-sm p-6 flex flex-col sm:flex-row sm:items-center justify-between gap-6 max-w-3xl mx-auto w-full">
            <div>
              <h3 className="font-extrabold text-gray-900 text-[18px] mb-1">
                Contact Landlord
              </h3>
              <p className="text-[13px] text-gray-500 font-medium">
                Interested in this property? Send a Message to the landlord.
              </p>
            </div>
            
            <div className="flex flex-col items-end gap-3 flex-shrink-0">
              <a href="tel:4155550189" className="flex items-center gap-2 text-[#2563EB] font-bold text-[14px] hover:underline">
                <Phone size={14} fill="currentColor" />
                <span>(415) 555-0189</span>
              </a>
              <button className="bg-[#2563EB] text-white font-extrabold text-[13px] px-6 py-2.5 rounded hover:bg-blue-700 transition-colors w-full sm:w-auto text-center">
                Send Message
              </button>
            </div>
          </div>

        </div>

      </div>

    </div>
  );
};

export default BookingSuccess;
