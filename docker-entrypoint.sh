#!/bin/sh
set -e

if [ -z "$API_BASE_URL" ]; then
  echo "WARNING: API_BASE_URL is not set. The app may not work correctly."
  API_BASE_URL=""
fi

# Replace the placeholder in compiled JS files with the actual API URL
find /usr/share/nginx/html -name '*.js' -exec sed -i "s|__API_BASE_URL_PLACEHOLDER__|${API_BASE_URL}|g" {} +

echo "API_BASE_URL set to: ${API_BASE_URL}"

exec nginx -g 'daemon off;'
