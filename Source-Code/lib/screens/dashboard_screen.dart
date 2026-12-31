import 'package:material_ui/material_ui.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onCalculate});

  final VoidCallback onCalculate;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          Text('AutiRoutine', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text('Your day, one step at a time', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: colors.onSurfaceVariant)),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [colors.primary, colors.tertiary]),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('READY FOR TODAY?', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                const Text('Follow a familiar daily routine', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: onCalculate,
                  style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: colors.primary),
                  icon: const Icon(Icons.calculate),
                  label: const Text("Start today's routine"),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
