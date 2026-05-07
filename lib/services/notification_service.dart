class NotificationService {
  static final NotificationService _instance = NotificationService._();
  static NotificationService get instance => _instance;

  NotificationService._();

  Future<void> init() async {
    // Mocked for Web compatibility
    print('Notification Service Initialized');
  }

  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    print('🔔 NOTIFICATION: $title - $body');
  }

  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    print('🕒 SCHEDULED NOTIFICATION for $scheduledDate: $title - $body');
  }
}
