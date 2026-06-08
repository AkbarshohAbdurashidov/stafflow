import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/domain/entities/employee.dart';
import '../../../auth/presentation/bloc/user_bloc.dart';
import '../bloc/rbac_bloc.dart';
import '../../domain/entities/permission.dart';
import '../../domain/entities/role.dart';

class RbacManagementPage extends StatefulWidget {
  const RbacManagementPage({super.key});

  @override
  State<RbacManagementPage> createState() => _RbacManagementPageState();
}

class _RbacManagementPageState extends State<RbacManagementPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    final bloc = context.read<RbacBloc>();
    bloc.add(RbacPermissionsFetchRequested());
    bloc.add(RbacRolesFetchRequested());
    context.read<UserBloc>().add(UsersFetchRequested());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<RbacBloc, RbacState>(
      listenWhen: (prev, curr) =>
          curr.saveSuccess != prev.saveSuccess ||
          curr.userRolesAssigned != prev.userRolesAssigned ||
          curr.errorMessage != prev.errorMessage,
      listener: (context, state) {
        if (state.saveSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Muvaffaqiyatli saqlandi'),
              backgroundColor: Colors.teal,
            ),
          );
        }
        if (state.userRolesAssigned) {
          context.read<UserBloc>().add(UsersFetchRequested());
        }
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: Colors.redAccent,
            ),
          );
          context.read<RbacBloc>().add(RbacErrorCleared());
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('RBAC Boshqaruvi'),
          backgroundColor: const Color(0xFF377796),
          foregroundColor: Colors.white,
          bottom: TabBar(
            controller: _tabController,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            indicatorColor: Colors.white,
            tabs: const [
              Tab(text: 'Ruxsatlar'),
              Tab(text: 'Rollar'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _PermissionsTab(tabController: _tabController),
            _RolesTab(tabController: _tabController),
          ],
        ),
        floatingActionButton: AnimatedBuilder(
          animation: _tabController,
          builder: (context, _) {
            final isPermissionsTab = _tabController.index == 0;
            return FloatingActionButton.extended(
              onPressed: isPermissionsTab
                  ? () => _showCreatePermissionDialog(context)
                  : () => _showCreateRoleDialog(context),
              backgroundColor: const Color(0xFF377796),
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: Text(isPermissionsTab ? 'Ruxsat qo\'shish' : 'Rol qo\'shish'),
            );
          },
        ),
      ),
    );
  }

  void _showCreatePermissionDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final rbacBloc = context.read<RbacBloc>();

    showDialog(
      context: context,
      builder: (ctx) => BlocProvider.value(
        value: rbacBloc,
        child: AlertDialog(
        title: const Text('Yangi ruxsat'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nomi *',
                  hintText: 'masalan: user:read',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Nom kiritish majburiy' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: descCtrl,
                decoration: const InputDecoration(
                  labelText: 'Tavsif',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Bekor qilish'),
          ),
          BlocBuilder<RbacBloc, RbacState>(
            builder: (context, state) => FilledButton(
              onPressed: state.isSaving
                  ? null
                  : () {
                      if (formKey.currentState!.validate()) {
                        context.read<RbacBloc>().add(
                              RbacPermissionCreateRequested(
                                name: nameCtrl.text.trim(),
                                description: descCtrl.text.trim().isEmpty
                                    ? null
                                    : descCtrl.text.trim(),
                              ),
                            );
                        Navigator.pop(ctx);
                      }
                    },
              style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF377796)),
              child: const Text('Saqlash'),
            ),
          ),
        ],
        ),
      ),
    );
  }

  void _showCreateRoleDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final rbacBloc = context.read<RbacBloc>();

    showDialog(
      context: context,
      builder: (ctx) => BlocProvider.value(
        value: rbacBloc,
        child: AlertDialog(
        title: const Text('Yangi rol'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nomi *',
                  hintText: 'masalan: hr_manager',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Nom kiritish majburiy' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: descCtrl,
                decoration: const InputDecoration(
                  labelText: 'Tavsif',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Bekor qilish'),
          ),
          BlocBuilder<RbacBloc, RbacState>(
            builder: (context, state) => FilledButton(
              onPressed: state.isSaving
                  ? null
                  : () {
                      if (formKey.currentState!.validate()) {
                        context.read<RbacBloc>().add(
                              RbacRoleCreateRequested(
                                name: nameCtrl.text.trim(),
                                description: descCtrl.text.trim().isEmpty
                                    ? null
                                    : descCtrl.text.trim(),
                              ),
                            );
                        Navigator.pop(ctx);
                      }
                    },
              style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF377796)),
              child: const Text('Saqlash'),
            ),
          ),
        ],
        ),
      ),
    );
  }
}

// ─── Permissions Tab ──────────────────────────────────────────────────────────
class _PermissionsTab extends StatelessWidget {
  final TabController tabController;
  const _PermissionsTab({required this.tabController});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RbacBloc, RbacState>(
      builder: (context, state) {
        if (state.isLoading && state.permissions.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.permissions.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lock_outline, size: 64, color: Colors.grey[300]),
                const SizedBox(height: 16),
                Text('Ruxsatlar mavjud emas',
                    style: TextStyle(color: Colors.grey[500], fontSize: 16)),
                const SizedBox(height: 8),
                Text('FAB tugmasidan yangi ruxsat qo\'shing',
                    style: TextStyle(color: Colors.grey[400], fontSize: 13)),
              ],
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: () async =>
              context.read<RbacBloc>().add(RbacPermissionsFetchRequested()),
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            itemCount: state.permissions.length,
            itemBuilder: (context, index) =>
                _PermissionCard(permission: state.permissions[index]),
          ),
        );
      },
    );
  }
}

class _PermissionCard extends StatelessWidget {
  final Permission permission;
  const _PermissionCard({required this.permission});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 0,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF377796).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.vpn_key_outlined,
                  color: Color(0xFF377796), size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF377796).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      permission.name,
                      style: const TextStyle(
                        color: Color(0xFF377796),
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                  if (permission.description != null &&
                      permission.description!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      permission.description!,
                      style:
                          const TextStyle(color: Colors.black54, fontSize: 13),
                    ),
                  ],
                ],
              ),
            ),
            Text('#${permission.id}',
                style: const TextStyle(color: Colors.black38, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

// ─── Roles Tab ────────────────────────────────────────────────────────────────
class _RolesTab extends StatelessWidget {
  final TabController tabController;
  const _RolesTab({required this.tabController});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RbacBloc, RbacState>(
      builder: (context, state) {
        if (state.isLoading && state.roles.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.roles.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.admin_panel_settings_outlined,
                    size: 64, color: Colors.grey[300]),
                const SizedBox(height: 16),
                Text('Rollar mavjud emas',
                    style: TextStyle(color: Colors.grey[500], fontSize: 16)),
                const SizedBox(height: 8),
                Text('FAB tugmasidan yangi rol qo\'shing',
                    style: TextStyle(color: Colors.grey[400], fontSize: 13)),
              ],
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: () async =>
              context.read<RbacBloc>().add(RbacRolesFetchRequested()),
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            itemCount: state.roles.length,
            itemBuilder: (context, index) =>
                _RoleCard(role: state.roles[index]),
          ),
        );
      },
    );
  }
}

class _RoleCard extends StatelessWidget {
  final Role role;
  const _RoleCard({required this.role});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 0,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.indigo.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.shield_outlined,
                      color: Colors.indigo, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        role.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      if (role.description != null &&
                          role.description!.isNotEmpty)
                        Text(
                          role.description!,
                          style: const TextStyle(
                              color: Colors.black54, fontSize: 13),
                        ),
                    ],
                  ),
                ),
                Text('#${role.id}',
                    style:
                        const TextStyle(color: Colors.black38, fontSize: 12)),
              ],
            ),
            if (role.permissions.isNotEmpty) ...[
              const SizedBox(height: 10),
              const Divider(height: 1),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: role.permissions
                    .map((p) => Chip(
                          label: Text(p.name,
                              style: const TextStyle(
                                  fontSize: 11,
                                  fontFamily: 'monospace',
                                  color: Color(0xFF377796))),
                          backgroundColor:
                              const Color(0xFF377796).withValues(alpha: 0.08),
                          side: BorderSide.none,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                        ))
                    .toList(),
              ),
            ] else ...[
              const SizedBox(height: 8),
              const Text('Ruxsatlar biriktirilmagan',
                  style: TextStyle(color: Colors.black38, fontSize: 12)),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        _showAssignPermissionsSheet(context, role),
                    icon: const Icon(Icons.vpn_key_outlined, size: 16),
                    label: const Text('Ruxsat biriktirish',
                        style: TextStyle(fontSize: 12)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF377796),
                      side: const BorderSide(color: Color(0xFF377796)),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        _showAssignUserRolesSheet(context, role),
                    icon: const Icon(Icons.person_add_outlined, size: 16),
                    label: const Text('Foydalanuvchiga',
                        style: TextStyle(fontSize: 12)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.indigo,
                      side: const BorderSide(color: Colors.indigo),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAssignPermissionsSheet(BuildContext context, Role role) {
    final rbacBloc = context.read<RbacBloc>();
    final allPermissions = rbacBloc.state.permissions;

    if (allPermissions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Avval ruxsatlar ro\'yxatini yuklang')),
      );
      return;
    }

    final selected = <int>{...role.permissions.map((p) => p.id)};

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => BlocProvider.value(
        value: rbacBloc,
        child: _AssignPermissionsSheet(
          role: role,
          allPermissions: allPermissions,
          initialSelected: selected,
          onConfirm: (ids) {
            rbacBloc.add(RbacPermissionsAssignRequested(
                roleId: role.id, permissionIds: ids));
          },
        ),
      ),
    );
  }

  void _showAssignUserRolesSheet(BuildContext context, Role role) {
    final rbacBloc = context.read<RbacBloc>();
    final userBloc = context.read<UserBloc>();
    final users = userBloc.state.users;
    final allRoles = rbacBloc.state.roles;

    if (users.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Foydalanuvchilar ro\'yxati yuklanmadi')),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: rbacBloc),
          BlocProvider.value(value: userBloc),
        ],
        child: _AssignUserRolesSheet(
          users: users,
          allRoles: allRoles,
          preselectedRole: role,
          onConfirm: (userId, roleIds) {
            rbacBloc.add(RbacUserRolesAssignRequested(
                userId: userId, roleIds: roleIds));
          },
        ),
      ),
    );
  }
}

// ─── Assign Permissions Bottom Sheet ─────────────────────────────────────────
class _AssignPermissionsSheet extends StatefulWidget {
  final Role role;
  final List<Permission> allPermissions;
  final Set<int> initialSelected;
  final void Function(List<int> permissionIds) onConfirm;

  const _AssignPermissionsSheet({
    required this.role,
    required this.allPermissions,
    required this.initialSelected,
    required this.onConfirm,
  });

  @override
  State<_AssignPermissionsSheet> createState() =>
      _AssignPermissionsSheetState();
}

class _AssignPermissionsSheetState extends State<_AssignPermissionsSheet> {
  late final Set<int> _selected;

  @override
  void initState() {
    super.initState();
    _selected = {...widget.initialSelected};
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      minChildSize: 0.4,
      expand: false,
      builder: (context, scrollController) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '"${widget.role.name}" ga ruxsatlar biriktirish',
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                controller: scrollController,
                children: widget.allPermissions
                    .map((p) => CheckboxListTile(
                          title: Text(p.name,
                              style: const TextStyle(
                                  fontFamily: 'monospace', fontSize: 13)),
                          subtitle: p.description != null
                              ? Text(p.description!,
                                  style: const TextStyle(fontSize: 12))
                              : null,
                          value: _selected.contains(p.id),
                          activeColor: const Color(0xFF377796),
                          onChanged: (val) => setState(() {
                            if (val == true) {
                              _selected.add(p.id);
                            } else {
                              _selected.remove(p.id);
                            }
                          }),
                        ))
                    .toList(),
              ),
            ),
            const SizedBox(height: 12),
            BlocBuilder<RbacBloc, RbacState>(
              builder: (context, state) => SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: state.isSaving
                      ? null
                      : () {
                          widget.onConfirm(_selected.toList());
                          Navigator.pop(context);
                        },
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF377796),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: state.isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Saqlash'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Assign User Roles Bottom Sheet ───────────────────────────────────────────
class _AssignUserRolesSheet extends StatefulWidget {
  final List<Employee> users;
  final List<Role> allRoles;
  final Role preselectedRole;
  final void Function(int userId, List<int> roleIds) onConfirm;

  const _AssignUserRolesSheet({
    required this.users,
    required this.allRoles,
    required this.preselectedRole,
    required this.onConfirm,
  });

  @override
  State<_AssignUserRolesSheet> createState() => _AssignUserRolesSheetState();
}

class _AssignUserRolesSheetState extends State<_AssignUserRolesSheet> {
  Employee? _selectedUser;
  late final Set<int> _selectedRoles;

  @override
  void initState() {
    super.initState();
    _selectedRoles = {widget.preselectedRole.id};
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.65,
      maxChildSize: 0.9,
      minChildSize: 0.4,
      expand: false,
      builder: (context, scrollController) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Foydalanuvchiga rol biriktirish',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<Employee>(
              value: _selectedUser,
              decoration: const InputDecoration(
                labelText: 'Foydalanuvchi tanlang *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person_outlined),
              ),
              items: widget.users
                  .map((u) => DropdownMenuItem(
                        value: u,
                        child: Text(u.name, overflow: TextOverflow.ellipsis),
                      ))
                  .toList(),
              onChanged: (u) => setState(() => _selectedUser = u),
            ),
            const SizedBox(height: 16),
            const Text('Rollar tanlang:',
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                controller: scrollController,
                children: widget.allRoles
                    .map((r) => CheckboxListTile(
                          title: Text(r.name,
                              style: const TextStyle(fontSize: 14)),
                          subtitle: r.description != null
                              ? Text(r.description!,
                                  style: const TextStyle(fontSize: 12))
                              : null,
                          value: _selectedRoles.contains(r.id),
                          activeColor: Colors.indigo,
                          onChanged: (val) => setState(() {
                            if (val == true) {
                              _selectedRoles.add(r.id);
                            } else {
                              _selectedRoles.remove(r.id);
                            }
                          }),
                        ))
                    .toList(),
              ),
            ),
            const SizedBox(height: 12),
            BlocBuilder<RbacBloc, RbacState>(
              builder: (context, state) => SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: (state.isSaving || _selectedUser == null)
                      ? null
                      : () {
                          final userId = int.tryParse(_selectedUser!.id);
                          if (userId == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text(
                                      'Foydalanuvchi ID si noto\'g\'ri formatda')),
                            );
                            return;
                          }
                          widget.onConfirm(userId, _selectedRoles.toList());
                          Navigator.pop(context);
                        },
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: state.isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Biriktirish'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}