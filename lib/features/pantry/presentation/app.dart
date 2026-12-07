import 'package:material_ui/material_ui.dart';

import '../domain/models.dart';
import 'pantry_store.dart';

const _ink = Color(0xFF17323D);
const _teal = Color(0xFF177C72);
const _mint = Color(0xFFDFF1EA);
const _cream = Color(0xFFFFFBF1);
const _amber = Color(0xFFE59635);
const _coral = Color(0xFFB9574F);

class FirstUseApp extends StatelessWidget {
  const FirstUseApp({super.key, required this.store, required this.endpoint});
  final PantryStore store;
  final String endpoint;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Primero se Usa',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _teal,
          brightness: Brightness.light,
          surface: _cream,
        ),
        scaffoldBackgroundColor: _cream,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(14))),
          filled: true,
          fillColor: Colors.white,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      ),
      home: _Navigator(store: store, endpoint: endpoint),
    );
  }
}

class FoodFormScreen extends StatelessWidget {
  const FoodFormScreen({
    super.key,
    required this.store,
    required this.onBack,
    required this.onSaved,
  });

  final PantryStore store;
  final VoidCallback onBack;
  final VoidCallback onSaved;

  @override
  Widget build(BuildContext context) {
    return _FoodItemForm(store: store, back: onBack, saved: onSaved);
  }
}

enum _Page { home, items, newFoodItem, composer, plan, summary }

class _Location {
  const _Location(this.page, [this.id]);
  final _Page page;
  final String? id;
}

class _Navigator extends StatefulWidget {
  const _Navigator({required this.store, required this.endpoint});
  final PantryStore store;
  final String endpoint;

  @override
  State<_Navigator> createState() => _NavigatorState();
}

class _NavigatorState extends State<_Navigator> {
  final _stack = <_Location>[const _Location(_Page.home)];

  @override
  void initState() {
    super.initState();
    widget.store.addListener(_changed);
    widget.store.refresh();
  }

  @override
  void dispose() {
    widget.store.removeListener(_changed);
    super.dispose();
  }

  void _changed() => mounted ? setState(() {}) : null;
  void _push(_Page page, [String? id]) =>
      setState(() => _stack.add(_Location(page, id)));
  void _back() => setState(() {
        if (_stack.length > 1) {
          _stack.removeLast();
        }
      });
  void _home() => setState(() {
        _stack
          ..clear()
          ..add(const _Location(_Page.home));
      });

  @override
  Widget build(BuildContext context) {
    final location = _stack.last;
    return switch (location.page) {
      _Page.home => _Home(
          store: widget.store,
          endpoint: widget.endpoint,
          open: _push,
        ),
      _Page.items => _FoodItems(store: widget.store, open: _push, back: _back),
      _Page.newFoodItem => _FoodItemForm(
          store: widget.store,
          back: _back,
          saved: _home,
        ),
      _Page.composer => _Composer(
          store: widget.store,
          back: _back,
          opened: (id) {
            _home();
            _push(_Page.plan, id);
          },
        ),
      _Page.plan => _PlanScreen(
          store: widget.store,
          id: location.id!,
          back: _back,
        ),
      _Page.summary => _Summary(store: widget.store, back: _back),
    };
  }
}

class _Frame extends StatelessWidget {
  const _Frame({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: child,
      ),
    );
  }
}

class _Home extends StatelessWidget {
  const _Home(
      {required this.store, required this.endpoint, required this.open});
  final PantryStore store;
  final String endpoint;
  final void Function(_Page, [String?]) open;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Primero se Usa',
            style: TextStyle(fontWeight: FontWeight.w900)),
        actions: [
          TextButton(
              onPressed: () => open(_Page.summary),
              child: const Text('Resumen')),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('new-item-fab'),
        onPressed: () => open(_Page.newFoodItem),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo alimento'),
      ),
      body: _Frame(
        child: store.loading && store.items.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : store.error != null && store.items.isEmpty
                ? _Empty(
                    icon: Icons.cloud_off_outlined,
                    title: 'No pudimos cargar tus planes',
                    body: '${store.error}\n$endpoint',
                    action: FilledButton(
                      onPressed: store.refresh,
                      child: const Text('Reintentar'),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: store.refresh,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(18, 18, 18, 100),
                      children: [
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: _ink,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('APROVECHA LO QUE YA TIENES',
                                  style: TextStyle(
                                      color: _mint,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.1)),
                              const SizedBox(height: 10),
                              Text(
                                  '${store.pending.length} alimentos disponibles',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 27,
                                      fontWeight: FontWeight.w900)),
                              const SizedBox(height: 6),
                              const Text(
                                  'Prioriza por fecha, ubicación y momento de consumo.',
                                  style: TextStyle(color: Color(0xFFD7E5E8))),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                                child: _Quick(
                                    icon: Icons.checklist,
                                    label: 'Inventario',
                                    count: store.pending.length,
                                    onTap: () => open(_Page.items))),
                            const SizedBox(width: 10),
                            Expanded(
                                child: _Quick(
                                    icon: Icons.route_outlined,
                                    label: 'Planes',
                                    count: store.openPlans.length,
                                    onTap: () => open(_Page.composer))),
                          ],
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          key: const Key('new-item'),
                          onPressed: () => open(_Page.newFoodItem),
                          icon: const Icon(Icons.add),
                          label: const Text('Añadir alimento'),
                        ),
                        const SizedBox(height: 24),
                        const Text('Planes abiertos',
                            style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                color: _ink)),
                        const SizedBox(height: 10),
                        if (store.openPlans.isEmpty)
                          _InlineEmpty(
                            text:
                                'Aún no hay planes. Elige al menos dos alimentos disponibles.',
                            action: TextButton(
                                onPressed: () => open(_Page.composer),
                                child: const Text('Crear un plan')),
                          )
                        else
                          ...store.openPlans.map((plan) => _PlanCard(
                              plan: plan,
                              stops: store.itemsFor(plan),
                              onTap: () => open(_Page.plan, plan.id))),
                      ],
                    ),
                  ),
      ),
    );
  }
}

class _Quick extends StatelessWidget {
  const _Quick(
      {required this.icon,
      required this.label,
      required this.count,
      required this.onTap});
  final IconData icon;
  final String label;
  final int count;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: '$label, $count',
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFD6E1DD))),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(icon, color: _teal),
              const SizedBox(height: 12),
              Text('$count',
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.w900, color: _ink)),
              Text(label, style: const TextStyle(color: Color(0xFF5D7177)))
            ]),
          ),
        ),
      );
}

class _FoodItems extends StatelessWidget {
  const _FoodItems(
      {required this.store, required this.open, required this.back});
  final PantryStore store;
  final void Function(_Page, [String?]) open;
  final VoidCallback back;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            leading: BackButton(onPressed: back),
            title: const Text('Alimentos pendientes',
                style: TextStyle(fontWeight: FontWeight.w900))),
        floatingActionButton: FloatingActionButton(
            onPressed: () => open(_Page.newFoodItem),
            tooltip: 'Nuevo alimento',
            child: const Icon(Icons.add)),
        body: _Frame(
          child: store.pending.isEmpty
              ? _Empty(
                  icon: Icons.task_alt,
                  title: 'Tu inventario está vacío',
                  body:
                      'Registra alimentos de demostración para decidir qué usar primero.',
                  action: FilledButton(
                      onPressed: () => open(_Page.newFoodItem),
                      child: const Text('Registrar alimento')))
              : ListView.builder(
                  padding: const EdgeInsets.all(18),
                  itemCount: store.pending.length,
                  itemBuilder: (context, index) {
                    final item = store.pending[index];
                    final partners = store.pending
                        .where((other) =>
                            other.id != item.id &&
                            compatibilityScore(item, other) >= 3)
                        .length;
                    return _FoodItemCard(
                        item: item,
                        compatibility: partners,
                        onDelete: () async {
                          final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                      title: const Text('¿Eliminar alimento?'),
                                      content: const Text(
                                          'Se retirará del sandbox local.'),
                                      actions: [
                                        TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context, false),
                                            child: const Text('Cancelar')),
                                        TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context, true),
                                            child: const Text('Eliminar'))
                                      ]));
                          if (confirmed == true) {
                            await store.deleteFoodItem(item.id);
                          }
                        });
                  },
                ),
        ),
      );
}

class _FoodItemCard extends StatelessWidget {
  const _FoodItemCard(
      {required this.item,
      required this.compatibility,
      required this.onDelete});
  final FoodItem item;
  final int compatibility;
  final VoidCallback onDelete;
  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 11),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                    color: _mint, borderRadius: BorderRadius.circular(13)),
                child: const Icon(Icons.place_outlined, color: _teal)),
            const SizedBox(width: 13),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(item.title,
                      style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: _ink)),
                  const SizedBox(height: 4),
                  Text(
                      '${item.storage} · usar antes de ${_time(item.useFirstBy)} · ${item.portions} porciones',
                      style: const TextStyle(color: Color(0xFF60757A))),
                  if (compatibility > 0)
                    Text('$compatibility afinidades',
                        style: const TextStyle(
                            color: _teal, fontWeight: FontWeight.w700))
                ])),
            IconButton(
                onPressed: onDelete,
                tooltip: 'Eliminar ${item.title}',
                icon: const Icon(Icons.delete_outline, color: _coral)),
          ]),
        ),
      );
}

class _FoodItemForm extends StatefulWidget {
  const _FoodItemForm(
      {required this.store, required this.back, required this.saved});
  final PantryStore store;
  final VoidCallback back;
  final VoidCallback saved;
  @override
  State<_FoodItemForm> createState() => _FoodItemFormState();
}

class _FoodItemFormState extends State<_FoodItemForm> {
  final _key = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _zone = TextEditingController();
  final _duration = TextEditingController(text: '2');
  final _notes = TextEditingController();
  TimeOfDay _start = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _end = const TimeOfDay(hour: 12, minute: 0);
  MealMoment _moment = MealMoment.breakfast;

  @override
  void dispose() {
    _title.dispose();
    _zone.dispose();
    _duration.dispose();
    _notes.dispose();
    super.dispose();
  }

  DateTime _date(TimeOfDay time) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, time.hour, time.minute);
  }

  Future<void> _submit() async {
    if (!_key.currentState!.validate()) {
      return;
    }
    if (!_date(_end).isAfter(_date(_start))) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('La hora final debe ser posterior a la inicial.')));
      return;
    }
    final now = DateTime.now();
    final value = FoodItem(
        id: 'item-${now.microsecondsSinceEpoch}',
        title: _title.text.trim(),
        storage: _zone.text.trim(),
        addedAt: _date(_start),
        useFirstBy: _date(_end),
        portions: int.parse(_duration.text),
        moment: _moment,
        status: FoodStatus.available,
        notes: _notes.text.trim(),
        createdAt: now);
    if (await widget.store.saveFoodItem(value)) {
      widget.saved();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            leading: BackButton(onPressed: widget.back),
            title: const Text('Nuevo alimento',
                style: TextStyle(fontWeight: FontWeight.w900))),
        body: _Frame(
            child: Form(
                key: _key,
                child: ListView(padding: const EdgeInsets.all(20), children: [
                  const Text('Haz visible lo que ya tienes',
                      style: TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.w900,
                          color: _ink)),
                  const SizedBox(height: 6),
                  const Text(
                      'Usa fechas orientativas de demostración; la app no decide si un alimento es seguro.',
                      style: TextStyle(color: Color(0xFF60757A))),
                  const SizedBox(height: 22),
                  TextFormField(
                      controller: _title,
                      decoration: const InputDecoration(
                          labelText: 'Nombre del alimento'),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                              ? 'Escribe el nombre del alimento.'
                              : null),
                  const SizedBox(height: 14),
                  TextFormField(
                      controller: _zone,
                      decoration: const InputDecoration(
                          labelText: 'Dónde está guardado'),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                              ? 'Indica una ubicación.'
                              : null),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<MealMoment>(
                      initialValue: _moment,
                      decoration:
                          const InputDecoration(labelText: 'Momento sugerido'),
                      items: MealMoment.values
                          .map((moment) => DropdownMenuItem(
                              value: moment, child: Text(momentLabel(moment))))
                          .toList(),
                      onChanged: (moment) => setState(() => _moment = moment!)),
                  const SizedBox(height: 14),
                  Row(children: [
                    Expanded(
                        child: _TimeField(
                            label: 'Registrado a las',
                            value: _start,
                            changed: (value) =>
                                setState(() => _start = value))),
                    const SizedBox(width: 10),
                    Expanded(
                        child: _TimeField(
                            label: 'Usar primero antes de',
                            value: _end,
                            changed: (value) => setState(() => _end = value)))
                  ]),
                  const SizedBox(height: 14),
                  TextFormField(
                      controller: _duration,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          labelText: 'Porciones disponibles'),
                      validator: (value) {
                        final parsed = int.tryParse(value ?? '');
                        return parsed == null || parsed < 1 || parsed > 50
                            ? 'Usa un valor entre 1 y 50.'
                            : null;
                      }),
                  const SizedBox(height: 14),
                  TextFormField(
                      controller: _notes,
                      maxLines: 3,
                      decoration:
                          const InputDecoration(labelText: 'Nota opcional')),
                  const SizedBox(height: 20),
                  FilledButton(
                      key: const Key('save-item'),
                      onPressed: widget.store.loading ? null : _submit,
                      child: Text(widget.store.loading
                          ? 'Guardando…'
                          : 'Guardar alimento')),
                ]))),
      );
}

class _TimeField extends StatelessWidget {
  const _TimeField(
      {required this.label, required this.value, required this.changed});
  final String label;
  final TimeOfDay value;
  final ValueChanged<TimeOfDay> changed;
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () async {
          final picked =
              await showTimePicker(context: context, initialTime: value);
          if (picked != null) {
            changed(picked);
          }
        },
        child: InputDecorator(
            decoration: InputDecoration(labelText: label),
            child: Text(value.format(context))),
      );
}

class _Composer extends StatefulWidget {
  const _Composer(
      {required this.store, required this.back, required this.opened});
  final PantryStore store;
  final VoidCallback back;
  final ValueChanged<String> opened;
  @override
  State<_Composer> createState() => _ComposerState();
}

class _ComposerState extends State<_Composer> {
  final _title = TextEditingController(text: 'Plan de esta semana');
  final _selected = <String>{};
  MealMoment _moment = MealMoment.breakfast;
  String? _error;
  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_selected.length < 2) {
      setState(() => _error = 'Selecciona al menos dos alimentos.');
      return;
    }
    if (_title.text.trim().isEmpty) {
      setState(() => _error = 'Escribe un nombre para el plan.');
      return;
    }
    final now = DateTime.now();
    try {
      final plan = createPlan(
          id: 'plan-${now.microsecondsSinceEpoch}',
          title: _title.text,
          date: now,
          moment: _moment,
          items: widget.store.pending
              .where((item) => _selected.contains(item.id))
              .toList(),
          now: now);
      if (await widget.store.createPlan(plan)) {
        widget.opened(plan.id);
      }
    } catch (error) {
      setState(() => _error = error.toString());
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            leading: BackButton(onPressed: widget.back),
            title: const Text('Crear plan de uso',
                style: TextStyle(fontWeight: FontWeight.w900))),
        body: _Frame(
            child: widget.store.pending.length < 2
                ? _Empty(
                    icon: Icons.route_outlined,
                    title: 'Faltan alimentos',
                    body:
                        'Necesitas al menos dos alimentos disponibles para crear un plan.',
                    action: OutlinedButton(
                        onPressed: widget.back, child: const Text('Volver')))
                : ListView(padding: const EdgeInsets.all(20), children: [
                    const Text('Elige qué usar primero',
                        style: TextStyle(
                            fontSize: 27,
                            fontWeight: FontWeight.w900,
                            color: _ink)),
                    const SizedBox(height: 6),
                    const Text(
                        'La prioridad es orientativa; revisa siempre olor, aspecto y conservación.',
                        style: TextStyle(color: Color(0xFF60757A))),
                    const SizedBox(height: 18),
                    TextField(
                        controller: _title,
                        decoration: const InputDecoration(
                            labelText: 'Nombre del plan')),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<MealMoment>(
                        initialValue: _moment,
                        decoration: const InputDecoration(
                            labelText: 'Momento principal'),
                        items: MealMoment.values
                            .map((moment) => DropdownMenuItem(
                                value: moment,
                                child: Text(momentLabel(moment))))
                            .toList(),
                        onChanged: (moment) =>
                            setState(() => _moment = moment!)),
                    const SizedBox(height: 16),
                    ...widget.store.pending.map((item) => CheckboxListTile(
                          value: _selected.contains(item.id),
                          title: Text(item.title,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800)),
                          subtitle: Text(
                              '${item.storage} · ${_time(item.addedAt)}–${_time(item.useFirstBy)} · ${momentLabel(item.moment)}'),
                          secondary:
                              const Icon(Icons.kitchen_outlined, color: _teal),
                          onChanged: (selected) => setState(() {
                            selected == true
                                ? _selected.add(item.id)
                                : _selected.remove(item.id);
                            _error = null;
                          }),
                        )),
                    if (_error != null)
                      Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(_error!,
                              style: const TextStyle(
                                  color: _coral, fontWeight: FontWeight.w700))),
                    FilledButton(
                        key: const Key('save-plan'),
                        onPressed: widget.store.loading ? null : _save,
                        child: const Text('Guardar plan')),
                  ])),
      );
}

class _PlanScreen extends StatelessWidget {
  const _PlanScreen(
      {required this.store, required this.id, required this.back});
  final PantryStore store;
  final String id;
  final VoidCallback back;
  @override
  Widget build(BuildContext context) {
    final plan = store.planById(id);
    if (plan == null) {
      return Scaffold(
          body: _Empty(
              icon: Icons.event_note_outlined,
              title: 'Plan no disponible',
              body: 'Regresa al inicio para continuar.',
              action:
                  FilledButton(onPressed: back, child: const Text('Volver'))));
    }
    final stops = store.itemsFor(plan);
    return Scaffold(
      appBar: AppBar(
          leading: BackButton(onPressed: back),
          title: Text(plan.title,
              style: const TextStyle(fontWeight: FontWeight.w900))),
      body: _Frame(
          child: ListView(padding: const EdgeInsets.all(18), children: [
        Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
                color: _ink, borderRadius: BorderRadius.circular(22)),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(planStatusLabel(plan.status).toUpperCase(),
                  style: const TextStyle(
                      color: _mint,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1)),
              const SizedBox(height: 10),
              Text('${stops.length} alimentos · ${momentLabel(plan.moment)}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w900)),
              const SizedBox(height: 6),
              Text(
                  '${stops.where((item) => item.status == FoodStatus.used).length}/${stops.length} completadas',
                  style: const TextStyle(color: Color(0xFFD7E5E8)))
            ])),
        const SizedBox(height: 20),
        const Text('Alimentos',
            style: TextStyle(
                fontSize: 20, fontWeight: FontWeight.w900, color: _ink)),
        const SizedBox(height: 8),
        ...stops.asMap().entries.map((entry) {
          final item = entry.value;
          final done = item.status == FoodStatus.used;
          return Semantics(
              label: '${item.title}, ${done ? 'completado' : 'pendiente'}',
              checked: done,
              child: Card(
                  child: CheckboxListTile(
                      value: done,
                      onChanged: plan.status == PlanStatus.active
                          ? (_) => store.toggleUsed(item)
                          : null,
                      title: Text('${entry.key + 1}. ${item.title}',
                          style: TextStyle(
                              fontWeight: FontWeight.w800,
                              decoration:
                                  done ? TextDecoration.lineThrough : null)),
                      subtitle: Text(
                          '${item.storage} · ${item.portions} porciones'))));
        }),
        const SizedBox(height: 12),
        if (plan.status == PlanStatus.draft)
          FilledButton(
              onPressed: () => store.savePlan(startPlan(plan, DateTime.now())),
              child: const Text('Empezar a usar')),
        if (plan.status == PlanStatus.active)
          FilledButton(
              onPressed: () async {
                try {
                  await store
                      .savePlan(completePlan(plan, stops, DateTime.now()));
                } catch (error) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(error.toString())));
                  }
                }
              },
              child: const Text('Completar plan')),
        if (plan.status == PlanStatus.completed)
          const _InlineEmpty(
              text:
                  'Plan finalizado. El resumen conserva únicamente resultados calculados desde tus datos.'),
      ])),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.store, required this.back});
  final PantryStore store;
  final VoidCallback back;
  @override
  Widget build(BuildContext context) {
    final usedInPlans = store.plannedFoods;
    return Scaffold(
      appBar: AppBar(
          leading: BackButton(onPressed: back),
          title: const Text('Resumen',
              style: TextStyle(fontWeight: FontWeight.w900))),
      body: _Frame(
          child: ListView(padding: const EdgeInsets.all(20), children: [
        const Text('Tu aprovechamiento',
            style: TextStyle(
                fontSize: 27, fontWeight: FontWeight.w900, color: _ink)),
        const SizedBox(height: 6),
        const Text(
            'Sin inventar ahorro ni seguridad alimentaria: solo resultados de tus registros.',
            style: TextStyle(color: Color(0xFF60757A))),
        const SizedBox(height: 20),
        Wrap(spacing: 10, runSpacing: 10, children: [
          _Metric(
              value: '${store.completedFoodItems}', label: 'alimentos usados'),
          _Metric(
              value: '${store.completedPlans}', label: 'planes completados'),
          _Metric(
              value: '$usedInPlans', label: 'alimentos incluidos en planes'),
        ]),
        const SizedBox(height: 22),
        Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
                color: _mint, borderRadius: BorderRadius.circular(17)),
            child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Cómo se calcula',
                      style:
                          TextStyle(fontWeight: FontWeight.w900, color: _ink)),
                  SizedBox(height: 5),
                  Text(
                      'Los contadores se calculan con alimentos marcados como usados y planes completados. No se atribuyen ahorros, frescura ni decisiones de inocuidad.',
                      style: TextStyle(color: Color(0xFF4F666C), height: 1.4))
                ])),
      ])),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.value, required this.label});
  final String value;
  final String label;
  @override
  Widget build(BuildContext context) => Semantics(
      label: '$value $label',
      child: Container(
          width: 155,
          height: 125,
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
              color: _ink, borderRadius: BorderRadius.circular(18)),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(value,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 31,
                    fontWeight: FontWeight.w900)),
            const SizedBox(height: 5),
            Text(label, style: const TextStyle(color: _mint))
          ])));
}

class _PlanCard extends StatelessWidget {
  const _PlanCard(
      {required this.plan, required this.stops, required this.onTap});
  final UsePlan plan;
  final List<FoodItem> stops;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: ListTile(
          onTap: onTap,
          contentPadding: const EdgeInsets.all(15),
          leading: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                  color: const Color(0xFFFFE9CB),
                  borderRadius: BorderRadius.circular(14)),
              child: const Icon(Icons.route_outlined, color: _amber)),
          title: Text(plan.title,
              style: const TextStyle(fontWeight: FontWeight.w900, color: _ink)),
          subtitle:
              Text('${stops.length} alimentos · ${momentLabel(plan.moment)}'),
          trailing: const Icon(Icons.chevron_right),
        ),
      );
}

class _Empty extends StatelessWidget {
  const _Empty(
      {required this.icon,
      required this.title,
      required this.body,
      required this.action});
  final IconData icon;
  final String title;
  final String body;
  final Widget action;
  @override
  Widget build(BuildContext context) => Center(
      child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(children: [
            Icon(icon, size: 64, color: _teal),
            const SizedBox(height: 14),
            Text(title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 24, fontWeight: FontWeight.w900, color: _ink)),
            const SizedBox(height: 8),
            Text(body,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF60757A), height: 1.45)),
            const SizedBox(height: 22),
            action
          ])));
}

class _InlineEmpty extends StatelessWidget {
  const _InlineEmpty({required this.text, this.action});
  final String text;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(17),
      decoration:
          BoxDecoration(color: _mint, borderRadius: BorderRadius.circular(15)),
      child: Row(children: [
        const Icon(Icons.info_outline, color: _teal),
        const SizedBox(width: 10),
        Expanded(
            child:
                Text(text, style: const TextStyle(color: Color(0xFF50686D)))),
        if (action != null) action!
      ]));
}

String _time(DateTime value) =>
    '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
