import { writable } from 'svelte/store';

// Toast store state
const { subscribe, update } = writable([]);

export const toastStore = {
  subscribe,

  /**
   * Add a new toast notification.
   * @param {string} message The notification message
   * @param {'success'|'error'|'warning'|'info'} type The type of notification
   * @param {number} duration Duration in ms (default 3500)
   */
  show(message, type = 'info', duration = 3500) {
    const id = crypto.randomUUID();
    
    update(toasts => [
      ...toasts,
      { id, message, type, duration }
    ]);

    // Automatically remove after duration
    setTimeout(() => {
      this.dismiss(id);
    }, duration);
  },

  success(message, duration) {
    this.show(message, 'success', duration);
  },

  error(message, duration) {
    this.show(message, 'error', duration);
  },

  warning(message, duration) {
    this.show(message, 'warning', duration);
  },

  info(message, duration) {
    this.show(message, 'info', duration);
  },

  /**
   * Dismiss/remove a toast by ID.
   * @param {string} id 
   */
  dismiss(id) {
    update(toasts => toasts.filter(t => t.id !== id));
  }
};
