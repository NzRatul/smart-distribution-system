// AppData - the in-memory "database".
//
// Every screen reads and writes data only through this class. When you add
// Firebase later, replace the contents of these methods and keep the screens.


class AppData {
  static const int lowStockLimit = 50;

  static int _productCounter = 7;
  static int _orderCounter = 101;

  static String newProductId() => 'P-${_productCounter++}';
  static final List<Map<String, String>> shops = [];
  // ---------------------------------------------------------------- products
  static final List<Map<String, dynamic>> products = [
    {'id': 'P-1', 'name': 'Coca-Cola 500ml', 'price': 40.0, 'stock': 500},
    {'id': 'P-2', 'name': 'Sprite 500ml', 'price': 40.0, 'stock': 400},
    {'id': 'P-3', 'name': 'Pran Juice', 'price': 25.0, 'stock': 300},
    {'id': 'P-4', 'name': 'Mineral Water', 'price': 20.0, 'stock': 600},
    {'id': 'P-5', 'name': 'Chips', 'price': 15.0, 'stock': 700},
    {'id': 'P-6', 'name': 'Biscuits', 'price': 30.0, 'stock': 350},
  ];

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
  static final List<Map<String, String>> distributors = [];
  static void addDistributor({
    required String name,
    required String phone,
    required String area,
    required String email,
    required String password,
  }) {
    distributors.add({
      'name': name,
      'phone': phone,
      'area': area,
      'status': 'Active',
    });
    users.add({
      'email': email.toLowerCase(),
      'password': password,
      'role': 'distributor',
      'name': name,
    });
  }

  // ------------------------------------------------------------------- login
  // Demo accounts (replace with Firebase Authentication later)
 static final List<Map<String, String>> users = [
  {
    'email': 'company@demo.com',
    'password': '123456',
    'role': 'company',
    'name': 'Company Admin',
  },
];

  static Map<String, String>? currentUser;

  static String get currentName => currentUser?['name'] ?? 'Distributor';

  // Returns null on success, or an error message
  static String? login(String email, String password, String role) {
    final matches = users.where((user) {
      return user['email'] == email.toLowerCase() &&
          user['password'] == password &&
          user['role'] == role;
    }).toList();

    if (matches.isEmpty) {
      return 'Wrong email, password or role';
    }

    if (role == 'distributor') {
      for (final distributor in distributors) {
        if (distributor['name'] == matches.first['name'] &&
            distributor['status'] == 'Inactive') {
          return 'This account is inactive. Please contact the company.';
        }
      }
    }

    currentUser = matches.first;
    return null;
  }

  static void logout() {
    currentUser = null;
  }

  // ------------------------------------------------------------------ orders
  static final List<Map<String, dynamic>> orders = [];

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
    String? distributor,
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

    orders.insert(0, {
      'id': id,
      'distributor': distributor ?? currentName,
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

  // -------------------------------------------------------------- analytics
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

  // ----------------------------------------------------------------- demo data
  // A few sample orders so the dashboards and charts are not empty
  // during a demo or viva. Remove the call in main() to start empty.
  static void seedDemoData() {
    if (orders.isNotEmpty) return;

    _seed('Hasan Distributor', 'New Market Store', {'P-1': 60, 'P-5': 80}, 'Delivered', 9);
    _seed('Karim Distributor', 'Rahim Store', {'P-1': 80, 'P-2': 50, 'P-4': 60}, 'Delivered', 7);
    _seed('Karim Distributor', 'Mina Store', {'P-1': 45, 'P-3': 40}, 'Delivered', 5);
    _seed('Hasan Distributor', 'Bhai Bhai Store', {'P-5': 70, 'P-6': 40}, 'Approved', 3);
    _seed('Karim Distributor', 'Rahim Store', {'P-2': 30, 'P-3': 25}, 'Declined', 2);
    _seed('Karim Distributor', 'Mina Store', {'P-1': 35, 'P-4': 40, 'P-6': 20}, 'Pending', 1);
    _seed('Hasan Distributor', 'New Market Store', {'P-3': 50, 'P-5': 60}, 'Pending', 0);
  }

  static void _seed(
    String distributor,
    String shop,
    Map<String, int> quantities,
    String status,
    int daysAgo,
  ) {
    addOrder(shop: shop, quantities: quantities, distributor: distributor);

    final order = orders.first;
    order['date'] = DateTime.now()
        .subtract(Duration(days: daysAgo))
        .toString()
        .substring(0, 10);

    if (status != 'Pending') updateOrderStatus(order, status);
  }
}