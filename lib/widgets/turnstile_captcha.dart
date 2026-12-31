
import 'package:flutter/material.dart';
import 'package:cloudflare_turnstile/cloudflare_turnstile.dart';

const String turnstileSiteKey =
    '0x4AAAAAAHLROIx1F1Gtxs3Q';

const String turnstileBaseUrl =
    'https://poleposition-api.onrender.com';

class TurnstileCaptcha extends StatefulWidget {
  final ValueChanged<String> onTokenReceived;

  const TurnstileCaptcha({
    super.key,
    required this.onTokenReceived,
  });

  @override
  State<TurnstileCaptcha> createState() =>
      _TurnstileCaptchaState();
}

class _TurnstileCaptchaState extends State<TurnstileCaptcha> {
  String? token;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CloudflareTurnstile(
          siteKey: turnstileSiteKey,
          baseUrl: turnstileBaseUrl,
          options: TurnstileOptions(
            size: TurnstileSize.normal,
            theme: TurnstileTheme.dark,
            retryAutomatically: true,
          ),
          onTokenReceived: (value) {
            setState(() {
              token = value;
            });
            widget.onTokenReceived(value);
          },
          onTokenExpired: () {
            setState(() {
              token = null;
            });
            widget.onTokenReceived('');
          },
          onError: (error) {
            setState(() {
              token = null;
            });
            widget.onTokenReceived('');
            debugPrint('TURNSTILE ERROR: $error');
          },
        ),
      ],
    );
  }
}
