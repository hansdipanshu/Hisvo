import 'package:flutter/material.dart';

import '../../data/country_dial_codes.dart';
import '../../../../core/theme/app_text_styles.dart';

class CountryCodeField extends StatelessWidget {
  const CountryCodeField({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final CountryDialCode value;
  final ValueChanged<CountryDialCode> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<CountryDialCode>(
      value: value,
      decoration: const InputDecoration(
        labelText: 'Country',
        isDense: true,
      ),
      items: [
        for (final c in CountryDialCode.defaults)
          DropdownMenuItem(
            value: c,
            child: Text('${c.name} (${c.dialCode})', style: AppTextStyles.body()),
          ),
      ],
      onChanged: (c) {
        if (c != null) onChanged(c);
      },
    );
  }
}