class Appointment {
  final int id;
  final String name;
  final int phone;
  final String date;
  final String time_choice;
  final String dent_choice;
  final String service_choice;

  Appointment({
    required this.id,
    required this.name,
    required this.phone,
    required this.date,
    required this.time_choice,
    required this.dent_choice,
    required this.service_choice,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'],
      name: json['name'],
      phone: json['phone'],
      date: json['date'],
      time_choice: json['time_choice'],
      dent_choice: json['dent_choice'],
      service_choice: json['service_choice'],
    );
  }
}
