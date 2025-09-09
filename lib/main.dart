import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:redline_motors/app.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const RedlineApp());
}

// import 'dart:typed_data';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_storage/firebase_storage.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/foundation.dart' show kIsWeb;
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'firebase_options.dart';

// // ==============================
// // LOGOUT: volta para landing HTML (opcional)
// // ==============================
// import 'dart:js' as js;

// Future<void> logoutToLanding() async {
//   if (kIsWeb) {
//     await FirebaseAuth.instance.signOut();
//     // Desmarca autostart
//     try {
//       js.context.callMethod('setAutostart', [false]);
//     } catch (_) {}
//     // Volta para a landing HTML
//     try {
//       js.context.callMethod('showLanding');
//     } catch (_) {}
//   }
// }

// // ==============================
// // MODELOS / DATA SOURCE (iguais aos seus, sem mudanças de lógica)
// // ==============================
// class Car {
//   final String id;
//   String brand;
//   String model;
//   int year;
//   double price;
//   String transmission;
//   String fuel;
//   Uint8List? photoPng;
//   String? photoUrl;

//   Car({
//     required this.id,
//     required this.brand,
//     required this.model,
//     required this.year,
//     required this.price,
//     this.transmission = 'Automático',
//     this.fuel = 'Flex',
//     this.photoPng,
//     this.photoUrl,
//   });

//   Map<String, dynamic> toMap() => {
//         'brand': brand,
//         'model': model,
//         'year': year,
//         'price': price,
//         'transmission': transmission,
//         'fuel': fuel,
//         'photoUrl': photoUrl,
//         'createdAt': FieldValue.serverTimestamp(),
//       };

//   static Car fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
//     final d = doc.data() ?? {};
//     return Car(
//       id: doc.id,
//       brand: d['brand'] ?? '',
//       model: d['model'] ?? '',
//       year: (d['year'] ?? DateTime.now().year) is int
//           ? d['year']
//           : int.tryParse('${d['year']}') ?? DateTime.now().year,
//       price: (d['price'] ?? 0).toDouble(),
//       transmission: d['transmission'] ?? 'Automático',
//       fuel: d['fuel'] ?? 'Flex',
//       photoUrl: d['photoUrl'],
//     );
//   }
// }

// abstract class CarDataSource {
//   Future<List<Car>> load();
//   Future<void> add(Car car);
// }

// class MemoryCarDataSource implements CarDataSource {
//   final List<Car> _items = [];
//   @override
//   Future<void> add(Car car) async => _items.add(car);
//   @override
//   Future<List<Car>> load() async => _items;
// }

// class FirebaseCarDataSource implements CarDataSource {
//   final _cars = FirebaseFirestore.instance.collection('cars');
//   final _storage = FirebaseStorage.instance;

//   @override
//   Future<List<Car>> load() async {
//     final snap = await _cars.orderBy('createdAt', descending: true).get();
//     return snap.docs.map((d) => Car.fromDoc(d)).toList();
//   }

//   @override
//   Future<void> add(Car car) async {
//     final docRef = car.id.isNotEmpty ? _cars.doc(car.id) : _cars.doc();
//     await docRef.set({
//       'brand': car.brand,
//       'model': car.model,
//       'year': car.year,
//       'price': car.price,
//       'transmission': car.transmission,
//       'fuel': car.fuel,
//       'photoUrl': car.photoUrl,
//       'createdAt': FieldValue.serverTimestamp(),
//     }, SetOptions(merge: true));
//   }
// }

// // ==============================
// // APP
// // ==============================
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
//   runApp(const RedlineApp());
// }

// class RedlineApp extends StatelessWidget {
//   const RedlineApp({super.key});

//   static const Color brandRed = Color.fromARGB(255, 229, 35, 41);
//   static const Color brandBlack = Color(0xFF0E0E10);

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'Redline Motors',
//       theme: ThemeData(useMaterial3: true),
//       // Se já estiver logado → AppShell, senão → TransparentGate (vai pro LoginPage)
//       home: FirebaseAuth.instance.currentUser != null
//           ? const AppShell()
//           : const TransparentGate(),
//     );
//   }
// }

// // ==============================
// // 1) Primeira tela: transparente
// //    - Ao carregar, navega para LoginPage imediatamente.
// //    - Mantém a landing HTML visível ao fundo enquanto abre.
// // ==============================
// class TransparentGate extends StatefulWidget {
//   const TransparentGate({super.key});
//   @override
//   State<TransparentGate> createState() => _TransparentGateState();
// }

// class _TransparentGateState extends State<TransparentGate> {
//   @override
//   void initState() {
//     super.initState();
//     Future.microtask(() {
//       Navigator.of(context).pushReplacement(
//         PageRouteBuilder(
//           opaque: false,
//           pageBuilder: (_, __, ___) => const LoginPage(),
//           transitionsBuilder: (_, a, __, child) =>
//               FadeTransition(opacity: a, child: child),
//         ),
//       );
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return const Scaffold(
//       backgroundColor: Colors.transparent, // transparente mesmo
//       body: SizedBox.shrink(), // nada visível (landing aparece por baixo)
//     );
//   }
// }

// // ==============================
// // 2) LoginPage (Flutter + FirebaseAuth)
// // ==============================
// class LoginPage extends StatefulWidget {
//   const LoginPage({super.key});
//   @override
//   State<LoginPage> createState() => _LoginPageState();
// }

// class _LoginPageState extends State<LoginPage> {
//   final _email = TextEditingController();
//   final _pass = TextEditingController();
//   String? _err;
//   bool _busy = false;

//   @override
//   void dispose() {
//     _email.dispose();
//     _pass.dispose();
//     super.dispose();
//   }

//   Future<void> _withBusy(Future<void> Function() fn) async {
//     setState(() {
//       _busy = true;
//       _err = null;
//     });
//     try {
//       await fn();
//     } catch (e) {
//       setState(() {
//         _err = _friendly(e);
//       });
//     } finally {
//       if (mounted)
//         setState(() {
//           _busy = false;
//         });
//     }
//   }

//   String _friendly(Object e) {
//     final code = (e is FirebaseAuthException) ? e.code : '';
//     switch (code) {
//       case 'invalid-email':
//         return 'E-mail inválido.';
//       case 'user-disabled':
//         return 'Usuário desativado.';
//       case 'user-not-found':
//         return 'Usuário não encontrado.';
//       case 'wrong-password':
//         return 'Senha incorreta.';
//       case 'email-already-in-use':
//         return 'E-mail já cadastrado.';
//       case 'weak-password':
//         return 'Senha muito fraca.';
//       default:
//         return 'Erro de autenticação.';
//     }
//   }

//   Future<void> _loginEmail() async {
//     final e = _email.text.trim(), p = _pass.text;
//     if (e.isEmpty || p.isEmpty) {
//       setState(() => _err = 'Informe e-mail e senha');
//       return;
//     }
//     await _withBusy(() async {
//       await FirebaseAuth.instance
//           .signInWithEmailAndPassword(email: e, password: p);
//     });
//   }

//   Future<void> _signupEmail() async {
//     final e = _email.text.trim(), p = _pass.text;
//     if (p.length < 6) {
//       setState(() => _err = 'Senha >= 6 caracteres');
//       return;
//     }
//     await _withBusy(() async {
//       await FirebaseAuth.instance
//           .createUserWithEmailAndPassword(email: e, password: p);
//     });
//   }

//   Future<void> _resetPass() async {
//     final e = _email.text.trim();
//     if (e.isEmpty) {
//       setState(() => _err = 'Digite seu e-mail');
//       return;
//     }
//     await _withBusy(() async {
//       await FirebaseAuth.instance.sendPasswordResetEmail(email: e);
//       if (mounted)
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Link de redefinição enviado!')),
//         );
//     });
//   }

//   Future<void> _loginGoogle() async {
//     await _withBusy(() async {
//       final provider = GoogleAuthProvider();
//       if (kIsWeb) {
//         await FirebaseAuth.instance.signInWithPopup(provider);
//       } else {
//         await FirebaseAuth.instance.signInWithProvider(provider);
//       }
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     // Se já logou, vai para o app
//     return StreamBuilder<User?>(
//       stream: FirebaseAuth.instance.authStateChanges(),
//       builder: (_, snap) {
//         final user = snap.data;
//         if (user != null) {
//           // Redireciona para o app
//           Future.microtask(() {
//             Navigator.of(context).pushReplacement(
//               MaterialPageRoute(builder: (_) => const AppShell()),
//             );
//           });
//         }

//         // UI do Login (cart com fundo semi-transparente para ver a landing ao fundo)
//         return Scaffold(
//           backgroundColor: Colors.transparent,
//           body: Center(
//             child: ConstrainedBox(
//               constraints: const BoxConstraints(maxWidth: 420),
//               child: Card(
//                 elevation: 12,
//                 shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(16)),
//                 color: Colors.white.withOpacity(0.96),
//                 child: Padding(
//                   padding: const EdgeInsets.all(20),
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       const Text('Entrar',
//                           style: TextStyle(
//                               fontSize: 22, fontWeight: FontWeight.w900)),
//                       const SizedBox(height: 8),
//                       TextField(
//                         controller: _email,
//                         keyboardType: TextInputType.emailAddress,
//                         decoration: const InputDecoration(
//                             labelText: 'E-mail', border: OutlineInputBorder()),
//                       ),
//                       const SizedBox(height: 10),
//                       TextField(
//                         controller: _pass,
//                         obscureText: true,
//                         decoration: const InputDecoration(
//                             labelText: 'Senha', border: OutlineInputBorder()),
//                       ),
//                       if (_err != null) ...[
//                         const SizedBox(height: 10),
//                         Text(_err!, style: const TextStyle(color: Colors.red)),
//                       ],
//                       const SizedBox(height: 12),
//                       Row(children: [
//                         Expanded(
//                           child: FilledButton(
//                             onPressed: _busy ? null : _loginEmail,
//                             child: _busy
//                                 ? const SizedBox(
//                                     height: 16,
//                                     width: 16,
//                                     child: CircularProgressIndicator(
//                                         strokeWidth: 2))
//                                 : const Text('Entrar'),
//                           ),
//                         ),
//                         const SizedBox(width: 8),
//                         Expanded(
//                           child: OutlinedButton(
//                             onPressed: _busy ? null : _signupEmail,
//                             child: const Text('Criar conta'),
//                           ),
//                         ),
//                       ]),
//                       const SizedBox(height: 8),
//                       Align(
//                         alignment: Alignment.centerLeft,
//                         child: TextButton(
//                           onPressed: _busy ? null : _resetPass,
//                           child: const Text('Esqueci a senha'),
//                         ),
//                       ),
//                       const Divider(height: 24),
//                       SizedBox(
//                         width: double.infinity,
//                         child: ElevatedButton(
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor:
//                                 const Color.fromARGB(255, 229, 35, 41),
//                             foregroundColor: Colors.white,
//                             shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(999)),
//                             padding: const EdgeInsets.symmetric(vertical: 12),
//                           ),
//                           onPressed: _busy ? null : _loginGoogle,
//                           child: const Text('Continuar com Google',
//                               style: TextStyle(fontWeight: FontWeight.w800)),
//                         ),
//                       ),
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           TextButton(
//                             onPressed: () {
//                               try {
//                                 js.context.callMethod('showLanding');
//                               } catch (_) {}
//                             },
//                             child: const Text('Voltar para landing'),
//                           ),
//                           TextButton(
//                             onPressed: _busy ? null : _resetPass,
//                             child: const Text('Esqueci a senha'),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
// }

// // ==============================
// // 3) AppShell (Home quando logado)
// // ==============================
// class AppShell extends StatefulWidget {
//   const AppShell({super.key});
//   @override
//   State<AppShell> createState() => _AppShellState();
// }

// class _AppShellState extends State<AppShell> {
//   late final CarDataSource _ds;
//   final ValueNotifier<List<Car>> _cars = ValueNotifier<List<Car>>([]);

//   @override
//   void initState() {
//     super.initState();
//     _ds = FirebaseCarDataSource();
//     _bootstrap();
//     // Esconde a landing quando entramos efetivamente no app
//     _hideLandingUnderFlutter();
//   }

//   void _hideLandingUnderFlutter() {
//     if (kIsWeb) {
//       try {
//         js.context.callMethod('setAutostart', [true]);
//       } catch (_) {}

//       // (se você já tinha isso) Esconde a landing quando dentro do app
//       try {
//         js.context.callMethod('eval', [
//           r'''
//       (function(){
//         var landing = document.getElementById('landing');
//         if (landing) landing.style.display='none';
//         document.documentElement.style.overflow='hidden';
//         document.body.style.overflow='hidden';
//       })();
//     '''
//         ]);
//       } catch (_) {}
//     }
//   }

//   Future<void> _bootstrap() async {
//     final items = await _ds.load();
//     _cars.value = items;
//   }

//   Future<void> _addCar(Car car) async {
//     await _ds.add(car);
//     _cars.value = [car, ..._cars.value];
//   }

//   @override
//   Widget build(BuildContext context) {
//     return InheritedCars(
//       notifier: _cars,
//       child: Scaffold(
//         backgroundColor: const Color(0xFFF5F6F7),
//         appBar: _TopBar(onAdd: () async {
//           final created = await showDialog<Car>(
//             context: context,
//             barrierDismissible: false,
//             builder: (_) => const AddCarDialog(),
//           );
//           if (created != null) await _addCar(created);
//         }),
//         floatingActionButton: FloatingActionButton.extended(
//           onPressed: () async {
//             final created = await showDialog<Car>(
//               context: context,
//               barrierDismissible: false,
//               builder: (_) => const AddCarDialog(),
//             );
//             if (created != null) await _addCar(created);
//           },
//           label: const Text('Adicionar carro'),
//           icon: const Icon(Icons.add),
//         ),
//         body: const HomeBody(),
//       ),
//     );
//   }
// }

// // ==============================
// // (restante: InheritedCars, _TopBar, HomeBody, _HeroStrip, _EmptyState,
// //  _ResponsiveGrid, CarCard, AddCarDialog) — use os seus componentes atuais.
// // No _TopBar, o botão de sair agora chama FirebaseAuth.instance.signOut()
// // e (opcional) recarrega a landing.
// // ==============================

// class InheritedCars extends InheritedNotifier<ValueNotifier<List<Car>>> {
//   const InheritedCars(
//       {super.key, required super.notifier, required super.child});
//   static ValueNotifier<List<Car>> of(BuildContext context) =>
//       context.dependOnInheritedWidgetOfExactType<InheritedCars>()!.notifier!;
// }

// class _TopBar extends StatelessWidget implements PreferredSizeWidget {
//   final VoidCallback onAdd;
//   const _TopBar({required this.onAdd});

//   @override
//   Widget build(BuildContext context) {
//     return AppBar(
//       centerTitle: false,
//       titleSpacing: 16,
//       title: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//             decoration: BoxDecoration(
//                 color: Colors.white, borderRadius: BorderRadius.circular(12)),
//             child: const Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Icon(Icons.directions_car,
//                     color: RedlineApp.brandRed, size: 22),
//                 SizedBox(width: 8),
//                 Text('Redline',
//                     style: TextStyle(
//                         color: RedlineApp.brandBlack,
//                         fontWeight: FontWeight.w800,
//                         letterSpacing: 0.5)),
//                 SizedBox(width: 4),
//                 Text('Motors',
//                     style: TextStyle(
//                         color: RedlineApp.brandRed,
//                         fontWeight: FontWeight.w800,
//                         letterSpacing: 0.5)),
//               ],
//             ),
//           ),
//           const Spacer(),
//           FilledButton.icon(
//             onPressed: onAdd,
//             icon: const Icon(Icons.add_photo_alternate_outlined),
//             label: const Text('Cadastrar carro'),
//             style: FilledButton.styleFrom(
//                 backgroundColor: RedlineApp.brandRed,
//                 foregroundColor: Colors.white),
//           ),
//           const SizedBox(width: 16),
//         ],
//       ),
//       actions: [
//         IconButton(
//           tooltip: 'Sair',
//           onPressed: () async {
//             await FirebaseAuth.instance.signOut();
//             logoutToLanding(); // volta para landing
//           },
//           icon: const Icon(Icons.logout),
//         ),
//         const SizedBox(width: 8),
//       ],
//     );
//   }

//   @override
//   Size get preferredSize => const Size.fromHeight(64);
// }

// class HomeBody extends StatelessWidget {
//   const HomeBody({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final carsVN = InheritedCars.of(context);

//     return ListView(
//       padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
//       children: [
//         const _HeroStrip(),
//         const SizedBox(height: 24),
//         ValueListenableBuilder<List<Car>>(
//           valueListenable: carsVN,
//           builder: (context, list, _) {
//             if (list.isEmpty) return const _EmptyState();
//             return _ResponsiveGrid(children: [
//               for (final car in list) CarCard(car: car),
//             ]);
//           },
//         ),
//       ],
//     );
//   }
// }

// class _HeroStrip extends StatelessWidget {
//   const _HeroStrip();
//   @override
//   Widget build(BuildContext context) {
//     return AspectRatio(
//       aspectRatio: 16 / 5,
//       child: Container(
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(24),
//           image: const DecorationImage(
//             image: AssetImage('assets/hero_dark.jpg'),
//             fit: BoxFit.cover,
//           ),
//           gradient: const LinearGradient(
//             colors: [Color.fromARGB(255, 229, 35, 41), Colors.black],
//             begin: Alignment.centerLeft,
//             end: Alignment.centerRight,
//           ),
//         ),
//         child: Container(
//           padding: const EdgeInsets.all(24),
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(24),
//             gradient: LinearGradient(
//               colors: [Colors.black.withOpacity(0.65), Colors.transparent],
//               begin: Alignment.centerLeft,
//               end: Alignment.centerRight,
//             ),
//           ),
//           child: Align(
//             alignment: Alignment.centerLeft,
//             child: ConstrainedBox(
//               constraints: const BoxConstraints(maxWidth: 720),
//               child: const Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Text(
//                     'Seu próximo carro está aqui.',
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontSize: 38,
//                       fontWeight: FontWeight.w800,
//                     ),
//                   ),
//                   SizedBox(height: 8),
//                   Text(
//                     'Experiência inspirada em marketplaces premium, com foco em fotos limpas e informações claras.',
//                     style: TextStyle(
//                       color: Colors.white70,
//                       fontSize: 16,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _EmptyState extends StatelessWidget {
//   const _EmptyState();

//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.symmetric(vertical: 64),
//         child: Column(
//           children: [
//             const Icon(Icons.directions_car_filled,
//                 size: 48, color: Colors.black38),
//             const SizedBox(height: 12),
//             Text('Nenhum carro cadastrado ainda',
//                 style: Theme.of(context).textTheme.titleMedium),
//             const SizedBox(height: 4),
//             const Text('Use o botão "Cadastrar carro" para começar.'),
//           ],
//         ),
//       ),
//     );
//   }
// }

// /// Grid responsivo
// class _ResponsiveGrid extends StatelessWidget {
//   final List<Widget> children;
//   const _ResponsiveGrid({required this.children});

//   int _colsForWidth(double w) {
//     if (w >= 1500) return 4;
//     if (w >= 1100) return 3;
//     if (w >= 760) return 2;
//     return 1;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return LayoutBuilder(builder: (context, c) {
//       final cols = _colsForWidth(c.maxWidth);
//       return GridView.count(
//         crossAxisCount: cols,
//         mainAxisSpacing: 16,
//         crossAxisSpacing: 16,
//         childAspectRatio: 16 / 11,
//         shrinkWrap: true,
//         physics: const NeverScrollableScrollPhysics(),
//         children: children,
//       );
//     });
//   }
// }

// class CarCard extends StatelessWidget {
//   final Car car;
//   const CarCard({super.key, required this.car});

//   @override
//   Widget build(BuildContext context) {
//     Widget imageWidget;
//     if (car.photoPng != null && car.photoPng!.isNotEmpty) {
//       imageWidget = Image.memory(car.photoPng!, fit: BoxFit.contain);
//     } else if (car.photoUrl != null && car.photoUrl!.isNotEmpty) {
//       imageWidget = Image.network(car.photoUrl!, fit: BoxFit.contain);
//     } else {
//       imageWidget = const Icon(Icons.image_not_supported_outlined,
//           size: 64, color: Colors.black26);
//     }

//     return Material(
//       color: Colors.white,
//       borderRadius: BorderRadius.circular(20),
//       elevation: 0,
//       child: InkWell(
//         borderRadius: BorderRadius.circular(20),
//         onTap: () {},
//         child: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             children: [
//               Expanded(
//                 child: Container(
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(16),
//                     gradient: const LinearGradient(
//                       colors: [Color(0xFFF9F9FB), Color(0xFFF1F2F5)],
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                     ),
//                   ),
//                   child: Center(child: imageWidget),
//                 ),
//               ),
//               const SizedBox(height: 12),
//               Row(
//                 children: [
//                   Expanded(
//                     child: Text(
//                       '${car.brand} ${car.model}',
//                       style: const TextStyle(
//                           fontWeight: FontWeight.w800, fontSize: 18),
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                   ),
//                   const SizedBox(width: 8),
//                   Container(
//                     padding:
//                         const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//                     decoration: BoxDecoration(
//                       color: RedlineApp.brandRed.withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(999),
//                     ),
//                     child: Text(
//                       'R\$ ${car.price.toStringAsFixed(0)}',
//                       style: const TextStyle(
//                           color: RedlineApp.brandRed,
//                           fontWeight: FontWeight.w900),
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 6),
//               Row(
//                 children: [
//                   const Icon(Icons.calendar_today,
//                       size: 16, color: Colors.black45),
//                   const SizedBox(width: 6),
//                   Text('${car.year}',
//                       style: const TextStyle(color: Colors.black54)),
//                   const SizedBox(width: 12),
//                   const Icon(Icons.settings_suggest,
//                       size: 16, color: Colors.black45),
//                   const SizedBox(width: 6),
//                   Text(car.transmission,
//                       style: const TextStyle(color: Colors.black54)),
//                   const SizedBox(width: 12),
//                   const Icon(Icons.local_gas_station,
//                       size: 16, color: Colors.black45),
//                   const SizedBox(width: 6),
//                   Text(car.fuel, style: const TextStyle(color: Colors.black54)),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// /// =============================================================================
// ///  DIALOGO DE CADASTRO
// /// =============================================================================

// class AddCarDialog extends StatefulWidget {
//   const AddCarDialog({super.key});
//   @override
//   State<AddCarDialog> createState() => _AddCarDialogState();
// }

// class _AddCarDialogState extends State<AddCarDialog> {
//   final _form = GlobalKey<FormState>();
//   final _brand = TextEditingController();
//   final _model = TextEditingController();
//   final _year = TextEditingController(text: '${DateTime.now().year}');
//   final _price = TextEditingController(text: '100000');
//   final _trans = TextEditingController(text: 'Automático');
//   final _fuel = TextEditingController(text: 'Flex');
//   Uint8List? _photoPng;
//   bool _processing = false;

//   @override
//   void dispose() {
//     _brand.dispose();
//     _model.dispose();
//     _year.dispose();
//     _price.dispose();
//     _trans.dispose();
//     _fuel.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Dialog(
//       insetPadding: const EdgeInsets.all(16),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//       child: ConstrainedBox(
//         constraints: const BoxConstraints(maxWidth: 920),
//         child: Padding(
//           padding: const EdgeInsets.all(20),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Row(
//                 children: [
//                   const Text('Cadastrar carro',
//                       style:
//                           TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
//                   const Spacer(),
//                   IconButton(
//                     onPressed: () => Navigator.pop(context),
//                     icon: const Icon(Icons.close),
//                   ),
//                 ],
//               ),
//               const Divider(height: 24),
//               Form(
//                 key: _form,
//                 child: LayoutBuilder(builder: (context, c) {
//                   final isNarrow = c.maxWidth < 720;
//                   final grid = SliverGridDelegateWithFixedCrossAxisCount(
//                     crossAxisCount: isNarrow ? 1 : 2,
//                     mainAxisSpacing: 12,
//                     crossAxisSpacing: 12,
//                     childAspectRatio: 16 / 3.4,
//                   );
//                   return Column(
//                     children: [
//                       GridView(
//                         gridDelegate: grid,
//                         shrinkWrap: true,
//                         physics: const NeverScrollableScrollPhysics(),
//                         children: [
//                           TextFormField(
//                             controller: _brand,
//                             decoration: const InputDecoration(
//                               labelText: 'Marca',
//                               border: OutlineInputBorder(),
//                             ),
//                             validator: (v) => (v == null || v.isEmpty)
//                                 ? 'Informe a marca'
//                                 : null,
//                           ),
//                           TextFormField(
//                             controller: _model,
//                             decoration: const InputDecoration(
//                               labelText: 'Modelo',
//                               border: OutlineInputBorder(),
//                             ),
//                             validator: (v) => (v == null || v.isEmpty)
//                                 ? 'Informe o modelo'
//                                 : null,
//                           ),
//                           TextFormField(
//                             controller: _year,
//                             decoration: const InputDecoration(
//                               labelText: 'Ano',
//                               border: OutlineInputBorder(),
//                             ),
//                             keyboardType: TextInputType.number,
//                             validator: (v) {
//                               final y = int.tryParse(v ?? '');
//                               if (y == null || y < 1980 || y > 2100) {
//                                 return 'Ano inválido';
//                               }
//                               return null;
//                             },
//                           ),
//                           TextFormField(
//                             controller: _price,
//                             decoration: const InputDecoration(
//                               labelText: 'Preço R\$',
//                               border: OutlineInputBorder(),
//                             ),
//                             keyboardType: TextInputType.number,
//                             validator: (v) {
//                               final p = double.tryParse(v ?? '');
//                               if (p == null || p <= 0) return 'Preço inválido';
//                               return null;
//                             },
//                           ),
//                           TextFormField(
//                             controller: _trans,
//                             decoration: const InputDecoration(
//                               labelText: 'Câmbio',
//                               border: OutlineInputBorder(),
//                             ),
//                           ),
//                           TextFormField(
//                             controller: _fuel,
//                             decoration: const InputDecoration(
//                               labelText: 'Combustível',
//                               border: OutlineInputBorder(),
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 16),
//                       Row(
//                         children: [
//                           Expanded(
//                             child: OutlinedButton(
//                               onPressed: _processing
//                                   ? null
//                                   : () => Navigator.pop(context),
//                               child: const Text('Cancelar'),
//                             ),
//                           ),
//                           const SizedBox(width: 12),
//                           Expanded(
//                             child: FilledButton(
//                               onPressed: _processing
//                                   ? null
//                                   : () {
//                                       if (_form.currentState?.validate() !=
//                                           true) return;
//                                       final c = Car(
//                                         id: 'car_${DateTime.now().millisecondsSinceEpoch}',
//                                         brand: _brand.text.trim(),
//                                         model: _model.text.trim(),
//                                         year: int.parse(_year.text.trim()),
//                                         price: double.parse(_price.text.trim()),
//                                         transmission: _trans.text.trim(),
//                                         fuel: _fuel.text.trim(),
//                                         photoPng: _photoPng,
//                                       );
//                                       Navigator.pop(context, c);
//                                     },
//                               style: FilledButton.styleFrom(
//                                 backgroundColor: RedlineApp.brandRed,
//                                 foregroundColor: Colors.white,
//                               ),
//                               child: const Text('Salvar'),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   );
//                 }),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
