require 'bcrypt'
require_relative '../lib/database'

class User
  attr_reader :id, :username

  def initialize(attributes = {})
    @id = attributes['id']
    @username = attributes['username']
    @password_hash = attributes['password_hash']
  end

  def self.authenticate(username, password)
    results = Database.query("SELECT * FROM users WHERE username = ?", [username])
    return nil if results.count == 0

    user_data = results.first
    password_hash = BCrypt::Password.new(user_data['password_hash'])
    
    if password_hash == password
      new(user_data)
    else
      nil
    end
  end

  def self.create(username, password)
    password_hash = BCrypt::Password.create(password)
    Database.query("INSERT INTO users (username, password_hash) VALUES (?, ?)", [username, password_hash])
  end

  def self.find(id)
    results = Database.query("SELECT * FROM users WHERE id = ?", [id])
    return nil if results.count == 0
    new(results.first)
  end
end