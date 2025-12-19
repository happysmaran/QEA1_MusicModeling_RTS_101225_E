#!/bin/bash

CLIENT_ID="157af209c95441099c29da600548bd0c"
CLIENT_SECRET="2f5f116817684b0db3dd45d9f18b14a6"

# Get access token
ACCESS_TOKEN=$(curl -X POST "https://accounts.spotify.com/api/token" \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "grant_type=client_credentials&client_id=$CLIENT_ID&client_secret=$CLIENT_SECRET" \
  | jq -r '.access_token')

echo "$ACCESS_TOKEN"

if [ -z "$ACCESS_TOKEN" ] || [ "$ACCESS_TOKEN" = "null" ]; then
  echo "ERROR: Failed to obtain Spotify access token"
  exit 1
fi

# Prepare CSV
echo "artist_id,genre" > artist_genres.csv


# 3. Loop over artists
while read -r ARTIST_ID; do
  ARTIST_ID=$(echo "$ARTIST_ID" | tr -d '\r')
  RESPONSE=$(curl "https://api.spotify.com/v1/artists/$ARTIST_ID" \
    -H "Authorization: Bearer $ACCESS_TOKEN")
  GENRE=$(echo "$RESPONSE" | jq -r '.genres[0] // "UNKNOWN"')
  echo "$ARTIST_ID,$GENRE" >> artist_genres.csv

  sleep 0.1
done < artist_ids.txt

chmod +x fetch_artist_genre.sh

