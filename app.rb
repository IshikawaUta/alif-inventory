require 'rack'
require 'erb'
require 'dotenv/load'
require_relative 'lib/database'
require_relative 'models/user'
require_relative 'models/item'
require_relative 'models/transaction'

class App
  def call(env)
    request = Rack::Request.new(env)
    @session = env['rack.session'] || {}

    case request.path
    when '/'
      redirect_to('/dashboard')
    when '/login'
      if @session[:user_id]
        redirect_to('/dashboard')
      elsif request.post?
        handle_login(request)
      else
        render_view('login', layout: false)
      end
    when '/logout'
      @session.clear
      redirect_to('/login')
    when '/dashboard'
      protected_route do
        @search_query = request.params['q']
        @current_page = [1, request.params['page'].to_i].max
        @per_page = 10
        @offset = (@current_page - 1) * @per_page

        @items = Item.all(search: @search_query, limit: @per_page, offset: @offset)
        @total_items = Item.count(search: @search_query)
        @total_pages = (@total_items.to_f / @per_page).ceil
        
        # Untuk statistik ringkasan, tetap ambil semua item tanpa limit (atau hitung ulang)
        @all_items_stats = Item.all
        
        render_view('dashboard', title: 'Dashboard')
      end
    when '/items/add'
      protected_route do
        if request.post?
          Item.create(
            name: request.params['name'],
            description: request.params['description'],
            quantity: request.params['quantity'].to_i,
            price: request.params['price'].to_f
          )
          redirect_to('/dashboard')
        else
          render_view('item_form', title: 'Tambah Barang')
        end
      end
    when %r{^/items/edit/(\d+)$}
      id = $1.to_i
      protected_route do
        if request.post?
          Item.update(id, 
            name: request.params['name'],
            description: request.params['description'],
            quantity: request.params['quantity'].to_i,
            price: request.params['price'].to_f
          )
          redirect_to('/dashboard')
        else
          @item = Item.find(id)
          render_view('item_form', title: 'Edit Barang')
        end
      end
    when '/transactions/new'
      protected_route do
        if request.post?
          begin
            # Rack mengurai input items[][item_id] menjadi array
            transaction_items = request.params['items']
            common_params = {
              transaction_date: request.params['transaction_date'],
              notes: request.params['notes']
            }
            
            Transaction.create_many(transaction_items, common_params)
            redirect_to('/transactions/history')
          rescue => e
            @error = "Gagal mencatat transaksi: #{e.message}"
            @items = Item.all
            render_view('transaction_form', title: 'Catat Barang Masuk/Keluar')
          end
        else
          @items = Item.all
          render_view('transaction_form', title: 'Catat Barang Masuk/Keluar')
        end
      end
    when '/transactions/history'
      protected_route do
        @search_query = request.params['q']
        @current_page = [1, request.params['page'].to_i].max
        @per_page = 10
        @offset = (@current_page - 1) * @per_page

        @filters = {
          search: @search_query,
          year: request.params['year'],
          month: request.params['month'],
          day: request.params['day']
        }
        
        @transactions = Transaction.all(@filters, limit: @per_page, offset: @offset)
        @total_transactions = Transaction.count_all(@filters)
        @total_pages = (@total_transactions.to_f / @per_page).ceil
        
        render_view('history', title: 'Riwayat Transaksi')
      end
    when %r{^/items/delete/(\d+)/?$}
      id = $1.to_i
      protected_route do
        Item.delete(id)
        redirect_to('/dashboard')
      end
    else
      [404, { 'Content-Type' => 'text/html' }, ['Page Not Found']]
    end
  end

  private

  def protected_route
    if @session[:user_id]
      yield
    else
      redirect_to('/login')
    end
  end

  def handle_login(request)
    user = User.authenticate(request.params['username'], request.params['password'])
    if user
      @session[:user_id] = user.id
      @session[:username] = user.username
      redirect_to('/dashboard')
    else
      @error = "Username atau Password salah!"
      render_view('login', layout: false)
    end
  end

  def render_view(view_name, layout: true, **locals)
    # Membuat variabel instance dari hash locals agar tersedia di ERB
    locals.each { |key, value| instance_variable_set("@#{key}", value) }
    
    template = File.read("views/#{view_name}.erb")
    @content = ERB.new(template).result(binding)
    
    if layout
      layout_template = File.read("views/layout.erb")
      final_output = ERB.new(layout_template).result(binding)
    else
      final_output = @content
    end

    [200, { 'Content-Type' => 'text/html' }, [final_output]]
  end

  def format_money(number)
    return "0" if number.nil?
    amount = number.to_f
    if amount == amount.to_i
      number_with_delimiter(amount.to_i)
    else
      parts = sprintf('%.2f', amount).split('.')
      "#{number_with_delimiter(parts[0])},#{parts[1]}"
    end
  end

  def number_with_delimiter(number)
    number.to_s.gsub(/(\d)(?=(\d{3})+(?!\d))/, "\\1.")
  end

  def redirect_to(path)
    [302, { 'Location' => path }, []]
  end
end