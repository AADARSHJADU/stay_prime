import React from 'react';

const cities = [
  { id: 1, name: 'Los Angeles', count: '4,500+', image: 'https://images.unsplash.com/photo-1501594907352-04cda38ebc29?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80' },
  { id: 2, name: 'San Diego', count: '2,800+', image: 'https://images.unsplash.com/photo-1514316454349-750a7fd3da3a?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80' },
  { id: 3, name: 'San Francisco', count: '2,300+', image: 'https://images.unsplash.com/photo-1501594907352-04cda38ebc29?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80' },
  { id: 4, name: 'San Jose', count: '1,900+', image: 'https://images.unsplash.com/photo-1501594907352-04cda38ebc29?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80' },
  { id: 5, name: 'Sacramento', count: '1,500+', image: 'https://images.unsplash.com/photo-1501594907352-04cda38ebc29?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80' },
];

const ExploreByCitiesSection = () => {
  return (
    <section className="w-full px-4 md:px-8 lg:px-16 py-10 font-sans bg-white overflow-hidden">
      <div className="mx-auto max-w-7xl">
        
        {/* Header Section */}
        <div className="mb-6 md:mb-10">
          <h2 className="text-2xl md:text-3xl font-extrabold text-gray-900 mb-1 md:mb-2">Explore by Cities</h2>
          <p className="text-sm md:text-base text-gray-600 font-medium">Explore properties in popular cities</p>
        </div>

        {/* Horizontal Scrolling Grid */}
        <div 
          className="featured-properties-scroll flex overflow-x-auto gap-4 pb-8 pt-2 snap-x snap-mandatory scroll-smooth overscroll-x-contain" 
          style={{ scrollbarWidth: 'none', msOverflowStyle: 'none', WebkitOverflowScrolling: 'touch' }}
        >
          <style dangerouslySetInnerHTML={{__html: `
            .featured-properties-scroll::-webkit-scrollbar { display: none; }
          `}} />
          
          {cities.map((city) => (
            <div 
              key={city.id} 
              className="relative snap-center md:snap-start shrink-0 w-full sm:w-[calc(50%-8px)] md:w-[calc(33.333%-10.66px)] lg:w-[calc(25%-12px)] xl:w-[calc(20%-12.8px)] h-[200px] rounded-[10px] overflow-hidden group cursor-pointer"
            >
              <img 
                src={city.image} 
                alt={city.name} 
                className="w-full h-full object-cover transition-transform duration-500 group-hover:scale-110"
              />
              <div className="absolute inset-0 bg-gradient-to-t from-black/80 via-black/30 to-transparent"></div>
              
              <div className="absolute bottom-0 left-0 p-4 sm:p-3 w-full text-white">
                <h3 className="font-bold text-[14px] sm:text-[12px] leading-tight mb-0.5 truncate">{city.name}</h3>
                <p className="text-[11px] sm:text-[9px] font-medium opacity-90">{city.count} Properties</p>
              </div>
            </div>
          ))}
        </div>

      </div>
    </section>
  );
};

export default ExploreByCitiesSection;
