import 'package:flutter/material.dart';

// Educational summaries. Check exact fields, bit lengths and applicability
// against the selected official SUBSET-026 edition before engineering use.
class PacketInfo {
  final int number;
  final String name, direction, purpose, fieldGuide, scenario, checks;
  const PacketInfo(this.number, this.name, this.direction, this.purpose,
      this.fieldGuide, this.scenario, this.checks);
}

const packetCatalog = <PacketInfo>[
  PacketInfo(0, 'Position Report', 'Train to track', 'Reports the train position relative to a balise group, including train state information.', 'Study NID_LRBG, D_LRBG, Q_DIRLRBG, Q_DLRBG, L_DOUBTOVER, L_DOUBTUNDER, Q_LENGTH, L_TRAIN, V_TRAIN, Q_DIRTRAIN, M_MODE and M_LEVEL. Check conditional fields in the official edition.', 'After passing a balise group, onboard ETCS updates its reference and reports position to the RBC.', 'Check reference group, direction, uncertainty, mode and level.'),
  PacketInfo(1, 'Position Report Based on Two Balise Groups', 'Train to track', 'Position report using two balise group references.', 'Study both references and uncertainty information in the selected SRS.', 'Onboard ETCS reports position with two relevant balise group references.', 'Compare the position references with Packet 0.'),
  PacketInfo(3, 'National Values', 'Track to train', 'Provides national values influencing defined ETCS behaviour.', 'Study validity area, national value identifiers and parameter values.', 'Train enters an area with a different national value set.', 'Review scope, validity and supervision impact.'),
  PacketInfo(5, 'Linking', 'Track to train', 'Identifies expected balise groups and linking information.', 'Study linking distances, balise identifiers, orientation and reactions.', 'Train expects the next balise group at a specified location.', 'Review missed and unexpected balise group handling.'),
  PacketInfo(12, 'Level 1 Movement Authority', 'Track to train', 'Provides Movement Authority information for Level 1.', 'Study MA sections, end of authority and applicable conditional data.', 'Balise telegram conveys an updated authority.', 'Separate authority limit and speed supervision.'),
  PacketInfo(15, 'Level 2/3 Movement Authority', 'Track to train', 'Provides Movement Authority information for radio-based ETCS operation.', 'Study MA section structure, end of authority, danger point and overlap concepts.', 'RBC sends updated authority to the train.', 'Review authority validity and supervised targets.'),
  PacketInfo(21, 'Gradient Profile', 'Track to train', 'Provides gradient profile information.', 'Study gradient direction, magnitude and distance sections.', 'A downhill gradient changes braking supervision assumptions.', 'Check gradient sign and distance references.'),
  PacketInfo(27, 'International Static Speed Profile', 'Track to train', 'Provides static speed profile information.', 'Study speed values, locations and train categories.', 'Train approaches a permanent speed reduction.', 'Differentiate static and temporary restrictions.'),
  PacketInfo(41, 'Level Transition Order', 'Track to train', 'Orders a transition between ETCS levels.', 'Study target level, transition distance and related conditions.', 'Train approaches a boundary between ETCS environments.', 'Distinguish order from completed transition.'),
  PacketInfo(42, 'Session Management', 'Track to train', 'Provides radio session management information.', 'Study RBC contact information and session parameters.', 'Onboard system prepares a radio session.', 'Review session prerequisites.'),
  PacketInfo(44, 'Data for Applications Outside ETCS', 'Track to train', 'Carries non-ETCS application data.', 'Study application identifier and payload boundaries.', 'Trackside sends application-specific data.', 'Do not interpret the payload as ETCS control data.'),
  PacketInfo(65, 'Temporary Speed Restriction', 'Track to train', 'Conveys a temporary speed restriction.', 'Study start, length, speed and restriction identifier.', 'A worksite requires a temporary speed reduction.', 'Review validity and revocation.'),
  PacketInfo(68, 'Track Condition', 'Track to train', 'Provides track condition information.', 'Study condition type and location.', 'A track condition is reported ahead of the train.', 'Review driver and onboard responses.'),
  PacketInfo(70, 'Route Suitability Data', 'Track to train', 'Provides route suitability information.', 'Study route characteristics and applicability.', 'Train enters a route with specific compatibility constraints.', 'Check train and route attributes.'),
  PacketInfo(71, 'Adhesion Factor', 'Track to train', 'Conveys adhesion information.', 'Study adhesion factor and applicable location.', 'Low adhesion affects braking considerations.', 'Review influence on supervision.'),
  PacketInfo(72, 'Plain Text Messages', 'Track to train', 'Provides plain text message information.', 'Study text, start and end display conditions.', 'DMI presents an operational message.', 'Review acknowledgement and display conditions.'),
  PacketInfo(79, 'Geographical Position Information', 'Track to train', 'Conveys geographic reference information.', 'Study geographic reference data.', 'Train receives geographical context.', 'Distinguish geographic and safe train position.'),
  PacketInfo(80, 'Mode Profile', 'Track to train', 'Provides a mode profile.', 'Study mode profile conditions and distance.', 'Trackside defines a forthcoming mode-related profile.', 'Distinguish mode profile from a transition order.'),
  PacketInfo(90, 'Track Ahead Free up to Level Transition Location', 'Track to train', 'Provides track-ahead-free information in a level transition context.', 'Study transition location and applicable conditions.', 'Train approaches a level transition boundary.', 'Review operational conditions.'),
  PacketInfo(131, 'RBC Transition Order', 'Track to train', 'Provides RBC transition order information.', 'Study RBC identifiers and transition parameters.', 'Train moves between RBC control areas.', 'Review handover continuity.'),
];

class PacketDetailScreen extends StatelessWidget {
  final PacketInfo packet;
  final String baseline;
  const PacketDetailScreen({super.key, required this.packet, required this.baseline});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('Packet ${packet.number}')),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      Text(packet.name, style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 10),
      Chip(label: Text(packet.direction)),
      _section('PURPOSE', packet.purpose),
      _section('FIELDS AND STRUCTURE TO STUDY', packet.fieldGuide),
      _section('PRACTICAL SCENARIO', packet.scenario),
      _section('ENGINEERING CHECKLIST', packet.checks),
      _section('REFERENCE', 'SUBSET-026 Chapter 7. Selected edition: $baseline.'),
      _section('VERIFICATION', 'Learning summary only. Exact field order, bit lengths, conditions and baseline differences require official edition-specific verification.'),
    ]),
  );

  Widget _section(String heading, String text) => Padding(
    padding: const EdgeInsets.only(top: 18),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(heading, style: const TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Text(text, style: const TextStyle(fontSize: 16, height: 1.5)),
    ]),
  );
}
