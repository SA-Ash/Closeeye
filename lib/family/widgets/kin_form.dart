import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../auth/dial_codes.dart';
import '../../auth/widgets/phone_field.dart';
import '../../setup/widgets/field_block.dart';
import '../../setup/widgets/plain_field.dart';
import '../../theme/fonts.dart';
import '../../theme/sizes.dart';
import '../kin.dart';
import 'role_chips.dart';

class KinForm extends StatelessWidget {
  const KinForm({
    super.key,
    required this.name,
    required this.phone,
    required this.code,
    required this.kin,
    required this.onKin,
    required this.onCode,
    required this.onSubmit,
    this.helper,
  });

  final TextEditingController name;
  final TextEditingController phone;
  final DialCode code;
  final Kin? kin;
  final ValueChanged<Kin> onKin;
  final ValueChanged<DialCode> onCode;
  final VoidCallback onSubmit;
  final String? helper;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const Text('THEIR ROLE', style: Fonts.label),
        const SizedBox(height: Sizes.labelGap + 2),
        RoleChips(
          value: kin,
          onPick: (Kin k) {
            HapticFeedback.selectionClick();
            onKin(k);
          },
        ),
        const SizedBox(height: Sizes.blockGap),
        FieldBlock(
          label: 'THEIR NAME',
          child: PlainField(ctrl: name, hint: 'e.g. Amma'),
        ),
        const SizedBox(height: Sizes.blockGap),
        PhoneField(
          ctrl: phone,
          label: 'THEIR PHONE NUMBER',
          helper: helper,
          onSubmit: onSubmit,
          code: code,
          onCode: onCode,
        ),
      ],
    );
  }
}
