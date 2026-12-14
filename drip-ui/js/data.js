// Dummy content for the three screens. All copy and prices are placeholders.
import * as art from './art.js';

export const brands = [
  {
    id: 'rare-rabbit',
    name: 'Rare Rabbit',
    mark: 'a',
    products: [
      { art: art.tee({ color: '#a8616a' }), bg: '#f0ede8', tag: 'Oversized fit', name: 'Men Oversized Graphic Printed T-shirt', price: '₹1,828', mrp: '₹2,999', off: '39% OFF' },
      { art: art.shirt({ color: '#b08a3e', pattern: 'diamond' }), bg: '#e0e0e0', tag: 'Good for weekends', name: 'Men Regular Fit Geometric Print Shirt', price: '₹1,849', mrp: '₹3,699', off: '50% OFF' },
      { art: art.shirt({ color: '#1f4a36', long: true }), bg: '#ebe8dc', tag: 'Date night ready', name: 'Holand Regular Fit Shirt', price: '₹1,899', mrp: '₹3,799', off: '50% OFF' },
      { art: art.polo({ color: '#24352f' }), bg: '#e6e6e4', tag: 'Everyday staple', name: 'Men Slim Fit Polo T-shirt', price: '₹1,499', mrp: '₹2,999', off: '50% OFF' },
      { art: art.shirt({ color: '#e7c3cb', long: true, pattern: 'stripe' }), bg: '#f0ede8', tag: 'Office to dinner', name: 'Men Striped Cotton Shirt', price: '₹1,999', mrp: '₹3,999', off: '50% OFF' },
    ],
  },
  {
    id: 'bonkers-corner',
    name: 'Bonkers Corner',
    mark: 'b',
    products: [
      { art: art.tee({ color: '#e9d9c8', sleeves: '#1a1d36', mark: '#7a6a8a' }), bg: '#ecebe7', tag: 'Street favourite', name: 'Raglan Sleeve Graphic T-shirt', price: '₹899', mrp: '₹1,799', off: '50% OFF' },
      { art: art.tee({ color: '#14161c', mark: '#6b4fa0' }), bg: '#e0e0e0', tag: 'Oversized fit', name: 'Oversized Back Print T-shirt', price: '₹799', mrp: '₹1,599', off: '50% OFF' },
      { art: art.trousers({ color: '#1c4fa8', wide: 2 }), bg: '#f0ede8', tag: 'Loose and easy', name: 'Relaxed Fit Track Pants', price: '₹1,199', mrp: '₹2,399', off: '50% OFF' },
      { art: art.tee({ color: '#9c1620', mark: '#1f5a3a' }), bg: '#ebe8dc', tag: 'Bold pick', name: 'Boxy Fit Cotton T-shirt', price: '₹749', mrp: '₹1,499', off: '50% OFF' },
    ],
  },
  {
    id: 'north-loom',
    name: 'North Loom',
    mark: 'c',
    products: [
      { art: art.shirt({ color: '#18181b', long: true }), bg: '#ecebe7', tag: 'After hours', name: 'Men Embellished Party Shirt', price: '₹2,099', mrp: '₹3,499', off: '40% OFF' },
      { art: art.shirt({ color: '#d9bcc0', long: true, pockets: true }), bg: '#e0e0e0', tag: 'Layer it', name: 'Twill Overshirt With Pockets', price: '₹2,299', mrp: '₹3,899', off: '41% OFF' },
      { art: art.trousers({ color: '#3a2a24', wide: 2 }), bg: '#f0ede8', tag: 'Wide leg', name: 'Pleated Wide Leg Trousers', price: '₹1,799', mrp: '₹2,999', off: '40% OFF' },
    ],
  },
  {
    id: 'studio-nine',
    name: 'Studio Nine',
    mark: 'd',
    products: [
      { art: art.cap({ color: '#d2b48c', brim: '#6b3d22', panel: '#e3caa3' }), bg: '#ecebe7', tag: 'Top it off', name: 'Two Tone Baseball Cap', price: '₹599', mrp: '₹999', off: '40% OFF' },
      { art: art.tee({ color: '#4b1d24', sleeves: '#d9c9a8', neck: '#d9c9a8' }), bg: '#e0e0e0', tag: 'Game day', name: 'Varsity Jersey T-shirt', price: '₹999', mrp: '₹1,999', off: '50% OFF' },
      { art: art.trousers({ color: '#8f9a84', wide: 0 }), bg: '#ebe8dc', tag: 'Smart casual', name: 'Slim Fit Chinos', price: '₹1,399', mrp: '₹2,799', off: '50% OFF' },
    ],
  },
];

// Feed overview: one row per feed card. `current` marks the card you came from.
export const overview = [
  {
    title: 'Socks that pop',
    items: [
      art.sock({ color: '#c62828', cuff: '#111', toe: '#f2b01e' }),
      art.sock({ color: '#8d9299', cuff: '#c62828' }),
      art.sock({ color: '#15161a', cuff: '#15161a' }),
      { tile: true, art: art.sock({ color: '#27508a', cuff: '#e0a81e' }) },
      art.sock({ color: '#101114', cuff: '#101114' }),
    ],
  },
  {
    title: 'Your first-pick tee',
    items: [
      art.tee({ color: '#0e1020', stripes: '#3f5fd0', neck: '#f1f1f1' }),
      art.tee({ color: '#ead8c8', sleeves: '#171a33', mark: '#7a6a8a' }),
      art.tee({ color: '#141518', mark: '#6b4fa0' }),
      art.tee({ color: '#6e1a22', sleeves: '#3b3526', neck: '#e8dcc0', mark: '#2b2b33' }),
      art.tee({ color: '#a3121c', mark: '#1f5a3a' }),
    ],
  },
  {
    title: 'Trousers that fit right',
    items: [
      art.trousers({ color: '#cdb9a5', wide: 2 }),
      art.trousers({ color: '#1247a6', wide: 1 }),
      art.trousers({ color: '#101114', wide: 2 }),
      art.trousers({ color: '#2b1d1a', wide: 2 }),
      art.trousers({ color: '#8d9a84', wide: 0 }),
    ],
  },
  {
    title: 'Cap it',
    items: [
      { tile: true, art: art.cap({ color: '#2f66a8', brim: '#1c3a5e', panel: '#5a9bd1' }) },
      { tile: true, art: art.cap({ color: '#d21f26', brim: '#b3151c' }) },
      art.cap({ color: '#111216', brim: '#0c0d10', mark: '#7a5a2a' }),
      art.cap({ color: '#6b3d22', brim: '#d2b48c', panel: '#dcc19a' }),
      art.cap({ color: '#6f7379', brim: '#585c62', mark: '#2a2c30' }),
    ],
  },
  {
    title: 'Scents people remember',
    items: [
      art.bottle({ glass: '#8fb4d6', top: '#9aa0a8', shape: 'flask', label: false }),
      art.bottle({ glass: '#eeeae6', top: '#6b2f1c', shape: 'slim' }),
      art.bottle({ glass: '#cfc5a6', top: '#c9ccd2', shape: 'flask' }),
      art.bottle({ glass: '#e4e2dc', top: '#111', shape: 'square' }),
      art.bottle({ glass: '#5f8fd0', top: '#b9bec6', shape: 'square' }),
    ],
  },
  {
    title: 'Brands on Drip',
    current: true,
    items: [
      art.shirt({ color: '#18181b', long: true }),
      art.shirt({ color: '#d9bcc0', long: true, pockets: true }),
      art.shirt({ color: '#efc9d2', long: true, pattern: 'stripe' }),
      art.polo({ color: '#24352f' }),
      art.tee({ color: '#a8616a' }),
    ],
  },
];

// Rewards ladder: one upgrade per ₹1,500 of lifetime spend.
const gifts = [
  'Adidas Set of 3 Socks',
  'Smoor Chocolate Truffles Hamper',
  'Canvas Tote Bag',
  'Scented Candle Duo',
  'Leather Card Holder',
  'Travel Perfume Set',
  'Steel Water Bottle',
  'Wireless Earbuds',
  'Weekender Duffle',
  'Limited Edition Sneakers',
];

const ordinal = (n) => `${n}${['th', 'st', 'nd', 'rd'][n % 100 > 10 && n % 100 < 14 ? 0 : Math.min(n % 10, 4) % 4]}`;

export const upgrades = gifts.map((gift, i) => {
  const level = i + 1;
  const spend = `₹${(level * 1500).toLocaleString('en-IN')}`;
  return {
    level,
    label: String(level).padStart(2, '0'),
    spend,
    gift,
    nextGift: gifts[(i + 1) % gifts.length],
    ordinal: ordinal(level),
  };
});
