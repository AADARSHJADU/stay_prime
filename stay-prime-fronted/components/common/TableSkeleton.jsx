import React from 'react';

const TableSkeleton = ({ columns = 4, rows = 3 }) => {
  // Generate random or specific widths to make the shimmer look like real text
  const getColumnStyle = (index) => {
    const styles = [
      "w-16", // e.g., Version
      "w-32", // e.g., Date
      "w-20 rounded-full", // e.g., Status pill
      "w-12 ml-auto" // e.g., Action buttons
    ];
    return styles[index % styles.length] || "w-full";
  };

  return (
    <>
      {Array.from({ length: rows }).map((_, rowIndex) => (
        <tr key={rowIndex} className="border-b border-slate-100 last:border-0">
          {Array.from({ length: columns }).map((_, colIndex) => (
            <td key={colIndex} className="px-6 py-4">
              <div className="flex w-full items-center">
                <div className={`h-4 bg-gray-300 rounded animate-pulse ${getColumnStyle(colIndex)}`}></div>
              </div>
            </td>
          ))}
        </tr>
      ))}
    </>
  );
};

export default TableSkeleton;
