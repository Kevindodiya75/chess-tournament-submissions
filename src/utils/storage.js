export function saveData(key, data) {
  localStorage.setItem(key, JSON.stringify(data));
}

export function loadData(key) {
  const savedData = localStorage.getItem(key);

  if (savedData === null) {
    return [];
  }

  return JSON.parse(savedData);
}

export function removeData(key) {
  localStorage.removeItem(key);
}

export function clearAllData() {
  localStorage.clear();
}
