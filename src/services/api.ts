import { Item, Expense, Stats } from "../types";

const API_BASE = "/api";

export const api = {
  // Items
  getItems: async (category?: string): Promise<Item[]> => {
    const url = category ? `${API_BASE}/items?category=${encodeURIComponent(category)}` : `${API_BASE}/items`;
    const res = await fetch(url);
    return res.json();
  },
  getItem: async (id: number): Promise<Item> => {
    const res = await fetch(`${API_BASE}/items/${id}`);
    return res.json();
  },
  createItem: async (item: Item): Promise<{ id: number }> => {
    const res = await fetch(`${API_BASE}/items`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(item),
    });
    return res.json();
  },
  updateItem: async (id: number, item: Item): Promise<void> => {
    await fetch(`${API_BASE}/items/${id}`, {
      method: "PUT",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(item),
    });
  },
  deleteItem: async (id: number): Promise<void> => {
    await fetch(`${API_BASE}/items/${id}`, { method: "DELETE" });
  },

  // Expenses
  getExpenses: async (): Promise<Expense[]> => {
    const res = await fetch(`${API_BASE}/expenses`);
    return res.json();
  },
  getExpensesByMonth: async (year: number, month: number): Promise<Expense[]> => {
    const res = await fetch(`${API_BASE}/expenses/month/${year}/${month}`);
    return res.json();
  },
  createExpense: async (expense: Expense): Promise<{ id: number }> => {
    const res = await fetch(`${API_BASE}/expenses`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(expense),
    });
    return res.json();
  },

  // Stats
  getStats: async (): Promise<Stats> => {
    const res = await fetch(`${API_BASE}/stats`);
    return res.json();
  },
};
