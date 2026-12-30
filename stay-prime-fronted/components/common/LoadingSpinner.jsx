import React from 'react';
// import './LoadingSpinner.css';

const LoadingSpinner = ({ size = 'medium', fullPage = false }) => {
  const sizeClass = `spinner-${size}`;
  
  if (fullPage) {
    return (
      <div className="spinner-fullpage">
        <div className={`spinner ${sizeClass}`}></div>
      </div>
    );
  }
  
  return <div className={`spinner ${sizeClass}`}></div>;
};

export default LoadingSpinner;