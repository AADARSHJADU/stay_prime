import React from 'react';

const HowItWorksSteps = ({ title, subtitle, steps }) => {
  return (
    <section className="w-full py-8 px-6 lg:px-16 max-w-[1400px] mx-auto font-['Inter',sans-serif] text-center">
      <h2 className="text-xl md:text-2xl font-semibold tracking-tight text-gray-900 mb-2">{title}</h2>
      <p className="text-gray-600 mb-10 leading-relaxed text-sm md:text-base">{subtitle}</p>
      
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-5 gap-6 text-center">
        {steps.map((step, index) => {
          const Icon = step.icon;
          return (
            <div 
              key={index}
              className="flex flex-col items-center p-6 bg-white border border-gray-100 shadow-sm rounded-xl"
            >
              <div className={`w-14 h-14 rounded-full flex items-center justify-center mb-5 ${step.iconBg}`}>
                <Icon size={24} className={step.iconColor} strokeWidth={2.5} />
              </div>
              <h3 className="font-semibold text-gray-900 mb-2 text-base">{step.title}</h3>
              <p className="text-sm text-gray-600 leading-relaxed max-w-[200px]">
                {step.description}
              </p>
            </div>
          );
        })}
      </div>
    </section>
  );
};

export default HowItWorksSteps;
