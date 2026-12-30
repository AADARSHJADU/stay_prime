import React from 'react';
import { ShieldCheck, Lock, MessageSquare, Calendar } from 'lucide-react';

const reasons = [
  {
    title: "Verified Landlord",
    description: "All landlords are verified for your safety",
    icon: ShieldCheck,
    iconColor: "text-blue-600",
    bgColor: "bg-blue-50/70",
  },
  {
    title: "Secure Payments",
    description: "Your payments are secure with 256-bit encryption",
    icon: Lock,
    iconColor: "text-green-600",
    bgColor: "bg-green-50/70",
  },
  {
    title: "Instant Messaging",
    description: "Chat directly with landlords anytime, anywhere",
    icon: MessageSquare,
    iconColor: "text-purple-600",
    bgColor: "bg-purple-50/70",
  },
  {
    title: "Flexible Rentals",
    description: "Find short-term or long term rentals that fit your needs",
    icon: Calendar,
    iconColor: "text-yellow-600",
    bgColor: "bg-yellow-50/70",
  },
];

const WhyChooseStayPrime = () => {
  return (
    <section className="w-full py-10 px-6 lg:px-16  mx-auto font-sans">
      <h2 className="text-2xl font-bold text-gray-900 mb-6">Why choose StayPrime?</h2>
      
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
        {reasons.map((reason, index) => {
          const Icon = reason.icon;
          return (
            <div key={index} className="flex flex-row items-center lg:items-start lg:flex-row gap-4">
              <div className={`flex-shrink-0 w-14 h-14 rounded-xl flex items-center justify-center ${reason.bgColor}`}>
                <Icon size={24} className={reason.iconColor} strokeWidth={2.5} />
              </div>
              <div className="flex flex-col justify-center">
                <h3 className="font-bold text-sm text-gray-900 mb-1">{reason.title}</h3>
                <p className="text-xs text-gray-600 leading-relaxed max-w-[200px]">{reason.description}</p>
              </div>
            </div>
          );
        })}
      </div>
    </section>
  );
};

export default WhyChooseStayPrime;
