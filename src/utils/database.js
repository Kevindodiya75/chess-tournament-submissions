/**
 * Database utility for managing Local Storage operations.
 * Centralizes all reads and writes to prevent stores from touching localStorage directly
 * and provides error handling for quota limits or storage exceptions.
 */

export const db = {
  /**
   * Retrieves data from localStorage by key.
   * @param {string} key 
   * @returns {any|null} Parsed JSON data or null if not found/corrupted
   */
  get(key) {
    try {
      const item = localStorage.getItem(key);
      return item ? JSON.parse(item) : null;
    } catch (error) {
      console.error(`Database read error for key "${key}":`, error);
      return null;
    }
  },

  /**
   * Saves data to localStorage.
   * @param {string} key 
   * @param {any} value 
   * @returns {boolean} True if successful, false otherwise
   */
  save(key, value) {
    try {
      const serialized = JSON.stringify(value);
      localStorage.setItem(key, serialized);
      return true;
    } catch (error) {
      console.error(`Database write error for key "${key}":`, error);
      return false;
    }
  },

  /**
   * Removes an item from localStorage.
   * @param {string} key 
   * @returns {boolean} True if successful, false otherwise
   */
  remove(key) {
    try {
      localStorage.removeItem(key);
      return true;
    } catch (error) {
      console.error(`Database remove error for key "${key}":`, error);
      return false;
    }
  }
};
