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
  });
};
