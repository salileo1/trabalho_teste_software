import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:redline_motors/models/car.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

typedef PickImagesFn = Future<List<LocalImage>> Function();
typedef UploadImagesFn = Future<List<String>> Function(
  String carId,
  List<LocalImage> images,
);
typedef GenerateIdFn = String Function();

class LocalImage {
  final Uint8List bytes;
  final String name;
  LocalImage({required this.bytes, required this.name});
}

class AddCarDialog extends StatefulWidget {
  const AddCarDialog({
    super.key,
    this.pickImagesFn,
    this.uploadImagesFn,
    this.generateIdFn,
    this.onSaved,
  });

  final PickImagesFn? pickImagesFn;
  final UploadImagesFn? uploadImagesFn;
  final GenerateIdFn? generateIdFn;

  final void Function(Car car)? onSaved;

  @override
  State<AddCarDialog> createState() => _AddCarDialogState();
}

class _AddCarDialogState extends State<AddCarDialog> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();

  final _brand = TextEditingController();
  final _model = TextEditingController();
  final _year = TextEditingController(text: '${DateTime.now().year}');
  final _price = TextEditingController(text: '100000');
  final _trans = TextEditingController(text: 'Automático');
  final _fuel = TextEditingController(text: 'Flex');
  final _description = TextEditingController();
  final _tagsText = TextEditingController();

  final _scroll = ScrollController();

  final List<_LocalImage> _pickedImages = [];

  bool _processing = false;

  static const Color certaRed = Color(0xFFE53E3E);
  static const Color certaDarkBg = Color(0xFF1A1A1A);
  static const Color certaGray = Color(0xFF2D2D2D);
  static const Color certaLightGray = Color(0xFF4A4A4A);
  static const Color certaWhite = Color(0xFFFFFFFF);

  @override
  void dispose() {
    _brand.dispose();
    _model.dispose();
    _year.dispose();
    _price.dispose();
    _trans.dispose();
    _fuel.dispose();
    _description.dispose();
    _tagsText.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _removeImageAt(int index) {
    setState(() {
      _pickedImages.removeAt(index);
    });
  }

  Future<List<String>> _uploadSelectedImages(String carId) async {
    if (_pickedImages.isEmpty) return const [];

    final storage = FirebaseStorage.instance;
    final List<String> urls = [];

    for (int i = 0; i < _pickedImages.length; i++) {
      final img = _pickedImages[i];
      final path = '${DateTime.now().millisecondsSinceEpoch}_$i.jpg';

      final ref = storage.ref(path);
      final metadata = SettableMetadata(
        contentType: 'image/jpeg',
        customMetadata: {
          'source': kIsWeb ? 'web' : 'mobile',
          'filename': img.name,
        },
      );

      await ref.putData(img.bytes, metadata);
      final downloadUrl = await ref.getDownloadURL();
      urls.add(downloadUrl);
    }
    return urls;
  }

  Future<void> _onSave() async {
    if (!_form.currentState!.validate()) return;

    setState(() => _processing = true);
    try {
      final tags = _tagsText.text
          .split(',')
          .map((t) => t.trim())
          .where((t) => t.isNotEmpty)
          .toList();

      final carId = widget.generateIdFn != null
          ? widget.generateIdFn!()
          : FirebaseFirestore.instance.collection('cars').doc().id;

      final photoUrls = await _uploadSelectedImages(carId);

      final newCar = Car(
        id: carId,
        brand: _brand.text.trim(),
        model: _model.text.trim(),
        year: int.parse(_year.text),
        price: double.parse(_price.text),
        transmission: _trans.text.trim(),
        fuel: _fuel.text.trim(),
        description:
            _description.text.trim().isEmpty ? null : _description.text.trim(),
        tags: tags,
        photoUrl: photoUrls.isNotEmpty ? photoUrls.first : null,
        photoUrls: photoUrls,
      );

      if (!mounted) return;
      if (widget.onSaved != null) {
        widget.onSaved!(newCar);
      } else {
        Navigator.pop(context, newCar);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao salvar: $e')),
      );
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final maxDialogWidth = size.width >= 1000 ? 920.0 : size.width * 0.96;
    final maxDialogHeight = size.height * 0.9;

    return Dialog(
      backgroundColor: certaDarkBg,
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: certaRed.withOpacity(0.3), width: 1),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxDialogWidth,
          maxHeight: maxDialogHeight,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [certaDarkBg, certaGray.withOpacity(0.8)],
            ),
          ),
          child: Scrollbar(
            controller: _scroll,
            thumbVisibility: true,
            radius: const Radius.circular(999),
            child: SingleChildScrollView(
              controller: _scroll,
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: certaRed,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'CARROS',
                          style: TextStyle(
                            color: certaWhite,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Text(
                          'Cadastrar Novo Veículo',
                          style: TextStyle(
                            color: certaWhite,
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close, color: certaWhite),
                        style: IconButton.styleFrom(
                          backgroundColor: certaGray,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Container(
                    height: 2,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          certaRed,
                          certaRed.withOpacity(0.3),
                          Colors.transparent
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Form(
                    key: _form,
                    child: LayoutBuilder(
                      builder: (context, c) {
                        final innerW = c.maxWidth;
                        int crossAxisCount = 2;
                        if (innerW < 680) crossAxisCount = 1;

                        final grid = SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 16 / 3.8,
                        );

                        return Column(
                          children: [
                            GridView(
                              gridDelegate: grid,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              children: [
                                _buildStyledTextField(
                                  controller: _brand,
                                  label: 'Marca',
                                  icon: Icons.directions_car,
                                  validator: (v) => (v == null || v.isEmpty)
                                      ? 'Informe a marca'
                                      : null,
                                ),
                                _buildStyledTextField(
                                  controller: _model,
                                  label: 'Modelo',
                                  icon: Icons.model_training,
                                  validator: (v) => (v == null || v.isEmpty)
                                      ? 'Informe o modelo'
                                      : null,
                                ),
                                _buildStyledTextField(
                                  controller: _year,
                                  label: 'Ano',
                                  icon: Icons.calendar_today,
                                  keyboardType: TextInputType.number,
                                  validator: (v) {
                                    final y = int.tryParse(v ?? '');
                                    if (y == null || y < 1980 || y > 2100) {
                                      return 'Ano inválido';
                                    }
                                    return null;
                                  },
                                ),
                                _buildStyledTextField(
                                  controller: _price,
                                  label: 'Preço R\$',
                                  icon: Icons.attach_money,
                                  keyboardType: TextInputType.number,
                                  validator: (v) {
                                    final p = double.tryParse(v ?? '');
                                    if (p == null || p <= 0)
                                      return 'Preço inválido';
                                    return null;
                                  },
                                ),
                                _buildStyledTextField(
                                  controller: _trans,
                                  label: 'Câmbio',
                                  icon: Icons.settings,
                                ),
                                _buildStyledTextField(
                                  controller: _fuel,
                                  label: 'Combustível',
                                  icon: Icons.local_gas_station,
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            LayoutBuilder(
                              builder: (context, l) {
                                final narrow = l.maxWidth < 720;
                                if (narrow) {
                                  return Column(
                                    children: [
                                      _buildStyledTextField(
                                        controller: _description,
                                        label: 'Descrição',
                                        icon: Icons.description,
                                        hintText:
                                            'Ex.: Revisões em dia, laudo aprovado, único dono...',
                                        maxLines: 4,
                                      ),
                                      const SizedBox(height: 16),
                                      _buildStyledTextField(
                                        controller: _tagsText,
                                        label: 'Tags',
                                        icon: Icons.tag,
                                        hintText:
                                            'Ex.: blindado, automático, teto solar',
                                        helperText: 'Separe por vírgula',
                                      ),
                                    ],
                                  );
                                }
                                return Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 2,
                                      child: _buildStyledTextField(
                                        controller: _description,
                                        label: 'Descrição',
                                        icon: Icons.description,
                                        hintText:
                                            'Ex.: Revisões em dia, laudo aprovado, único dono...',
                                        maxLines: 4,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: _buildStyledTextField(
                                        controller: _tagsText,
                                        label: 'Tags',
                                        icon: Icons.tag,
                                        hintText:
                                            'Ex.: blindado, automático, teto solar',
                                        helperText: 'Separe por vírgula',
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                            const SizedBox(height: 24),
                            _buildPhotosBlock(),
                            const SizedBox(height: 32),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildStyledButton(
                                    onPressed: () => Navigator.pop(context),
                                    text: 'Cancelar',
                                    isSecondary: true,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _buildStyledButton(
                                    onPressed: _processing ? null : _onSave,
                                    text: _processing
                                        ? 'Salvando...'
                                        : 'Salvar Veículo',
                                    isSecondary: false,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhotosBlock() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: certaGray.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: certaRed.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.photo_camera, color: certaRed),
              SizedBox(width: 8),
              Text(
                'Fotos do Veículo',
                style: TextStyle(
                  color: certaWhite,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Grade de previews
          if (_pickedImages.isNotEmpty)
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _pickedImages.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1,
              ),
              itemBuilder: (context, i) {
                final img = _pickedImages[i];
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.memory(img.bytes, fit: BoxFit.cover),
                    ),
                    Positioned(
                      top: 6,
                      right: 6,
                      child: InkWell(
                        onTap: () => _removeImageAt(i),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(Icons.close,
                              color: Colors.white, size: 18),
                        ),
                      ),
                    ),
                  ],
                );
              },
            )
          else
            Container(
              height: 120,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: certaLightGray.withOpacity(0.3),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: certaRed.withOpacity(0.5),
                  width: 2,
                ),
              ),
              child: const Text(
                'Nenhuma foto selecionada',
                style: TextStyle(color: certaWhite, fontSize: 14),
              ),
            ),

          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildStyledTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hintText,
    String? helperText,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(color: certaWhite),
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        helperText: helperText,
        prefixIcon: Icon(icon, color: certaRed),
        labelStyle: TextStyle(color: certaWhite.withOpacity(0.8)),
        hintStyle: TextStyle(color: certaWhite.withOpacity(0.5)),
        helperStyle:
            TextStyle(color: certaWhite.withOpacity(0.6), fontSize: 12),
        filled: true,
        fillColor: certaGray.withOpacity(0.6),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: certaLightGray),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: certaLightGray.withOpacity(0.5)),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: certaRed, width: 2),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: Colors.redAccent, width: 2),
        ),
        focusedErrorBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: Colors.redAccent, width: 2),
        ),
      ),
    );
  }

  Widget _buildStyledButton({
    required VoidCallback? onPressed,
    required String text,
    required bool isSecondary,
  }) {
    return SizedBox(
      height: 50,
      child: isSecondary
          ? OutlinedButton(
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(
                foregroundColor: certaWhite,
                side: const BorderSide(color: certaRed, width: 2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                backgroundColor: Colors.transparent,
              ),
              child: Text(
                text,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            )
          : ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: certaRed,
                foregroundColor: certaWhite,
                elevation: 4,
                shadowColor: certaRed.withOpacity(0.4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                disabledBackgroundColor: certaGray,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_processing)
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(certaWhite),
                      ),
                    )
                  else
                    const Icon(Icons.save, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    text,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
    );
  }
}

class _LocalImage {
  final Uint8List bytes;
  final String name;
  _LocalImage({required this.bytes, required this.name});
}
