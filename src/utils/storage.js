const key = 'chess-tournament-manager-v1'
export const loadData = () => { try { return JSON.parse(localStorage.getItem(key)) } catch { return null } }
export const saveData = (data) => { try { localStorage.setItem(key, JSON.stringify(data)); return true } catch { return false } }
