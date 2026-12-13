import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:katchny/core/utils/routes_manger.dart';
import 'package:katchny/database_manger/model/user_dm.dart';

void main() {
  test('Edit Profile returns the Boolean result expected by Settings', () {
    final previousUser = UserDm.currentUser;
    addTearDown(() => UserDm.currentUser = previousUser);
    const settings = RouteSettings(name: RoutesManger.editProfile);

    UserDm.currentUser = UserDm(
      id: 'client-id',
      firstName: 'Test',
      lastName: 'Client',
      email: 'client@example.com',
    );
    expect(RoutesManger.router(settings), isA<MaterialPageRoute<bool>>());

    UserDm.currentUser = null;
    expect(RoutesManger.router(settings), isA<MaterialPageRoute<bool>>());
  });

  test('New profiles start as clients and require personal information', () {
    final profile = UserDm(
      id: 'client-id',
      firstName: 'Test',
      lastName: 'Client',
      email: 'client@example.com',
    );

    final restored = UserDm.fromFireStore(profile.toFireStore());
    expect(restored.role, UserDm.roleClient);
    expect(restored.needsPersonalInfo, isTrue);
    expect(RoutesManger.homeFor(restored), RoutesManger.home);
  });

  test('Stored coach and admin roles resolve to their own routes', () {
    final profile = UserDm(
      id: 'staff-id',
      firstName: 'Test',
      lastName: 'Staff',
      email: 'staff@example.com',
      role: UserDm.roleCoach,
    );

    expect(RoutesManger.homeFor(profile), RoutesManger.coachHome);
    profile.role = UserDm.roleAdmin;
    expect(RoutesManger.homeFor(profile), RoutesManger.adminHome);
  });
}
