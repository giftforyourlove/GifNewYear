// เปลี่ยนชื่อไฟล์นี้เป็น config.js แล้วใส่ค่าจาก Supabase Project Settings > API
// Anon/Publishable key ใช้ในเว็บได้เมื่อเปิด Row Level Security และตั้ง Policies ตาม schema.sql
window.TARIKA_CONFIG = {
  SUPABASE_URL: 'https://YOUR_PROJECT.supabase.co',
  SUPABASE_ANON_KEY: 'YOUR_SUPABASE_ANON_KEY'
};
