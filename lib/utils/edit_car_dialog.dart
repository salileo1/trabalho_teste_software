import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:redline_motors/app.dart';
import 'package:redline_motors/models/car.dart';

class EditCarDialog extends StatefulWidget {
  final Car car;
  const EditCarDialog({super.key, required this.car});

  @override
  State<EditCarDialog> createState() => _EditCarDialogState();
}

class _EditCarDialogState extends State<EditCarDialog> {
  final _form = GlobalKey<FormState>();

  late TextEditingController _brand;
  late TextEditingController _model;
  late TextEditingController _year;
  late TextEditingController _price;
  late TextEditingController _trans;
  late TextEditingController _fuel;
  late TextEditingController _description;
  late TextEditingController _tagsText;

  final _scroll = ScrollController();

  Uint8List? _photoPng;
  bool _processing = false;

  static const Color certaRed = Color(0xFFE53E3E);
  static const Color certaDarkBg = Color(0xFF1A1A1A);
  static const Color certaGray = Color(0xFF2D2D2D);
  static const Color certaLightGray = Color(0xFF4A4A4A);
  static const Color certaWhite = Color(0xFFFFFFFF);

  @override
  void initState() {
    super.initState();
    _brand = TextEditingController(text: widget.car.brand);
    _model = TextEditingController(text: widget.car.model);
    _year = TextEditingController(text: widget.car.year.toString());
    _price = TextEditingController(text: widget.car.price.toStringAsFixed(0));
    _trans = TextEditingController(text: widget.car.transmission);
    _fuel = TextEditingController(text: widget.car.fuel);
    _description = TextEditingController(text: widget.car.description ?? '');
    _tagsText = TextEditingController(
      text: (widget.car.tags).join(', '),
    );
  }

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
              colors: [
                certaDarkBg,
                certaGray.withOpacity(0.8),
              ],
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
                  // Cabeçalho CERTA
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
                          'Editar Veículo',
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

                  // Divisória
                  Container(
                    height: 2,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          certaRed,
                          certaRed.withOpacity(0.3),
                          Colors.transparent,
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
                                    if (p == null || p <= 0) {
                                      return 'Preço inválido';
                                    }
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

                                // Descrição (multilinha)
                                _buildStyledTextField(
                                  controller: _description,
                                  label: 'Descrição',
                                  icon: Icons.description,
                                  hintText:
                                      'Ex.: Revisões em dia, laudo aprovado, único dono...',
                                  maxLines: 4,
                                ),

                                // Tags CSV
                                _buildStyledTextField(
                                  controller: _tagsText,
                                  label: 'Tags',
                                  icon: Icons.tag,
                                  hintText:
                                      'Ex.: blindado, automático, teto solar',
                                  helperText: 'Separe por vírgula',
                                ),
                              ],
                            ),

                            const SizedBox(height: 16),

                            // Foto (mesma lógica; mantém imagem atual)
                            Container(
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
                                children: [
                                  Row(
                                    children: const [
                                      Icon(Icons.photo_camera, color: certaRed),
                                      SizedBox(width: 8),
                                      Text(
                                        'Foto do Veículo',
                                        style: TextStyle(
                                          color: certaWhite,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  if (_photoPng != null)
                                    Container(
                                      height: 120,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        image: DecorationImage(
                                          image: MemoryImage(_photoPng!),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    )
                                  else
                                    Container(
                                      height: 120,
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        color: certaLightGray.withOpacity(0.3),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: certaRed.withOpacity(0.5),
                                          width: 2,
                                        ),
                                      ),
                                      child: (widget.car.photoUrl != null &&
                                              widget.car.photoUrl!.isNotEmpty)
                                          ? ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              child: Image.network(
                                                widget.car.photoUrl!,
                                                fit: BoxFit.cover,
                                              ),
                                            )
                                          : Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: const [
                                                Icon(
                                                  Icons.add_photo_alternate,
                                                  size: 40,
                                                  color: certaRed,
                                                ),
                                                SizedBox(height: 8),
                                                Text(
                                                  'Clique para adicionar uma foto',
                                                  style: TextStyle(
                                                    color: certaWhite,
                                                    fontSize: 14,
                                                  ),
                                                ),
                                              ],
                                            ),
                                    ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 32),

                            // Botões (mesmo layout)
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
                                    onPressed: _processing
                                        ? null
                                        : () {
                                            if (_form.currentState!
                                                .validate()) {
                                              final tags = _tagsText.text
                                                  .split(',')
                                                  .map((t) => t.trim())
                                                  .where((t) => t.isNotEmpty)
                                                  .toList();

                                              final updatedCar = Car(
                                                id: widget.car.id,
                                                brand: _brand.text.trim(),
                                                model: _model.text.trim(),
                                                year: int.parse(_year.text),
                                                price:
                                                    double.parse(_price.text),
                                                transmission:
                                                    _trans.text.trim(),
                                                fuel: _fuel.text.trim(),
                                                // mantém foto e array existentes
                                                photoUrl: widget.car.photoUrl,
                                                photoUrls: widget.car.photoUrls,
                                                // novos campos
                                                description: _description.text
                                                        .trim()
                                                        .isEmpty
                                                    ? null
                                                    : _description.text.trim(),
                                                tags: tags,
                                              );
                                              Navigator.pop(
                                                  context, updatedCar);
                                            }
                                          },
                                    text:
                                        _processing ? 'Salvando...' : 'Salvar',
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

  // ---------- Helpers idênticos ao AddCarDialog ----------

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
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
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
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
