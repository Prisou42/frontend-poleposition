
import http from 'k6/http';
import { check, sleep } from 'k6';
import { Rate, Trend } from 'k6/metrics';

const BASE_URL = __ENV.BASE_URL ||
  'https://poleposition-api.onrender.com';

const errorRate = new Rate('api_errors');
const responseTime = new Trend('api_response_time');

export const options = {
  stages: [
    { duration: '2m', target: 100 },
    { duration: '3m', target: 500 },
    { duration: '5m', target: 1000 },
    { duration: '5m', target: 1500 },
    { duration: '10m', target: 2500 },
    { duration: '2m', target: 0 },
  ],

  thresholds: {
    http_req_failed: ['rate<0.01'],
    http_req_duration: ['p(95)<500'],
    api_errors: ['rate<0.01'],
  },

  discardResponseBodies: false,
};

export default function () {
  const response = http.get(`${BASE_URL}/circuits`, {
    tags: { endpoint: 'circuits' },
    timeout: '30s',
  });

  const success = check(response, {
    'HTTP 200': (r) => r.status === 200,
    'Réponse JSON': (r) =>
      r.headers['Content-Type']?.includes('application/json'),
  });

  errorRate.add(!success);
  responseTime.add(response.timings.duration);

  // Simule un délai de consultation entre deux requêtes.
  sleep(Math.random() * 4 + 3);
}
