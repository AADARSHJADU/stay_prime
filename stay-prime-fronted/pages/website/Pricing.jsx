import React from 'react'
import { Link } from 'react-router-dom'
import HeroSection from '../../components/website/HeroSection'
import bgImage from '../../assets/images/bg-4.png'
import PricingSection from '../../components/website/PricingSection'
import Accordion from '../../components/common/Accordion'
import { useGetPublicFaqs } from '../../hooks/useFaq'
import TableSkeleton from '../../components/common/TableSkeleton'
import { Home } from 'lucide-react'

const Pricing = () => {
  const { data: apiFaqs = [], isLoading } = useGetPublicFaqs('All', 'PAYMENT');

  const defaultFaqItems = [
    {
      question: "WHAT IS STAYPRIME AND HOW DOES IT WORK?",
      answer: "StayPrime is a rental marketplace that connects tenants with verified landlords, making it easy to find properties, communicate directly, and secure your next home."
    },
    {
      question: "HOW DO I FIND RENTAL PROPERTIES ON STAYPRIME?",
      answer: "You can use our search filters to find properties by location, price, number of bedrooms, and amenities to match your needs perfectly."
    }
  ];

  const parsedFaqs = (Array.isArray(apiFaqs) ? apiFaqs : [])
    .map(item => ({
      question: item.question || item.title || '',
      answer: item.answer || item.content || item.description || '',
      category: item.category || item.type,
    }))
    .filter(item => item.question && item.answer);

  const formattedFaqs = parsedFaqs.length > 0 ? parsedFaqs : defaultFaqItems;

  return (
    <>
      <HeroSection 
        title={
          <>
            Simple, Transparent<br />
            Pricing For Everyone
          </>
        }
        subtitle="Whether you're finding your next home or listing your property we offer flexible plans that grow with your needs."
        bgImage={bgImage}
        hideSearchBar={true}
        overlayClassName="hidden"
        titleClassName="font-['Inter',sans-serif] text-3xl sm:text-4xl md:text-5xl lg:text-[52px] font-semibold tracking-tight text-gray-900 leading-tight mb-4 sm:mb-6"
        subtitleClassName="font-['Inter',sans-serif] text-sm sm:text-base md:text-lg text-gray-600 leading-relaxed max-w-xl"
      />

      <div className="bg-[#fcfcfc]">
        <PricingSection />
      </div>

      {/* FAQ Section */}
      <section className="w-full px-4 sm:px-6 lg:px-16 py-10 sm:py-16 font-['Inter',sans-serif] bg-white border-t border-gray-100">
        <div className="mx-auto max-w-6xl">
          <div className="mb-6 sm:mb-10 text-center lg:text-left">
              <h2 className="text-xl sm:text-2xl md:text-4xl font-semibold tracking-tight text-gray-900 mb-1.5 sm:mb-2">FAQs</h2>
              <h3 className="text-lg sm:text-xl md:text-3xl font-semibold tracking-tight text-[#2563EB]">
                  Have questions? <span className="text-gray-900 block sm:inline mt-1 sm:mt-0">We got answers.</span>
              </h3>
          </div>
          <div className="w-full">
              {isLoading ? (
                <div className="py-4">
                  <div className="overflow-x-auto">
                    <table className="w-full">
                      <tbody>
                        <TableSkeleton columns={2} rows={4} />
                      </tbody>
                    </table>
                  </div>
                </div>
              ) : formattedFaqs.length > 0 ? (
                <Accordion items={formattedFaqs} questionClassName="font-medium text-gray-900 text-sm sm:text-base leading-relaxed pr-2" />
              ) : (
                <div className="py-8 text-center text-gray-500 font-medium text-xs sm:text-sm">No FAQs available</div>
              )}
          </div>
        </div>
      </section>

      {/* CTA Section */}
      <section className="w-full px-4 sm:px-6 lg:px-16 pb-12 sm:pb-20 font-['Inter',sans-serif] bg-white">
        <div className="mx-auto max-w-6xl">
          <div className="relative bg-[#4F46E5] rounded-2xl sm:rounded-xl overflow-hidden flex flex-col sm:flex-row items-center justify-between p-6 sm:p-8 lg:p-10 gap-6 sm:gap-4">
            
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
            <div className="flex flex-col sm:flex-row items-center sm:items-center text-center sm:text-left gap-4 sm:gap-6 z-10 w-full sm:w-auto">
              <div className="w-12 h-12 sm:w-16 sm:h-16 rounded-full bg-white flex items-center justify-center shrink-0 shadow-sm">
                <Home className="w-6 h-6 sm:w-8 sm:h-8 text-[#4F46E5]" strokeWidth={2.5} />
              </div>
              <div className="text-white">
                <h3 className="text-xl sm:text-2xl font-semibold tracking-tight mb-1">Ready to Get Started?</h3>
                <p className="text-white/90 text-xs sm:text-sm md:text-base leading-relaxed">Join thousands of happy renters finding their perfect place</p>
              </div>
            </div>

            {/* Right Content */}
            <div className="z-10 mt-2 sm:mt-0 w-full sm:w-auto flex justify-center sm:justify-end">
              <Link 
                to="/browse" 
                onClick={() => window.scrollTo(0, 0)}
                className="w-full sm:w-auto bg-white text-[#4F46E5] font-bold px-6 sm:px-8 py-3 sm:py-3.5 rounded-xl sm:rounded-md hover:bg-gray-50 transition-all shadow-sm whitespace-nowrap text-xs sm:text-sm tracking-wide text-center"
              >
                Browse Properties
              </Link>
            </div>

          </div>
        </div>
      </section>

    </>
  )
}

export default Pricing
