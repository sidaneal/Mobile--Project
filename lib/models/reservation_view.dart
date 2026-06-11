import 'app_user.dart';
import 'menu_package.dart';
import 'reservation.dart';

class ReservationView {
  ReservationView(
      this.reservation,
      this.package,
      this.user,
      );

  final Reservation reservation;
  final MenuPackage package;
  final AppUser user;
}
