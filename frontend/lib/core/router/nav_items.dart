import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/auth/user.dart';

class NavItem {
  const NavItem(this.label, this.icon, this.path);

  final String label;
  final IconData icon;
  final String path;
}

const _items = {
  Role.patient: [
    NavItem('Dashboard', Icons.dashboard_outlined, '/patient'),
    NavItem('Find doctors', Icons.search, '/patient/doctors'),
    NavItem('Appointments', Icons.event_outlined, '/patient/appointments'),
    NavItem(
      'Prescriptions',
      Icons.receipt_long_outlined,
      '/patient/prescriptions',
    ),
    NavItem('Pharmacy', Icons.local_pharmacy_outlined, '/patient/pharmacy'),
    NavItem('Lab tests', Icons.science_outlined, '/patient/lab'),
    NavItem('Profile', Icons.person_outline, '/patient/profile'),
  ],
  Role.doctor: [
    NavItem('Dashboard', Icons.dashboard_outlined, '/doctor'),
    NavItem("Today's queue", Icons.people_outline, '/doctor/queue'),
    NavItem('Appointments', Icons.event_outlined, '/doctor/appointments'),
    NavItem(
      'Prescriptions',
      Icons.receipt_long_outlined,
      '/doctor/prescriptions',
    ),
    NavItem('Lab tests', Icons.science_outlined, '/doctor/lab'),
    NavItem('Profile', Icons.person_outline, '/doctor/profile'),
  ],
  Role.pharmacist: [
    NavItem('Dashboard', Icons.dashboard_outlined, '/pharmacy'),
    NavItem('Medicines', Icons.medication_outlined, '/pharmacy/medicines'),
    NavItem('Orders', Icons.shopping_bag_outlined, '/pharmacy/orders'),
    NavItem('Profile', Icons.person_outline, '/pharmacy/profile'),
  ],
  Role.admin: [
    NavItem('Overview', Icons.dashboard_outlined, '/admin'),
    NavItem('Doctors', Icons.medical_services_outlined, '/admin/doctors'),
    NavItem('Patients', Icons.people_outline, '/admin/patients'),
    NavItem('Appointments', Icons.event_outlined, '/admin/appointments'),
    NavItem(
      'Prescriptions',
      Icons.receipt_long_outlined,
      '/admin/prescriptions',
    ),
    NavItem('Medicines', Icons.medication_outlined, '/admin/medicines'),
    NavItem('Orders', Icons.shopping_bag_outlined, '/admin/orders'),
    NavItem('Lab tests', Icons.science_outlined, '/admin/lab'),
    NavItem('Profile', Icons.person_outline, '/admin/profile'),
  ],
};

List<NavItem> navItemsFor(Role role) => _items[role]!;

int selectedNavIndex(List<NavItem> items, String location) {
  for (var i = items.length - 1; i > 0; i--) {
    final path = items[i].path;
    if (location == path || location.startsWith('$path/')) return i;
  }
  return 0;
}
