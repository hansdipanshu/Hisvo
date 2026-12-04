import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/flow_scaffold.dart';

/// Hindi + English Firebase Phone OTP setup — fixes “operation not allowed” / no SMS.
class AuthSetupHelpScreen extends StatelessWidget {
  const AuthSetupHelpScreen({super.key});

  static const _sha1 = '02:9A:60:BF:BF:60:58:07:1E:33:44:93:7B:4B:E9:29:E6:63:17:45';
  static const _sha256 =
      '23:D2:65:B6:88:E3:7D:4F:6D:83:ED:57:D5:F7:6B:F3:9A:F9:EE:2D:72:F4:5B:B7:DF:50:E6:5E:74:F3:CA:E2';
  static const _console =
      'https://console.firebase.google.com/project/hisvo-6241d/authentication/providers';

  @override
  Widget build(BuildContext context) {
    return FlowScaffold(
      title: 'OTP सेटअप',
      subtitle: 'Firebase project: hisvo-6241d',
      body: ListView(
        children: [
          Text('OTP क्यों नहीं आ रहा?', style: AppTextStyles.screenHeading()),
          const SizedBox(height: 8),
          Text(
            'आपके फोन पर SMS तब तक नहीं भेजा जाएगा जब तक Firebase Console में Phone + India region + SHA keys ON नहीं हों। '
            'ऐप सही है — Firebase server request reject कर रहा है।',
            style: AppTextStyles.bodySecondary(),
          ),
          const SizedBox(height: AppDimensions.lg),
          _stepCard(
            context,
            '१',
            'Phone और Email चालू करें',
            'Firebase Console → Authentication → Sign-in method\n'
            '• Phone → Enable\n'
            '• Email/Password → Enable\n\n'
            'लिंक (कॉपी करके ब्राउज़र में खोलें):\n$_console',
          ),
          const SizedBox(height: 12),
          _stepCard(
            context,
            '२',
            'India SMS region allow करें',
            'Authentication → Settings → SMS region policy\n'
            '• Allow list में India (IN) जोड़ें\n\n'
            'यही error fix करता है: “SMS unable to be sent until this region enabled”',
          ),
          const SizedBox(height: 12),
          _stepCard(
            context,
            '३',
            'SHA fingerprints जोड़ें',
            'Project settings → Android app com.hisvo.hisvo\n'
            'नीचे SHA-1 और SHA-256 add करें, फिर नया google-services.json download करके android/app/ में रखें।',
            extra: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _copyRow(context, 'SHA-1', _sha1),
                const SizedBox(height: 8),
                _copyRow(context, 'SHA-256', _sha256),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _stepCard(
            context,
            '४',
            'तुरंत टेस्ट (बिना SMS के)',
            'Sign-in method → Phone → Phone numbers for testing\n'
            '• Number: +918743822882\n'
            '• Test OTP code: 123456\n\n'
            'App में वही नंबर डालें → OTP screen पर 123456 लिखें → account बनेगा।',
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(LucideIcons.save, size: 22),
                    const SizedBox(width: 8),
                    Text('Login save', style: AppTextStyles.cardHeading()),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'OTP verify होने के बाद User ID + password इस फोन पर save हो जाते हैं। '
                  'अगली बार Create account के बिना Sign in कर सकते हैं (फिर भी login पर OTP लगेगा — India में)।',
                  style: AppTextStyles.bodySecondary(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'सेटअप के बाद: flutter clean → app दोबारा install करें।',
            style: AppTextStyles.bodySecondary().copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _stepCard(
    BuildContext context,
    String numeral,
    String title,
    String body, {
    Widget? extra,
  }) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$numeral. $title', style: AppTextStyles.cardHeading()),
          const SizedBox(height: 8),
          SelectableText(body, style: AppTextStyles.bodySecondary()),
          if (extra != null) ...[const SizedBox(height: 12), extra],
        ],
      ),
    );
  }

  Widget _copyRow(BuildContext context, String label, String value) {
    return Row(
      children: [
        Expanded(
          child: SelectableText('$label:\n$value', style: AppTextStyles.bodySecondary().copyWith(fontSize: 11)),
        ),
        IconButton(
          icon: const Icon(LucideIcons.copy, size: 18),
          onPressed: () {
            Clipboard.setData(ClipboardData(text: value));
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$label copied')));
          },
        ),
      ],
    );
  }
}