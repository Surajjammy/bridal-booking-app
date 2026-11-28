// Attacks the artist-login security rules on the LOCAL emulators.
//
//   firebase emulators:start --only auth,firestore
//   node tool/seed_emulator.mjs
//   node tool/check_artist_login_rules.mjs
//
// Signs in with phone numbers (the Auth emulator hands out the codes), then
// checks what an artist, a customer and an admin can and cannot do with
// providers and artists. Exits non-zero if any check fails.

const PROJECT_ID = 'makeupartistbooking-3d2da';
const AUTH = 'http://127.0.0.1:9099';
const DOCS = `http://127.0.0.1:8080/v1/projects/${PROJECT_ID}/databases/(default)/documents`;

// Fictional numbers; they exist only inside the emulator. The artist's number
// matches the one the seed gives provider-artist-priya.
const ARTIST_PHONE = '+919100000001';
const CUSTOMER_PHONE = '+919100000009';
const ADMIN = { email: 'admin@example.test', password: 'Emulator-Admin-2026!' };

const PROVIDER = 'provider-artist-priya';
const ARTIST = 'artist-priya';
const OTHER_ARTIST = 'artist-anjali';

async function json(url, options) {
  const response = await fetch(url, options);
  return { status: response.status, body: await response.json().catch(() => ({})) };
}

async function signInWithPhone(phoneNumber) {
  const sent = await json(
    `${AUTH}/identitytoolkit.googleapis.com/v1/accounts:sendVerificationCode?key=fake`,
    {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ phoneNumber, recaptchaToken: 'ignored' }),
    },
  );
  const sessionInfo = sent.body.sessionInfo;
  const codes = await json(
    `${AUTH}/emulator/v1/projects/${PROJECT_ID}/verificationCodes`,
  );
  const code = codes.body.verificationCodes.find(
    (c) => c.sessionInfo === sessionInfo,
  ).code;
  const signedIn = await json(
    `${AUTH}/identitytoolkit.googleapis.com/v1/accounts:signInWithPhoneNumber?key=fake`,
    {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ sessionInfo, code }),
    },
  );
  return { token: signedIn.body.idToken, uid: signedIn.body.localId };
}

async function signInWithPassword({ email, password }) {
  const signedIn = await json(
    `${AUTH}/identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=fake`,
    {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email, password, returnSecureToken: true }),
    },
  );
  return { token: signedIn.body.idToken, uid: signedIn.body.localId };
}

const authHeaders = (token) => ({
  Authorization: `Bearer ${token}`,
  'Content-Type': 'application/json',
});

const get = (token, path) =>
  json(`${DOCS}/${path}`, { headers: authHeaders(token) });

const patch = (token, path, fields) =>
  json(
    `${DOCS}/${path}?${Object.keys(fields)
      .map((f) => `updateMask.fieldPaths=${f}`)
      .join('&')}`,
    {
      method: 'PATCH',
      headers: authHeaders(token),
      body: JSON.stringify({ fields }),
    },
  );

const providersByOwnerPhone = (token, phone) =>
  json(`${DOCS}:runQuery`, {
    method: 'POST',
    headers: authHeaders(token),
    body: JSON.stringify({
      structuredQuery: {
        from: [{ collectionId: 'providers' }],
        where: {
          fieldFilter: {
            field: { fieldPath: 'ownerPhone' },
            op: 'EQUAL',
            value: { stringValue: phone },
          },
        },
        limit: 1,
      },
    }),
  });

const activeArtists = (token) =>
  json(`${DOCS}:runQuery`, {
    method: 'POST',
    headers: authHeaders(token),
    body: JSON.stringify({
      structuredQuery: {
        from: [{ collectionId: 'artists' }],
        where: {
          fieldFilter: {
            field: { fieldPath: 'isActive' },
            op: 'EQUAL',
            value: { booleanValue: true },
          },
        },
      },
    }),
  });

let failures = 0;
function check(name, ok, detail = '') {
  console.log(`${ok ? 'PASS' : 'FAIL'}  ${name}${ok ? '' : `  ${detail}`}`);
  if (!ok) failures++;
}
const denied = (r) => r.status === 403;
const foundProvider = (r) => r.body.some?.((row) => row.document);

const artist = await signInWithPhone(ARTIST_PHONE);
const customer = await signInWithPhone(CUSTOMER_PHONE);
const admin = await signInWithPassword(ADMIN);

console.log('\nFinding the provider by login number');
check(
  'an artist finds their provider by their own number',
  foundProvider(await providersByOwnerPhone(artist.token, ARTIST_PHONE)),
);
check(
  'a customer cannot look up someone else\'s number',
  denied(await providersByOwnerPhone(customer.token, ARTIST_PHONE)),
);
const own = await providersByOwnerPhone(customer.token, CUSTOMER_PHONE);
check(
  'a customer looking up their own number finds nothing',
  own.status === 200 && !foundProvider(own),
);
check(
  'a customer cannot read a provider directly',
  denied(await get(customer.token, `providers/${PROVIDER}`)),
);

console.log('\nLinking on first sign-in');
check(
  'a customer cannot link themselves to an artist\'s provider',
  denied(
    await patch(customer.token, `providers/${PROVIDER}`, {
      ownerUid: { stringValue: customer.uid },
    }),
  ),
);
check(
  'an artist cannot link someone else\'s uid',
  denied(
    await patch(artist.token, `providers/${PROVIDER}`, {
      ownerUid: { stringValue: customer.uid },
    }),
  ),
);
check(
  'an artist cannot change their commission',
  denied(
    await patch(artist.token, `providers/${PROVIDER}`, {
      commissionRate: { doubleValue: 0 },
    }),
  ),
);
check(
  'an artist cannot change the login number',
  denied(
    await patch(artist.token, `providers/${PROVIDER}`, {
      ownerPhone: { stringValue: '+919100000099' },
    }),
  ),
);
check(
  'an artist cannot link and edit terms in the same write',
  denied(
    await patch(artist.token, `providers/${PROVIDER}`, {
      ownerUid: { stringValue: artist.uid },
      commissionRate: { doubleValue: 0 },
    }),
  ),
);
const linked = await patch(artist.token, `providers/${PROVIDER}`, {
  ownerUid: { stringValue: artist.uid },
});
check('the artist can link their own account', linked.status === 200, linked.status);

console.log('\nHidden profile and private data');
await patch(admin.token, `artists/${ARTIST}`, {
  isActive: { booleanValue: false },
});
await patch(admin.token, `artists/${OTHER_ARTIST}`, {
  isActive: { booleanValue: false },
});
check(
  'an artist can read their own hidden profile',
  (await get(artist.token, `artists/${ARTIST}`)).status === 200,
);
check(
  'an artist cannot read another artist\'s hidden profile',
  denied(await get(artist.token, `artists/${OTHER_ARTIST}`)),
);
check(
  'a customer cannot read a hidden profile',
  denied(await get(customer.token, `artists/${ARTIST}`)),
);
check(
  'customers can still list active artists',
  (await activeArtists(customer.token)).status === 200,
);
check(
  'an artist cannot read admin-only private details',
  denied(await get(artist.token, `artistPrivate/${ARTIST}`)),
);
check(
  'an artist cannot edit their public profile',
  denied(
    await patch(artist.token, `artists/${ARTIST}`, {
      name: { stringValue: 'Renamed' },
    }),
  ),
);

// Leave the seed as it was found.
await patch(admin.token, `artists/${ARTIST}`, {
  isActive: { booleanValue: true },
});
await patch(admin.token, `artists/${OTHER_ARTIST}`, {
  isActive: { booleanValue: true },
});

console.log(failures === 0 ? '\nAll checks passed.' : `\n${failures} check(s) failed.`);
process.exit(failures === 0 ? 0 : 1);
