import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nexa_ui/nexa_ui.dart';

import '../support/pump.dart';

void main() {
  testWidgets('MyAvatar renders every type and tap calls onTap', (
    tester,
  ) async {
    var taps = 0;
    await pumpApp(
      tester,
      Wrap(
        children: [
          for (final size in MyAvatarSize.values)
            for (final shape in MyAvatarShape.values) ...[
              MyAvatar(type: MyAvatarType.icon, size: size, shape: shape),
              MyAvatar(
                size: size,
                shape: shape,
                avatar: Icons.person,
                placeholder: Icons.person_outline,
              ),
              MyAvatar(
                type: MyAvatarType.initials,
                initials: 'AB',
                size: size,
                shape: shape,
              ),
            ],
          MyAvatar(
            type: MyAvatarType.icon,
            icon: Icons.tag_faces,
            onTap: () => taps++,
          ),
          for (final direction in Axis.values) ...[
            MyAvatar(
              type: MyAvatarType.display,
              direction: direction,
              avatars: const [Icons.person, Icons.person, Icons.person],
              infoText: '+5',
            ),
            const MyAvatar(
              type: MyAvatarType.display,
              avatars: [Icons.person, Icons.person],
              infoWidget: Text('info'),
            ),
            MyAvatar(
              type: MyAvatarType.operation,
              direction: direction,
              icon: Icons.group_add,
              avatars: const [Icons.person, Icons.person],
              onTap: () => taps++,
            ),
          ],
          const MyAvatar(type: MyAvatarType.operation),
          const MyAvatar(type: MyAvatarType.display),
        ],
      ),
      size: const Size(1200, 2000),
    );
    expect(find.text('AB'), findsNWidgets(6));
    await tester.tap(find.byIcon(Icons.tag_faces));
    expect(taps, 1);
    await tester.tap(find.byIcon(Icons.group_add).first);
    expect(taps, 2);
    await disposeApp(tester);
  });

  testWidgets('MyBadge shows counts, caps at maxCount, hides zero', (
    tester,
  ) async {
    await pumpApp(
      tester,
      Wrap(
        children: [
          const MyBadge(MyBadgeType.redPoint),
          const MyBadge(MyBadgeType.message, count: 8),
          const MyBadge(MyBadgeType.message, count: 120),
          const MyBadge(
            MyBadgeType.message,
            count: 15,
            size: MyBadgeSize.large,
            maxCount: 10,
          ),
          const MyBadge(MyBadgeType.message, count: 0, showZero: false),
          const MyBadge(MyBadgeType.bubble, message: 'new'),
          const MyBadge(MyBadgeType.square, count: 3),
          const MyBadge(
            MyBadgeType.square,
            message: 'hot',
            border: MyBadgeBorder.small,
          ),
          const MyBadge(MyBadgeType.subscript, message: 'NEW'),
          const MyBadgeWrapper(
            badge: MyBadge(MyBadgeType.message, count: 4),
            top: -4,
            right: -4,
            width: 40,
            height: 40,
            child: Icon(Icons.mail),
          ),
          const MyBadgeWrapper(child: Text('no badge')),
          const MyBanner(
            label: 'Left',
            child: SizedBox(width: 120, height: 60),
          ),
          const MyBanner(
            label: 'Right',
            position: MyBannerPosition.topRight,
            bannerColor: Colors.green,
            labelColor: Colors.white,
            child: SizedBox(width: 120, height: 60),
          ),
        ],
      ),
      size: const Size(1200, 1200),
    );
    expect(find.text('8'), findsOneWidget);
    expect(find.text('99+'), findsOneWidget);
    expect(find.text('10+'), findsOneWidget);
    expect(find.text('0'), findsNothing);
    expect(find.text('new'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('no badge'), findsOneWidget);
    expect(find.text('Left'), findsOneWidget);
    expect(const MyBadgeConfig().badge.type, MyBadgeType.redPoint);
    await disposeApp(tester);
  });
}
