# Learn-ETCS packet detail upgrade

Copy `lib/packet_details.dart` to your repository's `lib` folder.

In `lib/main.dart` add:

```dart
import 'packet_details.dart';
```

In your packet list `ListTile`, replace its `onTap` callback with:

```dart
onTap: () {
  final number = int.tryParse(items[i].id.replaceFirst('P', ''));
  PacketInfo? info;
  for (final packet in packetCatalog) {
    if (packet.number == number) {
      info = packet;
      break;
    }
  }
  if (info == null) return;
  Navigator.push(context, MaterialPageRoute(
    builder: (_) => PacketDetailScreen(packet: info!, baseline: baseline),
  ));
},
```

Apply this callback to the `ListTile` used for the **Packets** tab, not to other lesson categories. The detail screen provides direction, purpose, fields to study, scenario and checklist for 20 representative packets. It does not provide exact normative field layouts, bit lengths, or all ETCS packets.

Authoritative editions:
- https://www.era.europa.eu/era-folder/archived-set-specifications-3-etcs-b3-r2-gsm-r-b1
- https://www.era.europa.eu/era-folder/1-ccs-tsi-appendix-mandatory-specifications-etcs-b4-r1-rmr-gsm-r-b1-mr1-frmcs-b0-ato-b1
