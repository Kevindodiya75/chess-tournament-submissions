# Chess Tournament Management System

A Svelte-based chess tournament manager that supports player CRUD, tournament management, random match generation, and final ranking display.

## Features

- Create, edit, and delete players
- Create, edit, and delete tournaments
- Add or remove players from specific tournaments
- Run a random match round for a selected tournament
- View match logs and final 1st/2nd/3rd rankings
- Persistent browser state using localStorage

## Tech Stack

- Svelte
- JavaScript
- Vite

## Run locally

```bash
npm install
npm run dev -- --host 0.0.0.0
```

Then open:

```text
http://localhost:5173
```

## Production build

```bash
npm run build
```

## Deployment note

To satisfy the assignment requirement for a live website link, deploy the production build to a free hosting service such as Vercel or Netlify and include the public URL in the pull request description.

## Notes

This project is designed for the Bytelogik assignment and follows the approved Svelte + JavaScript stack.
