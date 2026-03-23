require_relative '../lib/database'

class Item
  attr_reader :id, :name, :description, :quantity, :price

  def initialize(attributes = {})
    @id = attributes['id']
    @name = attributes['name']
    @description = attributes['description']
    @quantity = attributes['quantity']
    @price = attributes['price']
  end

  def self.all(search: nil, limit: nil, offset: nil)
    sql = "SELECT * FROM items"
    params = []
    
    if search && !search.empty?
      sql += " WHERE name LIKE ?"
      params << "%#{search}%"
    end
    
    sql += " ORDER BY created_at DESC"
    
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

  def self.count(search: nil)
    sql = "SELECT COUNT(*) as total FROM items"
    params = []
    
    if search && !search.empty?
      sql += " WHERE name LIKE ?"
      params << "%#{search}%"
    end
    
    results = Database.query(sql, params)
    results.first['total']
  end

  def self.find(id)
    results = Database.query("SELECT * FROM items WHERE id = ?", [id])
    return nil if results.count == 0
    new(results.first)
  end

  def self.create(params)
    Database.query(
      "INSERT INTO items (name, description, quantity, price) VALUES (?, ?, ?, ?)",
      [params[:name], params[:description], params[:quantity], params[:price]]
    )
  end

  def self.update(id, params)
    Database.query(
      "UPDATE items SET name = ?, description = ?, quantity = ?, price = ? WHERE id = ?",
      [params[:name], params[:description], params[:quantity], params[:price], id]
    )
  end

  def self.delete(id)
    Database.query("DELETE FROM items WHERE id = ?", [id])
  end
end