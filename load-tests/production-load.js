
import http from 'k6/http';
import { check, sleep } from 'k6';

const BASE_URL = __ENV.BASE_URL || 'https://poleposition-api.onrender.com';
const PROFILE = __ENV.PROFILE || 'smoke';

const smokeStages = [
    { duration: '20s', target: 5 },
    { duration: '30s', target: 10 },
    { duration: '10s', target: 0 },
];

const test50Stages = [
    { duration: '30s', target: 10 },
    { duration: '30s', target: 25 },
    { duration: '1m', target: 50 },
    { duration: '1m', target: 50 },
    { duration: '30s', target: 0 },
];

const fullStages = [
    { duration: '1m', target: 50 },
    { duration: '1m', target: 100 },
    { duration: '1m', target: 250 },
    { duration: '2m', target: 500 },
    { duration: '2m', target: 1000 },
    { duration: '2m', target: 1500 },
    { duration: '2m', target: 2000 },
    { duration: '2m', target: 2500 },
    { duration: '5m', target: 2500 },
    { duration: '2m', target: 1500 },
    { duration: '1m', target: 500 },
    { duration: '1m', target: 0 },
];

let selectedStages = smokeStages;

if (PROFILE === 'test50') {
    selectedStages = test50Stages;
} else if (PROFILE === 'full') {
    selectedStages = fullStages;
}

export const options = {
    stages: selectedStages,

    thresholds: {
        http_req_failed: ['rate<0.01'],
        http_req_duration: ['p(95)<2000'],
    },
};

const endpoints = [
    '/races',
    '/drivers-standings',
    '/constructors-standings',
];

export default function () {
    const endpoint = endpoints[Math.floor(Math.random() * endpoints.length)];

    const response = http.get(`${BASE_URL}${endpoint}`, {
        timeout: '30s',
        tags: { endpoint },
    });

    check(response, {
        [`${endpoint} : HTTP 200`]: (r) => r.status === 200,
        [`${endpoint} : réponse JSON`]: (r) =>
            r.headers['Content-Type']?.includes('application/json'),
    });

    sleep(Math.random() * 3 + 3);
}
