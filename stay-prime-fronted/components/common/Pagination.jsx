import React from 'react';
import { ChevronLeft, ChevronRight, MoreHorizontal } from 'lucide-react';

const Pagination = ({ currentPage, totalPages, onPageChange, disabled }) => {
  if (totalPages <= 1) return null;

  const getPageNumbers = () => {
    const delta = 1; // Number of pages to show around current page
    const range = [];
    const rangeWithDots = [];
    let l;

    for (let i = 1; i <= totalPages; i++) {
      if (i === 1 || i === totalPages || (i >= currentPage - delta && i <= currentPage + delta)) {
        range.push(i);
      }
    }

    range.forEach((i) => {
      if (l) {
        if (i - l === 2) {
          rangeWithDots.push(l + 1);
        } else if (i - l !== 1) {
          rangeWithDots.push('...');
        }
      }
      rangeWithDots.push(i);
      l = i;
    });

    return rangeWithDots;
  };

  return (
    <div className={`flex flex-wrap items-center justify-center gap-1 sm:gap-2 mt-8 py-4 ${disabled ? 'opacity-60 pointer-events-none' : ''}`}>
      <button
        onClick={() => onPageChange(currentPage - 1)}
        disabled={currentPage === 1 || disabled}
        className="flex items-center justify-center w-8 h-8 sm:w-10 sm:h-10 rounded-xl border border-gray-200 bg-white text-gray-600 transition-all hover:border-blue-500 hover:text-blue-600 disabled:opacity-50 disabled:cursor-not-allowed shadow-sm"
        aria-label="Previous page"
      >
        <ChevronLeft size={20} />
      </button>

      <div className="flex flex-wrap items-center justify-center gap-1 sm:gap-1.5">
        {getPageNumbers().map((page, index) => (
          page === '...' ? (
            <span 
              key={`dots-${index}`} 
              className="w-8 h-8 sm:w-10 sm:h-10 flex items-center justify-center text-gray-400"
            >
              <MoreHorizontal size={16} />
            </span>
          ) : (
            <button
              key={page}
              onClick={() => onPageChange(page)}
              disabled={disabled}
              className={`w-8 h-8 sm:w-10 sm:h-10 rounded-xl flex items-center justify-center text-sm font-medium transition-all shadow-sm ${
                page === currentPage
                  ? 'bg-blue-600 text-white shadow-blue-200 border-blue-600'
                  : 'bg-white text-gray-600 border border-gray-200 hover:border-blue-500 hover:text-blue-600'
              }`}
            >
              {page}
            </button>
          )
        ))}
      </div>

      <button
        onClick={() => onPageChange(currentPage + 1)}
        disabled={currentPage === totalPages || disabled}
        className="flex items-center justify-center w-8 h-8 sm:w-10 sm:h-10 rounded-xl border border-gray-200 bg-white text-gray-600 transition-all hover:border-blue-500 hover:text-blue-600 disabled:opacity-50 disabled:cursor-not-allowed shadow-sm"
        aria-label="Next page"
      >
        <ChevronRight size={20} />
      </button>
    </div>
  );
};


export default Pagination;
