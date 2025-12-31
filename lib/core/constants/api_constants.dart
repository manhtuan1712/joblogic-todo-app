class ApiConstants {
  static const String baseUrl = 'http://localhost:3000';

  // To Call endpoints
  static const String personsToCall = '/persons';

  // To Buy endpoints
  static const String itemsToBuy = '/items-to-buy';

  // Sync endpoints
  static const String syncItems = '/sync';

  // Timeouts
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // Pagination
  static const int defaultPageSize = 10;
}
