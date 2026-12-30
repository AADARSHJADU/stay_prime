import React from 'react';
import { Link } from 'react-router-dom';
import { ChevronRight } from 'lucide-react';

export default function PropertyBreadcrumb({ title, isSale = false }) {
  return (
    <nav aria-label="Breadcrumb" className="mx-auto max-w-[1400px] px-4 pt-4 sm:px-6 sm:pt-6 lg:px-16">
      <ol className="flex items-center gap-1.5 overflow-x-auto whitespace-nowrap text-xs font-semibold text-gray-900 sm:gap-2">
        <li><Link to="/" className="hover:text-primary">Home</Link></li>
        <li aria-hidden="true"><ChevronRight size={14} className="text-gray-400" /></li>
        <li><Link to={isSale ? '/browse?purpose=sale' : '/browse'} className="hover:text-primary">{isSale ? 'Properties for sale' : 'Properties for rent'}</Link></li>
        <li aria-hidden="true"><ChevronRight size={14} className="text-gray-400" /></li>
        <li aria-current="page" className="max-w-[200px] truncate text-primary sm:max-w-md">{title || 'Property details'}</li>
      </ol>
    </nav>
  );
}
