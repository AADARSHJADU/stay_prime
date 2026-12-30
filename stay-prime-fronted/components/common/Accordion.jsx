import React, { useState } from 'react';
import { ChevronDown, ChevronUp } from 'lucide-react';

const Accordion = ({ items, questionClassName = 'font-semibold text-gray-900 text-sm sm:text-base leading-snug tracking-wide uppercase pr-2' }) => {
  const [activeIndex, setActiveIndex] = useState(0);

  const toggleAccordion = (index) => {
    setActiveIndex(activeIndex === index ? null : index);
  };

  return (
    <div className="w-full divide-y divide-gray-200 border-t border-b border-gray-200">
      {items.map((item, index) => (
        <div key={index} className="transition-colors duration-150">
          <button
            className="w-full py-4 sm:py-5 flex justify-between items-center text-left focus:outline-none group gap-4"
            onClick={() => toggleAccordion(index)}
          >
            <span className={questionClassName}>
              {item.question}
            </span>
            <div className={`p-1.5 rounded-full transition-colors shrink-0 ${activeIndex === index ? 'bg-blue-50 text-[#2563EB]' : 'bg-gray-100 text-gray-500 group-hover:bg-gray-200'}`}>
              {activeIndex === index ? (
                <ChevronUp className="w-4 h-4 sm:w-5 sm:h-5" />
              ) : (
                <ChevronDown className="w-4 h-4 sm:w-5 sm:h-5" />
              )}
            </div>
          </button>
          <div
            className={`overflow-hidden transition-all duration-300 ease-in-out ${
              activeIndex === index ? 'max-h-[600px] pb-5 opacity-100' : 'max-h-0 opacity-0'
            }`}
          >
            <p className="text-gray-600 text-sm sm:text-base leading-relaxed pr-2 sm:pr-8">{item.answer}</p>
          </div>
        </div>
      ))}
    </div>
  );
};

export default Accordion;
