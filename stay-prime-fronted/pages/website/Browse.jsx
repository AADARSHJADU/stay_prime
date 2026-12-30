import React from 'react'
import HeroSection from '../../components/website/HeroSection'
import bgImage from '../../assets/images/bg-b.png'
import ExploreByAmenitiesSection from '../../components/website/ExploreByAmenitiesSection'
import FeaturedPropertiesSection from '../../components/website/FeaturedPropertiesSection'
import TrendingPropertiesSection from '../../components/website/TrendingPropertiesSection'
import RecommendedSection from '../../components/website/RecommendedSection'
import BrowseByCategory from '../../components/website/BrowseByCategory'
import BrowseByBudget from '../../components/website/BrowseByBudget'
import BrowseByPropertyType from '../../components/website/BrowseByPropertyType'
import RecentlyAdded from '../../components/website/RecentlyAdded'
import WhyChooseStayPrime from '../../components/website/WhyChooseStayPrime'
import CallToAction from '../../components/website/CallToAction'
import './Browse.css'

const Browse = () => {
    return (
        <div className="browse-page">
            <HeroSection
                title={
                    <>
                        Discover Your<br />
                        Perfect <span className="text-blue-600">Home</span>
                    </>
                }
                subtitle="Explore verified rental properties and find your perfect home with confidence."
                bgImage={bgImage}
                overlayClassName="hidden"
                titleClassName="text-4xl md:text-5xl lg:text-[52px] font-semibold tracking-tight text-gray-900 leading-tight mb-6"
                subtitleClassName="text-base md:text-lg text-gray-600 leading-relaxed max-w-md"
            />
            <BrowseByCategory />
          
            <FeaturedPropertiesSection purpose="rent" />
            <ExploreByAmenitiesSection />
            <TrendingPropertiesSection />
            
            <BrowseByPropertyType />
            <RecentlyAdded />
            <BrowseByBudget />
            <RecommendedSection purpose="rent" />
            <WhyChooseStayPrime />
            <CallToAction />
        </div>
    )
}

export default Browse
