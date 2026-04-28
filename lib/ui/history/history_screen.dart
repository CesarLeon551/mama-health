import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mama_health/core/providers/providers.dart';
import 'history_notifier.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterSheet(context, ref),
          ),
          IconButton(
            icon: const Icon(Icons.clear_all),
            tooltip: 'Limpiar filtros',
            onPressed: () =>
                ref.read(historyFilterProvider.notifier).clearFilters(),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Barra de búsqueda ──────────────────────────────────────────
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: _SearchBar(),
          ),

          // ── Chips de tipo ──────────────────────────────────────────────
          _TypeFilterChips(),

          // ── Indicador de filtros activos ───────────────────────────────
          _ActiveFiltersIndicator(),

          // ── Lista de entradas ──────────────────────────────────────────
          const Expanded(child: _HistoryList()),
        ],
      ),
    );
  }

  void _showFilterSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => ProviderScope(
        parent: ProviderScope.containerOf(context),
        child: const _FilterBottomSheet(),
      ),
    );
  }
}

// ── Barra de búsqueda ─────────────────────────────────────────────────────────
class _SearchBar extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TextField(
      decoration: InputDecoration(
        hintText: 'Buscar en historial...',
        prefixIcon: const Icon(Icons.search),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      ),
      onChanged: (q) =>
          ref.read(historyFilterProvider.notifier).setSearchQuery(q),
    );
  }
}

// ── Chips de tipo ─────────────────────────────────────────────────────────────
class _TypeFilterChips extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentType = ref.watch(historyFilterProvider).type;

    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: HistoryType.values.map((type) {
          final label = switch (type) {
            HistoryType.all           => 'Todo',
            HistoryType.glucose       => '💉 Glucosa',
            HistoryType.bloodPressure => '🫀 Presión',
            HistoryType.weight        => '⚖️ Peso',
            HistoryType.food          => '🍽️ Alimentos',
          };
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(label),
              selected: currentType == type,
              onSelected: (_) =>
                  ref.read(historyFilterProvider.notifier).setType(type),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ── Indicador de filtros activos ──────────────────────────────────────────────
class _ActiveFiltersIndicator extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(historyFilterProvider);
    final dateFmt = DateFormat('dd/MM/yyyy');

    if (filter.dateFrom == null && filter.dateTo == null) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.date_range, size: 16),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              'Del ${dateFmt.format(filter.dateFrom!)} '
              'al ${dateFmt.format(filter.dateTo!)}',
              style: const TextStyle(fontSize: 12),
            ),
          ),
          GestureDetector(
            onTap: () => ref
                .read(historyFilterProvider.notifier)
                // ignore: invalid_use_of_protected_member
                .state = ref.read(historyFilterProvider).copyWith(
                  clearDates: true,
                ),
            child: const Icon(Icons.close, size: 16),
          ),
        ],
      ),
    );
  }
}

// ── Lista principal ───────────────────────────────────────────────────────────
class _HistoryList extends ConsumerWidget {
  const _HistoryList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entriesAsync = ref.watch(historyEntriesProvider);

    return entriesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (entries) {
        if (entries.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inbox_outlined,
                    size: 64,
                    color: Theme.of(context).colorScheme.outlineVariant),
                const SizedBox(height: 12),
                const Text('No hay registros con estos filtros.',
                    style: TextStyle(fontSize: 16)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: entries.length,
          itemBuilder: (ctx, i) => _HistoryTile(entry: entries[i]),
        );
      },
    );
  }
}

// ── Tile individual con swipe ─────────────────────────────────────────────────
class _HistoryTile extends ConsumerWidget {
  const _HistoryTile({required this.entry});
  final HistoryEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dateFmt = DateFormat('dd/MM/yyyy HH:mm', 'es_MX');
    final dt = DateTime.fromMillisecondsSinceEpoch(entry.timestamp);

    return Dismissible(
      key: Key('${entry.type}_${entry.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.delete_outline, color: Colors.white, size: 28),
            Text('Eliminar',
                style: TextStyle(color: Colors.white, fontSize: 11)),
          ],
        ),
      ),
      confirmDismiss: (_) => showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('¿Eliminar registro?'),
          content: const Text('Esta acción no se puede deshacer.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: Colors.red),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Eliminar'),
            ),
          ],
        ),
      ),
      onDismissed: (_) => _deleteEntry(ref),
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _showEditSheet(context, ref),
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                // Indicador de color por clasificación
                Container(
                  width: 5,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Color(entry.classificationColor),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 12),

                // Contenido
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.title,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      if (entry.subtitle.isNotEmpty)
                        Text(
                          entry.subtitle,
                          style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 13),
                        ),
                      const SizedBox(height: 4),
                      Text(
                        dateFmt.format(dt),
                        style: TextStyle(
                            color: Colors.grey.shade500, fontSize: 11),
                      ),
                    ],
                  ),
                ),

                // Badge de clasificación
                Chip(
                  label: Text(
                    entry.classificationLabel,
                    style: const TextStyle(
                        fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                  backgroundColor:
                      Color(entry.classificationColor).withOpacity(0.15),
                  side: BorderSide(
                      color: Color(entry.classificationColor)),
                  padding: EdgeInsets.zero,
                  materialTapTargetSize:
                      MaterialTapTargetSize.shrinkWrap,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _deleteEntry(WidgetRef ref) async {
    try {
      switch (entry.type) {
        case HistoryType.glucose:
          await ref
              .read(glucoseRepositoryProvider)
              .deleteReading(entry.rawGlucose!);
        case HistoryType.bloodPressure:
          await ref
              .read(bloodPressureRepositoryProvider)
              .deleteReading(entry.rawBP!);
        case HistoryType.weight:
          await ref
              .read(weightRepositoryProvider)
              .deleteReading(entry.rawWeight!);
        case HistoryType.food:
          await ref
              .read(foodRepositoryProvider)
              .deleteEntry(entry.rawFood!);
        default:
          break;
      }
    } catch (_) {}
  }

  void _showEditSheet(BuildContext context, WidgetRef ref) {
    // Por simplicidad mostramos los datos en un sheet informativo.
    // Puedes extender con formularios de edición por tipo.
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _EntryDetailSheet(entry: entry),
    );
  }
}

// ── Detalle / Edición en hoja modal ──────────────────────────────────────────
class _EntryDetailSheet extends StatelessWidget {
  const _EntryDetailSheet({required this.entry});
  final HistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('EEEE d MMMM yyyy, HH:mm', 'es_MX');
    final dt = DateTime.fromMillisecondsSinceEpoch(entry.timestamp);

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(entry.title,
              style: const TextStyle(
                  fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Color(entry.classificationColor).withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Color(entry.classificationColor)),
            ),
            child: Text(entry.classificationLabel,
                style: TextStyle(
                    color: Color(entry.classificationColor),
                    fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 12),
          if (entry.subtitle.isNotEmpty)
            Row(children: [
              const Icon(Icons.notes_outlined, size: 18),
              const SizedBox(width: 8),
              Expanded(child: Text(entry.subtitle)),
            ]),
          const SizedBox(height: 8),
          Row(children: [
            const Icon(Icons.access_time, size: 18),
            const SizedBox(width: 8),
            Text(dateFmt.format(dt)),
          ]),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close),
            label: const Text('Cerrar'),
            style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48)),
          ),
        ],
      ),
    );
  }
}

// ── Hoja de filtros por fecha ─────────────────────────────────────────────────
class _FilterBottomSheet extends ConsumerStatefulWidget {
  const _FilterBottomSheet();

  @override
  ConsumerState<_FilterBottomSheet> createState() =>
      _FilterBottomSheetState();
}

class _FilterBottomSheetState
    extends ConsumerState<_FilterBottomSheet> {
  DateTime? _from;
  DateTime? _to;
  final _dateFmt = DateFormat('dd/MM/yyyy');

  Future<void> _pickDate(bool isFrom) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isFrom
          ? (_from ?? DateTime.now().subtract(const Duration(days: 7)))
          : (_to ?? DateTime.now()),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked == null) return;
    setState(() {
      if (isFrom) {
        _from = picked;
      } else {
        _to = picked;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24, right: 24, top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Filtrar por fechas',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),

          // Presets rápidos
          Wrap(
            spacing: 8,
            children: [
              _presetChip('Hoy', 0),
              _presetChip('Últimos 7 días', 7),
              _presetChip('Últimos 30 días', 30),
              _presetChip('Este mes', -1),
            ],
          ),
          const SizedBox(height: 16),

          // Selectores de fecha
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.calendar_today, size: 18),
                  label: Text(_from != null
                      ? _dateFmt.format(_from!)
                      : 'Desde'),
                  onPressed: () => _pickDate(true),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text('—'),
              ),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.calendar_today, size: 18),
                  label: Text(
                      _to != null ? _dateFmt.format(_to!) : 'Hasta'),
                  onPressed: () => _pickDate(false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          FilledButton(
            onPressed: () {
              if (_from != null && _to != null) {
                ref
                    .read(historyFilterProvider.notifier)
                    .setDateRange(_from!, _to!);
              }
              Navigator.pop(context);
            },
            child: const Text('Aplicar filtro'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () {
              ref
                  .read(historyFilterProvider.notifier)
                  .clearFilters();
              Navigator.pop(context);
            },
            child: const Text('Limpiar filtros'),
          ),
        ],
      ),
    );
  }

  Widget _presetChip(String label, int days) {
    return ActionChip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      onPressed: () {
        final now = DateTime.now();
        if (days == 0) {
          setState(() {
            _from = DateTime(now.year, now.month, now.day);
            _to = now;
          });
        } else if (days == -1) {
          // Este mes
          setState(() {
            _from = DateTime(now.year, now.month, 1);
            _to = now;
          });
        } else {
          setState(() {
            _from = now.subtract(Duration(days: days));
            _to = now;
          });
        }
      },
    );
  }
}