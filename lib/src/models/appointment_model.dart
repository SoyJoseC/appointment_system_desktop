class Appointment {
  final int id;
  final String name;
  final int phone;
  final String date;
  final String timeChoice;
  final String dentChoice;
  final String serviceChoice;

  Appointment({
    required this.id,
    required this.name,
    required this.phone,
    required this.date,
    required this.timeChoice,
    required this.dentChoice,
    required this.serviceChoice,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'],
      name: json['name'],
      phone: json['phone'],
      date: json['date'],
      timeChoice: json['time_choice'],
      dentChoice: json['dent_choice'],
      serviceChoice: json['service_choice'],
    );
  }

  // Define a method to convert an Appointment object to JSON
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phone': phone,
      'date': date,
      'time_choice': timeChoice,
      'dent_choice': dentChoice,
      'service_choice': serviceChoice,
    };
  }
}
