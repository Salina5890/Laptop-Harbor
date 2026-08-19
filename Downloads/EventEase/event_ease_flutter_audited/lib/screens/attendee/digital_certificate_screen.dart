import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../data/models/models.dart';
import '../../services/data_service.dart';
import '../../state/navigation_controller.dart';
import '../../widgets/buttons.dart';
import '../../widgets/digital_certificate.dart';


class DigitalCertificateScreen extends StatefulWidget {
  const DigitalCertificateScreen({super.key});

  @override
  State<DigitalCertificateScreen> createState() => _DigitalCertificateScreenState();
}

class _DigitalCertificateScreenState extends State<DigitalCertificateScreen> {
  Registration? _registration;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    final id = Get.find<NavigationController>().screenParams['registrationId'];
    if (id != null) {
      DataService.instance.getRegistrationById(id).then((reg) {
        if (!mounted) return;
        setState(() {
          _registration = reg;
          _loading = false;
        });
      });
    } else {
      _loading = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final nav = Get.find<NavigationController>();

    if (_loading) {
      return Container(color: AppColors.screenBg, alignment: Alignment.center, child: const CircularProgressIndicator(color: AppColors.forest));
    }

    final reg = _registration;
    if (reg == null) {
      return Container(
        color: AppColors.screenBg,
        alignment: Alignment.center,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Certificate not found.', style: AppText.body(size: 13, weight: FontWeight.w700, color: AppColors.stone800)),
          const SizedBox(height: 12),
          AppButton.primary(label: 'Go Back', onPressed: nav.goBack),
        ]),
      );
    }

    return Container(
      color: AppColors.screenBg,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 20),
        child: DigitalCertificate(registration: reg, onBack: nav.goBack),
      ),
    );
  }
}
