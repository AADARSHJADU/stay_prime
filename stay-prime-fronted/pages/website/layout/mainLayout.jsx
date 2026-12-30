import React, { Suspense } from 'react'
import { Outlet } from 'react-router-dom'
import Header from '../../../components/website/Header'
import Footer from '../../../components/website/Footer'
import ScrollToTop from '../../../components/common/ScrollToTop'
import images from '../../../constants/images'

const PageContentLoader = () => (
  <div className="flex min-h-[70vh] w-full flex-col items-center justify-center bg-white text-slate-800">
    <div className="relative flex flex-col items-center gap-3">
      <div className="relative flex items-center justify-center">
        <div className="h-12 w-12 rounded-full border-4 border-blue-600/20 border-t-blue-600 animate-spin" />
        <img src={images.logo} alt="StayPrime" className="absolute h-6 w-6 object-contain animate-pulse" />
      </div>
      <span className="text-xs font-semibold tracking-wider text-blue-600">Loading...</span>
    </div>
  </div>
)

const MainLayout = () => {
  return (
    <div className="flex min-h-screen flex-col">
      <ScrollToTop />
      <Header />
      <main className="flex-1">
        <Suspense fallback={<PageContentLoader />}>
          <Outlet />
        </Suspense>
      </main>
      <Footer />
    </div>
  )
}

export default MainLayout

