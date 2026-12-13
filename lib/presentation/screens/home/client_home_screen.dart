import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:katchny/config/app_styles.dart';
import 'package:katchny/core/utils/assets_manger.dart';
import 'package:katchny/core/utils/colors_manger.dart';
import 'package:katchny/core/utils/routes_manger.dart';
import 'package:katchny/database_manger/model/booking_dm.dart';
import 'package:katchny/database_manger/model/coach_dm.dart';
import 'package:katchny/database_manger/model/sport_dm.dart';
import 'package:katchny/database_manger/model/user_dm.dart';
import 'package:katchny/presentation/screens/home/home_coach_card.dart';
import 'package:katchny/presentation/screens/widgets/catalog_photo.dart';
import 'package:katchny/presentation/screens/widgets/detail_panel.dart';
import 'package:katchny/presentation/screens/widgets/feature_card.dart';

class ClientHomeScreen extends StatefulWidget {
  const ClientHomeScreen({
    super.key,
    required this.profile,
    required this.onOpenSettings,
    required this.onOpenCoaches,
  });

  final UserDm profile;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenCoaches;

  @override
  State<ClientHomeScreen> createState() => _ClientHomeScreenState();
}

class _ClientHomeScreenState extends State<ClientHomeScreen> {
  late final Stream<List<CoachDm>> _coaches;
  late final Stream<List<SportDm>> _sports;
  late final Stream<List<BookingDm>> _bookings;
  String _search = '';

  @override
  void initState() {
    super.initState();
    final firestore = FirebaseFirestore.instance;
    _coaches = firestore
        .collection(CoachDm.collectionName)
        .where('approved', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CoachDm.fromFireStore(doc.data()))
            .toList()
          ..sort((first, second) => first.name.compareTo(second.name)));
    _sports = firestore
        .collection(SportDm.collectionName)
        .orderBy('name')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => SportDm.fromFireStore(doc.data()))
            .toList());
    _bookings = firestore
        .collection(BookingDm.collectionName)
        .where('client_id', isEqualTo: widget.profile.id)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BookingDm.fromFireStore(doc.data()))
            .toList()
          ..sort((first, second) => first.startsAt.compareTo(second.startsAt)));
  }

  bool _matches(String text) =>
      _search.split(RegExp(r'\s+')).every(text.toLowerCase().contains);

  void _openBookings() => Navigator.pushNamed(context, RoutesManger.myBookings);

  @override
  Widget build(BuildContext context) {
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: REdgeInsets.fromLTRB(16, 16, 16, 82),
      children: [
        _greeting(),
        SizedBox(height: 14.h),
        TextField(
          onChanged: (value) =>
              setState(() => _search = value.trim().toLowerCase()),
          style: AppStyles.body,
          decoration: InputDecoration(
            hintText: 'Search by sport, coach or location',
            hintStyle: AppStyles.subtitle,
            prefixIcon: const Icon(Icons.search, color: ColorsManger.grey),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.r),
              borderSide: const BorderSide(color: ColorsManger.border),
            ),
            border:
                OutlineInputBorder(borderRadius: BorderRadius.circular(10.r)),
          ),
        ),
        SizedBox(height: 14.h),
        if (_search.isEmpty) _nextSession() else _sportsResults(),
        SizedBox(height: 18.h),
        Row(
          children: [
            Expanded(
                child: Text(_search.isEmpty ? 'Explore coaches' : 'Coaches',
                    style: AppStyles.title)),
            if (_search.isEmpty)
              TextButton(
                  onPressed: widget.onOpenCoaches,
                  child: const Text('See all')),
          ],
        ),
        SizedBox(height: 8.h),
        _coachResults(),
      ],
    );
  }

  Widget _greeting() {
    final hour = DateTime.now().hour;
    final greeting = switch (hour) {
      < 12 => 'Good morning',
      < 18 => 'Good afternoon',
      _ => 'Good evening',
    };
    final profile = widget.profile;
    final firstName = profile.firstName.trim();
    final initial =
        firstName.isEmpty ? 'K' : firstName.characters.first.toUpperCase();

    return Row(children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(greeting, style: AppStyles.title),
          if (firstName.isNotEmpty)
            Text(firstName,
                style:
                    AppStyles.title.copyWith(color: const Color(0xFFAE86FF))),
          SizedBox(height: 5.h),
          Text('Small steps. Big results.', style: AppStyles.subtitle),
        ]),
      ),
      IconButton(
        onPressed: _openBookings,
        tooltip: 'My bookings',
        icon: const Icon(Icons.event_note_outlined, color: ColorsManger.grey),
      ),
      IconButton(
        onPressed: widget.onOpenSettings,
        tooltip: 'Account settings',
        icon: ClipOval(
          child: SizedBox.square(
            dimension: 44.r,
            child: CatalogPhoto(
              remoteUrl: profile.photoUrl ?? '',
              assetPath: null,
              placeholder: ColoredBox(
                color: ColorsManger.card,
                child: Center(child: Text(initial, style: AppStyles.label)),
              ),
            ),
          ),
        ),
      ),
    ]);
  }

  Widget _nextSession() {
    return StreamBuilder<List<BookingDm>>(
      stream: _bookings,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return DetailPanel(
              child: Text('Could not load your bookings.',
                  style: AppStyles.subtitle));
        }
        if (!snapshot.hasData) {
          return const DetailPanel(child: LinearProgressIndicator());
        }
        final now = DateTime.now();
        final next = snapshot.data!
            .where((booking) => booking.startsAt.isAfter(now))
            .firstOrNull;
        if (next == null) {
          return DetailPanel(
            child: Row(children: [
              const Icon(Icons.event_available_outlined,
                  color: ColorsManger.primary),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('No upcoming sessions', style: AppStyles.label),
                      Text('Find a coach to book your first session.',
                          style: AppStyles.subtitle),
                    ]),
              ),
              IconButton(
                  onPressed: widget.onOpenCoaches,
                  tooltip: 'Browse coaches',
                  icon: const Icon(Icons.chevron_right)),
            ]),
          );
        }
        final date = next.startsAt.toLocal();
        return DetailPanel(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Next session',
                style: AppStyles.link.copyWith(color: const Color(0xFFAE86FF))),
            SizedBox(height: 10.h),
            Row(children: [
              Container(
                padding: REdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  color: ColorsManger.primary,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Column(children: [
                  Text(DateFormat.d().format(date),
                      style: AppStyles.screenTitle),
                  Text(DateFormat.MMM().format(date).toUpperCase(),
                      style: AppStyles.label),
                ]),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          next.coachName.isEmpty
                              ? 'Coaching session'
                              : 'Session with ${next.coachName}',
                          style: AppStyles.label),
                      SizedBox(height: 4.h),
                      Text(DateFormat.EEEE().add_jm().format(date),
                          style: AppStyles.subtitle),
                    ]),
              ),
            ]),
            SizedBox(height: 8.h),
            const Divider(color: ColorsManger.border),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                  onPressed: _openBookings, child: const Text('View bookings')),
            ),
          ]),
        );
      },
    );
  }

  Widget _sportsResults() => StreamBuilder<List<SportDm>>(
        stream: _sports,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Text('Could not load sports.', style: AppStyles.subtitle);
          }
          final sports = snapshot.data;
          if (sports == null) return const LinearProgressIndicator();
          final results = sports.where((sport) =>
              _matches('${sport.name} ${sport.category} ${sport.level}'));
          return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Sports', style: AppStyles.title),
                SizedBox(height: 8.h),
                if (results.isEmpty)
                  Text('No matching sports.', style: AppStyles.subtitle),
                for (final sport in results)
                  Padding(
                    padding: REdgeInsets.only(bottom: 8),
                    child: FeatureCard(
                      title: sport.name,
                      subtitle: '${sport.category} · ${sport.level}',
                      imageUrl: sport.imageUrl,
                      assetPath: AssetsManger.sportPhoto(sport.id),
                      onTap: () => Navigator.pushNamed(
                          context, RoutesManger.sportDetails,
                          arguments: sport),
                    ),
                  ),
              ]);
        },
      );

  Widget _coachResults() => StreamBuilder<List<CoachDm>>(
        stream: _coaches,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Text('Could not load coaches.', style: AppStyles.subtitle);
          }
          final coaches = snapshot.data;
          if (coaches == null) return const LinearProgressIndicator();
          final results = _search.isEmpty
              ? coaches.take(5)
              : coaches.where((coach) => _matches(
                  '${coach.name} ${coach.specialty} ${coach.location}'));
          if (results.isEmpty) {
            return Text('No matching coaches.', style: AppStyles.subtitle);
          }
          return Column(children: [
            for (final coach in results)
              Padding(
                padding: REdgeInsets.only(bottom: 10),
                child: HomeCoachCard(
                  coach: coach,
                  onOpen: () => Navigator.pushNamed(
                      context, RoutesManger.coachDetails,
                      arguments: coach),
                ),
              ),
          ]);
        },
      );
}
