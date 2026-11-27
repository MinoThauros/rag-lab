// HTTP API for the web app (web/). Every route except login requires a Supabase
// session (httpOnly cookies) and is scoped to req.user.id.
// Usage: npm run web:api   (listens on 127.0.0.1:3100, local only)
// In a container, HOST=0.0.0.0 lets the cluster reach it, and the built UI (web/dist) is served from the same port.
import { existsSync } from "node:fs";
import path from "node:path";
import cookieParser from "cookie-parser";
import express from "express";
import { askRouter } from "./routes/askRouter.ts";
import { authRouter } from "./routes/authRouter.ts";
import { conversationsRouter } from "./routes/conversationsRouter.ts";

const PORT = 3100;
const HOST = process.env.HOST ?? "127.0.0.1";
const WEB_DIST = path.resolve(import.meta.dirname, "../web/dist");

const app = express();
app.use(express.json());
app.use(cookieParser());

app.use("/api/auth", authRouter);
app.use("/api/conversations", conversationsRouter);
app.use("/api/ask", askRouter);

// Locally the UI runs on Vite's dev server; a built UI, when there is one, is served here with a fallback to
// index.html for client-side routes.
if (existsSync(WEB_DIST)) {
  app.use(express.static(WEB_DIST));
  app.get(/^(?!\/api\/).*/, (_req, res) => res.sendFile(path.join(WEB_DIST, "index.html")));
}

app.listen(PORT, HOST, (error) => {
  if (error) {
    // Express 5 reports listen errors here (e.g. EADDRINUSE); don't claim to be running.
    console.error(`Could not start the API on port ${PORT}: ${error.message}`);
    process.exit(1);
  }
  console.log(`API on http://${HOST}:${PORT}`);
});
