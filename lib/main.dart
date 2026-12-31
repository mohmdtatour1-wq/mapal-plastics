import 'services/csv_export.dart';
import 'screens/performance_screen.dart';
import 'screens/downtime_screen.dart';

import 'package:material_ui/material_ui.dart';

import 'models/production_plan.dart';
import 'screens/plans_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/alerts_screen.dart';
import 'screens/login_screen.dart';
import 'screens/create_plan_screen.dart';
import 'screens/actual_entry_screen.dart';
import 'screens/production_history_screen.dart';
import 'services/auth_service.dart';
import 'services/production_storage.dart';

final AuthService authService = AuthService();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    final savedPlans = await ProductionStorage.load();

    if (savedPlans != null) {
      productionPlans
        ..clear()
        ..addAll(savedPlans);
    }

    runApp(const MyApp());
  } catch (error) {
    runApp(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: Text('Unable to load saved production data.')),
        ),
      ),
    );
  }
}

final List<ProductionPlan> productionPlans = [
  ProductionPlan(
    id: 'P-101',
    machine: 'Machine 01',
    product: 'Plastic Sheets',
    date: '2026-12-14',
    shift: 'A',
    target: 1000,
    actual: 800,
    unit: 'kg',
  ),
  ProductionPlan(
    id: 'P-102',
    machine: 'Machine 02',
    product: 'Packaging Sheets',
    date: '2026-12-14',
    shift: 'B',
    target: 600,
    actual: 580,
    unit: 'kg',
  ),
  ProductionPlan(
    id: 'P-103',
    machine: 'Machine 03',
    product: 'Plastic Sheets',
    date: '2026-12-15',
    shift: 'A',
    target: 1200,
    actual: 1250,
    unit: 'kg',
  ),
];

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mapal Plastics',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: ListenableBuilder(
        listenable: authService,
        builder: (context, child) {
          return authService.isLoggedIn
              ? const HomeScreen()
              : LoginScreen(auth: authService);
        },
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;

  Future<void> createPlan() async {
    final newPlan = await Navigator.push<ProductionPlan>(
      context,
      MaterialPageRoute(
        builder: (context) => CreatePlanScreen(plans: productionPlans),
      ),
    );

    if (newPlan != null && mounted) {
      setState(() {
        productionPlans.add(newPlan);
        selectedIndex = 0;
      });

      try {
        await ProductionStorage.save(productionPlans);
      } catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Changes are in memory but could not be saved.'),
          ),
        );
        return;
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Production plan ${newPlan.id} created successfully'),
        ),
      );
    }
  }

  Future<void> editPlan(ProductionPlan plan) async {
    final updatedPlan = await Navigator.push<ProductionPlan>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            CreatePlanScreen(plans: productionPlans, editingPlan: plan),
      ),
    );

    if (updatedPlan == null || !mounted) return;

    final index = productionPlans.indexWhere(
      (item) => item.id == updatedPlan.id,
    );

    if (index == -1) return;

    setState(() {
      productionPlans[index] = updatedPlan;
    });

    try {
      await ProductionStorage.save(productionPlans);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to save changes locally')),
      );
      return;
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Production plan ${updatedPlan.id} updated')),
    );
  }

  Future<void> recordActual() async {
    final result = await Navigator.push<ActualEntryResult>(
      context,
      MaterialPageRoute(
        builder: (context) => ActualEntryScreen(plans: productionPlans),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        result.plan.actual = (result.plan.actual ?? 0) + result.quantity;
        result.plan.entries.add(
          ProductionEntry(
            quantity: result.quantity,
            recordedAt: DateTime.now(),
            machine: result.plan.machine,
            product: result.plan.product,
            date: result.plan.date,
            shift: result.plan.shift,
            unit: result.plan.unit,
          ),
        );

        selectedIndex = 1;
      });

      try {
        await ProductionStorage.save(productionPlans);
      } catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Changes are in memory but could not be saved.'),
          ),
        );
        return;
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Actual production saved for ${result.plan.id}'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 680;
    final actions = <IconButton>[
      IconButton(
        tooltip: 'Machine downtime',
        icon: const Icon(Icons.timer_off),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const DowntimeScreen()),
        ),
      ),
      IconButton(
        tooltip: 'Export plans CSV',
        icon: const Icon(Icons.download),
        onPressed: () async {
          try {
            final result = await exportPlansCsv(productionPlans);
            if (context.mounted) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(result)));
            }
          } catch (error) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Export failed: $error')),
              );
            }
          }
        },
      ),
      IconButton(
        tooltip: 'Performance',
        icon: const Icon(Icons.bar_chart),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PerformanceScreen(plans: productionPlans),
          ),
        ),
      ),
      IconButton(
        tooltip: 'Production history',
        icon: const Icon(Icons.history),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductionHistoryScreen(plans: productionPlans),
          ),
        ),
      ),
      IconButton(
        tooltip: 'Logout',
        onPressed: authService.logout,
        icon: const Icon(Icons.logout),
      ),
    ];
    final tabs = IndexedStack(
      index: selectedIndex,
      children: [
        PlansScreen(plans: productionPlans, onEdit: editPlan),
        DashboardScreen(plans: productionPlans),
        AlertsScreen(plans: productionPlans),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mapal Plastics'),
        actions: [
          if (compact)
            PopupMenuButton<int>(
              tooltip: 'More actions',
              onSelected: (index) => actions[index].onPressed?.call(),
              itemBuilder: (_) => [
                PopupMenuItem<int>(
                  enabled: false,
                  child: Text(
                    authService.username,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                for (var i = 0; i < actions.length; i++)
                  PopupMenuItem<int>(
                    value: i,
                    child: Row(
                      children: [
                        actions[i].icon,
                        const SizedBox(width: 12),
                        Expanded(child: Text(actions[i].tooltip!)),
                      ],
                    ),
                  ),
              ],
            )
          else ...[
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 140),
              child: Center(
                child: Text(
                  authService.username,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const SizedBox(width: 12),
            ...actions,
            const SizedBox(width: 8),
          ],
        ],
      ),
      body: Column(
        children: [
          Expanded(child: tabs),
          if (selectedIndex == 0)
            SafeArea(
              top: false,
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: recordActual,
                      icon: const Icon(Icons.edit_note),
                      label: const Text('Record Actual'),
                    ),
                    FilledButton.icon(
                      onPressed: createPlan,
                      icon: const Icon(Icons.add),
                      label: const Text('New Plan'),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.list_alt), label: 'Plans'),
          NavigationDestination(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications),
            label: 'Alerts',
          ),
        ],
      ),
    );
  }
}
