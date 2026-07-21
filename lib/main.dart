import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  void initState() {
    super.initState();
    _loadSavedUser();
  }

  Future<void> _loadSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final savedName = prefs.getString('userName');
    final savedId = prefs.getString('userId');
    if (!mounted) return;
    setState(() {
      if (savedName != null && savedName.isNotEmpty)
        nameController.text = savedName;
      if (savedId != null && savedId.isNotEmpty) idController.text = savedId;
    });
  }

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
      final name = nameController.text.trim();
      final id = idController.text.trim();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('userName', name);
      await prefs.setString('userId', id);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => Shell(
            autoStartBooking: true,
            userName: name,
            userId: id,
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
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Ingresa tus datos para comenzar a gestionar tu cita.',
                  style: TextStyle(fontSize: 20, color: Colors.black54),
                ),
                const SizedBox(height: 28),
                const Text(
                  'Cedula',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                ),
                const SizedBox(height: 7),
                TextFormField(
                  controller: idController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.badge_outlined, size: 28),
                    hintText: 'Ej. 12345678',
                    border: OutlineInputBorder(),
                    hintStyle: TextStyle(fontSize: 18),
                  ),
                  validator: (value) {
                    final v = value?.trim() ?? '';
                    if (v.isEmpty) return 'La cedula es obligatoria';
                    if (!RegExp(r'^\d+$').hasMatch(v))
                      return 'Solo numeros en la cedula';
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                const Text(
                  'Nombres completos',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                ),
                const SizedBox(height: 7),
                TextFormField(
                  controller: nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.person_outline, size: 28),
                    hintText: 'Ej. Maria Gonzalez',
                    border: OutlineInputBorder(),
                    hintStyle: TextStyle(fontSize: 18),
                  ),
                  validator: (value) {
                    final v = value?.trim() ?? '';
                    if (v.isEmpty) return 'Los nombres son obligatorios';
                    if (v.length < 3)
                      return 'Ingresa tus nombres completos';
                    return null;
                  },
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
                      Icon(Icons.location_on_outlined, color: navy, size: 28),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Usaremos tu ubicacion para mostrarte el centro medico mas cercano.',
                          style: TextStyle(height: 1.4, fontSize: 18),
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
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.arrow_forward, size: 26),
                    label: Text(
                      loading
                          ? 'Detectando ubicacion...'
                          : 'Continuar a gestionar mi cita',
                      style: const TextStyle(fontSize: 20),
                    ),
                    style: ButtonStyle(
                      backgroundColor: WidgetStatePropertyAll(navy),
                      padding: WidgetStatePropertyAll(
                        EdgeInsets.symmetric(vertical: 20),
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
  final String? userId;
  final double? latitude;
  final double? longitude;
  const Shell({
    super.key,
    this.autoStartBooking = false,
    this.userName,
    this.userId,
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
  void openStep3(String doctor) => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => Step3(
        doctor: doctor,
        onDone: (date, time) => openSuccess(doctor, date, time),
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
      Home(
        onBook: booking,
        onMedicines: () => nav(1),
        onHouse: () => houseDialog(context),
        userName: widget.userName,
      ),
      const Medicines(),
      Appointments(date: savedDate, doctor: savedDoctor, time: savedTime),
      Profile(userName: widget.userName, userId: widget.userId),
    ];
    return Scaffold(
      body: SafeArea(child: pages[tab]),
      bottomNavigationBar: NavigationBar(
        height: 70,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        selectedIndex: tab,
        onDestinationSelected: nav,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined, size: 30),
            selectedIcon: Icon(Icons.home, size: 30),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.medication_outlined, size: 30),
            label: 'Medicinas',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined, size: 30),
            label: 'Citas',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline, size: 30),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }

  void houseDialog(BuildContext context) => showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Medico a domicilio', style: TextStyle(fontSize: 24)),
      content: const Text(
        'Confirmas que deseas un medico en tu direccion registrada?',
        style: TextStyle(fontSize: 22),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('No', style: TextStyle(fontSize: 20)),
        ),
        FilledButton(
          onPressed: () {
            Navigator.pop(context);
            showDialog(
              context: context,
              builder: (_) => const AlertDialog(
                title: Text('Solicitud enviada', style: TextStyle(fontSize: 24)),
                content: Text('Un medico va en camino.', style: TextStyle(fontSize: 22)),
              ),
            );
          },
          child: const Text('Si, confirmar', style: TextStyle(fontSize: 20)),
        ),
      ],
    ),
  );
}

class Top extends StatelessWidget {
  final bool home;
  final VoidCallback? help;
  final String? userName;
  const Top({super.key, this.home = false, this.help, this.userName});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: line)),
    ),
    child: Row(
      children: [
        const CircleAvatar(
          radius: 24,
          backgroundImage: AssetImage('assets/logo.png'),
          backgroundColor: Color(0xffdce8ed),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            home
                ? 'Buenas tardes,\n${userName ?? ''}'.trim()
                : 'MediCerca',
            style: const TextStyle(
              color: navy,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        IconButton(
          onPressed: help,
          icon: const Icon(Icons.help_outline, color: navy, size: 34),
        ),
      ],
    ),
  );
}

class Home extends StatelessWidget {
  final VoidCallback onBook, onHouse, onMedicines;
  final String? userName;
  const Home({
    super.key,
    required this.onBook,
    required this.onMedicines,
    required this.onHouse,
    this.userName,
  });
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Top(
          home: true,
          userName: userName,
          help: () => showDialog(
            context: context,
            builder: (_) => const AlertDialog(
              title: Text('Necesitas ayuda?', style: TextStyle(fontSize: 24)),
              content: Text(
                'Llama a Soporte o mira el video Como usar la app.',
                style: TextStyle(fontSize: 22),
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              const Text(
                'Como podemos\nayudarte hoy?',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Selecciona una de las opciones\nprincipales para comenzar.',
                style: TextStyle(fontSize: 22),
              ),
              const SizedBox(height: 24),
              Action(
                icon: Icons.calendar_month,
                title: 'Agendar una Cita\nMedica',
                color: const Color(0xffd8e7ff),
                tap: onBook,
              ),
              Action(
                icon: Icons.medication,
                title: 'Ver mis Recetas',
                color: const Color(0xff9ce9ce),
                tap: onMedicines,
              ),
              Action(
                icon: Icons.home_outlined,
                title: 'Solicitar Medico a\nCasa',
                color: const Color(0xffffd9d5),
                tap: onHouse,
              ),
            ],
          ),
        ),
      ],
    );
  }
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
      minVerticalPadding: 16,
      leading: CircleAvatar(
        radius: 32,
        backgroundColor: color,
        child: Icon(icon, color: navy, size: 30),
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: navy,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
      trailing: const Icon(Icons.chevron_right, size: 32),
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
          const Center(child: Text('PROGRESO DE LA CITA', style: TextStyle(fontSize: 18))),
        const Center(
          child: Text(
            'Elija la especialidad',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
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
            style: TextStyle(fontSize: 18),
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
      leading: const Icon(Icons.medical_services_outlined, color: navy, size: 30),
      title: Text(
        text,
        style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
      ),
      trailing: selected ? const Icon(Icons.check_circle, color: navy, size: 30) : null,
    ),
  );
}

class Step2 extends StatefulWidget {
  final String specialty;
  final ValueChanged<String> onNext;
  const Step2({super.key, required this.specialty, required this.onNext});
  @override
  State<Step2> createState() => _Step2State();
}

class _Step2State extends State<Step2> {
  String? selected;
  @override
  Widget build(BuildContext context) {
    final docs = widget.specialty == 'Cardiologia'
        ? ['Dra. Elena Martinez']
        : ['Dr. Roberto Sanchez', 'Dra. Ana Rosa Silva', 'Dr. Alberto Ruiz'];
    final cards = docs
        .map(
          (d) => Card(
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              side: BorderSide(color: selected == d ? navy : line, width: 1.7),
              borderRadius: BorderRadius.circular(10),
            ),
            child: ListTile(
              onTap: () => setState(() => selected = d),
              contentPadding: const EdgeInsets.all(14),
              leading: const CircleAvatar(
                radius: 34,
                backgroundColor: Color(0xffdce8ed),
                child: Icon(Icons.person, color: navy, size: 32),
              ),
              title: Text(
                d,
                style: const TextStyle(
                  color: navy,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: const Text('Medicina General\nHoy, 16:30', style: TextStyle(fontSize: 18)),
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
          : () => widget.onNext(selected!),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Paso 2 de 3',
            style: TextStyle(color: navy, fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const SizedBox(height: 22),
          const Text(
            'Elija su Medico',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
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
  final void Function(DateTime date, String time) onDone;
  const Step3({super.key, required this.doctor, required this.onDone});
  @override
  State<Step3> createState() => _Step3State();
}

class _Step3State extends State<Step3> {
  int month = DateTime.now().month;
  int year = DateTime.now().year;
  int day = DateTime.now().day;
  String? time;
  bool useManualDate = false;
  final manualDateController = TextEditingController();
  String? manualDateError;

  @override
  void dispose() {
    manualDateController.dispose();
    super.dispose();
  }

  DateTime? parseManualDate(String input) {
    final regex = RegExp(r'^(\d{2})-(\d{2})-(\d{4})$');
    final match = regex.firstMatch(input.trim());
    if (match == null) return null;
    final d = int.parse(match.group(1)!);
    final m = int.parse(match.group(2)!);
    final y = int.parse(match.group(3)!);
    if (m < 1 || m > 12 || d < 1 || d > 31) return null;
    try {
      final date = DateTime(y, m, d);
      if (date.day != d) return null;
      return date;
    } catch (_) {
      return null;
    }
  }

  Widget slot(String x) => Expanded(
    child: Padding(
      padding: const EdgeInsets.only(right: 10, top: 10),
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: time == x ? navy : null,
          foregroundColor: time == x ? Colors.white : Colors.black,
          minimumSize: const Size.fromHeight(52),
        ),
        onPressed: () => setState(() => time = x),
        child: Text(x, style: const TextStyle(fontSize: 20)),
      ),
    ),
  );
  @override
  Widget build(BuildContext context) {
    final totalDays = DateTime(year, month + 1, 0).day;
    final days = List<Widget>.generate(totalDays, (i) {
      final value = i + 1;
      final active = value == day;
      return InkWell(
        onTap: () => setState(() => day = value),
        borderRadius: BorderRadius.circular(6),
        child: Container(
          width: 42,
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? navy : Colors.white,
            border: Border.all(color: active ? navy : line),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            '$value',
            style: TextStyle(color: active ? Colors.white : Colors.black, fontSize: 20),
          ),
        ),
      );
    });

    final selectedDate = useManualDate
        ? parseManualDate(manualDateController.text)
        : DateTime(year, month, day);

    return Flow(
      title: 'Paso 3 de 3',
      progress: 1,
      back: () => Navigator.pop(context),
      next: time == null
          ? () => snack(context, 'Selecciona un horario')
          : () {
              final date = useManualDate
                  ? parseManualDate(manualDateController.text)
                  : DateTime(year, month, day);
              if (date == null) {
                setState(() => manualDateError = 'Fecha invalida. Use dd-mm-aaaa');
                return;
              }
              widget.onDone(date, time!);
            },
      nextText: 'Finalizar Agendamiento',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Elija Fecha y Hora',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
          const Text('Seleccione el dia y el horario que mejor le convenga.', style: TextStyle(fontSize: 20)),
          const SizedBox(height: 18),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => setState(() => useManualDate = false),
                  icon: Icon(Icons.calendar_month, size: 24, color: !useManualDate ? Colors.white : navy),
                  label: Text('Calendario', style: TextStyle(fontSize: 18, color: !useManualDate ? Colors.white : navy)),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: !useManualDate ? navy : null,
                    foregroundColor: !useManualDate ? Colors.white : navy,
                    minimumSize: const Size.fromHeight(50),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => setState(() => useManualDate = true),
                  icon: Icon(Icons.edit_calendar, size: 24, color: useManualDate ? Colors.white : navy),
                  label: Text('Manual', style: TextStyle(fontSize: 18, color: useManualDate ? Colors.white : navy)),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: useManualDate ? navy : null,
                    foregroundColor: useManualDate ? Colors.white : navy,
                    minimumSize: const Size.fromHeight(50),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (useManualDate) ...[
            TextField(
              controller: manualDateController,
              keyboardType: TextInputType.datetime,
              style: const TextStyle(fontSize: 22),
              maxLength: 10,
              decoration: InputDecoration(
                hintText: 'dd-mm-aaaa',
                hintStyle: const TextStyle(fontSize: 20),
                errorText: manualDateError,
                prefixIcon: const Icon(Icons.calendar_today, size: 26),
                border: const OutlineInputBorder(),
                counterText: '',
              ),
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (value) {
                setState(() => manualDateError = null);
                final raw = value.replaceAll('-', '');
                if (raw.length > 8) return;
                String formatted = raw;
                if (raw.length > 2) formatted = '${raw.substring(0, 2)}-${raw.substring(2)}';
                if (raw.length > 4) formatted = '${raw.substring(0, 2)}-${raw.substring(2, 4)}-${raw.substring(4)}';
                if (formatted != value) {
                  manualDateController.value = TextEditingValue(
                    text: formatted,
                    selection: TextSelection.collapsed(offset: formatted.length),
                  );
                }
              },
            ),
            if (selectedDate != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  'Fecha seleccionada: ${formatDate(selectedDate)}',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: navy),
                ),
              ),
          ] else ...[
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
                        onPressed: previousMonth,
                        icon: const Icon(Icons.chevron_left, size: 30),
                      ),
                      Text(
                        '${monthName(month)} $year',
                        style: const TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        onPressed: nextMonth,
                        icon: const Icon(Icons.chevron_right, size: 30),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(spacing: 6, runSpacing: 6, children: days),
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          const Text(
            'Turnos de Manana',
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
          ),
          Row(children: [slot('09:00 AM'), slot('10:30 AM')]),
          const SizedBox(height: 12),
          const Text(
            'Turnos de Tarde',
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
          ),
          Row(children: [slot('02:30 PM'), slot('04:00 PM')]),
          if (time != null && selectedDate != null)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 18),
              padding: const EdgeInsets.all(14),
              color: navy,
              child: Text(
                'Cita confirmada para: ${formatDate(selectedDate)}, $time\nMedico: ${widget.doctor}',
                style: const TextStyle(color: Colors.white, fontSize: 20),
              ),
            ),
        ],
      ),
    );
  }

  void previousMonth() => setState(() {
    month--;
    if (month == 0) {
      month = 12;
      year--;
    }
    day = 1;
  });

  void nextMonth() => setState(() {
    month++;
    if (month == 13) {
      month = 1;
      year++;
    }
    day = 1;
  });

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
                  child: const Text('Volver Atras', style: TextStyle(fontSize: 20)),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: next,
                  child: Text(nextText, style: const TextStyle(fontSize: 20)),
                  style: FilledButton.styleFrom(
                    backgroundColor: navy,
                    minimumSize: const Size.fromHeight(56),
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
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(
      content: Text(s, style: const TextStyle(fontSize: 20)),
      behavior: SnackBarBehavior.floating,
    ));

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
                    radius: 42,
                    backgroundColor: Color(0xff9ce9ce),
                    child: Icon(Icons.check, color: navy, size: 52),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Cita Agendada con\nExito!',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Hemos enviado los detalles a su correo electronico y recordatorio via mensaje.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 20),
                  ),
                  const SizedBox(height: 22),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Medico Especialista\n$doctor\n\nFecha Seleccionada\n${formatDate(date)}\n\nHora Programada\n$time',
                        style: const TextStyle(fontSize: 22, height: 1.5),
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
                        const Chip(label: Text('Centro Medico San Lucas', style: TextStyle(fontSize: 16))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: onHome,
                    style: FilledButton.styleFrom(
                      backgroundColor: navy,
                      minimumSize: const Size.fromHeight(56),
                    ),
                    child: const Text('Entendido, volver al Inicio', style: TextStyle(fontSize: 20)),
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
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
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
        child: Icon(Icons.medication, color: navy, size: 28),
      ),
      title: Text(a, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
      subtitle: Text(b, style: const TextStyle(fontSize: 18)),
      trailing: Text(
        c,
        style: const TextStyle(color: navy, fontWeight: FontWeight.bold, fontSize: 18),
      ),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: const [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Doctor que la receto: Dra. Elena Martinez\nFecha de receta: 12 de septiembre de 2023\nDosis: tomar despues del desayuno\nDuracion: 30 dias',
            style: TextStyle(height: 1.6, fontSize: 18),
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
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 18),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                side: const BorderSide(color: navy),
                borderRadius: BorderRadius.circular(10),
              ),
              child: ExpansionTile(
                leading: const Icon(Icons.calendar_month, color: navy, size: 30),
                title: Text(
                  'Proxima cita',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
                ),
                subtitle: Text(
                  date == null
                      ? 'Aun no tienes citas agendadas'
                      : 'Medicina General\n${formatDate(date!)} - ${time ?? ''}',
                  style: const TextStyle(fontSize: 18),
                ),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Doctor: ${doctor ?? 'Pendiente'}\nEspecialidad: Medicina General\nLugar: Centro Medico Vanguardia\nDireccion: Av. Principal 123, La Paz\nEstado: Confirmada',
                      style: TextStyle(height: 1.6, fontSize: 18),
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
  final String? userName;
  final String? userId;
  const Profile({super.key, this.userName, this.userId});
  @override
  Widget build(BuildContext context) => Column(
    children: [
      const Top(),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const CircleAvatar(
              radius: 50,
              backgroundColor: Color(0xffdce8ed),
              child: Icon(Icons.person, size: 62, color: navy),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                userName ?? 'Usuario',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 22),
            Card(
              child: ListTile(
                title: Text('Cedula', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                subtitle: Text(userId ?? 'No registrada', style: TextStyle(fontSize: 18)),
              ),
            ),
            Card(
              child: ListTile(
                title: Text('Telefono', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                subtitle: Text('+591 700 00000', style: TextStyle(fontSize: 18)),
              ),
            ),
            Card(
              child: ListTile(
                title: Text('Direccion registrada', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                subtitle: Text('Av. Principal 123, La Paz', style: TextStyle(fontSize: 18)),
              ),
            ),
            Card(
              child: ListTile(
                title: Text('Contacto de emergencia', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                subtitle: Text('Carlos Gonzalez - +591 711 11111', style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
