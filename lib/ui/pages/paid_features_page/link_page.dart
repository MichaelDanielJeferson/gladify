import 'package:flutter/material.dart';
import 'w_s_p_f_p/ai_description.dart';
import '../../widgets/button/btn_icon.dart';
import '../../widgets/box_input/textfield.dart';
import '../../widgets/text/app_text_style.dart';
import '../../widgets/button/btn_primary.dart';

class LinkPage extends StatefulWidget{
  final VoidCallback? onPressed;

  const LinkPage({
    super.key,
    this.onPressed
  });

  @override
  _LinkState createState() => _LinkState();
}

class _LinkState extends State<LinkPage>{
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController linkController = TextEditingController();
  String? errorText;

  bool isValidUrl(String value) {
    final uri = Uri.tryParse(value);
    return uri != null &&
        uri.hasScheme &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  @override
  void dispose() {
    linkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: BtnIcon(
          onPressed: widget.onPressed!,
          icon: Icons.arrow_back
        )
      ),
      body: Form(
        key: _formKey,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          padding: EdgeInsets.only(left: 20, right: 20, top: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Target Iklan.', style: AppTextStyle.text15bold),
              const SizedBox(height: 20),
              AiDescription(icon: true, noSize: true, descriptions: 'Lebih banyak audiens'),
              const SizedBox(height: 20),
              AiDescription(icon: true, noSize: true, descriptions: 'Lebih banyak pengikut'),
              const SizedBox(height: 20),
              AiDescription(noSize: true, descriptions: 'Tambahkan tautan !!'),
              const SizedBox(height: 20),
              CustomTextField(
                hintText: 'https://',
                controller: linkController,
                isUrl: true,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Masukkan URL';
                  }
                  final uri = Uri.tryParse(value.trim());
                  if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
                    return 'URL tidak valid';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              BtnPrimary(
                text: 'Lanjutkan',
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    debugPrint(
                      'URL valid: ${linkController.text}',
                    );
                  }
                },
              )
            ],
          ),
        )
      )
    );
  }
}