import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mama_health/core/providers/providers.dart';
import 'package:mama_health/data/repositories/food_repository.dart';

class FoodScreen extends ConsumerStatefulWidget {
  const FoodScreen({super.key});

  @override
  ConsumerState<FoodScreen> createState() => _FoodScreenState();
}

class _FoodScreenState extends ConsumerState<FoodScreen> {
  final _descCtrl = TextEditingController();
  FoodCategory _category = FoodCategory.breakfast;
  CarbsLevel _carbsLevel = CarbsLevel.medium;
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final todayAsync = ref.watch(foodTodayStreamProvider);
    final timeFmt = DateFormat('HH:mm', 'es_MX');

    return Scaffold(
      appBar: AppBar(title: const Text('Registro de Alimentos')),
      body: Column(
        children: [
          // ── Formulario de entrada rápida ─────────────────────────────
          Container(
            color: Theme.of(context).colorScheme.surface,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('¿Qué comiste?',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                TextField(
                  controller: _descCtrl,
                  decoration: InputDecoration(
                    hintText:
                        'Ej: Avena con fruta, pollo a la plancha...',
                    border: const OutlineInputBorder(),
                    errorText: _error,
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () => _descCtrl.clear(),
                    ),
                  ),
                  onSubmitted: (_) => _save(),
                ),
                const SizedBox(height: 12),

                // Categoría (comida del día)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: FoodCategory.values.map((cat) {
                      final selected = _category == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text('${cat.emoji} ${cat.displayName}'),
                          selected: selected,
                          onSelected: (_) =>
                              setState(() => _category = cat),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 8),

                // Nivel de carbohidratos
                Row(
                  children: [
                    const Text('Carbos: ',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    ...CarbsLevel.values.map((level) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(
                              '${level.emoji} ${level.displayName}'),
                          selected: _carbsLevel == level,
                          onSelected: (_) =>
                              setState(() => _carbsLevel = level),
                        ),
                      );
                    }),
                  ],
                ),
                const SizedBox(height: 12),

                FilledButton.icon(
                  onPressed: _isLoading ? null : _save,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.add),
                  label: const Text('Agregar alimento'),
                  style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(44)),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // ── Lista de hoy ─────────────────────────────────────────────
          Expanded(
            child: todayAsync.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (entries) {
                if (entries.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('🍽️',
                            style: TextStyle(fontSize: 48)),
                        const SizedBox(height: 8),
                        Text(
                          'Aún no has registrado alimentos hoy',
                          style: TextStyle(color: Colors.grey.shade500),
                        ),
                      ],
                    ),
                  );
                }
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: Row(
                        children: [
                          Text(
                            'Hoy — ${entries.length} registro(s)',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge,
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: entries.length,
                        itemBuilder: (ctx, i) {
                          final e = entries[i];
                          final catEnum = FoodCategory.values.firstWhere(
                            (c) =>
                                c.name.toUpperCase() == e.category,
                            orElse: () => FoodCategory.snack,
                          );
                          final carbEnum = CarbsLevel.values.firstWhere(
                            (c) =>
                                c.name.toUpperCase() == e.carbsLevel,
                            orElse: () => CarbsLevel.medium,
                          );
                          return Dismissible(
                            key: Key('food_${e.id}'),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              margin:
                                  const EdgeInsets.symmetric(vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.red.shade300,
                                borderRadius:
                                    BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.delete_outline,
                                  color: Colors.white),
                            ),
                            onDismissed: (_) => ref
                                .read(foodRepositoryProvider)
                                .deleteEntry(e),
                            child: Card(
                              margin: const EdgeInsets.only(bottom: 6),
                              child: ListTile(
                                leading: Text(catEnum.emoji,
                                    style:
                                        const TextStyle(fontSize: 24)),
                                title: Text(e.description),
                                subtitle: Text(
                                    '${catEnum.displayName} • Carbos ${carbEnum.emoji} ${carbEnum.displayName}'),
                                trailing: Text(
                                  timeFmt.format(
                                    DateTime.fromMillisecondsSinceEpoch(
                                        e.timestamp),
                                  ),
                                  style: TextStyle(
                                      color: Colors.grey.shade500,
                                      fontSize: 12),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (_descCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Describe qué comiste');
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await ref.read(foodRepositoryProvider).insertEntry(
            description: _descCtrl.text,
            category: _category,
            carbsLevel: _carbsLevel,
          );
      _descCtrl.clear();
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }
}