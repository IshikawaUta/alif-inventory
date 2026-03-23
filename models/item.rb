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

  def self.all
    results = Database.query("SELECT * FROM items ORDER BY created_at DESC")
    results.map { |row| new(row) }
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