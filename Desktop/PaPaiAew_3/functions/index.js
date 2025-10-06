const functions = require("firebase-functions");
const axios = require("axios");
const cors = require("cors")({ origin: true }); // อนุญาตทุก origin
require("dotenv").config(); // ✅ โหลด .env

exports.getPlaceDetails = functions.https.onRequest(async (req, res) => {

  res.set('Access-Control-Allow-Origin', '*'); // อนุญาตทุก domain
  res.set('Access-Control-Allow-Methods', 'GET,OPTIONS');
  res.set('Access-Control-Allow-Headers', 'Content-Type');

  if (req.method === 'OPTIONS') {
    res.status(204).send('');
    return;
  }

  const placeId = req.query.place_id;
  const language = req.query.language || "th";
  const fields = req.query.fields || "reviews";
  const apiKey = process.env.GMAPS_API_KEY; // ✅ ใช้ environment variable ของ Node.js

  try {
    const url = `https://maps.googleapis.com/maps/api/place/details/json?place_id=${placeId}&language=${language}&fields=${fields}&key=${apiKey}`;
    const response = await axios.get(url);
    res.json(response.data);
  } catch (error) {
    console.error(error);
    res.status(500).send("Error fetching place details");
  }
});
