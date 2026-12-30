import React, { useState } from 'react';
import HeroSection from '../../components/website/HeroSection';
import HowItWorksSection from '../../components/website/HowItWorksSection';
import ExplorePropertiesSection from '../../components/website/ExplorePropertiesSection';
import FeaturedPropertiesSection from '../../components/website/FeaturedPropertiesSection';
import TrendingPropertiesSection from '../../components/website/TrendingPropertiesSection';
import RecommendedSection from '../../components/website/RecommendedSection';
import FaqSection from '../../components/website/FaqSection';
import TestimonialSection from '../../components/website/TestimonialSection';
import CallToActionSection from '../../components/website/CallToActionSection';
import ContactUsSection from '../../components/website/ContactUsSection';
import './Home.css';

const Home = () => {
  const [location, setLocation] = useState({ city: '', state: '' });
  return (
    <div className="home-page">
      <HeroSection onLocationChange={(city) => setLocation({ city, state: '' })} />
      <ExplorePropertiesSection detectedCity={location.city} />
      <FeaturedPropertiesSection detectedCity={location.city} />
      <TrendingPropertiesSection detectedCity={location.city} />
      <RecommendedSection detectedCity={location.city} detectedState={location.state} />
      <HowItWorksSection />
      <TestimonialSection />
      <CallToActionSection />
      <FaqSection />
      <ContactUsSection />
    </div>
  )
}

export default Home;
