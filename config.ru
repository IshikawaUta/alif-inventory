require 'dotenv/load'
require 'rack/session/cookie'
require_relative 'app'
require_relative 'lib/database'

# Setup database tables
begin
  Database.setup
rescue => e
  puts "Gagal setup database: #{e.message}"
end

use Rack::Session::Cookie, 
    key: 'rack.session',
    path: '/',
    secret: ENV['SESSION_SECRET'] || 'change_me'

run App.new