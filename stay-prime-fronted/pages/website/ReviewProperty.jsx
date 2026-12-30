import React, { useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { 
  ChevronRight, MapPin, Star, Camera, X
} from 'lucide-react';
import { ROUTES } from '../../routes/routeConstants';

const ReviewProperty = () => {
  const navigate = useNavigate();
  const [rating, setRating] = useState(4);
  const [reviewText, setReviewText] = useState('');

  // Dummy photos mimicking the uploaded state
  const uploadedPhotos = [
    'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=150&q=80',
    'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=150&q=80',
    'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=150&q=80',
    'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=150&q=80',
  ];

  return (
    <div className="w-full min-h-screen bg-gray-50/50 font-sans pb-24">
      
      {/* Top Navigation Breadcrumbs */}
      <div className="max-w-[1200px] mx-auto px-6 lg:px-8 pt-8 mb-6">
        <div className="flex items-center text-sm font-semibold">
          <Link to={ROUTES.Entry} className="text-gray-800 hover:text-[#2563EB] transition-colors">Home</Link>
          <ChevronRight size={16} className="text-gray-500 mx-1" strokeWidth={2.5} />
          <span className="text-gray-800 cursor-default">Bookings</span>
          <ChevronRight size={16} className="text-gray-500 mx-1" strokeWidth={2.5} />
          <span className="text-[#2563EB] cursor-default">Review Property</span>
        </div>
      </div>

      {/* Main Content */}
      <div className="max-w-[1200px] mx-auto px-6 lg:px-8">
        
        {/* Header */}
        <div className="mb-8">
          <h1 className="text-2xl font-extrabold text-gray-900 mb-2">
            Rate Your Experience
          </h1>
          <p className="text-[13px] text-gray-500 font-semibold">
            Share your experience to help future renters find their perfect home
          </p>
        </div>

        <div className="grid grid-cols-1 lg:grid-cols-12 gap-8 items-start">
          
          {/* Left Column (4 Cols) */}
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
                  <span className="text-[#15803d]">Very Good</span>
                  <span className="text-gray-400">|</span>
                  <span className="text-gray-900">8.8</span>
                  <div className="flex items-center text-[#F59E0B] fill-[#F59E0B]">
                    <Star size={12} className="fill-[#F59E0B]" />
                    <Star size={12} className="fill-[#F59E0B]" />
                    <Star size={12} className="fill-[#F59E0B]" />
                    <Star size={12} className="fill-[#F59E0B]" />
                    <Star size={12} className="text-gray-300 fill-gray-300" />
                  </div>
                  <span className="text-gray-400">|</span>
                  <span className="text-gray-500 font-medium">2050 reviews</span>
                </div>
              </div>
            </div>

            {/* About Landlord Card */}
            <div className="bg-white rounded-xl border border-gray-200 shadow-sm p-6">
              <h3 className="font-extrabold text-gray-900 text-[18px] mb-5">
                About the Landlord
              </h3>
              
              <div className="flex items-center gap-4 mb-6">
                <div className="w-16 h-16 rounded-full overflow-hidden flex-shrink-0 bg-gray-100 border-2 border-green-100">
                  <img 
                    src="https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150&q=80" 
                    alt="Landlord" 
                    className="w-full h-full object-cover"
                  />
                </div>
                <div>
                  <h4 className="font-extrabold text-gray-900 text-[16px] mb-0.5">
                    Michael Anderson
                  </h4>
                  <div className="text-[12px] text-[#2563EB] font-bold mb-1.5 flex items-center gap-1">
                    Verified landlord
                  </div>
                  <div className="flex items-center gap-1.5 text-[12px] font-semibold text-gray-600">
                    <Star size={14} className="text-[#F59E0B] fill-[#F59E0B]" />
                    <span className="text-gray-900 font-extrabold">4.8</span>
                    <span>(12 reviews)</span>
                  </div>
                </div>
              </div>

              <div className="space-y-4">
                <div className="flex justify-between items-center text-[13px]">
                  <span className="text-gray-600 font-bold">Response Rate :</span>
                  <span className="text-gray-900 font-extrabold">98%</span>
                </div>
                <div className="flex justify-between items-center text-[13px]">
                  <span className="text-gray-600 font-bold">Avg. Response Time :</span>
                  <span className="text-gray-900 font-extrabold">1 hour</span>
                </div>
                <div className="flex justify-between items-center text-[13px]">
                  <span className="text-gray-600 font-bold">Member Since :</span>
                  <span className="text-gray-900 font-extrabold">Jan 2020</span>
                </div>
              </div>
            </div>

          </div>

          {/* Right Column (8 Cols) */}
          <div className="lg:col-span-8 flex flex-col gap-8">
            
            {/* How was your stay */}
            <div className="bg-white rounded-xl border border-gray-200 shadow-sm p-8 text-center flex flex-col items-center">
              <h2 className="text-[18px] font-extrabold text-gray-900 mb-2 w-full text-left">
                How was your stay?
              </h2>
              <p className="text-[14px] text-gray-600 font-semibold mb-8 w-full text-left">
                Tap a star to rate
              </p>
              
              <div className="flex items-center justify-center gap-4 mb-4">
                {[1, 2, 3, 4, 5].map((star) => (
                  <button 
                    key={star}
                    onClick={() => setRating(star)}
                    className={`focus:outline-none transition-transform hover:scale-110 active:scale-95`}
                  >
                    <Star 
                      size={48} 
                      className={`${
                        star <= rating 
                          ? 'text-[#F59E0B] fill-[#F59E0B]' 
                          : 'text-gray-300 fill-gray-300'
                      }`} 
                    />
                  </button>
                ))}
              </div>
              <p className="text-[#2563EB] font-extrabold text-[16px]">
                {rating === 5 ? 'Excellent' : rating === 4 ? 'Great' : rating === 3 ? 'Good' : rating === 2 ? 'Fair' : 'Poor'}
              </p>
            </div>

            {/* Write a short review */}
            <div className="space-y-3">
              <h2 className="text-[16px] font-extrabold text-gray-900 flex items-baseline gap-2">
                Write a short review <span className="text-gray-400 font-semibold text-[14px]">(Optional)</span>
              </h2>
              <div className="relative">
                <textarea 
                  value={reviewText}
                  onChange={(e) => setReviewText(e.target.value)}
                  placeholder="Share your experience..."
                  className="w-full h-36 p-4 rounded-xl border border-gray-200 focus:border-[#2563EB] text-[15px] font-medium outline-none transition-all placeholder:text-gray-400 resize-none shadow-sm"
                  maxLength={250}
                ></textarea>
                <div className="absolute bottom-4 right-4 text-[13px] text-gray-400 font-semibold">
                  {reviewText.length}/250
                </div>
              </div>
            </div>

            {/* Add a photo */}
            <div className="space-y-3">
              <h2 className="text-[16px] font-extrabold text-gray-900 flex items-baseline gap-2">
                Add a photo <span className="text-gray-400 font-semibold text-[14px]">(Optional)</span>
              </h2>
              
              <div className="flex flex-wrap items-center gap-4">
                
                {/* Upload Button */}
                <button className="w-28 h-28 border-2 border-dashed border-gray-300 rounded-lg flex flex-col items-center justify-center gap-2 bg-gray-50 hover:bg-gray-100 transition-colors text-gray-600">
                  <Camera size={24} strokeWidth={2.5} />
                  <span className="text-[12px] font-extrabold">Add Photo</span>
                </button>

                {/* Uploaded Photos Preview */}
                {uploadedPhotos.map((photo, i) => (
                  <div key={i} className="w-28 h-28 relative rounded-lg overflow-hidden border border-gray-200">
                    <img src={photo} alt={`Upload ${i}`} className="w-full h-full object-cover" />
                    <button className="absolute top-1.5 right-1.5 w-5 h-5 bg-white rounded-full flex items-center justify-center text-gray-600 shadow-sm hover:bg-gray-100">
                      <X size={12} strokeWidth={3} />
                    </button>
                  </div>
                ))}
                
              </div>
              <p className="text-[13px] text-gray-500 font-semibold pt-1">
                Upload up to 3 photos
              </p>
            </div>

            {/* Submit Button */}
            <div className="pt-4 flex justify-center lg:justify-start w-full">
              <button 
                onClick={() => navigate(ROUTES.MyBookings)}
                className="bg-[#2563EB] text-white font-extrabold text-[15px] px-8 py-3.5 rounded-lg shadow-sm hover:bg-blue-700 active:scale-[0.98] transition-all w-full md:w-auto min-w-[240px] text-center"
              >
                Submit Review
              </button>
            </div>

          </div>

        </div>

      </div>
    </div>
  );
};

export default ReviewProperty;
