import { C as writable } from "./server.js";
import "./index-server.js";
//#region src/lib/data/store.js
var players = writable([]);
var tournaments = writable([]);
var matches = writable([]);
//#endregion
export { players as n, tournaments as r, matches as t };
