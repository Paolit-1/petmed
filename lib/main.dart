import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const navy = Color(0xFF14285A), coral = Color(0xFFFF6B4A);
const tipos = ['Vacuna', 'Medicamento', 'Desparasitación', 'Cita', 'Condición'];
const iconos = [Icons.vaccines, Icons.medication, Icons.bug_report, Icons.event, Icons.healing];

void main() => runApp(const PetMedApp());

class PetMedApp extends StatelessWidget {
  const PetMedApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'PetMed',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: navy, primary: navy),
          scaffoldBackgroundColor: const Color(0xFFF6F8FC),
          appBarTheme: const AppBarTheme(backgroundColor: navy, foregroundColor: Colors.white),
          floatingActionButtonTheme: const FloatingActionButtonThemeData(
              backgroundColor: coral, foregroundColor: Colors.white),
        ),
        home: const Home(),
      );
}

String fecha(String iso) {
  final d = DateTime.parse(iso);
  return '${d.day}/${d.month}/${d.year}';
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  List<Map<String, dynamic>> pets = [];
  int tab = 0, sel = 0;
  String? filtro;
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    cargar();
  }

  List<Map<String, dynamic>> demo() {
    String dia(int n) => DateTime.now().add(Duration(days: n)).toIso8601String();
    Map<String, dynamic> r(String t, String n, int d, [bool hecho = false]) =>
        {'tipo': t, 'nombre': n, 'fecha': dia(d), 'hecho': hecho};
    return [
      {'nombre': 'Max', 'detalle': 'Perro · Labrador · 3 años', 'registros': [
        r('Vacuna', 'Rabia', 12), r('Desparasitación', 'Interna', -3),
        r('Vacuna', 'Múltiple', -200, true), r('Cita', 'Revisión general', 5),
      ]},
      {'nombre': 'Luna', 'detalle': 'Gato · Mestizo · 2 años', 'registros': [
        r('Medicamento', 'Gotas para oído', 1), r('Condición', 'Alergia al pollo', -90),
      ]},
    ];
  }

  Future<void> cargar() async {
    final p = await SharedPreferences.getInstance();
    final s = p.getString('pets');
    setState(() {
      pets = s == null ? demo() : List<Map<String, dynamic>>.from(jsonDecode(s));
      cargando = false;
    });
  }

  Future<void> guardar() async {
    setState(() {});
    final p = await SharedPreferences.getInstance();
    await p.setString('pets', jsonEncode(pets));
  }

  Future<void> formulario({required bool mascota}) async {
    final nombre = TextEditingController(), detalle = TextEditingController();
    var tipo = tipos.first;
    var dia = DateTime.now();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, set) => AlertDialog(
          title: Text(mascota ? 'Nueva mascota' : 'Nuevo registro'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              if (!mascota)
                DropdownButtonFormField<String>(
                  initialValue: tipo,
                  items: [for (final t in tipos) DropdownMenuItem(value: t, child: Text(t))],
                  onChanged: (v) => tipo = v!,
                ),
              TextField(controller: nombre, decoration: const InputDecoration(labelText: 'Nombre')),
              if (mascota)
                TextField(controller: detalle,
                    decoration: const InputDecoration(labelText: 'Especie, raza y edad'))
              else
                TextButton.icon(
                  icon: const Icon(Icons.calendar_today),
                  label: Text(fecha(dia.toIso8601String())),
                  onPressed: () async {
                    final d = await showDatePicker(context: c, initialDate: dia,
                        firstDate: DateTime(2000), lastDate: DateTime(2040));
                    if (d != null) set(() => dia = d);
                  },
                ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Guardar')),
          ],
        ),
      ),
    );
    if (ok != true || nombre.text.trim().isEmpty) return;
    if (mascota) {
      pets.add({'nombre': nombre.text.trim(), 'detalle': detalle.text.trim(), 'registros': []});
      sel = pets.length - 1;
    } else {
      (pets[sel]['registros'] as List).add({'tipo': tipo, 'nombre': nombre.text.trim(),
          'fecha': dia.toIso8601String(), 'hecho': false});
    }
    await guardar();
  }

  Widget tarjeta(Map<String, dynamic> pet, Map<String, dynamic> r) {
    final hoy = DateUtils.dateOnly(DateTime.now());
    final condicion = r['tipo'] == 'Condición';
    final (estado, color) = condicion
        ? ('Condición registrada', navy)
        : r['hecho'] == true
            ? ('Al día', Colors.green.shade700)
            : DateTime.parse(r['fecha']).isBefore(hoy)
                ? ('Vencida', Colors.red.shade700)
                : ('Próxima', Colors.orange.shade800);
    return Card(
      child: ListTile(
        leading: Icon(iconos[tipos.indexOf(r['tipo'])], color: color),
        title: Text('${r['nombre']} · ${pet['nombre']}'),
        subtitle: Text('${r['tipo']} · ${fecha(r['fecha'])}\n$estado',
            style: TextStyle(color: color)),
        isThreeLine: true,
        trailing: PopupMenuButton<String>(
          onSelected: (v) {
            if (v == 'hecho') r['hecho'] = true;
            if (v == 'borrar') (pet['registros'] as List).remove(r);
            guardar();
          },
          itemBuilder: (_) => [
            if (!condicion) const PopupMenuItem(value: 'hecho', child: Text('Marcar como hecho')),
            const PopupMenuItem(value: 'borrar', child: Text('Eliminar')),
          ],
        ),
      ),
    );
  }

  List<Widget> mascotas() {
    if (pets.isEmpty) return [const Text('Agrega tu primera mascota con el botón de abajo.')];
    final pet = pets[sel];
    final regs = List<Map<String, dynamic>>.from(pet['registros'])
      ..removeWhere((r) => filtro != null && r['tipo'] != filtro)
      ..sort((a, b) => (b['fecha'] as String).compareTo(a['fecha']));
    return [
      Wrap(spacing: 8, children: [
        for (var i = 0; i < pets.length; i++)
          ChoiceChip(avatar: const Icon(Icons.pets), label: Text(pets[i]['nombre']),
              selected: i == sel, onSelected: (_) => setState(() => sel = i)),
        ActionChip(label: const Text('+ Mascota'), onPressed: () => formulario(mascota: true)),
      ]),
      Card(color: navy, child: ListTile(
        textColor: Colors.white,
        leading: const CircleAvatar(backgroundColor: coral, child: Icon(Icons.pets, color: Colors.white)),
        title: Text(pet['nombre'], style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        subtitle: Text(pet['detalle']),
      )),
      Wrap(spacing: 6, children: [
        for (final t in tipos)
          FilterChip(label: Text(t), selected: filtro == t,
              onSelected: (v) => setState(() => filtro = v ? t : null)),
      ]),
      const Padding(padding: EdgeInsets.all(8), child: Text('Historial de salud')),
      if (regs.isEmpty) const Text('Sin registros. Toca + para agregar uno.'),
      for (final r in regs) tarjeta(pet, r),
    ];
  }

  List<Widget> recordatorios() {
    final pend = [
      for (final p in pets)
        for (final r in p['registros'])
          if (r['hecho'] != true && r['tipo'] != 'Condición') (p, Map<String, dynamic>.from(r), r)
    ]..sort((a, b) => (a.$2['fecha'] as String).compareTo(b.$2['fecha']));
    if (pend.isEmpty) return [const Text('No hay pendientes.')];
    return [for (final x in pend) tarjeta(x.$1, x.$3 as Map<String, dynamic>)];
  }

  @override
  Widget build(BuildContext context) {
    if (cargando) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return Scaffold(
      appBar: AppBar(title: Text(['PetMed', 'Recordatorios', 'Ajustes'][tab])),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        children: tab == 0
            ? mascotas()
            : tab == 1
                ? recordatorios()
                : [
                    ListTile(
                      leading: const Icon(Icons.restart_alt),
                      title: const Text('Restaurar datos de ejemplo'),
                      onTap: () {
                        pets = demo();
                        sel = 0;
                        filtro = null;
                        tab = 0;
                        guardar();
                      },
                    ),
                    const ListTile(leading: Icon(Icons.info), title: Text('PetMed 1.0')),
                  ],
      ),
      floatingActionButton: tab == 0 && pets.isNotEmpty
          ? FloatingActionButton(onPressed: () => formulario(mascota: false), child: const Icon(Icons.add))
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.pets), label: 'Mascotas'),
          NavigationDestination(icon: Icon(Icons.notifications), label: 'Recordatorios'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Ajustes'),
        ],
      ),
    );
  }
}
