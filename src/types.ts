export interface Item {
  id?: number;
  name: string;
  category: string;
  sub_category?: string;
  price: number;
  image_url?: string;
  note?: string;
  created_at?: string;
}

export interface Expense {
  id?: number;
  amount: number;
  category: string;
  description?: string;
  date: string;
  created_at?: string;
}

export interface Stats {
  totalItems: number;
  totalValue: number;
  categoryDistribution: { category: string; count: number }[];
  expenseDistribution: { category: string; total: number }[];
  monthlySpent: number;
  recentItems: Item[];
}
