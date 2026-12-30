import React, { useEffect, useRef, useState } from 'react';
import L from 'leaflet';
import { MapContainer, Marker, TileLayer, useMap, useMapEvents } from 'react-leaflet';

const pin = L.divIcon({ className: '', html: '<div style="background:#2563eb;border:3px solid white;border-radius:50%;width:20px;height:20px;box-shadow:0 1px 5px #555"></div>', iconSize: [20, 20], iconAnchor: [10, 10] });
const validPosition = (latitude, longitude) => latitude !== '' && longitude !== '' && latitude != null && longitude != null && Number.isFinite(Number(latitude)) && Number.isFinite(Number(longitude)) && Math.abs(Number(latitude)) <= 90 && Math.abs(Number(longitude)) <= 180;

function MapControls({ position, onPick }) {
  const map = useMap();
  useMapEvents({ click: (event) => onPick(event.latlng.lat, event.latlng.lng) });
  useEffect(() => { if (position) map.setView(position, Math.max(map.getZoom(), 12)); }, [map, position?.[0], position?.[1]]);
  return null;
}

export default function LocationPicker({ latitude, longitude, onChange, onAddress, errors = {} }) {
  const [mapStyle, setMapStyle] = useState('street');
  const [lookupStatus, setLookupStatus] = useState('');
  const mapRef = useRef(null);
  const lookupRef = useRef({ timer: null, controller: null, sequence: 0 });
  const cancelLookup = () => { clearTimeout(lookupRef.current.timer); lookupRef.current.controller?.abort(); lookupRef.current.sequence += 1; };
  useEffect(() => () => { clearTimeout(lookupRef.current.timer); lookupRef.current.controller?.abort(); }, []);
  const position = validPosition(latitude, longitude) ? [Number(latitude), Number(longitude)] : null;
  const pick = (lat, lng) => {
    const coordinates = { latitude1: lat.toFixed(8), longitude1: lng.toFixed(8) };
    cancelLookup();
    const sequence = lookupRef.current.sequence;
    onChange(coordinates);
    setLookupStatus('Finding address...');
    lookupRef.current.timer = setTimeout(async () => {
      const controller = new AbortController();
      lookupRef.current.controller = controller;
      try {
        const params = new URLSearchParams({ format: 'jsonv2', lat: coordinates.latitude1, lon: coordinates.longitude1, addressdetails: '1' });
        const response = await fetch(`https://nominatim.openstreetmap.org/reverse?${params}`, { signal: controller.signal });
        if (!response.ok) throw new Error('Address lookup failed');
        const result = await response.json();
        if (!result.address || lookupRef.current.sequence !== sequence) throw new Error('Address unavailable');
        const address = result.address;
        const street = [address.house_number, address.road || address.pedestrian || address.footway].filter(Boolean).join(' ');
        onAddress?.({ address1: street || address.neighbourhood || address.suburb || result.name || result.display_name?.split(',')[0], city: address.city || address.town || address.village || address.municipality || address.county, state: address.state || address.region, pincode: address.postcode, country: address.country }, coordinates);
        setLookupStatus('Address filled where available. Please check and complete it.');
      } catch (error) {
        if (error.name !== 'AbortError' && lookupRef.current.sequence === sequence) setLookupStatus('Address could not be found. Please enter it manually.');
      }
    }, 1100);
  };
  const control = 'w-full rounded-xl border border-gray-200 bg-white px-4 py-3 text-sm font-semibold text-gray-900 outline-none focus:border-primary';
  return <div className="space-y-3"><div><h4 className="text-sm font-bold text-gray-800">Property location on map</h4><p className="mt-1 text-xs text-gray-500">Click the map or drag the pin to find the address. You can also enter coordinates below.</p>{lookupStatus && <p role="status" className="mt-1 text-xs text-gray-600">{lookupStatus}</p>}</div>
    <div className="relative h-72 overflow-hidden rounded-xl border border-gray-200">
      <MapContainer ref={mapRef} center={position || [0, 0]} zoom={position ? 12 : 2} zoomControl={false} scrollWheelZoom className="h-full w-full" style={{ zIndex: 0 }}>
        {mapStyle === 'street' ? <TileLayer attribution="&copy; OpenStreetMap contributors" url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png" maxZoom={19} /> : <TileLayer attribution="Tiles &copy; Esri" url="https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}" maxZoom={19} maxNativeZoom={18} />}
        <MapControls position={position} onPick={pick} />{position && <Marker position={position} icon={pin} draggable eventHandlers={{ dragend: (event) => { const point = event.target.getLatLng(); pick(point.lat, point.lng); } }} />}
      </MapContainer>
      <div className="absolute left-3 top-3 z-10 flex flex-col overflow-hidden rounded-lg border border-gray-200 bg-white shadow-md"><button type="button" aria-label="Zoom in" onClick={() => mapRef.current?.zoomIn()} className="h-9 w-9 text-xl font-semibold text-gray-700 hover:bg-gray-100">+</button><button type="button" aria-label="Zoom out" onClick={() => mapRef.current?.zoomOut()} className="h-9 w-9 border-t border-gray-200 text-xl font-semibold text-gray-700 hover:bg-gray-100">−</button></div>
      <div className="absolute right-3 top-3 z-10 flex rounded-lg border border-gray-200 bg-white p-1 shadow-md" role="group" aria-label="Map style"><button type="button" aria-pressed={mapStyle === 'street'} onClick={() => setMapStyle('street')} className={`rounded-md px-3 py-1.5 text-xs font-semibold ${mapStyle === 'street' ? 'bg-blue-600 text-white' : 'text-gray-600 hover:bg-gray-100'}`}>Map</button><button type="button" aria-pressed={mapStyle === 'satellite'} onClick={() => setMapStyle('satellite')} className={`rounded-md px-3 py-1.5 text-xs font-semibold ${mapStyle === 'satellite' ? 'bg-blue-600 text-white' : 'text-gray-600 hover:bg-gray-100'}`}>Satellite</button></div>
    </div>
    <div className="grid gap-4 sm:grid-cols-2">{[['latitude1', 'Latitude', latitude], ['longitude1', 'Longitude', longitude]].map(([key, label, value]) => <label key={key} className="block text-sm font-semibold text-gray-700">{label}<input type="number" step="any" min={key === 'latitude1' ? -90 : -180} max={key === 'latitude1' ? 90 : 180} value={value ?? ''} onChange={(event) => { cancelLookup(); setLookupStatus(''); onChange({ [key]: event.target.value }); }} className={`${control} mt-2`} aria-invalid={Boolean(errors[key])} />{errors[key] && <span role="alert" className="mt-1 block text-xs text-red-600">{errors[key]}</span>}</label>)}</div>
    {(latitude || longitude) && <button type="button" onClick={() => { cancelLookup(); setLookupStatus(''); onChange({ latitude1: '', longitude1: '' }); }} className="text-xs font-semibold text-primary hover:underline">Clear location</button>}
  </div>;
}
