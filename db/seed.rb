require 'dotenv/load'
require_relative '../models/user'
require_relative '../lib/database'

# Setup database tables
begin
  Database.setup
  puts "Tabel database berhasil diinisialisasi."
rescue => e
  puts "Error setup: #{e.message}"
end

# Buat akun admin default
begin
  User.create('admin', 'admin123')
  puts "Akun admin berhasil dibuat!"
  puts "Username: admin"
  puts "Password: admin123"
rescue => e
  puts "Error seeding admin: #{e.message}"
  puts "Mungkin akun admin sudah ada."
end