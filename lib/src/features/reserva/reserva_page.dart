import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ReservaPage extends StatefulWidget {
  final String? restaurantName;

  const ReservaPage({super.key, this.restaurantName});

  @override
  State<ReservaPage> createState() => _ReservaPageState();
}

class _ReservaPageState extends State<ReservaPage> {
  // Clave global para el Formulario para validación
  final _formKey = GlobalKey<FormState>();

  // Controladores para los campos de texto
  final _fullNameController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _fechaController = TextEditingController();
  final _horaController = TextEditingController();
  final _restaurantNameController =
      TextEditingController(); // Nuevo controlador para el restaurante

  // Nodos de foco para controlar el flujo de navegación
  final _fullNameFocusNode = FocusNode();
  final _telefonoFocusNode = FocusNode();
  final _personasFocusNode = FocusNode();
  final _fechaFocusNode = FocusNode();
  final _horaFocusNode = FocusNode();
  final _restaurantNameFocusNode = FocusNode(); // Nuevo focus node

  // Estado del formulario
  int _personas = 1;
  String? _zonaSeleccionada = 'Terraza';
  bool _isFormComplete = false;
  DateTime? _fechaSeleccionada;
  TimeOfDay? _horaSeleccionada;

  // Paleta de colores
  final Color primary = const Color.fromARGB(255, 138, 158, 141);
  final Color primaryDisabled = const Color.fromARGB(255, 105, 121, 108);
  final Color backgroundLight = const Color(0xFFF8F8F8);
  final Color surfaceLight = const Color(0xFFFFFFFF);
  final Color borderLight = const Color(0xFFDDDDDD);
  final Color textLight = const Color(0xFF333333);
  final Color mutedLight = const Color(0xFF666666);

  @override
  void initState() {
    super.initState();
    _loadUserData(); // Cargar datos del usuario
    // Inicializar el controlador del nombre del restaurante
    if (widget.restaurantName != null) {
      _restaurantNameController.text = widget.restaurantName!;
    }
    // Añadir listeners para comprobar el estado del formulario en tiempo real
    _fullNameController.addListener(_updateFormState);
    _telefonoController.addListener(_updateFormState);
    _fechaController.addListener(_updateFormState);
    _horaController.addListener(_updateFormState);
    _restaurantNameController.addListener(_updateFormState);
  }

  Future<void> _loadUserData() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        final response = await Supabase.instance.client
            .from('profiles')
            .select('full_name')
            .eq('id', user.id)
            .single();
        if (response['full_name'] != null) {
          setState(() {
            _fullNameController.text = response['full_name'];
          });
        }
      }
    } catch (e) {
      debugPrint('Error loading user data: $e');
    }
  }

  @override
  void dispose() {
    // Liberar recursos para evitar fugas de memoria
    _fullNameController.dispose();
    _telefonoController.dispose();
    _fechaController.dispose();
    _horaController.dispose();
    _restaurantNameController.dispose(); // Disponer del nuevo controlador

    _fullNameFocusNode.dispose();
    _telefonoFocusNode.dispose();
    _personasFocusNode.dispose();
    _fechaFocusNode.dispose();
    _horaFocusNode.dispose();
    _restaurantNameFocusNode.dispose(); // Disponer del nuevo focus node
    super.dispose();
  }

  // Actualiza el estado del botón de confirmación
  void _updateFormState() {
    final isComplete = _fullNameController.text.isNotEmpty &&
        _telefonoController.text.isNotEmpty &&
        _fechaController.text.isNotEmpty &&
        _horaController.text.isNotEmpty &&
        _restaurantNameController.text.isNotEmpty && // Validar el nuevo campo
        _zonaSeleccionada != null;

    if (_isFormComplete != isComplete) {
      setState(() {
        _isFormComplete = isComplete;
      });
    }
  }

  // Procesa el envío del formulario
  Future<void> _submitForm() async {
    // Primero, valida que todos los campos del formulario cumplan las reglas
    if (!_formKey.currentState!.validate()) {
      return; // Si el formulario no es válido, no hace nada.
    }

    // Muestra un indicador de carga
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final supabase = Supabase.instance.client;

      // Convertir fecha a formato ISO (YYYY-MM-DD)
      String fechaISO = '';
      if (_fechaSeleccionada != null) {
        fechaISO = _fechaSeleccionada!.toIso8601String().split('T')[0];
      } else {
        // Si no hay fecha seleccionada, intentar parsear del texto
        final fechaParts = _fechaController.text.split('/');
        if (fechaParts.length == 3) {
          final day = fechaParts[0].padLeft(2, '0');
          final month = fechaParts[1].padLeft(2, '0');
          final year = fechaParts[2];
          fechaISO = '$year-$month-$day';
        } else {
          throw Exception('Formato de fecha inválido');
        }
      }

      // Convertir hora a formato 24 horas (HH:mm)
      String hora24 = '';
      if (_horaSeleccionada != null) {
        final hour = _horaSeleccionada!.hour.toString().padLeft(2, '0');
        final minute = _horaSeleccionada!.minute.toString().padLeft(2, '0');
        hora24 = '$hour:$minute';
      } else {
        // Si no hay hora seleccionada, intentar parsear del texto
        final horaText = _horaController.text;
        // Intentar parsear formato 12 horas (ej: "2:30 PM")
        if (horaText.contains('AM') || horaText.contains('PM')) {
          final parts = horaText
              .replaceAll('AM', '')
              .replaceAll('PM', '')
              .trim()
              .split(':');
          if (parts.length == 2) {
            int hour = int.parse(parts[0]);
            int minute = int.parse(parts[1]);
            if (horaText.contains('PM') && hour != 12) hour += 12;
            if (horaText.contains('AM') && hour == 12) hour = 0;
            hora24 =
                '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
          } else {
            throw Exception('Formato de hora inválido');
          }
        } else {
          // Asumir formato 24 horas
          hora24 = horaText;
        }
      }

      // Obtener el usuario actual y agregar su ID al mapa de datos.
      // Si no hay usuario, lanzar un error.
      final user = supabase.auth.currentUser;
      if (user == null) {
        throw Exception("No hay usuario logueado.");
      }

      // --- VERIFICAR RESERVAS DUPLICADAS ---
      if (_restaurantNameController.text.isEmpty) {
        throw Exception("Nombre del restaurante no proporcionado.");
      }

      final existingReservations = await supabase
          .from('reservations')
          .select()
          .eq('user_id', user.id)
          .eq('restaurant_name', _restaurantNameController.text)
          .eq('reservation_date', fechaISO)
          .eq('reservation_time', hora24)
          .limit(1);

      if (existingReservations.isNotEmpty) {
        // Cierra el indicador de carga
        // ignore: use_build_context_synchronously
        Navigator.of(context).pop();

        // Muestra un mensaje de advertencia al usuario
        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'Ya tienes una reserva en este restaurante, día y hora.'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 5)),
        );
        return; // Detiene el proceso de reserva.
      }
      // --- FIN VERIFICAR RESERVAS DUPLICADAS ---

      // Preparar los datos de la reserva
      final reservaData = <String, dynamic>{
        'full_name': _fullNameController.text.trim(),
        'phone_number': _telefonoController.text.trim(),
        'restaurant_name':
            _restaurantNameController.text, // Usamos el nuevo controlador
        'reservation_date': fechaISO,
        'reservation_time': hora24,
        'people_count': _personas,
        'area': _zonaSeleccionada,
        'user_id': user.id, // Agregamos el user_id
        'created_at': DateTime.now().toIso8601String(),
      };

      await supabase.from('reservations').insert(reservaData);

      // Cierra el indicador de carga
      // ignore: use_build_context_synchronously
      Navigator.of(context).pop();

      // Navega a la página de confirmación
      // ignore: use_build_context_synchronously
      Navigator.of(context).pushNamed('/reservation-confirmation');
    } on PostgrestException catch (error) {
      // Cierra el indicador de carga
      // ignore: use_build_context_synchronously
      Navigator.of(context).pop();

      // Muestra un mensaje de error específico de Supabase con más detalles
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                'Error al guardar la reserva: ${error.message}\nCódigo: ${error.code ?? "N/A"}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5)),
      );

      // Imprimir detalles del error para depuración
      debugPrint('Error de Supabase: ${error.message}');
      debugPrint('Código: ${error.code}');
      debugPrint('Detalles: ${error.details}');
    } catch (error, stackTrace) {
      // Cierra el indicador de carga
      // ignore: use_build_context_synchronously
      Navigator.of(context).pop();

      // Muestra un mensaje de error genérico
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Error al guardar la reserva: $error'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5)),
      );

      // Imprimir detalles del error para depuración
      debugPrint('Error al guardar reserva: $error');
      debugPrint('Stack trace: $stackTrace');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundLight,
      appBar: AppBar(
        backgroundColor: backgroundLight,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textLight),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('Haz tu Reserva',
            style: TextStyle(color: textLight, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionTitle('Detalles de Contacto'),
                const SizedBox(height: 16),
                _buildFullNameField(),
                const SizedBox(height: 16),
                _buildTelefonoField(),
                const SizedBox(height: 24),
                _buildSectionTitle('Detalles de la Reserva'),
                const SizedBox(height: 16),
                _buildRestaurantField(), // Nuevo campo de restaurante
                const SizedBox(height: 16),
                _buildPersonasField(),
                const SizedBox(height: 16),
                _buildFechaField(),
                const SizedBox(height: 16),
                _buildHoraField(),
                const SizedBox(height: 16),
                _buildZonaField(),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomButton(),
    );
  }

  // --- Widgets de construcción de UI ---

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
          fontSize: 18, fontWeight: FontWeight.bold, color: textLight),
    );
  }

  Widget _buildFullNameField() {
    return TextFormField(
      controller: _fullNameController,
      focusNode: _fullNameFocusNode,
      textInputAction: TextInputAction.next,
      decoration: _inputDecoration('Ingresa tu nombre completo'),
      validator: (value) =>
          value!.isEmpty ? 'El nombre completo es obligatorio' : null,
      onEditingComplete: () =>
          FocusScope.of(context).requestFocus(_telefonoFocusNode),
    );
  }

  Widget _buildTelefonoField() {
    return TextFormField(
      controller: _telefonoController,
      focusNode: _telefonoFocusNode,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.next,
      maxLength: 10, // Limitar a 10 dígitos
      decoration: _inputDecoration('Ingresa tu número de teléfono'),
      validator: (value) {
        if (value!.isEmpty) {
          return 'El teléfono es obligatorio';
        }
        if (value.length != 10) {
          return 'El teléfono debe tener 10 dígitos';
        }
        return null;
      },
      onEditingComplete: () =>
          FocusScope.of(context).requestFocus(_personasFocusNode),
    );
  }

  Widget _buildRestaurantField() {
    return TextFormField(
      controller: _restaurantNameController,
      focusNode: _restaurantNameFocusNode,
      textInputAction: TextInputAction.next,
      readOnly: widget.restaurantName != null, // Solo lectura si se pre-rellena
      decoration: _inputDecoration('Nombre del restaurante'),
      validator: (value) =>
          value!.isEmpty ? 'El nombre del restaurante es obligatorio' : null,
      onEditingComplete: () =>
          FocusScope.of(context).requestFocus(_personasFocusNode),
    );
  }

  Widget _buildPersonasField() {
    return _buildCard(
      focusNode: _personasFocusNode,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Número de personas', style: TextStyle(color: textLight)),
          Row(
            children: [
              _circleButton(Icons.remove, () {
                if (_personas > 1) setState(() => _personas--);
              }),
              SizedBox(
                width: 40,
                child: Text(
                  '$_personas',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              _circleButton(Icons.add, () => setState(() => _personas++)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFechaField() {
    return TextFormField(
      controller: _fechaController,
      focusNode: _fechaFocusNode,
      readOnly: true,
      decoration: _inputDecoration('Seleccionar fecha',
          suffixIcon: Icon(Icons.calendar_today, color: mutedLight)),
      validator: (value) => value!.isEmpty ? 'La fecha es obligatoria' : null,
      onTap: () async {
        FocusScope.of(context).requestFocus(_fechaFocusNode);
        DateTime? pickedDate = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 365)),
        );
        if (pickedDate != null) {
          setState(() {
            _fechaSeleccionada = pickedDate;
            _fechaController.text =
                "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
          });
          // ignore: use_build_context_synchronously
          FocusScope.of(context).requestFocus(_horaFocusNode);
        }
      },
    );
  }

  Widget _buildHoraField() {
    return TextFormField(
      controller: _horaController,
      focusNode: _horaFocusNode,
      readOnly: true,
      decoration: _inputDecoration('Seleccionar hora',
          suffixIcon: Icon(Icons.access_time, color: mutedLight)),
      validator: (value) => value!.isEmpty ? 'La hora es obligatoria' : null,
      onTap: () async {
        FocusScope.of(context).requestFocus(_horaFocusNode);
        TimeOfDay? pickedTime = await showTimePicker(
          context: context,
          initialTime: TimeOfDay.now(),
        );
        if (pickedTime != null) {
          setState(() {
            _horaSeleccionada = pickedTime;
            // ignore: use_build_context_synchronously
            _horaController.text = pickedTime.format(context);
          });
          // ignore: use_build_context_synchronously
          FocusScope.of(context).unfocus(); // Cierra el teclado
        }
      },
    );
  }

  Widget _buildZonaField() {
    return DropdownButtonFormField<String>(
      initialValue: _zonaSeleccionada,
      decoration: _inputDecoration(''),
      items: ['Terraza', 'Interior', 'Balcón', 'VIP']
          .map((label) => DropdownMenuItem(
                value: label,
                child: Text(label),
              ))
          .toList(),
      onChanged: (value) {
        setState(() {
          _zonaSeleccionada = value;
        });
        _updateFormState();
      },
      validator: (value) => value == null ? 'Debes seleccionar una zona' : null,
    );
  }

  Widget _buildBottomButton() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: backgroundLight,
        border: Border(top: BorderSide(color: borderLight, width: 1.0)),
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: _isFormComplete ? primary : primaryDisabled,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: _isFormComplete ? _submitForm : null,
        child: const Text(
          'Confirmar Reserva',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  // --- Widgets de utilidad ---

  Widget _circleButton(IconData icon, VoidCallback onPressed) {
    return Material(
      color: primary.withAlpha((255 * 0.1).round()),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onPressed,
        child: SizedBox(
          width: 32,
          height: 32,
          child: Icon(icon, color: primary, size: 18),
        ),
      ),
    );
  }

  Widget _buildCard({FocusNode? focusNode, required Widget child}) {
    return Material(
      color: surfaceLight,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          if (focusNode != null) {
            FocusScope.of(context).requestFocus(focusNode);
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderLight),
          ),
          child: child,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hintText, {Widget? suffixIcon}) {
    return InputDecoration(
      hintText: hintText,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: surfaceLight,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: borderLight),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: borderLight),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: primary, width: 1.5),
      ),
    );
  }
}
