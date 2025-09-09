import 'package:flutter/material.dart';
import 'package:redline_motors/app.dart';
import 'package:redline_motors/models/car.dart';
import 'package:redline_motors/utils/edit_car_dialog.dart';

class CarCard extends StatefulWidget {
  final Car car;
  final Function(Car) onCarUpdated;
  final Function(String) onCarDeleted;

  final List<String>? photoUrls;

  const CarCard({
    super.key,
    required this.car,
    required this.onCarUpdated,
    required this.onCarDeleted,
    this.photoUrls,
  });

  @override
  State<CarCard> createState() => _CarCardState();
}

class _CarCardState extends State<CarCard> {
  late final PageController _pageController;
  int _page = 0;

  List<String> get _photos {
    if (widget.photoUrls != null && widget.photoUrls!.isNotEmpty) {
      return widget.photoUrls!;
    }
    if (widget.car.photoUrls.isNotEmpty) {
      return widget.car.photoUrls;
    }
    return const [];
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goPrev() {
    if (_photos.isEmpty) return;
    final prev = (_page - 1) % _photos.length;
    _pageController.animateToPage(
      prev < 0 ? _photos.length - 1 : prev,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  void _goNext() {
    if (_photos.isEmpty) return;
    final next = (_page + 1) % _photos.length;
    _pageController.animateToPage(
      next,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  Widget _buildImageArea() {
    if (_photos.isEmpty) {
      return const Center(
        child: Icon(Icons.image_not_supported_outlined,
            size: 64, color: Colors.black26),
      );
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        // Carrossel
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: PageView.builder(
            controller: _pageController,
            itemCount: _photos.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (context, index) {
              final url = _photos[index];
              return Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFF9F9FB), Color(0xFFF1F2F5)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: Image.network(
                    url,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                    errorBuilder: (context, error, stack) {
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.broken_image,
                              size: 48, color: Colors.red),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              "Erro ao carregar imagem\n$url",
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),

        if (_photos.length > 1)
          Positioned(
            left: 8,
            child: _CircleButton(
              icon: Icons.chevron_left,
              onTap: _goPrev,
            ),
          ),

        if (_photos.length > 1)
          Positioned(
            right: 8,
            child: _CircleButton(
              icon: Icons.chevron_right,
              onTap: _goNext,
            ),
          ),

        if (_photos.length > 1)
          Positioned(
            bottom: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.25),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                children: List.generate(_photos.length, (i) {
                  final active = i == _page;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: active ? 18 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: active ? Colors.white : Colors.white70,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  );
                }),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          showModalBottomSheet(
            context: context,
            builder: (context) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.edit),
                  title: const Text("Editar"),
                  onTap: () async {
                    Navigator.pop(context);
                    final updatedCar = await showDialog<Car>(
                      context: context,
                      barrierDismissible: false,
                      builder: (_) => EditCarDialog(car: widget.car),
                    );
                    if (updatedCar != null) {
                      widget.onCarUpdated(updatedCar);
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.delete),
                  title: const Text("Excluir"),
                  onTap: () {
                    Navigator.pop(context);
                    widget.onCarDeleted(widget.car.id);
                  },
                ),
              ],
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(child: _buildImageArea()),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${widget.car.brand} ${widget.car.model}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 18),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: RedlineApp.brandRed.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'R\$ ${widget.car.price.toStringAsFixed(0)}',
                      style: const TextStyle(
                          color: RedlineApp.brandRed,
                          fontWeight: FontWeight.w900),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.calendar_today,
                      size: 16, color: Colors.black45),
                  const SizedBox(width: 6),
                  Text('${widget.car.year}',
                      style: const TextStyle(color: Colors.black54)),
                  const SizedBox(width: 12),
                  const Icon(Icons.settings_suggest,
                      size: 16, color: Colors.black45),
                  const SizedBox(width: 6),
                  Text(widget.car.transmission,
                      style: const TextStyle(color: Colors.black54)),
                  const SizedBox(width: 12),
                  const Icon(Icons.local_gas_station,
                      size: 16, color: Colors.black45),
                  const SizedBox(width: 6),
                  Text(widget.car.fuel,
                      style: const TextStyle(color: Colors.black54)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _CircleButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withOpacity(0.35),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: const Padding(
          padding: EdgeInsets.all(6),
          child: Icon(Icons.chevron_right, color: Colors.white, size: 22),
        ),
      ),
    );
  }
}
