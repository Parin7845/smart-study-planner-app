class DummyData {
  static final List<Map<String, dynamic>> studySessions = [
    {
      'id': '1',
      'subject': 'Mathematics',
      'topic': 'Calculus',
      'durationInMinutes': 120,
      'date': DateTime.now().subtract(const Duration(days: 1)),
      'completed': true,
    },
    {
      'id': '2',
      'subject': 'Physics',
      'topic': 'Thermodynamics',
      'durationInMinutes': 90,
      'date': DateTime.now(),
      'completed': false,
    },
  ];
}
