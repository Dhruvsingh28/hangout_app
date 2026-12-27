import 'package:hangout_project/core/utils/helper_functions/time_utils.dart';

import '../model/hangout_model.dart';

/// Demo feed. Start times are offsets from [now] so the list always looks
/// live, and the set covers every card state: plenty of room, last spot, full.
List<Hangout> sampleHangouts(DateTime now) {
  final base = TimeUtils.roundUp(now);

  Hangout seed({
    required String id,
    required String title,
    required String place,
    required int startsInMinutes,
    required int maxPeople,
    required String host,
    required int going,
  }) {
    final hostId = 'u_${host.toLowerCase()}';
    return Hangout(
      id: 'seed_$id',
      title: title,
      place: place,
      startsAt: base.add(Duration(minutes: startsInMinutes)),
      maxPeople: maxPeople,
      hostId: hostId,
      hostName: host,
      attendeeIds: [
        hostId,
        for (var i = 1; i < going; i++) '${hostId}_plus_$i',
      ],
    );
  }

  return [
    seed(
      id: 'chai',
      title: 'Chai break before the 5 pm lab',
      place: 'Nescafe, near Block C',
      startsInMinutes: 20,
      maxPeople: 5,
      host: 'Ishita',
      going: 3,
    ),
    seed(
      id: 'basketball',
      title: '3v3 basketball, need two more',
      place: 'Main court, sports complex',
      startsInMinutes: 45,
      maxPeople: 6,
      host: 'Kabir',
      going: 4,
    ),
    seed(
      id: 'dsa',
      title: 'DSA revision for tomorrow\'s quiz',
      place: 'Library, 2nd floor discussion room',
      startsInMinutes: 75,
      maxPeople: 4,
      host: 'Meera',
      going: 4,
    ),
    seed(
      id: 'badminton',
      title: 'Badminton doubles',
      place: 'Indoor court 2',
      startsInMinutes: 110,
      maxPeople: 4,
      host: 'Rohan',
      going: 3,
    ),
    seed(
      id: 'maggi',
      title: 'Maggi run',
      place: 'Night canteen',
      startsInMinutes: 150,
      maxPeople: 6,
      host: 'Aarav',
      going: 1,
    ),
    seed(
      id: 'walk',
      title: 'Evening walk around the lake',
      place: 'Meet at Gate 2',
      startsInMinutes: 200,
      maxPeople: 8,
      host: 'Sana',
      going: 2,
    ),
    seed(
      id: 'fifa',
      title: 'FIFA on the common room TV',
      place: 'H4 common room',
      startsInMinutes: 290,
      maxPeople: 6,
      host: 'Tanvi',
      going: 5,
    ),
  ];
}
