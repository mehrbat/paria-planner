# Me Planner

A local Persian/RTL Next.js planner app based on the included `Me planner ....pdf`.

The app uses Drizzle ORM with a local SQLite database file through `better-sqlite3`.

## What You Need

Install these once:

1. Node.js LTS from https://nodejs.org
2. Git from https://git-scm.com/downloads

After installing Node.js, close and reopen Terminal or Command Prompt so the `npm` command is available.

## First-Time Setup

Open Terminal on macOS, or Command Prompt / PowerShell on Windows.

Choose a folder where you want to keep the app, then run:

```bash
git clone git@github.com:mehrbat/paria-planner.git
cd paria-planner
npm install
```

If SSH GitHub access is not set up on the computer, download the project as a ZIP from GitHub instead:

1. Open the repository page in a browser.
2. Click `Code`.
3. Click `Download ZIP`.
4. Unzip it.
5. Open Terminal / Command Prompt inside the unzipped folder.
6. Run:

```bash
npm install
```

## Start The App

```bash
npm run dev
```

The terminal will print a local address, usually:

```text
http://localhost:3000
```

Open that address in a browser. Keep the terminal window open while using the app.

## Stop The App

Go back to the terminal window and press:

```text
Ctrl + C
```

## Start It Again Later

Open Terminal / Command Prompt in the project folder and run:

```bash
npm run dev
```

## Your Data

The SQLite database is created automatically on first use:

```text
data/planner.sqlite
```

Back up this file if you want to keep a copy of your planner data. Do not delete it unless you intentionally want to reset the app data.

## Common Problems

### `npm` command not found

Node.js is not installed, or the terminal was opened before Node.js was installed. Install Node.js LTS, then close and reopen the terminal.

### The browser page does not open

Make sure `npm run dev` is still running. The terminal should show a local URL.

### Port 3000 is busy

Run the app on another port:

```bash
npm run dev -- --port 3001
```

Then open:

```text
http://localhost:3001
```

### The page shows a chunk/loading error during development

Stop the server with `Ctrl + C`, then start it again:

```bash
npm run dev
```

If it still happens, delete the `.next` folder and run `npm run dev` again.
