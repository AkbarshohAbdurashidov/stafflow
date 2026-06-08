class Shift {
  final int id;
  final String name;
  final String startTime;
  final String endTime;
  final String? description;

  const Shift({
    required this.id,
    required this.name,
    required this.startTime,
    required this.endTime,
    this.description,
  });
}
