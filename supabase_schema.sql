-- ======================================================
-- قاعدة البيانات - نظام التخطيط المالي الشخصي
-- انسخ هذا الكود وشغّله في Supabase SQL Editor
-- ======================================================

-- جدول الإعدادات والمدخلات المالية
CREATE TABLE IF NOT EXISTS financial_settings (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,

  -- الوضع الحالي
  cash_in_hand DECIMAL(12,3) DEFAULT 0,
  bank_balance DECIMAL(12,3) DEFAULT 0,
  other_assets DECIMAL(12,3) DEFAULT 0,

  -- الدخل
  monthly_salary DECIMAL(12,3) DEFAULT 0,
  avg_freelance DECIMAL(12,3) DEFAULT 0,

  -- المصروفات
  rent DECIMAL(12,3) DEFAULT 0,
  food DECIMAL(12,3) DEFAULT 0,
  transport DECIMAL(12,3) DEFAULT 0,
  bills DECIMAL(12,3) DEFAULT 0,
  entertainment DECIMAL(12,3) DEFAULT 0,
  misc DECIMAL(12,3) DEFAULT 0,

  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now(),

  UNIQUE(user_id)
);

-- جدول الأهداف المالية
CREATE TABLE IF NOT EXISTS financial_goals (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  name TEXT NOT NULL,
  target_amount DECIMAL(12,3) NOT NULL,
  sort_order INT DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- جدول سجلات الأشهر (لتتبع التغييرات الفعلية)
CREATE TABLE IF NOT EXISTS monthly_records (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  record_month DATE NOT NULL, -- أول يوم من الشهر
  actual_income DECIMAL(12,3),
  actual_expenses DECIMAL(12,3),
  balance_snapshot DECIMAL(12,3),
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT now(),
  UNIQUE(user_id, record_month)
);

-- Row Level Security (حماية البيانات - كل مستخدم يرى بياناته فقط)
ALTER TABLE financial_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE financial_goals ENABLE ROW LEVEL SECURITY;
ALTER TABLE monthly_records ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users see own settings" ON financial_settings
  FOR ALL USING (auth.uid() = user_id);

CREATE POLICY "Users see own goals" ON financial_goals
  FOR ALL USING (auth.uid() = user_id);

CREATE POLICY "Users see own records" ON monthly_records
  FOR ALL USING (auth.uid() = user_id);

-- تحديث updated_at تلقائياً
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN NEW.updated_at = now(); RETURN NEW; END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_settings_updated_at
  BEFORE UPDATE ON financial_settings
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER update_goals_updated_at
  BEFORE UPDATE ON financial_goals
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();
