import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';

const navy = Color(0xff062d4d);
const line = Color(0xffc6c9ce);
const bg = Color(0xfff8f8f9);

const monthNames = [
  '',
  'Enero',
  'Febrero',
  'Marzo',
  'Abril',
  'Mayo',
  'Junio',
  'Julio',
  'Agosto',
  'Septiembre',
  'Octubre',
  'Noviembre',
  'Diciembre',
];
String formatDate(DateTime date) =>
    '${date.day} de ${monthNames[date.month]} de ${date.year}';

void main() => runApp(const MediCerca());

class MediCerca extends StatelessWidget {
  const MediCerca({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme.fromSeed(seedColor: navy),
      fontFamily: 'Arial',
    ),
    home: const EntryPage(),
  );
}

class EntryPage extends StatefulWidget {
  const EntryPage({super.key});
  @override
  State<EntryPage> createState() => _EntryPageState();
}

class _EntryPageState extends State<EntryPage> {
  final formKey = GlobalKey<FormState>();
  final idController = TextEditingController();
  final nameController = TextEditingController();
  bool loading = false;

  @override
  void dispose() {
    idController.dispose();
    nameController.dispose();
    super.dispose();
  }

  Future<void> enterApp() async {
    if (!formKey.currentState!.validate()) return;
    setState(() => loading = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw Exception('Activa la ubicacion de tu telefono para continuar.');
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied)
        permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception(
          'Necesitamos permiso de ubicacion para detectar tu centro medico cercano.',
        );
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => Shell(
            autoStartBooking: true,
            userName: nameController.text.trim(),
            latitude: position.latitude,
            longitude: position.longitude,
          ),
        ),
      );
    } catch (error) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.toString().replaceFirst('Exception: ', '')),
          ),
        );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Image.asset(
                    'assets/logo.png',
                    width: 150,
                    height: 150,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Bienvenido a CitaMedica',
                  style: TextStyle(
                    color: navy,
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Ingresa tus datos para comenzar a gestionar tu cita.',
                  style: TextStyle(fontSize: 16, color: Colors.black54),
                ),
                const SizedBox(height: 28),
                const Text(
                  'Cedula',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 7),
                TextFormField(
                  controller: idController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.badge_outlined),
                    hintText: 'Ej. 12345678',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Ingresa tu cedula'
                      : null,
                ),
                const SizedBox(height: 18),
                const Text(
                  'Nombres completos',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 7),
                TextFormField(
                  controller: nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.person_outline),
                    hintText: 'Ej. Maria Gonzalez',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => value == null || value.trim().length < 3
                      ? 'Ingresa tus nombres completos'
                      : null,
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xffe8f1ff),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.location_on_outlined, color: navy),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Usaremos tu ubicacion para mostrarte el centro medico mas cercano.',
                          style: TextStyle(height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: loading ? null : enterApp,
                    icon: loading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.arrow_forward),
                    label: Text(
                      loading
                          ? 'Detectando ubicacion...'
                          : 'Continuar a gestionar mi cita',
                    ),
                    style: ButtonStyle(
                      backgroundColor: WidgetStatePropertyAll(navy),
                      padding: WidgetStatePropertyAll(
                        EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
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

class Shell extends StatefulWidget {
  final bool autoStartBooking;
  final String? userName;
  final double? latitude;
  final double? longitude;
  const Shell({
    super.key,
    this.autoStartBooking = false,
    this.userName,
    this.latitude,
    this.longitude,
  });
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 0;
  DateTime? savedDate;
  String? savedDoctor;
  String? savedTime;
  @override
  void initState() {
    super.initState();
    if (widget.autoStartBooking)
      WidgetsBinding.instance.addPostFrameCallback((_) => booking());
  }

  void haptic() => HapticFeedback.selectionClick();
  void nav(int value) {
    haptic();
    setState(() => tab = value);
  }

  void booking() {
    haptic();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => Step1(onNext: openStep2)),
    );
  }

  void openStep2(String specialty) => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => Step2(specialty: specialty, onNext: openStep3),
    ),
  );
  void openStep3(String doctor, String time) => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => Step3(
        doctor: doctor,
        time: time,
        onDone: (date, selectedTime) => openSuccess(doctor, date, selectedTime),
      ),
    ),
  );
  void openSuccess(String doctor, DateTime date, String time) {
    setState(() {
      savedDoctor = doctor;
      savedDate = date;
      savedTime = time;
    });
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Success(
          doctor: doctor,
          date: date,
          time: time,
          onHome: () => Navigator.popUntil(context, (r) => r.isFirst),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      Home(onBook: booking),
      Appointments(date: savedDate, doctor: savedDoctor, time: savedTime),
      const Profile(),
    ];
    return Scaffold(
      body: SafeArea(child: pages[tab]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: nav,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            label: 'Citas',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }

  void houseDialog(BuildContext context) => showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Medico a domicilio'),
      content: const Text(
        'Confirmas que deseas un medico en tu direccion registrada?',
        style: TextStyle(fontSize: 18),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('No'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.pop(context);
            showDialog(
              context: context,
              builder: (_) => const AlertDialog(
                title: Text('Solicitud enviada'),
                content: Text('Un medico va en camino.'),
              ),
            );
          },
          child: const Text('Si, confirmar'),
        ),
      ],
    ),
  );
}

class Top extends StatelessWidget {
  final bool home;
  final VoidCallback? help;
  const Top({super.key, this.home = false, this.help});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: line)),
    ),
    child: Row(
      children: [
        const CircleAvatar(
          backgroundImage: AssetImage('assets/logo.png'),
          backgroundColor: Color(0xffdce8ed),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            home ? 'Buenas tardes,\nMaria' : 'MediCerca',
            style: const TextStyle(
              color: navy,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        IconButton(
          onPressed: help,
          icon: const Icon(Icons.help_outline, color: navy, size: 27),
        ),
      ],
    ),
  );
}

class Home extends StatelessWidget {
  final VoidCallback onBook;
  const Home({super.key, required this.onBook});
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Top(
          home: true,
          help: () => showDialog(
            context: context,
            builder: (_) => const AlertDialog(
              title: Text('Necesitas ayuda?'),
              content: Text(
                'Llama a Soporte o mira el video Como usar la app.',
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              const Text(
                'Tu salud, en un solo lugar',
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Consulta tus servicios, citas y tratamientos.',
                style: TextStyle(fontSize: 17),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [navy, Color(0xff147d85)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Resumen de salud',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Todo bajo control',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 14),
                    Row(
                      children: [
                        _Metric(
                          icon: Icons.calendar_today,
                          value: '1',
                          label: 'cita pendiente',
                        ),
                        SizedBox(width: 22),
                        _Metric(
                          icon: Icons.local_hospital_outlined,
                          value: '24/7',
                          label: 'atencion medica',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'Acciones rápidas',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Action(
                icon: Icons.calendar_month,
                title: 'Agendar una Cita\nMedica',
                color: const Color(0xffd8e7ff),
                tap: onBook,
              ),
              Card(
                elevation: 0,
                color: const Color(0xffeef6f5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const ListTile(
                  leading: Icon(
                    Icons.event_available,
                    color: Color(0xff147d85),
                  ),
                  title: Text(
                    'Proxima cita',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'Medicina General  •  Martes, 3 de Octubre\n10:30 AM  •  Centro Medico Vanguardia',
                  ),
                  trailing: Icon(Icons.chevron_right),
                ),
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  height: 160,
                  width: double.infinity,
                  child: Image.asset('assets/attention.png', fit: BoxFit.cover),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  const _Metric({required this.icon, required this.value, required this.label});
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, color: Colors.white, size: 19),
      const SizedBox(width: 7),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
        ],
      ),
    ],
  );
}

class Action extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback tap;
  const Action({
    super.key,
    required this.icon,
    required this.title,
    required this.color,
    required this.tap,
  });
  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 14),
    shape: RoundedRectangleBorder(
      side: const BorderSide(color: line, width: 1.5),
      borderRadius: BorderRadius.circular(10),
    ),
    child: ListTile(
      onTap: tap,
      minVerticalPadding: 12,
      leading: CircleAvatar(
        radius: 27,
        backgroundColor: color,
        child: Icon(icon, color: navy),
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: navy,
          fontSize: 17,
          fontWeight: FontWeight.bold,
        ),
      ),
      trailing: const Icon(Icons.chevron_right),
    ),
  );
}

class Step1 extends StatefulWidget {
  final ValueChanged<String> onNext;
  const Step1({super.key, required this.onNext});
  @override
  State<Step1> createState() => _Step1State();
}

class _Step1State extends State<Step1> {
  String? selected;
  final choices = [
    'Medicina General',
    'Cardiologia',
    'Oftalmologia',
    'Pediatria',
  ];
  @override
  Widget build(BuildContext context) => Flow(
    title: 'Paso 1 de 3',
    progress: .33,
    back: () => Navigator.pop(context),
    next: selected == null
        ? () => snack(context, 'Toca una opcion para continuar')
        : () => widget.onNext(selected!),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Center(child: Text('PROGRESO DE LA CITA')),
        const Center(
          child: Text(
            'Elija la especialidad',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 15),
        ...choices.map(
          (x) => Choice(
            text: x,
            selected: selected == x,
            tap: () => setState(() => selected = x),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xffd4e4ff),
            border: Border.all(color: navy),
            borderRadius: BorderRadius.circular(9),
          ),
          child: const Text(
            'Seleccione la especialidad que mejor describa su necesidad. Si no esta seguro, elija Medicina General para una evaluacion inicial.',
          ),
        ),
      ],
    ),
  );
}

class Choice extends StatelessWidget {
  final String text;
  final bool selected;
  final VoidCallback tap;
  const Choice({
    super.key,
    required this.text,
    required this.selected,
    required this.tap,
  });
  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 12),
    shape: RoundedRectangleBorder(
      side: BorderSide(
        color: selected ? navy : line,
        width: selected ? 2.5 : 1.5,
      ),
      borderRadius: BorderRadius.circular(9),
    ),
    child: ListTile(
      onTap: tap,
      leading: const Icon(Icons.medical_services_outlined, color: navy),
      title: Text(
        text,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      trailing: selected ? const Icon(Icons.check_circle, color: navy) : null,
    ),
  );
}

class Step2 extends StatefulWidget {
  final String specialty;
  final void Function(String doctor, String time) onNext;
  const Step2({super.key, required this.specialty, required this.onNext});
  @override
  State<Step2> createState() => _Step2State();
}

class _Step2State extends State<Step2> {
  String? selected;
  String? selectedTime;
  @override
  Widget build(BuildContext context) {
    final docs = widget.specialty == 'Cardiologia'
        ? {'Dra. Elena Martinez': '09:00 AM'}
        : {
            'Dr. Roberto Sanchez': '10:30 AM',
            'Dra. Ana Rosa Silva': '02:30 PM',
            'Dr. Alberto Ruiz': '04:00 PM',
          };
    final cards = docs
        .entries
        .map(
          (entry) => Card(
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              side: BorderSide(
                color: selected == entry.key ? navy : line,
                width: 1.7,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: ListTile(
              onTap: () => setState(() {
                selected = entry.key;
                selectedTime = entry.value;
              }),
              contentPadding: const EdgeInsets.all(12),
              leading: const CircleAvatar(
                radius: 30,
                backgroundColor: Color(0xffdce8ed),
                child: Icon(Icons.person, color: navy),
              ),
              title: Text(
                entry.key,
                style: const TextStyle(
                  color: navy,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text('${widget.specialty}\nHoy, ${entry.value}'),
            ),
          ),
        )
        .toList();
    return Flow(
      title: 'Paso 2 de 3',
      progress: .66,
      back: () => Navigator.pop(context),
      next: selected == null
          ? () => snack(context, 'Selecciona un medico para continuar')
          : () => widget.onNext(selected!, selectedTime!),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Paso 2 de 3',
            style: TextStyle(color: navy, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 22),
          const Text(
            'Elija su Medico',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...cards,
        ],
      ),
    );
  }
}

class Step3 extends StatefulWidget {
  final String doctor;
  final String time;
  final void Function(DateTime date, String time) onDone;
  const Step3({
    super.key,
    required this.doctor,
    required this.time,
    required this.onDone,
  });
  @override
  State<Step3> createState() => _Step3State();
}

class _Step3State extends State<Step3> {
  final DateTime today = DateTime.now();
  Widget slot(String x) => Expanded(
    child: Padding(
      padding: const EdgeInsets.only(right: 10, top: 10),
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: widget.time == x ? navy : null,
          foregroundColor: widget.time == x ? Colors.white : Colors.black,
        ),
        onPressed: null,
        child: Text(x),
      ),
    ),
  );
  @override
  Widget build(BuildContext context) {
    final days = <Widget>[
      Container(
        width: 76,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: navy,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          '${today.day}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    ];
    return Flow(
      title: 'Paso 3 de 3',
      progress: 1,
      back: () => Navigator.pop(context),
      next: () => widget.onDone(today, widget.time),
      nextText: 'Finalizar Agendamiento',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Elija Fecha y Hora',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
          const Text('Seleccione el dia y el horario que mejor le convenga.'),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: line, width: 1.5),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: null,
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Text(
                      'Hoy, ${monthName(today.month)} ${today.year}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: null,
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(spacing: 6, runSpacing: 6, children: days),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Card(
            elevation: 0,
            color: const Color(0xffe8f1ff),
            child: ListTile(
              leading: const Icon(Icons.schedule, color: navy),
              title: const Text(
                'Horario asignado',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text('${widget.time}\nMédico: ${widget.doctor}'),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            color: navy,
            child: Text(
              'Cita confirmada para: Hoy, ${formatDate(today)}, ${widget.time}\nMedico: ${widget.doctor}',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  String monthName(int value) => monthNames[value];
}

class Flow extends StatelessWidget {
  final String title;
  final double progress;
  final Widget child;
  final VoidCallback back, next;
  final String nextText;
  const Flow({
    super.key,
    required this.title,
    required this.progress,
    required this.child,
    required this.back,
    required this.next,
    this.nextText = 'Continuar',
  });
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          const Top(),
          LinearProgressIndicator(value: progress, color: navy),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: child,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                OutlinedButton(
                  onPressed: back,
                  child: const Text('Volver Atras'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: next,
                  child: Text(nextText),
                  style: FilledButton.styleFrom(
                    backgroundColor: navy,
                    minimumSize: const Size.fromHeight(48),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

void snack(BuildContext c, String s) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(s)));

class Success extends StatelessWidget {
  final String doctor, time;
  final DateTime date;
  final VoidCallback onHome;
  const Success({
    super.key,
    required this.doctor,
    required this.date,
    required this.time,
    required this.onHome,
  });
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Top(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const CircleAvatar(
                    radius: 35,
                    backgroundColor: Color(0xff9ce9ce),
                    child: Icon(Icons.check, color: navy, size: 42),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Cita Agendada con\nExito!',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Hemos enviado los detalles a su correo electronico y recordatorio via mensaje.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 22),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Medico Especialista\n$doctor\n\nFecha Seleccionada\n${formatDate(date)}\n\nHora Programada\n$time',
                        style: const TextStyle(fontSize: 17, height: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        Image.asset(
                          'assets/medical_center.png',
                          height: 130,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                        const Chip(label: Text('Centro Medico San Lucas')),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: onHome,
                    style: FilledButton.styleFrom(backgroundColor: navy),
                    child: const Text('Entendido, volver al Inicio'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Medicines extends StatelessWidget {
  const Medicines({super.key});
  @override
  Widget build(BuildContext context) => Column(
    children: [
      const Top(),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const Text(
              'Mis Medicinas',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 18),
            medicine('Losartan 50 mg', '1 tableta - Cada 12 horas', '08:00 AM'),
            medicine(
              'Paracetamol 500 mg',
              '1 tableta - Segun necesidad',
              '02:00 PM',
            ),
          ],
        ),
      ),
    ],
  );
  static Widget medicine(String a, String b, String c) => Card(
    elevation: 0,
    shape: RoundedRectangleBorder(
      side: const BorderSide(color: line),
      borderRadius: BorderRadius.circular(10),
    ),
    child: ExpansionTile(
      leading: const CircleAvatar(
        backgroundColor: Color(0xff9ce9ce),
        child: Icon(Icons.medication, color: navy),
      ),
      title: Text(a, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(b),
      trailing: Text(
        c,
        style: const TextStyle(color: navy, fontWeight: FontWeight.bold),
      ),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: const [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Doctor que la receto: Dra. Elena Martinez\nFecha de receta: 12 de septiembre de 2023\nDosis: tomar despues del desayuno\nDuracion: 30 dias',
            style: TextStyle(height: 1.6),
          ),
        ),
      ],
    ),
  );
}

class Appointments extends StatelessWidget {
  final DateTime? date;
  final String? doctor;
  final String? time;
  const Appointments({super.key, this.date, this.doctor, this.time});
  @override
  Widget build(BuildContext context) => Column(
    children: [
      const Top(),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const Text(
              'Mis Citas',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 18),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                side: const BorderSide(color: navy),
                borderRadius: BorderRadius.circular(10),
              ),
              child: ExpansionTile(
                leading: const Icon(Icons.calendar_month, color: navy),
                title: Text(
                  'Proxima cita',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  date == null
                      ? 'Aun no tienes citas agendadas'
                      : 'Medicina General\n${formatDate(date!)} - ${time ?? ''}',
                ),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Doctor: ${doctor ?? 'Pendiente'}\nEspecialidad: Medicina General\nLugar: Centro Medico Vanguardia\nDireccion: Av. Principal 123, La Paz\nEstado: Confirmada',
                      style: TextStyle(height: 1.6),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class Profile extends StatelessWidget {
  const Profile({super.key});
  @override
  Widget build(BuildContext context) => Column(
    children: [
      const Top(),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const CircleAvatar(
              radius: 42,
              backgroundColor: Color(0xffdce8ed),
              child: Icon(Icons.person, size: 52, color: navy),
            ),
            const SizedBox(height: 12),
            const Center(
              child: Text(
                'Maria Gonzalez',
                style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 22),
            const Card(
              child: ListTile(
                title: Text('Telefono'),
                subtitle: Text('+591 700 00000'),
              ),
            ),
            const Card(
              child: ListTile(
                title: Text('Direccion registrada'),
                subtitle: Text('Av. Principal 123, La Paz'),
              ),
            ),
            const Card(
              child: ListTile(
                title: Text('Contacto de emergencia'),
                subtitle: Text('Carlos Gonzalez - +591 711 11111'),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
