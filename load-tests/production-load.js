
import http from 'k6/http';
import { check, sleep } from 'k6';

const BASE_URL =
    __ENV.BASE_URL || 'https://poleposition-api.onrender.com';

const PROFILE = __ENV.PROFILE || 'test100';
const TEST_TOKEN = __ENV.TEST_TOKEN || '';

const stages = {
    smoke: [
        { duration: '20s', target: 5 },
        { duration: '30s', target: 10 },
        { duration: '10s', target: 0 },
    ],
    test50: [
    { duration: '30s', target: 15 },
    { duration: '30s', target: 30 },
    { duration: '1m', target: 50 },
    { duration: '1m', target: 50 },
    { duration: '30s', target: 0 },
],

    test100: [
        { duration: '30s', target: 25 },
        { duration: '30s', target: 50 },
        { duration: '1m', target: 100 },
        { duration: '1m', target: 100 },
        { duration: '30s', target: 0 },
    ],

    test250: [
        { duration: '30s', target: 50 },
        { duration: '30s', target: 100 },
        { duration: '1m', target: 250 },
        { duration: '1m', target: 250 },
        { duration: '30s', target: 0 },
    ],

    test500: [
        { duration: '30s', target: 100 },
        { duration: '30s', target: 250 },
        { duration: '1m', target: 500 },
        { duration: '1m', target: 500 },
        { duration: '30s', target: 0 },
    ],

    test600: [
        { duration: '30s', target: 150 },
        { duration: '30s', target: 300 },
        { duration: '1m', target: 600 },
        { duration: '1m', target: 600 },
        { duration: '30s', target: 0 },
    ],
};

if (!stages[PROFILE]) {
    throw new Error(`Profil inconnu : ${PROFILE}`);
}

export const options = {
    stages: stages[PROFILE],

    thresholds: {
    http_req_failed: ['rate<0.01'],

    'http_req_duration{endpoint:/auth/me}': ['p(95)<2000'],
    'http_req_duration{endpoint:/news}': ['p(95)<2000'],
    'http_req_duration{endpoint:/races}': ['p(95)<2000'],
    'http_req_duration{endpoint:/drivers-standings}': ['p(95)<2000'],
    'http_req_duration{endpoint:/constructors-standings}': ['p(95)<2000'],
    'http_req_duration{endpoint:/favorites}': ['p(95)<2000'],
    'http_req_duration{endpoint:/drivers/1/career-stats}': ['p(95)<2000'],
    'http_req_duration{endpoint:/teams/2/historic-stats}': ['p(95)<2000'],
    'http_req_duration{endpoint:/races/2026/1}': ['p(95)<2000'],
    'http_req_duration{endpoint:/races/2026/1/results}': ['p(95)<2000'],
    'http_req_duration{endpoint:/races/2026/1/qualifying/Q3}': ['p(95)<2000'],
},
};

const headers = {
    Accept: 'application/json',
    ...(TEST_TOKEN
        ? { Authorization: `Bearer ${TEST_TOKEN}` }
        : {}),
};

// Chaque VU conserve son propre profil.
function getUserProfile() {
    const maxVUs = Math.max(
        ...stages[PROFILE].map(stage => stage.target)
    );

    const ratio = (__VU - 0.5) / maxVUs;

    if (ratio < 0.30) return 'news';
    if (ratio < 0.55) return 'standings';
    if (ratio < 0.85) return 'calendar';

    return 'stats';
}


function request(endpoint) {
    let response;

    try {
        response = http.get(
            `${BASE_URL}${endpoint}`,
            {
                headers,
                timeout: '30s',
                tags: { endpoint },
            }
        );
    } catch (error) {
        console.error(
            `ERREUR RESEAU | ${endpoint} | ${String(error)}`
        );

        check(null, {
            [`${endpoint} : HTTP 200`]: () => false,
            [`${endpoint} : JSON valide`]: () => false,
        });

        return null;
    }

    if (!response) {
        console.error(
            `ERREUR RESEAU | ${endpoint} | Réponse absente`
        );

        check(null, {
            [`${endpoint} : HTTP 200`]: () => false,
            [`${endpoint} : JSON valide`]: () => false,
        });

        return null;
    }

    if (response.status !== 200) {
        const body = response.body ?? '';

        console.error(
            `ERREUR API | ${endpoint} | HTTP ${response.status} | ${String(body).substring(0, 300)}`
        );
    }

    check(response, {
        [`${endpoint} : HTTP 200`]:
            (r) => r.status === 200,

        [`${endpoint} : JSON valide`]:
            (r) =>
                r.headers?.['Content-Type']
                    ?.includes('application/json') ?? false,
    });

    return response;
}

// Une seule initialisation authentifiée par VU.
let initialized = false;
let userAuthenticated = false;
let navigationIndex = 0;
function initializeUser() {
    if (!initialized) {
        const response = request('/auth/me');

        userAuthenticated = Boolean(
            response && response.status === 200
        );

        initialized = true;

        if (!userAuthenticated) {
            console.error(
                'INITIALISATION ECHOUEE | /auth/me | VU désactivé'
            );
        }
    }

    return userAuthenticated;
}
function newsJourney() {
    const routes = [
        '/news',
        '/races',
        '/news',
        '/drivers-standings',
    ];

    request(routes[navigationIndex % routes.length]);
}

function standingsJourney() {
    const routes = [
        '/drivers-standings',
        '/constructors-standings',
        '/drivers-standings',
    ];

    request(routes[navigationIndex % routes.length]);
}

function calendarJourney() {
    const step = navigationIndex % 3;

    if (step === 0) {
        request('/races');
    }

    if (step === 1) {
        request('/races/2026/1');
        request('/races/2026/1/results');
    }

    if (step === 2) {
        request('/races/2026/1/qualifying/Q3');
    }
}

function statsJourney() {
    const routes = [
        '/favorites',
        '/drivers/1/career-stats',
        '/teams/2/historic-stats',
    ];

    request(routes[navigationIndex % routes.length]);
}


export default function () {
    const profile = getUserProfile();

    const authenticated = initializeUser();

    if (authenticated) {
        if (profile === 'news') {
            newsJourney();
        } else if (profile === 'standings') {
            standingsJourney();
        } else if (profile === 'calendar') {
            calendarJourney();
        } else if (profile === 'stats') {
            statsJourney();
        }

        navigationIndex++;
    }

    sleep(Math.random() * 2 + 9);
}

