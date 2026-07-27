const DATABASE_NAME = 'chessTournamentDatabase';
const DATABASE_VERSION = 1;
const STORE_NAME = 'applicationData';
const STATE_KEY = 'chessTournamentState';

function openDatabase() {
	return new Promise((resolve, reject) => {
		if (!('indexedDB' in window)) {
			reject(
				new Error('IndexedDB is not supported in this browser.')
			);
			return;
		}

		const request = window.indexedDB.open(
			DATABASE_NAME,
			DATABASE_VERSION
		);

		request.onupgradeneeded = () => {
			const database = request.result;

			if (!database.objectStoreNames.contains(STORE_NAME)) {
				database.createObjectStore(STORE_NAME);
			}
		};

		request.onsuccess = () => {
			resolve(request.result);
		};

		request.onerror = () => {
			reject(
				request.error ||
					new Error('Unable to open the browser database.')
			);
		};
	});
}

export async function loadApplicationData() {
	const database = await openDatabase();

	return new Promise((resolve, reject) => {
		const transaction = database.transaction(
			STORE_NAME,
			'readonly'
		);

		const store = transaction.objectStore(STORE_NAME);
		const request = store.get(STATE_KEY);

		request.onsuccess = () => {
			resolve(
				request.result || {
					players: [],
					tournaments: []
				}
			);
		};

		request.onerror = () => {
			reject(
				request.error ||
					new Error('Unable to load saved data.')
			);
		};

		transaction.oncomplete = () => {
			database.close();
		};

		transaction.onerror = () => {
			database.close();

			reject(
				transaction.error ||
					new Error('Database read transaction failed.')
			);
		};
	});
}

export async function saveApplicationData(
	players,
	tournaments
) {
	const database = await openDatabase();

	return new Promise((resolve, reject) => {
		const transaction = database.transaction(
			STORE_NAME,
			'readwrite'
		);

		const store = transaction.objectStore(STORE_NAME);

		const applicationData = {
			players,
			tournaments,
			updatedAt: new Date().toISOString()
		};

		store.put(applicationData, STATE_KEY);

		transaction.oncomplete = () => {
			database.close();
			resolve();
		};

		transaction.onerror = () => {
			database.close();

			reject(
				transaction.error ||
					new Error('Unable to save application data.')
			);
		};

		transaction.onabort = () => {
			database.close();

			reject(
				transaction.error ||
					new Error('Database save transaction was cancelled.')
			);
		};
	});
}