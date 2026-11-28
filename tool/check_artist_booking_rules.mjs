// Attacks the booking and customer-contact security rules on the LOCAL
// emulators.
//
//   firebase emulators:start --only auth,firestore
//   node tool/seed_emulator.mjs
//   node tool/check_artist_booking_rules.mjs
//
// Checks that an artist sees only their own bookings, that the customer's
// phone number is readable by the artist only after the booking is
// confirmed, and that nobody can forge or change a contact document.
// Exits non-zero if any check fails.

const PROJECT_ID = 'makeupartistbooking-3d2da';
const AUTH = 'http://127.0.0.1:9099';
const DOCS = `http://127.0.0.1:8080/v1/projects/${PROJECT_ID}/databases/(default)/documents`;

const ARTIST_PHONE = '+919100000001'; // owns provider-artist-priya (see seed)
const CUSTOMER_PHONE = '+919100000009';
const OTHER_CUSTOMER_PHONE = '+919100000008';

const PROVIDER = 'provider-artist-priya';
const ARTIST = 'artist-priya';
const OTHER_ARTIST = 'artist-anjali';

const OWNER = 'owner'; // the emulator's rules bypass token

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

const headers = (token) => ({
  Authorization: `Bearer ${token}`,
  'Content-Type': 'application/json',
});

const str = (value) => ({ stringValue: value });
const ts = (date) => ({ timestampValue: date.toISOString() });

const get = (token, path) => json(`${DOCS}/${path}`, { headers: headers(token) });

const create = (token, parent, id, fields) =>
  json(`${DOCS}/${parent}?documentId=${id}`, {
    method: 'POST',
    headers: headers(token),
    body: JSON.stringify({ fields }),
  });

const patch = (token, path, fields) =>
  json(
    `${DOCS}/${path}?${Object.keys(fields)
      .map((f) => `updateMask.fieldPaths=${f}`)
      .join('&')}`,
    { method: 'PATCH', headers: headers(token), body: JSON.stringify({ fields }) },
  );

const remove = (token, path) =>
  json(`${DOCS}/${path}`, { method: 'DELETE', headers: headers(token) });

// `bookings where artistId in [...]`, the query the artist screen runs.
const bookingsOfArtists = (token, artistIds) =>
  json(`${DOCS}:runQuery`, {
    method: 'POST',
    headers: headers(token),
    body: JSON.stringify({
      structuredQuery: {
        from: [{ collectionId: 'bookings' }],
        where: {
          fieldFilter: {
            field: { fieldPath: 'artistId' },
            op: 'IN',
            value: { arrayValue: { values: artistIds.map(str) } },
          },
        },
      },
    }),
  });

let failures = 0;
function check(name, passed, detail = '') {
  if (!passed) failures++;
  console.log(`${passed ? 'PASS' : 'FAIL'}  ${name}${passed ? '' : `  ${detail}`}`);
}
const allowed = (r) => r.status === 200;
const denied = (r) => r.status === 403;

const artist = await signInWithPhone(ARTIST_PHONE);
const customer = await signInWithPhone(CUSTOMER_PHONE);
const otherCustomer = await signInWithPhone(OTHER_CUSTOMER_PHONE);

// Make sure the provider carries the number this script signs in with, then
// link the account the way the app does on first sign-in.
await patch(OWNER, `providers/${PROVIDER}`, { ownerPhone: str(ARTIST_PHONE), ownerUid: str('') });
await patch(artist.token, `providers/${PROVIDER}`, { ownerUid: str(artist.uid) });

const start = new Date(Date.now() + 3 * 24 * 3600 * 1000);
const end = new Date(start.getTime() + 2 * 3600 * 1000);
const booking = (artistId, userId, status) => ({
  artistId: str(artistId),
  userId: str(userId),
  status: str(status),
  startAt: ts(start),
  endAt: ts(end),
});

const ids = ['rb-requested', 'rb-confirmed', 'rb-other-artist', 'rb-new'];
await create(OWNER, 'bookings', 'rb-requested', booking(ARTIST, customer.uid, 'requested'));
await create(OWNER, 'bookings', 'rb-confirmed', booking(ARTIST, customer.uid, 'confirmed'));
await create(OWNER, 'bookings', 'rb-other-artist', booking(OTHER_ARTIST, otherCustomer.uid, 'confirmed'));
await create(OWNER, 'bookings', 'rb-new', booking(ARTIST, customer.uid, 'requested'));
const contact = (userId) => ({ userId: str(userId), phone: str('+919100000009') });
for (const id of ['rb-requested', 'rb-confirmed']) {
  await create(OWNER, `bookings/${id}/contact`, 'customer', contact(customer.uid));
}
await create(OWNER, 'bookings/rb-other-artist/contact', 'customer', contact(otherCustomer.uid));

try {
  // --- the artist's booking list ---
  const own = await bookingsOfArtists(artist.token, [ARTIST]);
  check('artist can list bookings of their own artist', allowed(own), JSON.stringify(own.body).slice(0, 120));
  const single = await bookingsOfArtists(artist.token, [ARTIST]);
  const mixed = await bookingsOfArtists(artist.token, [ARTIST, OTHER_ARTIST]);
  check('artist cannot list bookings that include another artist', denied(mixed), `status ${mixed.status}`);

  // An artist running two profiles (a salon) queries both at once.
  const originalProvider = (await get(OWNER, `artists/${OTHER_ARTIST}`)).body.fields?.providerId?.stringValue ?? '';
  await patch(OWNER, `artists/${OTHER_ARTIST}`, { providerId: str(PROVIDER) });
  const both = await bookingsOfArtists(artist.token, [ARTIST, OTHER_ARTIST]);
  check('artist with two profiles can list both at once', allowed(both), JSON.stringify(both.body).slice(0, 200));
  await patch(OWNER, `artists/${OTHER_ARTIST}`, { providerId: str(originalProvider) });

  // --- the customer's phone, read by the artist ---
  check('artist cannot read the phone of a requested booking',
    denied(await get(artist.token, 'bookings/rb-requested/contact/customer')));
  const confirmedRead = await get(artist.token, 'bookings/rb-confirmed/contact/customer');
  check('artist can read the phone once confirmed', allowed(confirmedRead), JSON.stringify(confirmedRead.body).slice(0, 300));
  check("artist cannot read another artist's customer phone",
    denied(await get(artist.token, 'bookings/rb-other-artist/contact/customer')));

  // --- the customer's own phone ---
  check('customer can read their own contact',
    allowed(await get(customer.token, 'bookings/rb-requested/contact/customer')));
  check("another customer cannot read someone's contact",
    denied(await get(otherCustomer.token, 'bookings/rb-confirmed/contact/customer')));

  // --- writes ---
  check('customer can create the contact of their own booking',
    allowed(await create(customer.token, 'bookings/rb-new/contact', 'customer', contact(customer.uid))));
  check("customer cannot create a contact on someone else's booking",
    denied(await create(otherCustomer.token, 'bookings/rb-confirmed/contact', 'customer', contact(otherCustomer.uid))));
  check('contact cannot carry extra fields',
    denied(await create(customer.token, 'bookings/rb-requested/contact', 'other', {
      ...contact(customer.uid), extra: str('x'),
    })));
  check('contact must use the fixed document id',
    denied(await create(customer.token, 'bookings/rb-requested/contact', 'sneaky', contact(customer.uid))));
  check('artist cannot create a contact',
    denied(await create(artist.token, 'bookings/rb-requested/contact', 'customer', contact(artist.uid))));
  check('customer cannot change the phone afterwards',
    denied(await patch(customer.token, 'bookings/rb-new/contact/customer', { phone: str('+910000000000') })));
  check('artist cannot change the phone',
    denied(await patch(artist.token, 'bookings/rb-confirmed/contact/customer', { phone: str('+910000000000') })));
  check('artist cannot delete the contact',
    denied(await remove(artist.token, 'bookings/rb-confirmed/contact/customer')));
} finally {
  for (const id of ids) {
    await remove(OWNER, `bookings/${id}/contact/customer`);
    await remove(OWNER, `bookings/${id}`);
  }
  // Leave the provider as the seed made it, so the check can run again.
  await patch(OWNER, `providers/${PROVIDER}`, { ownerUid: str('') });
}

console.log(failures === 0 ? '\nAll checks passed.' : `\n${failures} check(s) FAILED.`);
process.exit(failures === 0 ? 0 : 1);
