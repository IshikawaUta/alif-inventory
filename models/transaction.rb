require_relative '../lib/database'

class Transaction
  attr_reader :id, :item_id, :item_name, :type, :quantity, :transaction_date, :notes, :created_at

  def initialize(attributes = {})
    @id = attributes['id']
    @item_id = attributes['item_id']
    @item_name = attributes['item_name'] # Joined from items table
    @type = attributes['type']
    @quantity = attributes['quantity']
    @transaction_date = attributes['transaction_date']
    @notes = attributes['notes']
    @created_at = attributes['created_at']
  end

  def self.all(filters = {}, limit: nil, offset: nil)
    sql = "SELECT t.*, i.name as item_name FROM transactions t JOIN items i ON t.item_id = i.id WHERE 1=1"
    params = []

    if filters[:search] && !filters[:search].empty?
      sql += " AND i.name LIKE ?"
      params << "%#{filters[:search]}%"
    end

    if filters[:year] && !filters[:year].empty?
      sql += " AND YEAR(t.transaction_date) = ?"
      params << filters[:year]
    end

    if filters[:month] && !filters[:month].empty?
      sql += " AND MONTH(t.transaction_date) = ?"
      params << filters[:month]
    end

    if filters[:day] && !filters[:day].empty?
      sql += " AND DAY(t.transaction_date) = ?"
      params << filters[:day]
    end

    sql += " ORDER BY t.transaction_date DESC, t.created_at DESC"
    
    if limit
      sql += " LIMIT ?"
      params << limit
    end

    if offset
      sql += " OFFSET ?"
      params << offset
    end
    
    results = Database.query(sql, params)
    results.map { |row| new(row) }
  end

  def self.count_all(filters = {})
    sql = "SELECT COUNT(*) as total FROM transactions t JOIN items i ON t.item_id = i.id WHERE 1=1"
    params = []

    if filters[:search] && !filters[:search].empty?
      sql += " AND i.name LIKE ?"
      params << "%#{filters[:search]}%"
    end

    if filters[:year] && !filters[:year].empty?
      sql += " AND YEAR(t.transaction_date) = ?"
      params << filters[:year]
    end

    if filters[:month] && !filters[:month].empty?
      sql += " AND MONTH(t.transaction_date) = ?"
      params << filters[:month]
    end

    if filters[:day] && !filters[:day].empty?
      sql += " AND DAY(t.transaction_date) = ?"
      params << filters[:day]
    end
    
    results = Database.query(sql, params)
    results.first['total']
  end

  def self.create_many(items_data, common_params)
    Database.client.query("START TRANSACTION")
    begin
      items_data.each do |item|
        next if item['item_id'].to_i == 0
        
        # 1. Simpan Log Transaksi
        Database.query(
          "INSERT INTO transactions (item_id, type, quantity, transaction_date, notes) VALUES (?, ?, ?, ?, ?)",
          [item['item_id'].to_i, item['type'], item['quantity'].to_i, common_params[:transaction_date], common_params[:notes]]
        )

        # 2. Update Stok di tabel items
        operator = (item['type'] == 'masuk' ? '+' : '-')
        Database.query(
          "UPDATE items SET quantity = quantity #{operator} ? WHERE id = ?",
          [item['quantity'].to_i, item['item_id'].to_i]
        )
      end

      Database.client.query("COMMIT")
      true
    rescue => e
      Database.client.query("ROLLBACK")
      raise e
    end
  end
end