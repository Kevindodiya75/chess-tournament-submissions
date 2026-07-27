# Chess Tournament Management System

A **Chess Tournament Management System** built using **Svelte + JavaScript**. The application allows organizers to manage players and tournaments, generate random match pairings, progress through tournament rounds, and automatically determine the final rankings.

## Features

- Player CRUD (Create, Read, Update, Delete)
- Tournament CRUD
- Player selection for tournaments
- Random match pairing generation
- Winner selection for each match
- Automatic next-round generation
- Champion, Runner-up, and Third Place rankings
- Responsive and user-friendly interface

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

## Step 4: Complete the Assignment

Work on the assignment in your local repository.

If you have already completed the project in another repository:

1. Copy all completed project files into your forked repository.
2. Make sure all required project files are included.
3. Verify the project builds and runs successfully before committing.

## Step 5: Commit Your Changes

Stage and commit your work.

```bash
git add .
git commit -m "Describe your changes"
```

## Step 6: Push Your Branch

```bash
git push origin your-branch-name
```

## Step 7: Create a Pull Request

1. Open your fork repository on GitHub.
2. Click **Compare & pull request**.
3. Add a clear title and description of your changes.
4. Include the following in your Pull Request description:
   - Your email ID
   - Your resume as an attachment
   - A live link or demo video of the assignment
     - **Svelte Assignment:** A live website link is mandatory.
     - **Flutter Assignment:** Deploy using Flutter Web and include the live website link.
5. Click **Create pull request**.

Your submission is now ready for review.

---

## Project Setup

### Install dependencies

```bash
npm install
```

### Start the development server

```bash
npm run dev
```

Open the local URL displayed in your terminal.

### Build for production

```bash
npm run build
```

### Preview the production build

```bash
npm run preview
```

---

## Tech Stack

- Svelte
- JavaScript
- Vite

---

## Project Structure

```
src/
├── components/
├── pages/
├── stores/
├── App.svelte
└── main.js

public/
package.json
vite.config.js
README.md
```

---

## Best Practices

- Create a new branch for every task.
- Write clear and meaningful commit messages.
- Respond to review comments and update your Pull Request if requested.
- Do not commit auto-generated files.
- Add generated files to `.gitignore`.
- If generated files have already been committed, remove them from the repository and commit the updated `.gitignore`.

---

## License

This project is submitted as part of the candidate assignment process.