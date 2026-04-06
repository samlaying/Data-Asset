import express from "express";
import sqlite3 from "sqlite3";
import cors from "cors";
import path from "path";
import { createServer as createViteServer } from "vite";
import fs from "fs";

const app = express();
const PORT = 3000;
const DB_PATH = path.join(process.cwd(), "database.sqlite");

// Initialize Database
const db = new sqlite3.Database(DB_PATH, (err) => {
  if (err) {
    console.error("Error opening database", err.message);
  } else {
    console.log("Connected to SQLite database.");
    db.serialize(() => {
      // Items Table
      db.run(`
        CREATE TABLE IF NOT EXISTS items (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          category TEXT NOT NULL,
          sub_category TEXT,
          price REAL,
          image_url TEXT,
          note TEXT,
          created_at DATETIME DEFAULT CURRENT_TIMESTAMP
        )
      `);
      // Expenses Table
      db.run(`
        CREATE TABLE IF NOT EXISTS expenses (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          amount REAL NOT NULL,
          category TEXT NOT NULL,
          description TEXT,
          date TEXT NOT NULL,
          created_at DATETIME DEFAULT CURRENT_TIMESTAMP
        )
      `);
    });
  }
});

app.use(cors());
app.use(express.json());

// --- Items APIs ---

// List all items
app.get("/api/items", (req, res) => {
  const { category } = req.query;
  let query = "SELECT * FROM items ORDER BY created_at DESC";
  let params: any[] = [];
  if (category) {
    query = "SELECT * FROM items WHERE category = ? ORDER BY created_at DESC";
    params = [category];
  }
  db.all(query, params, (err, rows) => {
    if (err) return res.status(500).json({ error: err.message });
    res.json(rows);
  });
});

// Create item
app.post("/api/items", (req, res) => {
  const { name, category, sub_category, price, image_url, note } = req.body;
  db.run(
    `INSERT INTO items (name, category, sub_category, price, image_url, note) VALUES (?, ?, ?, ?, ?, ?)`,
    [name, category, sub_category, price, image_url, note],
    function (err) {
      if (err) return res.status(500).json({ error: err.message });
      res.json({ id: this.lastID });
    }
  );
});

// Get item detail
app.get("/api/items/:id", (req, res) => {
  db.get("SELECT * FROM items WHERE id = ?", [req.params.id], (err, row) => {
    if (err) return res.status(500).json({ error: err.message });
    if (!row) return res.status(404).json({ error: "Item not found" });
    res.json(row);
  });
});

// Update item
app.put("/api/items/:id", (req, res) => {
  const { name, category, sub_category, price, image_url, note } = req.body;
  db.run(
    `UPDATE items SET name = ?, category = ?, sub_category = ?, price = ?, image_url = ?, note = ? WHERE id = ?`,
    [name, category, sub_category, price, image_url, note, req.params.id],
    function (err) {
      if (err) return res.status(500).json({ error: err.message });
      res.json({ updated: this.changes });
    }
  );
});

// Delete item
app.delete("/api/items/:id", (req, res) => {
  db.run("DELETE FROM items WHERE id = ?", [req.params.id], function (err) {
    if (err) return res.status(500).json({ error: err.message });
    res.json({ deleted: this.changes });
  });
});

// --- Expenses APIs ---

// List all expenses
app.get("/api/expenses", (req, res) => {
  db.all("SELECT * FROM expenses ORDER BY date DESC", [], (err, rows) => {
    if (err) return res.status(500).json({ error: err.message });
    res.json(rows);
  });
});

// Create expense
app.post("/api/expenses", (req, res) => {
  const { amount, category, description, date } = req.body;
  db.run(
    `INSERT INTO expenses (amount, category, description, date) VALUES (?, ?, ?, ?)`,
    [amount, category, description, date],
    function (err) {
      if (err) return res.status(500).json({ error: err.message });
      res.json({ id: this.lastID });
    }
  );
});

// Filter expenses by month
app.get("/api/expenses/month/:year/:month", (req, res) => {
  const { year, month } = req.params;
  const datePrefix = `${year}-${month.padStart(2, "0")}`;
  db.all(
    "SELECT * FROM expenses WHERE date LIKE ? ORDER BY date DESC",
    [`${datePrefix}%`],
    (err, rows) => {
      if (err) return res.status(500).json({ error: err.message });
      res.json(rows);
    }
  );
});

// --- Stats API ---
app.get("/api/stats", (req, res) => {
  const stats: any = {};
  db.get("SELECT COUNT(*) as totalItems, SUM(price) as totalValue FROM items", [], (err, row: any) => {
    if (err) return res.status(500).json({ error: err.message });
    stats.totalItems = row.totalItems || 0;
    stats.totalValue = row.totalValue || 0;

    db.all("SELECT category, COUNT(*) as count FROM items GROUP BY category", [], (err, rows) => {
      if (err) return res.status(500).json({ error: err.message });
      stats.categoryDistribution = rows;

      db.all("SELECT category, SUM(amount) as total FROM expenses GROUP BY category", [], (err, rows) => {
        if (err) return res.status(500).json({ error: err.message });
        stats.expenseDistribution = rows;

        db.get("SELECT SUM(amount) as monthlySpent FROM expenses WHERE date LIKE ?", [`${new Date().toISOString().slice(0, 7)}%`], (err, row: any) => {
          if (err) return res.status(500).json({ error: err.message });
          stats.monthlySpent = row.monthlySpent || 0;
          
          db.all("SELECT * FROM items ORDER BY created_at DESC LIMIT 5", [], (err, rows) => {
            if (err) return res.status(500).json({ error: err.message });
            stats.recentItems = rows;
            res.json(stats);
          });
        });
      });
    });
  });
});

// --- Vite Middleware ---
async function startServer() {
  if (process.env.NODE_ENV !== "production") {
    const vite = await createViteServer({
      server: { middlewareMode: true },
      appType: "spa",
    });
    app.use(vite.middlewares);
  } else {
    const distPath = path.join(process.cwd(), "dist");
    app.use(express.static(distPath));
    app.get("*", (req, res) => {
      res.sendFile(path.join(distPath, "index.html"));
    });
  }

  app.listen(PORT, "0.0.0.0", () => {
    console.log(`Server running on http://localhost:${PORT}`);
  });
}

startServer();
