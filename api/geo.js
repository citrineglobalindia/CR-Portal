// Approximate location (city level) of the visitor, taken from the network address
// by Vercel's edge. The address itself is never returned or stored.
module.exports = (req, res) => {
  const h = req.headers || {};
  const dec = (v) => { try { return decodeURIComponent(v || ''); } catch (e) { return v || ''; } };
  res.setHeader('Cache-Control', 'no-store');
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.status(200).json({
    city: dec(h['x-vercel-ip-city']),
    region: dec(h['x-vercel-ip-country-region']),
    country: (h['x-vercel-ip-country'] || '').toString().slice(0, 4),
    postal: (h['x-vercel-ip-postal-code'] || '').toString().slice(0, 16),
    lat: (h['x-vercel-ip-latitude'] || '').toString().slice(0, 12),
    lon: (h['x-vercel-ip-longitude'] || '').toString().slice(0, 12),
  });
};
