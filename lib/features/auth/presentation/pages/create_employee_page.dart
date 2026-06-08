
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/main_background.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/user_bloc.dart';
import '../../domain/entities/employee.dart';

class CreateEmployeePage extends StatefulWidget {
  const CreateEmployeePage({super.key});

  @override
  State<CreateEmployeePage> createState() => _CreateEmployeePageState();
}

class _CreateEmployeePageState extends State<CreateEmployeePage> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _positionController = TextEditingController();
  final _salaryController = TextEditingController();
  final _hoursController = TextEditingController(text: '160');
  final _passwordController = TextEditingController();

  UserRole _selectedRole = UserRole.employee;
  ShiftType _selectedShift = ShiftType.fullTime;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _positionController.dispose();
    _salaryController.dispose();
    _hoursController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    if (email.isEmpty && phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.info_rounded, color: Colors.white, size: 20),
              SizedBox(width: 10),
              Expanded(child: Text('Email yoki telefon raqamdan kamida birini kiriting')),
            ],
          ),
          backgroundColor: Colors.orange.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    final currentUser = context.read<AuthBloc>().state.currentUser;
    final isHR = currentUser?.isHR ?? false;

    final fullName = '${_firstNameController.text.trim()} ${_lastNameController.text.trim()}'.trim();
    final employee = Employee(
      id: '',
      name: fullName,
      email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
      phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
      position: _positionController.text.trim(),
      shiftType: _selectedShift,
      role: isHR ? UserRole.employee : _selectedRole,
      baseSalary: double.tryParse(_salaryController.text.trim()) ?? 0,
      expectedMonthlyHours: int.tryParse(_hoursController.text.trim()) ?? 160,
    );

    context.read<UserBloc>().add(
      UserCreateRequested(employee: employee, password: _passwordController.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = context.read<AuthBloc>().state.currentUser;
    final isHR = currentUser?.isHR ?? false;

    return BlocListener<UserBloc, UserState>(
      listenWhen: (prev, curr) => prev.isLoading && !curr.isLoading,
      listener: (context, state) {
        if (state.errorMessage == null) {
          Navigator.pop(context, true);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
        }
      },
      child: MainBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Column(
              children: [
                _buildTopBar(context),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(top: 16),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(32),
                        topRight: Radius.circular(32),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(32),
                        topRight: Radius.circular(32),
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(24, 28, 24, 40),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSectionLabel('Shaxsiy ma\'lumotlar'),
                              const SizedBox(height: 12),
                              _buildField(
                                controller: _firstNameController,
                                label: 'Ism *',
                                icon: Icons.person_outline_rounded,
                                validator: (v) => (v == null || v.trim().isEmpty)
                                    ? 'Ism kiritilishi shart'
                                    : null,
                              ),
                              const SizedBox(height: 14),
                              _buildField(
                                controller: _lastNameController,
                                label: 'Familiya *',
                                icon: Icons.person_outline_rounded,
                                validator: (v) => (v == null || v.trim().isEmpty)
                                    ? 'Familiya kiritilishi shart'
                                    : null,
                              ),
                              const SizedBox(height: 14),
                              _buildField(
                                controller: _emailController,
                                label: 'Email',
                                icon: Icons.email_outlined,
                                keyboardType: TextInputType.emailAddress,
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty) return null;
                                  if (!RegExp(r'^[\w.-]+@[\w.-]+\.\w+$').hasMatch(v.trim())) {
                                    return 'Email formati noto\'g\'ri';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 14),
                              _buildField(
                                controller: _phoneController,
                                label: 'Telefon raqam',
                                icon: Icons.phone_outlined,
                                keyboardType: TextInputType.phone,
                              ),
                              const SizedBox(height: 24),
                              _buildSectionLabel('Ish ma\'lumotlari'),
                              const SizedBox(height: 12),
                              _buildField(
                                controller: _positionController,
                                label: 'Lavozim *',
                                icon: Icons.work_outline_rounded,
                                validator: (v) => (v == null || v.trim().isEmpty)
                                    ? 'Lavozim kiritilishi shart'
                                    : null,
                              ),
                              const SizedBox(height: 14),
                              _buildField(
                                controller: _salaryController,
                                label: 'Asosiy maosh (so\'m) *',
                                icon: Icons.account_balance_wallet_outlined,
                                keyboardType: TextInputType.number,
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty) return 'Maosh kiritilishi shart';
                                  if (double.tryParse(v.trim()) == null) return 'To\'g\'ri raqam kiriting';
                                  return null;
                                },
                              ),
                              const SizedBox(height: 14),
                              _buildDropdownField<ShiftType>(
                                label: 'Ish rejimi',
                                icon: Icons.schedule_outlined,
                                value: _selectedShift,
                                items: const [
                                  DropdownMenuItem(value: ShiftType.fullTime, child: Text('Full-time')),
                                  DropdownMenuItem(value: ShiftType.partTime, child: Text('Part-time')),
                                  DropdownMenuItem(value: ShiftType.remote, child: Text('Remote')),
                                ],
                                onChanged: (v) {
                                  setState(() {
                                    _selectedShift = v!;
                                    if (v == ShiftType.partTime) {
                                      _hoursController.text = '80';
                                    } else {
                                      _hoursController.text = '160';
                                    }
                                  });
                                },
                              ),
                              const SizedBox(height: 14),
                              _buildField(
                                controller: _hoursController,
                                label: 'Oylik soat *',
                                icon: Icons.timer_outlined,
                                keyboardType: TextInputType.number,
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty) return 'Soat kiritilishi shart';
                                  if (int.tryParse(v.trim()) == null) return 'To\'g\'ri raqam kiriting';
                                  return null;
                                },
                              ),
                              if (!isHR) ...[
                                const SizedBox(height: 14),
                                _buildDropdownField<UserRole>(
                                  label: 'Rol',
                                  icon: Icons.shield_outlined,
                                  value: _selectedRole,
                                  items: const [
                                    DropdownMenuItem(value: UserRole.employee, child: Text('Xodim')),
                                    DropdownMenuItem(value: UserRole.hrManager, child: Text('HR Menejer')),
                                    DropdownMenuItem(value: UserRole.admin, child: Text('Admin')),
                                  ],
                                  onChanged: (v) => setState(() => _selectedRole = v!),
                                ),
                              ],
                              const SizedBox(height: 24),
                              _buildSectionLabel('Kirish ma\'lumotlari'),
                              const SizedBox(height: 12),
                              _buildPasswordField(),
                              const SizedBox(height: 32),
                              _buildSubmitButton(),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Yangi xodim',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                Text('Ma\'lumotlarni to\'ldiring',
                    style: TextStyle(fontSize: 12, color: Colors.white70)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.person_add_rounded, color: Colors.white, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 4),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: Colors.grey[400],
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF1A237E)),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.black45, fontSize: 14),
        prefixIcon: Icon(icon, color: const Color(0xFF377796), size: 22),
        filled: true,
        fillColor: const Color(0xFFF5F7FA),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF377796), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildDropdownField<T>({
    required String label,
    required IconData icon,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required void Function(T?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7FA),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF377796), size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<T>(
                value: value,
                isExpanded: true,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A237E),
                ),
                hint: Text(label, style: const TextStyle(color: Colors.black45, fontSize: 14)),
                items: items,
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordField() {
    return TextFormField(
      controller: _passwordController,
      obscureText: _obscurePassword,
      validator: (v) {
        if (v == null || v.isEmpty) return 'Parol kiritilishi shart';
        if (v.length < 6) return 'Parol kamida 6 ta belgi bo\'lishi kerak';
        return null;
      },
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF1A237E)),
      decoration: InputDecoration(
        labelText: 'Parol *',
        labelStyle: const TextStyle(color: Colors.black45, fontSize: 14),
        prefixIcon: const Icon(Icons.lock_outline_rounded, color: Color(0xFF377796), size: 22),
        suffixIcon: GestureDetector(
          onTap: () => setState(() => _obscurePassword = !_obscurePassword),
          child: Icon(
            _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
            color: Colors.black38,
            size: 20,
          ),
        ),
        filled: true,
        fillColor: const Color(0xFFF5F7FA),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF377796), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return BlocBuilder<UserBloc, UserState>(
      builder: (context, state) {
        return SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: state.isLoading ? null : _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF377796),
              foregroundColor: Colors.white,
              disabledBackgroundColor: const Color(0xFF377796).withValues(alpha: 0.5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              elevation: 0,
            ),
            child: state.isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                  )
                : const Text(
                    'Xodim yaratish',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
          ),
        );
      },
    );
  }
}