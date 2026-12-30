import { useState, useEffect, useCallback, useRef } from 'react';

const useInfiniteScroll = (loadMore, hasMore, loading) => {
  const [element, setElement] = useState(null);
  const observer = useRef();

  const handleObserver = useCallback((entries) => {
    const [target] = entries;
    if (target.isIntersecting && hasMore && !loading) {
      loadMore();
    }
  }, [loadMore, hasMore, loading]);

  useEffect(() => {
    if (!element) return;

    observer.current = new IntersectionObserver(handleObserver, {
      root: null,
      rootMargin: '0px',
      threshold: 0.1,
    });

    observer.current.observe(element);

    return () => {
      if (observer.current) {
        observer.current.disconnect();
      }
    };
  }, [element, handleObserver]);

  return { setElement };
};

export default useInfiniteScroll;