import React from 'react';
// import './InfiniteScrollLoader.css';

const InfiniteScrollLoader = ({ hasMore, loading }) => {
  if (!hasMore) {
    return (
      <div className="infinite-scroll-end">
        <span className="end-message">🎉 You've reached the end!</span>
      </div>
    );
  }

  if (loading) {
    return (
      <div className="infinite-scroll-loader">
        <div className="loader-spinner"></div>
        <span>Loading more blogs...</span>
      </div>
    );
  }

  return null;
};

export default InfiniteScrollLoader;