require 'mysql2'
require 'dotenv/load'

module Database
  def self.client
    @client ||= Mysql2::Client.new(
      host: ENV['DB_HOST'] || 'localhost',
      username: ENV['DB_USER'],
      password: ENV['DB_PASS'],
      database: ENV['DB_NAME']
    )
  end

  def self.query(sql, params = [])
    statement = client.prepare(sql)
    statement.execute(*(params))
  end

  def self.setup
    query("CREATE TABLE IF NOT EXISTS users (
      id INT AUTO_INCREMENT PRIMARY KEY,
      username VARCHAR(50) UNIQUE NOT NULL,
      password_hash VARCHAR(255) NOT NULL,
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    )")

    query("CREATE TABLE IF NOT EXISTS items (
      id INT AUTO_INCREMENT PRIMARY KEY,
      name VARCHAR(100) NOT NULL,
      description TEXT,
      quantity INT DEFAULT 0,
      price DECIMAL(10, 2) DEFAULT 0.00,
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
    )")

    query("CREATE TABLE IF NOT EXISTS transactions (
      id INT AUTO_INCREMENT PRIMARY KEY,
      item_id INT NOT NULL,
      type ENUM('masuk', 'keluar') NOT NULL,
      quantity INT NOT NULL,
      transaction_date DATE NOT NULL,
      notes TEXT,
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (item_id) REFERENCES items(id) ON DELETE CASCADE
    )")
  end
end