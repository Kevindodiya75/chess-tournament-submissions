# Chess Tournament Management System

A polished Svelte dashboard for administering chess tournaments from registration through match results and final standings. Data is stored locally in the browser, so the app is ready to run with no backend setup.

## Features

- Dashboard metrics, recent tournaments, activity, and quick actions
- Player CRUD with duplicate-email validation, profiles, search, and safe deletion
- Tournament creation, editing, capacity-aware player selection, reset, and deletion controls
- Fisher–Yates random pairing with automatic byes for odd player counts
- Random match winner simulation and winner-based next-round progression
- Live leaderboard with points, wins, losses, win rate, and a final podium
- Searchable Match Centre, export/import backup, local data reset confirmations, toast feedback, and responsive styling

## Technology

Svelte 5, JavaScript, HTML, CSS, and browser LocalStorage.

## Installation

```bash
npm install
npm run dev
```

## Production build

```bash
npm run build
```

The static output is written to `dist/` and can be deployed to Netlify, Vercel, GitHub Pages, or any static host.

## Project structure

```text
src/
  App.svelte              Dashboard, views, forms and interactive controls
  app.css                 Responsive design system
  utils/storage.js        Resilient LocalStorage persistence
  utils/tournament.js     Pairing, ranking and formatting utilities
```

## Tournament logic

The opening round uses a Fisher–Yates shuffle and sequentially pairs the shuffled player IDs. A lone player receives an automatically completed bye worth three points. Simulating a match selects one of its two players at random. When every match in a round is complete, its winners are shuffled and paired into the next round. The final surviving player becomes champion.

Rankings update automatically after every result: wins and byes award 3 points, losses award 0. Players are sorted by points, wins, win percentage, then rating.

## Data persistence and demo

The first visit starts with clearly seeded demo players and an event. Subsequent changes persist in LocalStorage. Use **Settings → Export data** before switching browsers or deploying a refreshed version; the same page supports JSON import.

For a demo recording, show: add player → create tournament → select participants → generate matches → simulate results → advance round → view rankings → export backup.
---

# Candidate Assignment Submission Guide

Follow these steps to submit your assignment to this repository.

## Step 1: Fork the Repository

Click the **Fork** button in the top-right corner of this repository. This creates your own copy of the project in your GitHub account.

## Step 2: Clone Your Fork

Copy the URL of your fork and run:

```bash
git clone https://github.com/your-username/repository-name.git
```

Go to the project directory:

```bash
cd repository-name
```

## Step 3: Create a New Branch

Create a branch for your changes.

```bash
git checkout -b your-branch-name
```

## Step 4: Work on the Assignment

Complete the assigned task in your local repository and save your changes.

or

If you have already completed the project using another repository then follow this steps:

1. Copy all of your completed project files into your forked repository.
3. Make sure all required project files are included.
4. Verify that the project builds and runs correctly before committing your changes.

## Step 5: Commit Your Changes

Stage and commit your work.

```bash
git add .
git commit -m "Describe your changes"
```

## Step 6: Push Your Branch

Push your branch to your GitHub fork.

```bash
git push origin your-branch-name
```

## Step 7: Create a Pull Request

1. Open your fork repository on GitHub.
2. Click **Compare & pull request**.
3. Add a clear title and description of your changes.
4. In the PR description, also include:
   - Your email ID
   - Your resume as an attachment
   - A live link or demo video of the assignment
     - **Svelte assignment:** A live website link is **mandatory**.
     - **Flutter assignment:** Using Flutter Web, you can deploy the project and include the live website link.
5. Click **Create pull request**.

Your submission is now ready for review.

---

## Instructions

- Write clear and meaningful commit messages.
- Respond to review comments and update your Pull Request if requested.
- Do not push auto-generated files to the repository. Add them to `.gitignore` as per the task requirements. If auto-generated files have already been pushed, remove them from the repository first, then commit the updated `.gitignore` in your next commit.
