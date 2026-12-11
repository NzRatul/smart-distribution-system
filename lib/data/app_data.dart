class AppData {
  static const int lowStockLimit = 50;

  static int _productCounter = 1;
  static int _orderCounter = 101;
  static int _companyCounter = 1;

  // ----------------------------------------------------- raw data (all companies)
  static final List<Map<String, String>> companies = []; // {id, name}
  static final List<Map<String, String>> users = [];
  static final List<Map<String, dynamic>> _allProducts = [];
  static final List<Map<String, String>> _allShops = [];
  static final List<Map<String, String>> _allDistributors = [];
  static final List<Map<String, dynamic>> _allOrders = [];

  // ------------------------------------------------------------ current user
  static Map<String, String>? currentUser;

  static String get currentName => currentUser?['name'] ?? '';

  static String get companyId => currentUser?['companyId'] ?? '';

  static String get companyName {
    for (final company in companies) {
      if (company['id'] == companyId) return company['name'] ?? '';
    }
    return '';
  }

  // ---------------------------------------------------------- sign up / login
  // Company sign up. Returns null on success (and logs the company in),
  // or an error message.
  static String? registerCompany({
    required String companyName,
    required String email,
    required String password,
  }) {
    final cleanEmail = email.trim().toLowerCase();
    final cleanName = companyName.trim();

    if (users.any((user) => user['email'] == cleanEmail)) {
      return 'This email is already registered';
    }
    if (companies.any(
      (company) => company['name']!.toLowerCase() == cleanName.toLowerCase(),
    )) {
      return 'A company with this name already exists';
    }

    final id = 'C-${_companyCounter++}';
    companies.add({'id': id, 'name': cleanName});

    final user = {
      'email': cleanEmail,
      'password': password,
      'role': 'company',
      'name': cleanName,
      'companyId': id,
    };
    users.add(user);
    currentUser = user;
    return null;
  }

  // Returns null on success, or an error message
  static String? login(String email, String password, String role) {
    final matches = users.where((user) {
      return user['email'] == email.trim().toLowerCase() &&
          user['password'] == password &&
          user['role'] == role;
    }).toList();

    if (matches.isEmpty) {
      return 'Wrong email, password or role';
    }

    final user = matches.first;

    if (role == 'distributor') {
      for (final distributor in _allDistributors) {
        if (distributor['companyId'] == user['companyId'] &&
            distributor['name'] == user['name'] &&
            distributor['status'] == 'Inactive') {
          return 'This account is inactive. Please contact the company.';
        }
      }
    }

    currentUser = user;
    return null;
  }

  static void logout() {
    currentUser = null;
  }

  // ---------------------------------------------------------------- products
  static List<Map<String, dynamic>> get products {
    return _allProducts.where((p) => p['companyId'] == companyId).toList();
  }

  static void addProduct({
    required String name,
    required double price,
    required int stock,
  }) {
    _allProducts.add({
      'id': 'P-${_productCounter++}',
      'companyId': companyId,
      'name': name,
      'price': price,
      'stock': stock,
    });
  }

  static void removeProduct(Map<String, dynamic> product) {
    _allProducts.remove(product);
  }

  static Map<String, dynamic>? findProduct(String id) {
    for (final product in products) {
      if (product['id'] == id) return product;
    }
    return null;
  }

  static List<Map<String, dynamic>> get lowStockProducts {
    return products
        .where((product) => (product['stock'] as int) < lowStockLimit)
        .toList();
  }

  // ------------------------------------------------------------------- shops
  static List<Map<String, String>> get shops {
    return _allShops.where((s) => s['companyId'] == companyId).toList();
  }

  // [data] = name, owner, phone, address
  static void addShop(Map<String, String> data) {
    _allShops.add({...data, 'companyId': companyId});
  }

  static void removeShop(Map<String, String> shop) {
    _allShops.remove(shop);
  }

  // ------------------------------------------------------------ distributors
  static List<Map<String, String>> get distributors {
    return _allDistributors.where((d) => d['companyId'] == companyId).toList();
  }

  // Adds the distributor to the logged-in company and creates their login
  static void addDistributor({
    required String name,
    required String phone,
    required String area,
    required String email,
    required String password,
  }) {
    _allDistributors.add({
      'name': name,
      'phone': phone,
      'area': area,
      'status': 'Active',
      'companyId': companyId,
    });
    users.add({
      'email': email.trim().toLowerCase(),
      'password': password,
      'role': 'distributor',
      'name': name,
      'companyId': companyId,
    });
  }

  // ------------------------------------------------------------------ orders
  // Orders of the logged-in user's company
  static List<Map<String, dynamic>> get orders {
    return _allOrders.where((o) => o['companyId'] == companyId).toList();
  }

  // Orders of the logged-in distributor
  static List<Map<String, dynamic>> get myOrders {
    return orders.where((order) => order['distributor'] == currentName).toList();
  }

  // Orders that count as real sales (not declined / cancelled)
  static List<Map<String, dynamic>> get validOrders {
    return orders.where((order) {
      return order['status'] != 'Declined' && order['status'] != 'Cancelled';
    }).toList();
  }

  static int countByStatus(String status) {
    return orders.where((order) => order['status'] == status).length;
  }

  static double get totalSales {
    return validOrders.fold<double>(
      0,
      (sum, order) => sum + (order['amount'] as num).toDouble(),
    );
  }

  // Submit a new order. Returns the new order id.
  // [quantities] maps product id -> quantity.
  static String addOrder({
    required String shop,
    required Map<String, int> quantities,
    String note = '',
  }) {
    if (quantities.isEmpty) {
      throw Exception('Select at least one product');
    }

    // 1) Validate stock before changing anything
    for (final entry in quantities.entries) {
      final product = findProduct(entry.key);

      if (product == null) {
        throw Exception('A selected product is no longer available');
      }
      if (entry.value <= 0 || entry.value > (product['stock'] as int)) {
        throw Exception(
          'Invalid quantity or insufficient stock for ${product['name']}',
        );
      }
    }

    // 2) Copy the products into the order, reduce stock, calculate totals
    final List<Map<String, dynamic>> items = [];
    int itemCount = 0;
    double total = 0;

    for (final entry in quantities.entries) {
      final product = findProduct(entry.key)!;
      final price = (product['price'] as num).toDouble();

      items.add({
        'id': product['id'],
        'name': product['name'],
        'price': price,
        'qty': entry.value,
      });

      product['stock'] = (product['stock'] as int) - entry.value;
      itemCount += entry.value;
      total += price * entry.value;
    }

    // 3) Save the order
    final id = 'ORD-${_orderCounter++}';

    _allOrders.insert(0, {
      'id': id,
      'companyId': companyId,
      'distributor': currentName,
      'shop': shop,
      'items': itemCount,
      'amount': total,
      'status': 'Pending',
      'date': DateTime.now().toString().substring(0, 10),
      'note': note,
      'products': items,
    });

    return id;
  }

  // Change an order's status. Declined / cancelled orders give their
  // quantities back to the stock (only once).
  static void updateOrderStatus(Map<String, dynamic> order, String newStatus) {
    final oldStatus = order['status'] as String;
    if (oldStatus == newStatus) return;

    final releasesStock = newStatus == 'Declined' || newStatus == 'Cancelled';
    final alreadyReleased =
        oldStatus == 'Declined' || oldStatus == 'Cancelled';

    if (releasesStock && !alreadyReleased) {
      for (final item in order['products'] as List) {
        final product = findProduct(item['id'] as String);
        if (product != null) {
          product['stock'] = (product['stock'] as int) + (item['qty'] as int);
        }
      }
    }

    order['status'] = newStatus;
  }

  // --------------------------------------------------------------- analytics
  static Map<String, int> unitsSoldByProduct() {
    final result = <String, int>{};

    for (final order in validOrders) {
      for (final item in order['products'] as List) {
        final name = item['name'] as String;
        result[name] = (result[name] ?? 0) + (item['qty'] as int);
      }
    }
    return result;
  }

  static Map<String, double> revenueByShop() {
    final result = <String, double>{};

    for (final order in validOrders) {
      final shop = order['shop'] as String;
      result[shop] = (result[shop] ?? 0) + (order['amount'] as num).toDouble();
    }
    return result;
  }
}